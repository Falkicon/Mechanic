"""Regression tests for the redesigned MechanicQueue.lua system (Bugs 1-3)."""

import os
import shutil
import subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from threading import Barrier

import pytest
from filelock import FileLock

from mechanic import config, queue, sv_cache
from mechanic.commands import api, lua
from mechanic.commands.core import get_server

ROOT = Path(__file__).resolve().parents[2]


def _install_client(tmp_path, monkeypatch, db_body=None):
    sv = tmp_path / "_retail_" / "WTF" / "Account" / "ACC" / "SavedVariables"
    sv.mkdir(parents=True)
    addon = tmp_path / "_retail_" / "Interface" / "AddOns" / "!Mechanic"
    addon.mkdir(parents=True)
    body = (
        db_body
        or 'MechanicDB = { ["profileKeys"] = { ["Hero - Realm"] = "Default" }, '
        '["profiles"] = { ["Default"] = {} } }'
    )
    sv_file = sv / "!Mechanic.lua"
    sv_file.write_text(body, encoding="utf-8")
    monkeypatch.setattr(config, "discover_saved_variables", lambda: [sv])
    sv_cache.clear_cache()
    return addon, sv_file


@pytest.mark.asyncio
async def test_lua_and_api_queues_coexist_in_same_queue_file(tmp_path, monkeypatch):
    addon, _ = _install_client(tmp_path, monkeypatch)
    monkeypatch.setattr(api, "load_all_apis", lambda: {"C_Test.Ping": {}})
    server = get_server()

    lua_res = await server.execute(
        "lua.queue", {"code": ["return 1 + 1"], "labels": ["math"]}
    )
    assert lua_res.success, lua_res.error
    assert lua_res.data.queue_id and lua_res.data.queue_id.startswith("lua-")

    api_res = await server.execute(
        "api.queue", {"apis": ["C_Test.Ping"], "params": {"C_Test.Ping": {"id": 7}}}
    )
    assert api_res.success, api_res.error
    assert api_res.data.queue_id and api_res.data.queue_id.startswith("api-")

    content = (addon / "MechanicQueue.lua").read_text(encoding="utf-8")
    assert "MECHANIC_LUA_QUEUE" in content
    assert lua_res.data.queue_id in content
    assert "MECHANIC_LUA_TARGET" in content
    assert "MECHANIC_API_QUEUE" in content
    assert api_res.data.queue_id in content
    assert "MECHANIC_API_TARGET" in content

    # Re-queuing Lua updates Lua section while preserving the pending API section.
    lua_res_2 = await server.execute(
        "lua.queue", {"code": ["return 2 + 2"], "labels": ["math2"]}
    )
    assert lua_res_2.success, lua_res_2.error
    assert lua_res_2.data.queue_id != lua_res.data.queue_id

    content_2 = (addon / "MechanicQueue.lua").read_text(encoding="utf-8")
    assert lua_res_2.data.queue_id in content_2
    assert lua_res.data.queue_id not in content_2
    assert api_res.data.queue_id in content_2
    assert "C_Test.Ping" in content_2


def test_concurrent_queue_writes_keep_both_sections(tmp_path):
    start = Barrier(2, timeout=5)

    def write(kind):
        start.wait()
        return queue.write_queue_section(tmp_path, kind, f"-- {kind} request")

    with ThreadPoolExecutor(max_workers=2) as pool:
        lua_path, api_path = pool.map(write, ("lua", "api"))
    assert lua_path == api_path
    content = lua_path.read_text(encoding="utf-8")
    for kind in ("lua", "api"):
        assert queue._extract_section_body(content, kind) == f"-- {kind} request"


@pytest.mark.asyncio
@pytest.mark.parametrize("failure", ["busy", "read", "replace"])
@pytest.mark.parametrize("kind", ["api", "lua"])
async def test_queue_write_failure_preserves_other_request(
    tmp_path, monkeypatch, kind, failure
):
    addon, _ = _install_client(tmp_path, monkeypatch)
    monkeypatch.setattr(api, "load_all_apis", lambda: {"C_Test.Ping": {}})
    server = get_server()
    inputs = {"lua": {"code": ["1"]}, "api": {"apis": ["C_Test.Ping"]}}
    other = "api" if kind == "lua" else "lua"
    assert (await server.execute(f"{other}.queue", inputs[other])).success
    path = addon / queue.QUEUE_FILENAME
    before = path.read_bytes()

    def fail(*args, **kwargs):
        raise PermissionError("simulated I/O failure")

    if failure == "busy":
        monkeypatch.setattr(queue, "_LOCK_TIMEOUT", 0)
        with FileLock(str(path) + ".lock"):
            result = await server.execute(f"{kind}.queue", inputs[kind])
    else:
        if failure == "read":
            read = Path.read_text

            def read_text(self, *args, **kwargs):
                if self == path:
                    fail()
                return read(self, *args, **kwargs)

            monkeypatch.setattr(Path, "read_text", read_text)
        else:
            monkeypatch.setattr(Path, "replace", fail)
        result = await server.execute(f"{kind}.queue", inputs[kind])

    assert not result.success and result.error.code == "QUEUE_WRITE_ERROR"
    assert path.read_bytes() == before
    assert not list(addon.glob("*.tmp"))


