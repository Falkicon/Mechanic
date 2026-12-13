"""Regression tests for async event-loop offloading, UTF-8 subprocess decoding, and finite-float Lua guards."""

import asyncio
import json
import subprocess
import threading
from pathlib import Path

import pytest

from mechanic.commands import apidefs, atlas, diagnostics, sandbox
from mechanic.commands.core import get_server
from mechanic.targets import SelectedTarget


@pytest.fixture
def spy_to_thread(monkeypatch):
    """Wrap asyncio.to_thread and record (callable_name, worker_thread_id)."""
    real_to_thread = asyncio.to_thread
    calls = []

    async def wrapper(func, /, *args, **kwargs):
        def traced(*a, **kw):
            calls.append((getattr(func, "__name__", repr(func)), threading.get_ident()))
            return func(*a, **kw)

        return await real_to_thread(traced, *args, **kwargs)

    monkeypatch.setattr(asyncio, "to_thread", wrapper)
    return calls


# ─── Event-loop offloading ───────────────────────────────────────────────────


@pytest.mark.asyncio
async def test_diagnostic_metrics_offloads_storage_and_target_io(
    tmp_path, monkeypatch, spy_to_thread
):
    main_tid = threading.get_ident()
    monkeypatch.setenv("MECHANIC_DATA_DIR", str(tmp_path))

    res_no_target = await get_server().execute("diagnostic.metrics", {})
    assert res_no_target.success
    assert any(name == "read_stats" and tid != main_tid for name, tid in spy_to_thread)

    spy_to_thread.clear()
    selected = SelectedTarget(
        client="retail",
        account="ACC",
        character="Hero - Realm",
        profile="Default",
        sv_path=str(tmp_path / "!Mechanic.lua"),
        addon_path=str(tmp_path / "addon"),
    )
    monkeypatch.setattr(diagnostics, "select_target", lambda selector: selected)
    monkeypatch.setattr(
        diagnostics,
        "read_profile",
        lambda target: {"diagnosticOverhead": {"active_tickers": 2}},
    )

    res_with_target = await get_server().execute(
        "diagnostic.metrics", {"target": {"profile": "Default"}}
    )
    assert res_with_target.success
    assert res_with_target.data.addon.active_tickers == 2
    assert len(spy_to_thread) >= 3
    assert all(tid != main_tid for _, tid in spy_to_thread)


@pytest.mark.asyncio
async def test_sandbox_status_and_generate_offload_to_thread(
    tmp_path, monkeypatch, spy_to_thread
):
    main_tid = threading.get_ident()
    stubs_dir = tmp_path / "sandbox" / "generated"
    stubs_dir.mkdir(parents=True)
    stubs_file = stubs_dir / "wow_stubs.lua"
    stubs_file.write_text(
        "-- @@ns C_Test\nfunction C_Test.Foo(...)\n    return nil\nend\n-- @@end\n",
        encoding="utf-8",
    )
    monkeypatch.setattr(sandbox, "find_sandbox_folder", lambda: tmp_path / "sandbox")

    status = await get_server().execute("sandbox.status", {})
    assert status.success
    assert status.data.stubs_exist is True
    assert status.data.stubs_generated == 1
    assert any(
        name == "_read_stubs_status" and tid != main_tid for name, tid in spy_to_thread
    )

    spy_to_thread.clear()
    apidefs_dir = tmp_path / "Mechanic" / "UI" / "APIDefs"
    apidefs_dir.mkdir(parents=True)
    (apidefs_dir / "C_Test.lua").write_text(
        "local _, ns = ...\nlocal APIDefs = ns.APIDefinitions\n"
        'APIDefs["C_Test.Bar"] = {\n'
        '    key = "C_Test.Bar",\n'
        '    name = "Bar",\n'
        '    category = "general",\n'
        '    subcategory = "test",\n'
        '    funcPath = "C_Test.Bar",\n'
        "    params = {},\n"
        "    returns = {},\n"
        '    midnightImpact = "NORMAL",\n'
        "}\n",
        encoding="utf-8",
    )
    monkeypatch.setattr(sandbox, "get_apidefs_dir", lambda: apidefs_dir)
    gen = await get_server().execute("sandbox.generate", {"force": True})
    assert gen.success and gen.data.stubs_generated == 1
    assert any(
        name == "_generate_with_discovery" and tid != main_tid
        for name, tid in spy_to_thread
    )

    spy_to_thread.clear()
    monkeypatch.setattr(sandbox, "find_lua_exe", lambda: None)
    exec_res = await get_server().execute("sandbox.exec", {"code": "return 1"})
    assert not exec_res.success and exec_res.error.code == "LUA_NOT_FOUND"
    assert any(
        name == "_prepare_exec" and tid != main_tid for name, tid in spy_to_thread
    )

    spy_to_thread.clear()
    monkeypatch.setattr(sandbox, "find_dev_addon_path", lambda name: None)
    test_res = await get_server().execute("sandbox.test", {"addon": "MissingAddon"})
    assert not test_res.success and test_res.error.code == "ADDON_NOT_FOUND"
    assert any(
        name == "_prepare_test" and tid != main_tid for name, tid in spy_to_thread
    )


