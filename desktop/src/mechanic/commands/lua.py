"""
Lua Eval Queue Commands for Mechanic Desktop.

Provides round-trip Lua execution:
- lua.queue: Queue Lua code for in-game execution
- lua.results: Read results from last eval (via addon.output)

Workflow:
1. Agent calls `lua.queue` with code snippets
2. User does /reload in WoW
3. Addon executes code and stores results
4. Agent reads results via `addon.output` or `lua.results`
"""

import asyncio
import re
from pathlib import Path
from typing import Any, Dict, List, Optional

from afd import CommandResult, error, success
from afd.core.metadata import create_source
from pydantic import BaseModel, Field

from ..lua_strings import quote_lua_string as escape_lua_label
from ..queue import find_addon_path as _shared_find_addon_path
from ..queue import (
    generate_queue_id,
    queue_write_error,
    write_queue_section,
)
from ..targets import (
    DiagnosticTarget,
    SelectedTarget,
    TargetError,
    read_profile,
    select_target,
)

# ═══════════════════════════════════════════════════════════════════════════════
# SCHEMAS
# ═══════════════════════════════════════════════════════════════════════════════


class LuaQueueInput(BaseModel):
    target: Optional[DiagnosticTarget] = None
    code: List[str] = Field(
        ...,
        description="List of Lua code snippets to execute. Each snippet should return a value.",
    )
    labels: Optional[List[str]] = Field(
        None,
        description="Optional labels for each snippet (for easier identification in results)",
    )


class LuaQueueResult(BaseModel):
    target: Optional[SelectedTarget] = None
    queue_id: Optional[str] = None
    queued: int
    queue_file: str
    snippets: List[str]
    message: str


class LuaResultsInput(BaseModel):
    target: Optional[DiagnosticTarget] = None
    queue_id: Optional[str] = Field(
        None,
        pattern=r"\S",
        description="Only return results if the latest saved queue ID matches this lua.queue request.",
    )


class LuaResultsResult(BaseModel):
    target: Optional[SelectedTarget] = None
    queue_id: Optional[str] = None
    results: List[Dict[str, Any]]
    total: int
    last_run: Optional[str]


# ═══════════════════════════════════════════════════════════════════════════════
# HELPERS
# ═══════════════════════════════════════════════════════════════════════════════


def find_addon_path() -> Optional[Path]:
    return _shared_find_addon_path()


def escape_lua_string(s: str) -> str:
    """Encode ``s`` as a Lua long string whose value is ``s`` (plus a newline after a trailing ``]``).

    The bracket level is raised until neither a closing nor an opening bracket of
    that level occurs inside. Lua drops a newline that directly follows the
    opening bracket, so a leading newline is doubled; a trailing ``]`` or
    ``]=`` would fuse with the closing bracket, so a newline is appended.
    """
    body = s
    if body.startswith(("\n", "\r")):
        body = "\n" + body
    if re.search(r"\]=*$", body):
        body += "\n"
    level = 0
    while f"]{'=' * level}]" in body or f"[{'=' * level}[" in body:
        level += 1
    eq = "=" * level
    return f"[{eq}[{body}]{eq}]"


def write_lua_queue_file(
    snippets: List[str],
    labels: Optional[List[str]] = None,
    target: Optional[SelectedTarget] = None,
    queue_id: Optional[str] = None,
) -> Optional[Path]:
    """
    Write the Lua eval queue to MechanicQueue.lua, preserving any pending API queue.
    """
    addon_path = Path(target.addon_path) if target else find_addon_path()
    if not addon_path or not addon_path.exists():
        return None

    effective_id = queue_id or generate_queue_id("lua")

    # Build the Lua table for the queue
    queue_items = []
    for i, code in enumerate(snippets):
        label = labels[i] if labels and i < len(labels) else f"snippet_{i + 1}"
        escaped_code = escape_lua_string(code)
        escaped_label = escape_lua_label(label)
        queue_items.append(
            f'\t{{\n\t\t["label"] = {escaped_label},\n'
            f'\t\t["code"] = {escaped_code},\n\t}}'
        )

    queue_lua = "{\n" + ",\n".join(queue_items) + "\n}"
    body = (
        f"MECHANIC_LUA_QUEUE_ID = {escape_lua_label(effective_id)}\n"
        f"MECHANIC_LUA_QUEUE = {queue_lua}\n"
    )
    return write_queue_section(addon_path, "lua", body, target=target)


