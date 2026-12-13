from ..targets import (
    DiagnosticTarget,
    SelectedTarget,
    TargetError,
    select_target,
    targets_for_file,
)
from afd import CommandResult, success, error
from afd.server import create_server
from afd.core.metadata import create_source
from pathlib import Path
from pydantic import BaseModel, Field
from typing import Dict, Any, List
from .. import __version__
import asyncio
import sys
import warnings

# Mechanic registers dotted registry names (e.g. addon.output) and translates
# them to kebab-case in mcp_server.py; suppress AFD 0.14's naming UserWarning.
warnings.filterwarnings(
    "ignore",
    message=r"\[AFD\] Command name .* must use kebab-case",
    category=UserWarning,
)

# Create the AFD server instance
server = create_server(name="mechanic-desktop", version=__version__)

# ═══════════════════════════════════════════════════════════════════════════════
# SCHEMAS
# ═══════════════════════════════════════════════════════════════════════════════


class ParseInput(BaseModel):
    target: DiagnosticTarget | None = None
    file_path: str = Field(..., description="Absolute path to the !Mechanic.lua file")


class SavedVariables(BaseModel):
    target: SelectedTarget | None = None
    addons: Dict[str, Any] = Field(..., description="Dictionary of addon data")


class DiscoverOutput(BaseModel):
    paths: List[str]


class ShutdownOutput(BaseModel):
    status: str
    message: str


# ═══════════════════════════════════════════════════════════════════════════════
# COMMANDS
# ═══════════════════════════════════════════════════════════════════════════════


@server.command(
    name="sv.parse",
    description="Parse a WoW SavedVariables file and extract !Mechanic data",
    input_schema=ParseInput,
    output_schema=SavedVariables,
)
async def parse_sv(
    input: ParseInput, context: Any = None
) -> CommandResult[SavedVariables]:
    from ..parsers import PARSE_ERROR_PREFIX, is_parse_error
    from ..sv_cache import parse_sv_file

    file_path_obj = Path(input.file_path)
    if not file_path_obj.exists():
        return error(
            code="FILE_NOT_FOUND",
            message=f"SavedVariables file not found: {file_path_obj.name}",
            suggestion="Ensure the path is correct and World of Warcraft has written the file.",
        )

    try:
        # Large files are parsed off the event loop; the cached mapping is
        # read-only, so anything modified below is copied first.
        data = await asyncio.to_thread(parse_sv_file, file_path_obj)

        # Logic from watcher moved to command for compliance
        var_name = file_path_obj.stem
        matched_var = None

        if var_name in data:
            matched_var = var_name
        elif f"{var_name}DB" in data:
            matched_var = f"{var_name}DB"
        elif var_name.startswith("!") and var_name[1:] + "DB" in data:
            matched_var = var_name[1:] + "DB"
        elif data:
            matched_var = list(data.keys())[0]

        if not matched_var:
            return success(
                data=SavedVariables(addons={}),
                reasoning=f"No valid variables found in {file_path_obj.name}",
            )

        addon_data = data[matched_var]
        if is_parse_error(addon_data):
            # WoW rewrites these files in place, so a read can see a truncated file.
            return error(
                code="PARSE_ERROR",
                message=f"Failed to parse {matched_var} in {file_path_obj.name}: "
                f"{addon_data[len(PARSE_ERROR_PREFIX) :].strip(' >')}",
                suggestion="The file may be mid-write or truncated; retry after the game finishes saving.",
                retryable=True,
            )

        selected = None
        if isinstance(addon_data, dict) and "profiles" in addon_data:
            try:
                resolved = select_target(
                    input.target, targets_for_file(file_path_obj, addon_data)
                )
            except TargetError as exc:
                return exc.result()
            addon_data = addon_data["profiles"].get(resolved.profile, {})
            # Generic sv.parse supports unrelated addon files; only Mechanic
            # SavedVariables carry diagnostic client/account identity.
            if matched_var == "MechanicDB" and file_path_obj.name == "!Mechanic.lua":
                selected = resolved

        # Map key 'testResults' to 'tests' - preserve test ID as 'name'
        if isinstance(addon_data, dict):
            if "testResults" in addon_data and "tests" not in addon_data:
                # Convert { "test_id": {passed, message, ...} } to [ {name, passed, ...} ]
                tests = []
                results = addon_data["testResults"]
                for test_id, result in (
                    results.items() if isinstance(results, dict) else ()
                ):
                    if isinstance(result, dict):
                        test_entry = {"name": test_id, **result}
                        tests.append(test_entry)
                addon_data = {**addon_data, "tests": tests}

        src = create_source(
            type="file",
            id=f"sv-{var_name}",
            title=f"SavedVariables: {file_path_obj.name}",
            location=str(file_path_obj),
        )

        return success(
            data=SavedVariables(target=selected, addons={var_name: addon_data}),
            reasoning=f"Successfully identified and normalized {var_name} data",
            sources=[src],
            confidence=0.95,
        )
    except Exception as e:
        return error(
            code="PARSE_ERROR",
            message=f"Failed to parse Lua file: {str(e)}",
            suggestion="Check if the file is a valid WoW SavedVariables format.",
        )