@pytest.mark.asyncio
async def test_atlas_search_and_scan_offload_to_thread(
    tmp_path, monkeypatch, spy_to_thread
):
    main_tid = threading.get_ident()
    monkeypatch.setattr(atlas, "get_data_dir", lambda create=False: tmp_path)
    index_path = tmp_path / "atlas_index.json"
    index_path.write_text(
        json.dumps(
            {
                "meta": {"source": "test", "atlas_count": 2},
                "atlases": {
                    "UI-Quest-Icon": {"files": ["Quest.xml"], "types": ["xml"]},
                    "UI-Frame-Icon": {"files": ["Frame.lua"], "types": ["lua"]},
                },
            }
        ),
        encoding="utf-8",
    )

    result = await get_server().execute("atlas.search", {"query": "UI-*-Icon"})
    assert result.success
    assert result.data.count == 2
    assert any(
        name == "_search_atlas_index" and tid != main_tid for name, tid in spy_to_thread
    )

    spy_to_thread.clear()
    source = tmp_path / "wow-ui-source"
    addon_dir = source / "Interface" / "AddOns" / "Blizzard_ActionBar"
    addon_dir.mkdir(parents=True)
    (addon_dir / "Icon.xml").write_text('<Texture atlas="Bag-Icon"/>', encoding="utf-8")
    out_file = tmp_path / "scanned.json"

    scan_result = await get_server().execute(
        "atlas.scan", {"source_path": str(source), "output_path": str(out_file)}
    )
    assert scan_result.success
    assert scan_result.data.atlas_count == 1
    assert any(
        name == "_scan_and_write_atlas_index" and tid != main_tid
        for name, tid in spy_to_thread
    )


@pytest.mark.asyncio
async def test_perf_commands_offload_to_thread(tmp_path, monkeypatch, spy_to_thread):
    main_tid = threading.get_ident()
    monkeypatch.setenv("MECHANIC_DATA_DIR", str(tmp_path / "data"))

    rec = await get_server().execute(
        "perf.baseline",
        {"addon": "Demo", "version": "1.0.0", "memory_kb": 120.0, "cpu_ms": 2.0},
    )
    assert rec.success
    assert any(
        name == "_record_baseline_sync" and tid != main_tid
        for name, tid in spy_to_thread
    )

    spy_to_thread.clear()
    listed = await get_server().execute("perf.list", {})
    assert listed.success and listed.data.addons == ["Demo"]
    assert any(
        name == "_list_baselines" and tid != main_tid for name, tid in spy_to_thread
    )

    spy_to_thread.clear()
    compared = await get_server().execute(
        "perf.compare", {"addon": "Demo", "memory_kb": 130.0, "cpu_ms": 2.5}
    )
    assert compared.success
    assert any(
        name == "_load_baseline" and tid != main_tid for name, tid in spy_to_thread
    )

    spy_to_thread.clear()
    reported = await get_server().execute("perf.report", {"addon": "Demo"})
    assert reported.success
    assert any(
        name == "_load_baseline" and tid != main_tid for name, tid in spy_to_thread
    )