def test_queue_boundary_cannot_be_spoofed_by_lua_snippet(tmp_path, monkeypatch):
    monkeypatch.setattr(lua, "find_addon_path", lambda: tmp_path)
    monkeypatch.setattr(api, "find_addon_path", lambda: tmp_path)

    tricky_snippet = (
        "-- BEGIN_LUA_QUEUE\n"
        "-- END_LUA_QUEUE\n"
        "-- BEGIN_API_QUEUE\n"
        "-- END_API_QUEUE\n"
        "return 'ok'"
    )
    lua.write_lua_queue_file([tricky_snippet], ["tricky"], queue_id="lua-tricky")
    api.write_queue_file(["C_Test.Run"], queue_id="api-after")

    content = (tmp_path / "MechanicQueue.lua").read_text(encoding="utf-8")
    assert "lua-tricky" in content
    assert "return 'ok'" in content
    assert "api-after" in content
    assert "C_Test.Run" in content


@pytest.mark.asyncio
async def test_lua_results_and_output_expose_queue_id(tmp_path, monkeypatch):
    db = """
MechanicDB = {
    ["profileKeys"] = { ["Hero - Realm"] = "Default" },
    ["profiles"] = { ["Default"] = {
        ["luaEvalResults"] = {
            ["queueId"] = "lua-abc123def456",
            ["lastRun"] = "2026-12-12 10:00:00",
            ["results"] = {
                { ["label"] = "ping", ["success"] = true, ["result"] = "pong" },
            },
        },
    } },
}
"""
    _install_client(tmp_path, monkeypatch, db)
    server = get_server()

    res = await server.execute("lua.results", {})
    out = await server.execute("addon.output", {})

    assert res.success and res.data.queue_id == "lua-abc123def456"
    assert out.success and out.data.lua_eval["queueId"] == "lua-abc123def456"
    assert "lua-abc123def456" in out.data.output
    match = await server.execute("lua.results", {"queue_id": "lua-abc123def456"})
    assert match.success and match.data.results == res.data.results
    stale = await server.execute("lua.results", {"queue_id": "lua-other"})
    assert not stale.success and stale.data is None
    assert stale.error.code == "QUEUE_ID_MISMATCH"
    assert stale.error.details == {
        "requested_queue_id": "lua-other",
        "saved_queue_id": "lua-abc123def456",
    }


@pytest.mark.asyncio
@pytest.mark.parametrize("legacy", [False, True])
async def test_lua_results_missing_id_requires_explicit_opt_in(
    tmp_path, monkeypatch, legacy
):
    body = (
        '["luaEvalResults"] = { ["results"] = { { ["result"] = "old" } } }'
        if legacy
        else ""
    )
    _install_client(
        tmp_path,
        monkeypatch,
        'MechanicDB = { ["profiles"] = { ["Default"] = { ' + body + " } } }",
    )
    server = get_server()
    latest = await server.execute("lua.results", {})
    assert latest.success and latest.data.total == int(legacy)
    missing = await server.execute("lua.results", {"queue_id": "lua-new"})
    assert not missing.success and missing.error.code == "QUEUE_ID_MISMATCH"
    assert missing.error.details["saved_queue_id"] is None and missing.data is None
    blank = await server.execute("lua.results", {"queue_id": " "})
    assert not blank.success and blank.error.code == "VALIDATION_ERROR"