def get_lua_results(target=None) -> Dict[str, Any]:
    results = read_profile(target or select_target()).get("luaEvalResults", {})
    return results if isinstance(results, dict) else {}


# ═══════════════════════════════════════════════════════════════════════════════
# COMMANDS
# ═══════════════════════════════════════════════════════════════════════════════


def register_commands(server):
    """Register Lua eval commands with the server."""

    @server.command(
        name="lua.queue",
        description="Queue Lua code snippets for in-game execution. After running this, /reload in WoW to execute.",
        input_schema=LuaQueueInput,
        output_schema=LuaQueueResult,
    )
    async def lua_queue(
        input: LuaQueueInput, context: Any = None
    ) -> CommandResult[LuaQueueResult]:
        if not input.code:
            return error(
                code="NO_CODE",
                message="No code snippets provided",
                suggestion="Provide at least one Lua code snippet",
            )

        # Validate labels count matches if provided
        if input.labels and len(input.labels) != len(input.code):
            return error(
                code="LABEL_MISMATCH",
                message=f"Labels count ({len(input.labels)}) doesn't match code count ({len(input.code)})",
                suggestion="Provide one label per code snippet, or omit labels",
            )

        queue_id = generate_queue_id("lua")

        def queue() -> tuple:
            chosen = select_target(input.target)
            return chosen, write_lua_queue_file(
                input.code, input.labels, chosen, queue_id=queue_id
            )

        try:
            selected, queue_path = await asyncio.to_thread(queue)
        except TargetError as exc:
            return exc.result()
        except (OSError, UnicodeError) as exc:
            return queue_write_error(exc)

        if not queue_path:
            return error(
                code="ADDON_NOT_FOUND",
                message="Could not find !Mechanic addon folder",
                suggestion="Ensure !Mechanic is installed in Interface/AddOns",
            )

        # Generate preview of snippets
        previews = []
        for i, code in enumerate(input.code):
            label = input.labels[i] if input.labels else f"snippet_{i + 1}"
            preview = code[:50] + "..." if len(code) > 50 else code
            previews.append(f"{label}: {preview}")

        return success(
            data=LuaQueueResult(
                target=selected,
                queue_id=queue_id,
                queued=len(input.code),
                queue_file=str(queue_path),
                snippets=previews,
                message=f"Queued {len(input.code)} Lua snippet(s) (id: {queue_id}). /reload in WoW to execute.",
            ),
            reasoning=f"Wrote {len(input.code)} Lua snippets ({queue_id}) to {queue_path.name}",
        )

    @server.command(
        name="lua.results",
        description="Get results from the last Lua eval queue execution",
        input_schema=LuaResultsInput,
        output_schema=LuaResultsResult,
    )
    async def lua_results(
        input: LuaResultsInput, context: Any = None
    ) -> CommandResult[LuaResultsResult]:
        def read() -> tuple:
            chosen = select_target(input.target)
            return chosen, get_lua_results(chosen)

        try:
            selected, results_data = await asyncio.to_thread(read)
        except TargetError as exc:
            return exc.result()

        queue_id = results_data.get("queueId")
        if not isinstance(queue_id, str):
            queue_id = None
        if input.queue_id is not None and input.queue_id != queue_id:
            return error(
                code="QUEUE_ID_MISMATCH",
                message="The latest saved Lua results do not match the requested queue ID.",
                suggestion="Verify the target and wait for WoW to save the run on reload or logout. Only the latest run is retained.",
                details={
                    "requested_queue_id": input.queue_id,
                    "saved_queue_id": queue_id,
                },
            )

        if not results_data:
            return success(
                data=LuaResultsResult(
                    target=selected, results=[], total=0, last_run=None
                ),
                reasoning="No Lua eval results found. Queue some code with lua.queue, then /reload in WoW.",
            )

        results = results_data.get("results", [])
        if isinstance(results, dict):
            results = list(results.values())
        if not isinstance(results, list):
            results = []
        results = [r for r in results if isinstance(r, dict)]
        last_run = results_data.get("lastRun")

        src = create_source(
            type="file", id="mechanic-db", title="MechanicDB Lua Results"
        )

        return success(
            data=LuaResultsResult(
                target=selected,
                queue_id=queue_id,
                results=results,
                total=len(results),
                last_run=last_run,
            ),
            reasoning=f"Found {len(results)} Lua eval results from {last_run or 'unknown time'}",
            sources=[src],
        )
