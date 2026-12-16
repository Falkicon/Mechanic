"""On-demand local checks and overhead snapshots."""

import asyncio
import sys
from typing import Any, Literal

from afd import CommandResult, error, success
from pydantic import BaseModel, Field, ValidationError

from .. import telemetry
from ..config import get_data_dir
from ..storage import Storage
from ..targets import (
    DiagnosticTarget,
    SelectedTarget,
    TargetError,
    read_profile,
    select_target,
)
from .environment import EnvStatusResult
from .tools import ToolsStatusOutput


class DoctorInput(BaseModel):
    """Local checks need no target."""


class DoctorCheck(BaseModel):
    """Outcome and local evidence for one status command."""

    status: Literal["ok", "missing", "failed", "unknown", "skipped"]
    message: str


class DoctorOutput(BaseModel):
    """Independent results from env.status and tools.status."""

    environment: DoctorCheck
    tools: DoctorCheck

    @property
    def healthy(self) -> bool:
        return self.environment.status == self.tools.status == "ok"


def _environment_check(data: EnvStatusResult) -> DoctorCheck:
    clients = [f.name for f in data.flavors if f.exists]
    if not data.wow_root or not clients:
        return DoctorCheck(
            status="missing",
            message="No local WoW client found. Check MECHANIC_WOW_ROOT.",
        )
    return DoctorCheck(status="ok", message=f"{data.wow_root} ({', '.join(clients)})")


def _tools_check(data: ToolsStatusOutput) -> DoctorCheck:
    if not data.tools:
        return DoctorCheck(status="unknown", message="No tool inventory returned.")
    for tool in data.tools:
        if tool.name == "error":
            return DoctorCheck(
                status="failed", message=tool.message or "Tool catalog unavailable."
            )
    required = [t.name for t in data.tools if t.required and not t.installed]
    optional = [t.name for t in data.tools if not t.required and not t.installed]
    if (
        len(required) != data.required_missing
        or len(required) + len(optional) != data.missing_count
        or data.installed_count + data.missing_count != len(data.tools)
    ):
        return DoctorCheck(
            status="unknown", message="Tool counts disagree with inventory."
        )
    message = f"{data.installed_count} installed."
    if required:
        message += f" Missing required tools: {', '.join(required)}."
    if optional:
        message += f" Missing optional tools: {', '.join(optional)}."
    return DoctorCheck(status="missing" if required else "ok", message=message)


async def _check(server, name, schema, summarize) -> DoctorCheck:
    result = await server.execute(name, {})
    if result is None:
        return DoctorCheck(status="unknown", message=f"No result from {name}.")
    if not result.success:
        err = result.error
        if err:
            return DoctorCheck(
                status=err.code.lower()
                if err.code in {"SKIPPED", "UNKNOWN"}
                else "failed",
                message=f"{err.code}: {err.message}",
            )
        return DoctorCheck(status="failed", message=f"{name} failed without details.")
    try:
        data = schema.model_validate(result.data, strict=True)
    except ValidationError:
        return DoctorCheck(
            status="unknown", message=f"Incomplete evidence from {name}."
        )
    return summarize(data)


class MetricsInput(BaseModel):
    target: DiagnosticTarget | None = Field(
        None,
        description="Explicit target to include its last saved addon overhead snapshot",
    )


class RuntimeMetrics(BaseModel):
    available: bool = False
    reason: str | None = None
    async_tasks: int | None = None
    websocket_connections: int | None = None


class HistoryMetrics(BaseModel):
    available: bool
    reason: str | None = None
    file_bytes: int = 0
    rows: dict[str, int] = Field(default_factory=dict)


class AddonOverhead(BaseModel):
    captured_at: int | None = None
    active_tickers: int = 0
    perf_ticker_active: bool = False
    inspect_ticker_active: bool = False
    hub_sync_ms: float = 0
    ui_refresh_ms: float = 0


class MetricsOutput(BaseModel):
    desktop: telemetry.OverheadSnapshot
    runtime: RuntimeMetrics
    history: HistoryMetrics
    target: SelectedTarget | None = None
    addon: AddonOverhead | None = None
    addon_status: str


def register_commands(server):
    @server.command(
        name="diagnostic.doctor",
        description="Check local WoW client paths and development tools without repairs",
        input_schema=DoctorInput,
        output_schema=DoctorOutput,
    )
    async def doctor(
        input: DoctorInput, context: Any = None
    ) -> CommandResult[DoctorOutput]:
        """Report local findings even when one check is inconclusive."""
        report = DoctorOutput(
            environment=await _check(
                server, "env.status", EnvStatusResult, _environment_check
            ),
            tools=await _check(server, "tools.status", ToolsStatusOutput, _tools_check),
        )
        return success(
            data=report,
            reasoning="Local env.status and tools.status checks only. No in-game verification.",
        )

    @server.command(
        name="diagnostic.metrics",
        description="Read bounded desktop overhead and optional explicitly selected addon snapshot",
        input_schema=MetricsInput,
        output_schema=MetricsOutput,
    )
    async def diagnostic_metrics(
        input: MetricsInput, context: Any = None
    ) -> CommandResult[MetricsOutput]:
        selected = None
        addon = None
        addon_status = "Not requested; provide an explicit target to read the last saved addon snapshot"
        if input.target is not None:
            if not any(input.target.model_dump().values()):
                return error(
                    code="TARGET_REQUIRED",
                    message="An empty target is not an explicit selection",
                    suggestion="Call diagnostic.targets and select a client/account/character/profile",
                )
            try:
                selected = await asyncio.to_thread(select_target, input.target)
                profile = await asyncio.to_thread(read_profile, selected)
                snapshot = profile.get("diagnosticOverhead")
                if snapshot is not None:
                    addon = AddonOverhead.model_validate(snapshot)
                    addon_status = "Last saved snapshot; not a live in-game measurement"
                else:
                    addon_status = (
                        "No saved addon overhead snapshot for the selected target"
                    )
            except TargetError as exc:
                return exc.result()
            except (ValueError, TypeError) as exc:
                return error(
                    code="INVALID_SNAPSHOT",
                    message=f"Invalid addon overhead snapshot: {exc}",
                    suggestion="Sync the selected addon profile in game and retry",
                )
        http = sys.modules.get("mechanic.server")
        runtime = RuntimeMetrics(reason="HTTP runtime is not running in this process")
        if http is not None and getattr(http, "http_runtime_running", False):
            runtime = RuntimeMetrics(
                available=True,
                async_tasks=len(asyncio.all_tasks()),
                websocket_connections=len(http.manager.active_connections),
            )
        history_stats = await asyncio.to_thread(
            Storage.read_stats, get_data_dir(create=False) / "mechanic.db"
        )
        return success(
            MetricsOutput(
                desktop=telemetry.metrics.snapshot(),
                runtime=runtime,
                history=HistoryMetrics(**history_stats),
                target=selected,
                addon=addon,
                addon_status=addon_status,
            ),
            reasoning="Process-local counters and recent duration samples; history inspected read-only",
        )
