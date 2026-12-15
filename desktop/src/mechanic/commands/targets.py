"""Discover the diagnostic identities available to producers and consumers."""

import asyncio
from typing import Any, List

from afd import CommandResult, success
from pydantic import BaseModel

from ..targets import SelectedTarget, TargetError, discover_targets


class TargetsInput(BaseModel):
    pass


class TargetsResult(BaseModel):
    targets: List[SelectedTarget]


def register_commands(server):
    @server.command(
        name="diagnostic.targets",
        description="List deterministic client/account/character/profile diagnostic targets",
        input_schema=TargetsInput,
        output_schema=TargetsResult,
    )
    async def diagnostic_targets(
        input: TargetsInput, context: Any = None
    ) -> CommandResult[TargetsResult]:
        try:
            targets = await asyncio.to_thread(discover_targets)
            return success(data=TargetsResult(targets=targets))
        except TargetError as exc:
            return exc.result()