@pytest.mark.asyncio
async def test_api_populate_and_generate_offload_to_thread(
    tmp_path, monkeypatch, spy_to_thread
):
    main_tid = threading.get_ident()
    monkeypatch.setattr(apidefs, "_get_lua_exe", lambda: None)

    source = tmp_path / "wow-ui-source"
    doc_dir = source / "Interface" / "AddOns" / "Blizzard_APIDocumentationGenerated"
    doc_dir.mkdir(parents=True)
    (doc_dir / "DemoDocumentation.lua").write_text(
        """
local Doc = {
    Name = "Demo",
    Type = "System",
    Namespace = "C_Demo",
    Functions = {
        {
            Name = "Ping",
            Type = "Function",
            Arguments = {},
            Returns = { { Name = "ok", Type = "bool", Nilable = false } },
        },
    },
}
APIDocumentation:AddDocumentationTable(Doc)
""",
        encoding="utf-8",
    )

    db_file = tmp_path / "api_database.json"
    pop = await get_server().execute(
        "api.populate", {"source_path": str(source), "output_path": str(db_file)}
    )
    assert pop.success and pop.data.api_count == 1
    assert any(
        name == "_populate_sync" and tid != main_tid for name, tid in spy_to_thread
    )

    spy_to_thread.clear()
    out_dir = tmp_path / "APIDefs"
    gen = await get_server().execute(
        "api.generate",
        {"database_path": str(db_file), "output_path": str(out_dir)},
    )
    assert gen.success and gen.data.api_count == 1
    assert any(
        name == "_generate_sync" and tid != main_tid for name, tid in spy_to_thread
    )


# ─── Non-finite float guards ─────────────────────────────────────────────────


@pytest.mark.parametrize("bad_value", [float("nan"), float("inf"), float("-inf")])
def test_apidefs_lua_value_maps_non_finite_floats_to_nil(bad_value):
    assert apidefs._lua_value(bad_value) == "nil"


def test_apidefs_lua_value_preserves_finite_literals():
    assert apidefs._lua_value(0) == "0"
    assert apidefs._lua_value(3.5) == "3.5"
    assert apidefs._lua_value(-1.25) == "-1.25"
    assert apidefs._lua_value(True) == "true"
    assert apidefs._lua_value(False) == "false"
    assert apidefs._lua_value(None) == "nil"


@pytest.mark.parametrize("bad_value", [float("nan"), float("inf"), float("-inf")])
def test_sandbox_lua_config_rejects_non_finite_floats(bad_value):
    with pytest.raises(ValueError, match="NaN or infinity"):
        sandbox._lua_config({"timeout": bad_value})
    with pytest.raises(ValueError, match="NaN or infinity"):
        sandbox._lua_config({"nested": [1, bad_value]})


def test_sandbox_lua_config_allows_finite_numbers_and_bools():
    chunk = sandbox._lua_config({"n": 42, "f": 1.5, "ok": True, "no": False})
    assert "42" in chunk
    assert "1.5" in chunk
    assert "true" in chunk
    assert "false" in chunk


# ─── UTF-8 subprocess decoding guards ────────────────────────────────────────


def test_subprocess_calls_specify_utf8_and_replace(tmp_path, monkeypatch):
    seen_kwargs = []

    def fake_run(cmd, **kwargs):
        seen_kwargs.append(kwargs)
        return subprocess.CompletedProcess(cmd, 0, stdout="{}", stderr="")

    monkeypatch.setattr(sandbox.subprocess, "run", fake_run)
    sandbox._run_runner(Path("lua"), {"mode": "exec"}, "return 1", timeout=5)

    dumper = tmp_path / "dumper.lua"
    dumper.write_text("-- stub", encoding="utf-8")
    doc_file = tmp_path / "Doc.lua"
    doc_file.write_text("local X = {}", encoding="utf-8")

    monkeypatch.setattr(apidefs.subprocess, "run", fake_run)
    apidefs._parse_blizzard_file(Path("lua"), dumper, doc_file)

    assert len(seen_kwargs) == 2
    for kwargs in seen_kwargs:
        assert kwargs.get("text") is True
        assert kwargs.get("encoding") == "utf-8"
        assert kwargs.get("errors") == "replace"