@server.command(
    name="dashboard.metrics",
    description="Get the latest reload and test metrics from the local history",
)
async def get_metrics(
    input: Dict[str, Any], context: Any = None
) -> CommandResult[Dict[str, Any]]:
    import sys
    import sqlite3
    from ..config import get_data_dir
    from ..storage import Storage

    # Reuse an already running HTTP host's configured history without importing
    # that module or initializing its lazily created database.
    http = sys.modules.get("mechanic.server")
    storage = vars(http).get("storage") if http is not None else None
    path = (
        storage.db_path
        if storage is not None
        else get_data_dir(create=False) / "mechanic.db"
    )
    try:
        metrics = await asyncio.to_thread(Storage.read_latest_metrics, path)
    except (sqlite3.Error, OSError) as exc:
        return error(
            code="HISTORY_READ_FAILED",
            message=f"Unable to read history: {exc}",
            suggestion="Inspect the configured history database and its permissions",
        )

    if not metrics:
        return error(
            code="NO_DATA",
            message="No reload metrics found in history database",
            suggestion="Trigger a reload in-game to generate initial data",
        )

    src = create_source(
        type="database",
        id="mechanic-sqlite",
        title="Local History Database",
        location="mechanic.db",
    )

    return success(
        data=metrics,
        reasoning="Retrieved most recent metrics from SQLite storage",
        sources=[src],
        confidence=1.0,
    )


@server.command(
    name="sv.discover",
    description="Automatically discover SavedVariables paths for all WoW flavors",
    output_schema=DiscoverOutput,
)
async def discover_sv(
    input: Dict[str, Any], context: Any = None
) -> CommandResult[DiscoverOutput]:
    from ..config import discover_saved_variables, get_config

    paths = await asyncio.to_thread(discover_saved_variables)

    if not paths:
        return error(
            code="NOT_FOUND",
            message="No WoW accounts with !Mechanic installed were found",
            suggestion="Install the !Mechanic addon in your Interface/AddOns folder first",
            retryable=True,
        )

    # Build discovery transparency from configured paths
    config = get_config()
    sources = []
    if config.wow_root:
        sources.append(
            create_source(
                type="directory", id="wow-root", title=f"WoW Root: {config.wow_root}"
            )
        )

    return success(
        data=DiscoverOutput(paths=[str(p) for p in paths]),
        reasoning=f"Discovered {len(paths)} valid account directories across discovered WoW installations",
        sources=sources,
        confidence=1.0,
    )


@server.command(
    name="server.shutdown",
    description="Gracefully shut down the Mechanic Desktop server",
    output_schema=ShutdownOutput,
)
async def shutdown_server(
    input: Dict[str, Any], context: Any = None
) -> CommandResult[ShutdownOutput]:
    # Only the process hosting the dashboard can be shut down; the supervisor
    # drains uvicorn and the watcher instead of killing the interpreter, and
    # nothing is printed (stdout carries the protocol under MCP stdio).
    http = sys.modules.get("mechanic.server")
    request = getattr(http, "request_shutdown", None)
    if request is None or not request(delay=0.5):
        return error(
            code="NOT_RUNNING",
            message="No Mechanic dashboard server is running in this process",
            suggestion="Use `mech stop --port <port>` to stop a dashboard started in another process",
        )

    return success(
        data=ShutdownOutput(
            status="shutting_down", message="Server will stop in 500ms"
        ),
        reasoning="Remote shutdown requested via AFD command",
    )


# Flag to track if commands have been registered
_commands_registered = False


def _load_external_modules(server, catalog) -> List[str]:
    """Import configured command modules and register their commands.

    A module that fails to import or register is skipped with a warning, so a broken
    add-on package cannot take the dashboard down.
    """
    import importlib
    import logging

    from ..config import get_config

    loaded: List[str] = []
    for name in get_config().command_modules:
        try:
            module = importlib.import_module(name)
            catalog.declare_external(
                getattr(module, "READ_ONLY", ()), getattr(module, "MUTATING", ())
            )
            module.register_commands(server)
            loaded.append(name)
        except Exception as exc:  # noqa: BLE001 - third-party code
            logging.getLogger("mechanic").warning(
                "Skipping command module %s: %s", name, exc
            )
    return loaded


def get_server():
    global _commands_registered

    if not _commands_registered:
        # Register development commands from the development module
        from . import development, interface

        development.register_commands(server)
        interface.register_commands(server)

        # Register release pipeline commands
        from . import release

        release.register_commands(server)

        # Register locale commands
        from . import locale

        locale.register_commands(server)

        # Register atlas commands
        from . import atlas

        atlas.register_commands(server)

        # Register environment commands
        from . import environment, libraries

        environment.register_commands(server)
        libraries.register_commands(server)

        # Register tool management commands
        from . import tools

        tools.register_tools_commands(server)

        # Register addon output command (AFD)
        from . import output

        output.register_commands(server)

        # Register documentation generation commands
        from . import docs

        docs.register_commands(server)

        # Register API reference commands
        from . import api

        api.register_commands(server)

        # Register Lua eval commands
        from . import lua

        lua.register_commands(server)

        # Register sandbox testing commands
        from . import sandbox

        sandbox.register_commands(server)

        # Register research commands (Gemini API)
        from . import research

        research.register_commands(server)

        # Register asset management commands
        from . import assets

        assets.register_commands(server)

        # Register performance profiling commands
        from . import perf

        perf.register_commands(server)

        # Register API definition generation commands
        from . import apidefs

        apidefs.register_commands(server)

        # Register FenCore catalog commands
        from . import fencore

        fencore.register_commands(server)

        # Register dead code detection commands
        from . import deadcode

        deadcode.register_commands(server)

        # Register stale documentation detection commands
        from . import staledocs

        staledocs.register_commands(server)

        # Register security analysis commands
        from . import security

        security.register_commands(server)

        # Register complexity analysis commands
        from . import complexity

        complexity.register_commands(server)

        from . import catalog

        catalog.register_commands(server)

        from . import targets

        targets.register_commands(server)
        from . import diagnostics

        diagnostics.register_commands(server)
        _load_external_modules(server, catalog)
        catalog.apply_mutation_audit(server)
        from ..telemetry import instrument_server
        from ..validation import install_input_validation

        install_input_validation(server)
        instrument_server(server)
        _commands_registered = True

    return server
