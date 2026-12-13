"""
Environment commands for WoW addon development.
Handles addon creation, junction syncing, and environment discovery.
"""

import asyncio
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path
from typing import Any, List, Optional

from afd import CommandResult, error, success
from afd.core.metadata import create_source
from pydantic import BaseModel, Field

# Use centralized config
from ..config import find_addon_path, get_config, get_data_dir
from ._common import _remove_tree_robust, addon_not_found, is_safe_component

TEMPLATE_NAME = "TemplateAddon"
AUTHOR_PLACEHOLDERS = ("YourName", "Your Name")
_SKIP_REWRITE_DIRS = {"libs", ".git"}
_MAX_REWRITE_BYTES = 2_000_000


# ═══════════════════════════════════════════════════════════════════════════════
# HELPERS
# ═══════════════════════════════════════════════════════════════════════════════


def _rewrite_template_file(path: Path, name: str, author: Optional[str]) -> None:
    """Replace template placeholders in one text file, preserving its bytes otherwise."""
    raw = path.read_bytes()
    if len(raw) > _MAX_REWRITE_BYTES or b"\0" in raw:
        return
    try:
        text = raw.decode("utf-8")
    except UnicodeDecodeError:
        return
    updated = text.replace(TEMPLATE_NAME, name)
    if author:
        for placeholder in AUTHOR_PLACEHOLDERS:
            updated = updated.replace(placeholder, author)
    if updated != text:
        path.write_bytes(updated.encode("utf-8"))


def scaffold_addon(template: Path, dest: Path, name: str, author: Optional[str]) -> int:
    """Copy ``template`` to ``dest`` and personalise it. Returns the file count.

    The copy is removed again when any step fails so no half-made addon remains.
    """
    shutil.copytree(
        template, dest, ignore=shutil.ignore_patterns(".git", "__pycache__")
    )
    try:
        for path in dest.rglob("*"):
            relative = path.relative_to(dest).parts[:-1]
            if path.is_file() and not any(
                part.lower() in _SKIP_REWRITE_DIRS for part in relative
            ):
                _rewrite_template_file(path, name, author)
        # Deepest first so renaming a folder never invalidates a pending path
        for path in sorted(dest.rglob("*"), key=lambda p: len(p.parts), reverse=True):
            if TEMPLATE_NAME in path.name:
                path.rename(path.with_name(path.name.replace(TEMPLATE_NAME, name)))
        return sum(1 for p in dest.rglob("*") if p.is_file())
    except Exception:
        _remove_tree_robust(dest)
        raise


# ═══════════════════════════════════════════════════════════════════════════════
# COMMAND REGISTRATION
# ═══════════════════════════════════════════════════════════════════════════════


