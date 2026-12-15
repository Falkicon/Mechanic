"""Preview and apply exact Interface build replacements in addon TOCs."""

import asyncio
import re
from pathlib import Path
from tempfile import NamedTemporaryFile

from afd import CommandResult, error, success
from afd.core.metadata import create_source
from pydantic import BaseModel, Field

from ..analysis_common import find_addon_tocs
from ..config import find_addon_path
from ._common import addon_not_found

_BUILD = r"^[1-9][0-9]{4,5}$"
_LINE = re.compile(r"^([ \t]*##[ \t]*Interface:[ \t]*)([^\r\n]*)", re.M | re.I)


class InterfaceInput(BaseModel):
    addon: str = Field(description="Name of the addon to update")
    path: str | None = Field(None, description="Override path to the addon folder")
    from_version: str = Field(
        pattern=_BUILD, description="Exact Interface build to replace across TOCs"
    )
    to_version: str | None = Field(
        None,
        pattern=_BUILD,
        description="New build, required unless a reference TOC identifies one newer build for this client",
    )
    reference_toc: str | None = Field(
        None, description="Local trusted TOC containing the desired Interface build"
    )
    dry_run: bool = Field(
        True, strict=True, description="Preview without modifying any files"
    )


class InterfaceChange(BaseModel):
    file: str
    before: list[str]
    after: list[str]


class InterfaceOutput(BaseModel):
    addon: str
    dry_run: bool
    to_version: str
    changes: list[InterfaceChange]


def _builds(text: str) -> list[str]:
    builds = []
    for match in _LINE.finditer(text):
        for value in match[2].split(","):
            version = value.strip()
            if not re.fullmatch(_BUILD, version):
                raise ValueError(f"Invalid Interface value {version!r}")
            builds.append(version)
    if not builds:
        raise ValueError("Missing Interface directive")
    return builds


def _target(request: InterfaceInput) -> str:
    old, new = request.from_version, request.to_version

    # Retail uses six digits. Five-digit builds belong to distinct Classic branches.
    def family(build):
        return "retail" if len(build) == 6 else build[:2]

    if request.reference_toc:
        path = Path(request.reference_toc)
        if path.suffix.lower() != ".toc":
            raise ValueError("The reference must be a .toc file")
        builds = _builds(path.read_text(encoding="utf-8-sig"))
        candidates = {v for v in builds if family(v) == family(old) and v > old}
        if new is None and len(candidates) == 1:
            new = candidates.pop()
        elif new not in candidates:
            raise ValueError(
                f"Specify a newer to_version from the reference candidates {sorted(candidates)}"
            )
    if not new or family(new) != family(old) or new <= old:
        raise ValueError(
            "Specify a newer build for the same client or a reference TOC with one newer build"
        )
    return new


def _replace(path: Path, data: bytes) -> None:
    pending: Path | None = None
    try:
        with NamedTemporaryFile(dir=path.parent, suffix=".tmp", delete=False) as temp:
            pending = Path(temp.name)
            temp.write(data)
        pending.chmod(path.stat().st_mode)
        pending.replace(path)
    finally:
        if pending is not None:
            pending.unlink(missing_ok=True)


def _update(request: InterfaceInput) -> CommandResult[InterfaceOutput]:
    root = find_addon_path(request.addon, request.path)
    if not root:
        return addon_not_found(request.addon)
    plan = {}
    changes = []
    sources = []
    written = []
    try:
        new = _target(request)
        if request.reference_toc:
            sources.append(
                create_source(
                    type="file",
                    id="reference",
                    title="Interface reference",
                    location=request.reference_toc,
                )
            )
        files = find_addon_tocs(root, request.addon)
        if not files:
            return error(
                code="NO_TOC",
                message="No addon TOCs found",
                suggestion="Select the folder containing the addon TOCs.",
            )
        for path in files:
            if path.is_symlink():
                raise ValueError(f"Cannot update linked TOC {path.name}")
            original = path.read_bytes()
            text = original.decode("utf-8-sig")
            before = _builds(text)
            if request.from_version not in before:
                continue

            def rewrite(match):
                values = match[2].split(",")
                if new in (v.strip() for v in values):
                    values = [v for v in values if v.strip() != request.from_version]
                return match[1] + ",".join(
                    v.replace(request.from_version, new)
                    if v.strip() == request.from_version
                    else v
                    for v in values
                )

            updated = _LINE.sub(rewrite, text)
            encoding = "utf-8-sig" if original.startswith(b"\xef\xbb\xbf") else "utf-8"
            plan[path] = (original, updated.encode(encoding))
            changes.append(
                InterfaceChange(file=path.name, before=before, after=_builds(updated))
            )
            sources.append(
                create_source(
                    type="file", id=path.name, title=path.name, location=str(path)
                )
            )

        if not request.dry_run:
            for path, (before_bytes, after_bytes) in plan.items():
                if path.read_bytes() != before_bytes:
                    raise OSError(f"{path.name} changed during the update")
                _replace(path, after_bytes)
                written.append(path)
    except (ValueError, OSError) as exc:
        recovery = []
        for path in reversed(written):
            try:
                original, updated_bytes = plan[path]
                if path.read_bytes() != updated_bytes:
                    recovery.append(path.name)
                else:
                    _replace(path, original)
            except OSError:
                recovery.append(path.name)
        return error(
            code="INTERFACE_UPDATE_FAILED",
            message=str(exc),
            suggestion="Check the builds, file contents and permissions. Review any unrestored files before retrying.",
            details={"unrestored": recovery},
        )
    return success(
        InterfaceOutput(
            addon=request.addon,
            dry_run=request.dry_run,
            to_version=new,
            changes=changes,
        ),
        reasoning=f"{'Would update' if request.dry_run else 'Updated'} {len(changes)} TOC files",
        sources=sources or None,
    )


def register_commands(server):
    @server.command(
        name="addon.interface",
        description="Preview or update matching Interface builds across addon TOCs",
        input_schema=InterfaceInput,
        output_schema=InterfaceOutput,
    )
    async def update_interface(
        input: InterfaceInput, context=None
    ) -> CommandResult[InterfaceOutput]:
        return await asyncio.to_thread(_update, input)