@pytest.mark.asyncio
@pytest.mark.parametrize("agent_mode", [True, False])
@pytest.mark.parametrize("with_rows", [True, False])
async def test_api_queue_acknowledgement_survives_empty_test_bench(
    tmp_path, monkeypatch, agent_mode, with_rows
):
    rows = (
        '["C_Test.Ping"] = { ["lastRun"] = 1, ["status"] = "pass" }'
        if with_rows
        else ""
    )
    db = (
        'MechanicDB = { ["profiles"] = { ["Default"] = { ["apiTestQueueLastId"] = "api-123", ["apiTests"] = { '
        + rows
        + " } } } }"
    )
    _install_client(tmp_path, monkeypatch, db)
    out = await get_server().execute("addon.output", {"agent_mode": agent_mode})
    assert out.success and out.data.api_tests["queueId"] == "api-123"
    assert out.data.api_test_count == int(with_rows)
    assert "api-123" in out.data.output


@pytest.mark.asyncio
async def test_bootstrap_skips_already_processed_queue_id_on_reload(
    tmp_path, monkeypatch
):
    runtime = (
        os.environ.get("MECHANIC_LUA") or shutil.which("lua5.1") or shutil.which("lua")
    )
    if not runtime:
        pytest.skip("Lua runtime is required for Bootstrap reload deduplication test")

    _addon, sv_file = _install_client(tmp_path, monkeypatch)
    server = get_server()
    queued = await server.execute(
        "lua.queue",
        {"code": ["x = 1; return x"], "labels": ["stmt"]},
    )
    assert queued.success, queued.error

    # First reload executes the queue and records processedQueueIds[queue_id]
    subprocess.run(
        [
            runtime,
            str(ROOT / "tests/fixtures/diagnostic_roundtrip.lua"),
            queued.data.queue_file,
            str(sv_file),
            str(ROOT / "!Mechanic/Bootstrap.lua"),
            "Hero",
        ],
        check=True,
        capture_output=True,
        text=True,
    )
    sv_cache.clear_cache()
    first = await server.execute("lua.results", {})
    assert first.success and first.data.queue_id == queued.data.queue_id
    assert first.data.total == 1 and first.data.results[0]["result"] == "1"

    # Mutate snippet in-place with the SAME queue_id to verify second reload skips it
    queue_path = Path(queued.data.queue_file)
    queue_path.write_text(
        queue_path.read_text(encoding="utf-8").replace("return x", "return 999"),
        encoding="utf-8",
    )
    subprocess.run(
        [
            runtime,
            str(ROOT / "tests/fixtures/diagnostic_roundtrip.lua"),
            str(queue_path),
            str(sv_file),
            str(ROOT / "!Mechanic/Bootstrap.lua"),
            "Hero",
        ],
        check=True,
        capture_output=True,
        text=True,
    )
    sv_cache.clear_cache()
    second = await server.execute("lua.results", {})
    assert second.success and second.data.results[0]["result"] == "1"


@pytest.mark.asyncio
async def test_sandbox_status_is_read_only_and_does_not_create_data_dir(
    tmp_path, monkeypatch
):
    from mechanic.commands import sandbox

    data_dir = tmp_path / "fresh_data_dir"
    monkeypatch.setenv("MECHANIC_DATA_DIR", str(data_dir))
    monkeypatch.setattr(sandbox, "find_repo_root", lambda: None)

    result = await get_server().execute("sandbox.status", {})

    assert result.success and result.data.stubs_exist is False
    assert not data_dir.exists()


@pytest.mark.asyncio
async def test_api_download_propagates_refresh_failure(tmp_path, monkeypatch):
    import io
    import zipfile

    from afd import error as afd_error

    from mechanic.commands import apidefs

    zip_buf = io.BytesIO()
    with zipfile.ZipFile(zip_buf, "w") as zf:
        zf.writestr(
            "wow-ui-source-64889/Interface/AddOns/Blizzard_APIDocumentationGenerated/Test.lua",
            "-- test",
        )
    zip_bytes = zip_buf.getvalue()

    monkeypatch.setattr(
        apidefs,
        "_download_zip",
        lambda url: (zip_bytes, {"Content-Type": "application/zip"}),
    )

    async def _fail_refresh(inp, ctx=None):
        return afd_error(
            code="PARSE_FAILED",
            message="simulated refresh failure",
            suggestion="inspect source",
        )

    monkeypatch.setattr(apidefs, "_api_refresh", _fail_refresh)

    result = await get_server().execute(
        "api.download",
        {
            "build_id": "64889",
            "output_path": str(tmp_path / "framexml"),
            "refresh": True,
        },
    )

    assert not result.success
    assert result.error.code == "PARSE_FAILED"
    assert "simulated refresh failure" in result.error.message