def register_commands(server):
    """Register all environment commands with the AFD server."""

    # ═══════════════════════════════════════════════════════════════════════════
    # addon.create - Create new addon from template
    # ═══════════════════════════════════════════════════════════════════════════

    class AddonCreateInput(BaseModel):
        name: str = Field(..., description="Name for the new addon")
        template: Optional[str] = Field(
            None, description="Template to use (defaults to _TemplateAddon)"
        )
        author: Optional[str] = Field(None, description="Author name for metadata")

    class AddonCreateResult(BaseModel):
        name: str
        path: str
        files_created: int = 0
        next_steps: List[str] = []

    @server.command(
        name="addon.create",
        description="Create a new WoW addon from a template",
        input_schema=AddonCreateInput,
        output_schema=AddonCreateResult,
    )
    async def create_addon(
        input: AddonCreateInput, context: Any = None
    ) -> CommandResult[AddonCreateResult]:
        if not is_safe_component(input.name):
            return error(
                code="INVALID_NAME",
                message=f"Invalid addon name: {input.name!r}",
                suggestion="Use a single folder name without path separators or reserved characters",
            )
        if input.author is not None and (
            not input.author.strip() or any(ord(c) < 32 for c in input.author)
        ):
            return error(
                code="INVALID_AUTHOR",
                message="The author must be a single line of text",
                suggestion="Provide a plain author name or omit it",
            )

        config = get_config()
        dev_path = config.dev_path

        if not dev_path or not dev_path.exists():
            return error(
                code="DEV_PATH_NOT_FOUND",
                message="Development path not found or not configured",
                suggestion="Set MECHANIC_DEV_PATH environment variable or create ~/.mechanic/config.json",
            )

        addon_path = dev_path / input.name
        if addon_path.exists():
            return error(
                code="ADDON_EXISTS",
                message=f"Addon '{input.name}' already exists at {addon_path}",
                suggestion="Choose a different name or delete the existing folder",
            )

        template_path = Path(input.template) if input.template else config.template_path
        if not template_path or not template_path.is_dir():
            return error(
                code="TEMPLATE_NOT_FOUND",
                message=f"Template not found: {template_path}",
                suggestion="Ensure _TemplateAddon exists in your dev path or specify a valid template path",
            )

        try:
            files_created = await asyncio.to_thread(
                scaffold_addon, template_path, addon_path, input.name, input.author
            )
        except Exception as e:
            if addon_path.exists():
                await asyncio.to_thread(_remove_tree_robust, addon_path)
            return error(
                code="COPY_FAILED",
                message=f"Failed to create addon from template: {e}",
                suggestion="Check permissions and disk space; nothing was left behind, so you can retry",
            )

        src = create_source(
            type="folder",
            id=f"addon-{input.name}",
            title=input.name,
            location=str(addon_path),
        )

        def call(command: str) -> str:
            return f"mech call {command} '{json.dumps({'addon': input.name})}'"

        next_steps = [call("addon.sync"), call("addon.validate")]
        if not input.author:
            next_steps.append(f"Set ## Author in {input.name}/{input.name}.toc")
        next_steps.append(f"Edit {input.name}/Core.lua to add your addon logic")
        return success(
            data=AddonCreateResult(
                name=input.name,
                path=str(addon_path),
                files_created=files_created,
                next_steps=next_steps,
            ),
            reasoning=f"Created addon repo '{input.name}' from {template_path.name}",
            sources=[src],
            confidence=1.0,
        )

    # ═══════════════════════════════════════════════════════════════════════════
    # addon.sync - Create junction links to WoW clients
    # ═══════════════════════════════════════════════════════════════════════════

    class AddonSyncInput(BaseModel):
        addon: str = Field(..., description="Name of the addon to sync")
        flavors: Optional[List[str]] = Field(
            None, description="WoW flavors to sync to (defaults to all)"
        )
        dry_run: bool = Field(
            False,
            description="Validate and preview junctions without creating directories or links",
        )

    class SyncLink(BaseModel):
        flavor: str
        target: str
        status: str
        source: str = ""

    class AddonSyncResult(BaseModel):
        addon: str
        dry_run: bool = False
        links: List[SyncLink] = Field(default_factory=list)
        success_count: int = 0
        error_count: int = 0
        steps_completed: List[str] = Field(default_factory=list)
        recovery: List[str] = Field(default_factory=list)

    def plan_links(
        wow_base: Path, source: Path, addon: str, flavors: List[str]
    ) -> List[SyncLink]:
        """Preflight one link per installed client; nothing is created."""
        links = []
        for flavor in dict.fromkeys(flavors):
            client = wow_base / flavor
            target = client / "Interface" / "AddOns" / addon
            if not client.is_dir():
                status = "skipped: client not installed"
            elif not target.parent.resolve().is_relative_to(wow_base.resolve()):
                status = "conflict: parent points outside WoW installation"
            elif os.path.lexists(target):
                status = (
                    "exists"
                    if target.exists() and target.resolve() == source
                    else "conflict: existing target differs from source"
                )
            else:
                status = "planned"
            links.append(
                SyncLink(
                    flavor=flavor, target=str(target), source=str(source), status=status
                )
            )
        return links

    def create_link(target: Path, source: Path) -> None:
        target.parent.mkdir(parents=True, exist_ok=True)
        if sys.platform == "win32":
            env = os.environ.copy()
            env.update(
                MECHANIC_LINK_TARGET=str(target), MECHANIC_LINK_SOURCE=str(source)
            )
            result = subprocess.run(
                [
                    "powershell",
                    "-NoProfile",
                    "-Command",
                    "New-Item -ItemType Junction -Path $env:MECHANIC_LINK_TARGET -Target $env:MECHANIC_LINK_SOURCE -ErrorAction Stop | Out-Null",
                ],
                capture_output=True,
                text=True,
                encoding="utf-8",
                errors="replace",
                timeout=30,
                env=env,
            )
            if result.returncode:
                raise OSError(result.stderr.strip() or "Junction creation failed")
        else:
            target.symlink_to(source, target_is_directory=True)

    @server.command(
        name="addon.sync",
        description="Preflight and create addon junction links; supports dry_run",
        input_schema=AddonSyncInput,
        output_schema=AddonSyncResult,
    )
    async def sync_addon(
        input: AddonSyncInput, context: Any = None
    ) -> CommandResult[AddonSyncResult]:
        config = get_config()
        wow_base = config.wow_root
        if not wow_base or not wow_base.exists():
            return error(
                code="WOW_NOT_FOUND",
                message="WoW installation not found",
                suggestion="Configure MECHANIC_WOW_ROOT",
            )
        flavors = input.flavors or config.flavors
        if not is_safe_component(input.addon) or any(
            not is_safe_component(f) for f in flavors
        ):
            return error(
                code="INVALID_TARGET",
                message="Addon and flavors must be single folder names",
                suggestion="Use configured WoW flavor names and an addon folder name",
            )
        found = find_addon_path(input.addon)
        if not found:
            return addon_not_found(
                input.addon, "Check the addon name or create it first"
            )
        source = found.resolve()
        if not (source / f"{input.addon}.toc").is_file():
            return error(
                code="NO_TOC",
                message=f"{source} does not contain {input.addon}.toc",
                suggestion="Point the addon at the folder that holds its .toc (not the repository root); "
                "a junction to the wrong folder would not load in game",
            )

        data = AddonSyncResult(addon=input.addon, dry_run=input.dry_run)
        data.links = await asyncio.to_thread(
            plan_links, wow_base, source, input.addon, flavors
        )
        conflicts = [link for link in data.links if link.status.startswith("conflict")]
        if conflicts:
            data.error_count = len(conflicts)
            data.recovery = [
                "Inspect conflicting targets and correct the configured paths before syncing."
            ]
            result = error(
                code="SYNC_PREFLIGHT_FAILED",
                message="Conflicting addon destinations",
                suggestion=data.recovery[0],
                details={"links": [link.model_dump() for link in conflicts]},
            )
            result.data = data
            return result
        if not any(link.status in ("planned", "exists") for link in data.links):
            return error(
                code="NO_CLIENT_FOUND",
                message="None of the requested WoW clients are installed",
                suggestion=f"Check MECHANIC_WOW_ROOT ({wow_base}) and the flavors {list(dict.fromkeys(flavors))}",
            )
        if input.dry_run:
            return success(
                data, reasoning="Junction preview; no directories or links created"
            )
        for link in data.links:
            if link.status == "exists":
                data.success_count += 1
                continue
            if link.status != "planned":
                continue
            target = Path(link.target)
            try:
                await asyncio.to_thread(create_link, target, source)
                link.status = "created"
                data.success_count += 1
                data.steps_completed.append(str(target))
            except Exception as exc:
                link.status = f"error: {exc}"
                data.error_count += 1
                data.recovery = [
                    "Inspect the failed target and its parent folders; completed links and created parent directories remain.",
                    "Correct permissions or paths and retry addon.sync; existing matching links are preserved.",
                ]
                result = error(
                    code="SYNC_PARTIAL_FAILURE",
                    message=f"Could not create {target}: {exc}",
                    suggestion=data.recovery[0],
                    details={
                        "steps_completed": data.steps_completed,
                        "failed_target": str(target),
                        "recovery": data.recovery,
                    },
                )
                result.data = data
                return result
        return success(
            data,
            reasoning=f"Synced {input.addon} to {data.success_count} clients",
            confidence=1.0,
        )

    # ═══════════════════════════════════════════════════════════════════════════
    # env.status - Environment status for dashboard
    # ═══════════════════════════════════════════════════════════════════════════

    class FlavorInfo(BaseModel):
        name: str
        path: str
        exists: bool

    class EnvStatusInput(BaseModel):
        """Empty input for env.status"""

    class EnvStatusResult(BaseModel):
        wow_root: Optional[str]
        dev_path: Optional[str]
        data_dir: str
        flavors: List[FlavorInfo]

    @server.command(
        name="env.status",
        description="Get Mechanic environment configuration and status",
        input_schema=EnvStatusInput,
        output_schema=EnvStatusResult,
    )
    async def env_status(
        input: EnvStatusInput, context: Any = None
    ) -> CommandResult[EnvStatusResult]:
        config = get_config()

        flavors = []
        for flavor in config.flavors:
            flavor_path = config.wow_root / flavor if config.wow_root else None
            flavors.append(
                FlavorInfo(
                    name=flavor,
                    path=str(flavor_path) if flavor_path else "",
                    exists=flavor_path.exists() if flavor_path else False,
                )
            )

        return success(
            data=EnvStatusResult(
                wow_root=str(config.wow_root) if config.wow_root else None,
                dev_path=str(config.dev_path) if config.dev_path else None,
                data_dir=str(get_data_dir(create=False)),
                flavors=flavors,
            ),
            reasoning=f"Environment configured with {len([f for f in flavors if f.exists])} active WoW clients",
            confidence=1.0,
        )

    # ═══════════════════════════════════════════════════════════════════════════
    # system.pick_file - Open native file picker dialog
    # ═══════════════════════════════════════════════════════════════════════════

    class PickFileInput(BaseModel):
        title: str = Field("Select File", description="Title of the dialog window")
        filter: str = Field(
            "All Files (*.*)|*.*",
            description="File filter (e.g., 'Text Files (*.txt)|*.txt')",
        )

    class PickFileResult(BaseModel):
        path: str
        filename: str
        directory: str

    @server.command(
        name="system.pick_file",
        description="Open a native file picker dialog to select a file (Windows only)",
        input_schema=PickFileInput,
        output_schema=PickFileResult,
    )
    async def pick_file(
        input: PickFileInput, context: Any = None
    ) -> CommandResult[PickFileResult]:
        if sys.platform != "win32":
            return error(
                code="UNSUPPORTED_PLATFORM",
                message="The native file picker is only available on Windows",
                suggestion="Pass the file path explicitly instead of picking it",
            )

        ps_script = """
        Add-Type -AssemblyName System.Windows.Forms
        $FileBrowser = New-Object System.Windows.Forms.OpenFileDialog
        $FileBrowser.Title = $env:MECHANIC_PICKER_TITLE
        $FileBrowser.Filter = $env:MECHANIC_PICKER_FILTER
        $FileBrowser.InitialDirectory = [System.Environment]::GetFolderPath('MyDocuments')

        if ($FileBrowser.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            Write-Output $FileBrowser.FileName
        }
        """

        picker_env = os.environ.copy()
        picker_env["MECHANIC_PICKER_TITLE"] = input.title
        picker_env["MECHANIC_PICKER_FILTER"] = input.filter
        try:
            result = await asyncio.to_thread(
                subprocess.run,
                ["powershell", "-NoProfile", "-STA", "-Command", ps_script],
                capture_output=True,
                text=True,
                encoding="utf-8",
                errors="replace",
                timeout=60,  # Give user time to pick
                env=picker_env,
            )
        except subprocess.TimeoutExpired:
            return error(
                code="TIMEOUT",
                message="The file picker was not answered within 60 seconds",
                suggestion="Run the command again and choose a file in the dialog",
            )
        except OSError as exc:
            return error(
                code="PICKER_FAILED",
                message=f"File picker could not be started: {exc}",
                suggestion="Ensure Windows PowerShell is available, or pass the path explicitly",
            )

        if result.returncode != 0:
            return error(
                code="PICKER_FAILED",
                message=f"File picker failed (exit {result.returncode}): {result.stderr.strip()[:300]}",
                suggestion="Run from an interactive desktop session, or pass the path explicitly",
            )

        file_path = result.stdout.strip()
        if not file_path or not Path(file_path).exists():
            return error(
                code="NO_SELECTION",
                message="No file selected or file does not exist",
                suggestion="Try again and select a valid file",
            )

        path_obj = Path(file_path)
        src = create_source(
            type="file",
            id="file-picker",
            title="User Selection",
            location=str(path_obj),
        )
        return success(
            data=PickFileResult(
                path=str(path_obj),
                filename=path_obj.name,
                directory=str(path_obj.parent),
            ),
            reasoning=f"User selected: {path_obj.name}",
            sources=[src],
            confidence=1.0,
        )
