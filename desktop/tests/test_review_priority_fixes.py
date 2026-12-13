"""Regression tests for Slice B priority fixes (dependencies, release, deadcode,
watcher, CLI, MCP kwargs validation, sandbox hardening, addon path traversal).
"""

import json
import subprocess
import tomllib
from pathlib import Path

import pytest
from afd import success
from afd.server import create_server
from click.testing import CliRunner
from pydantic import BaseModel

from mechanic import cli, config, mcp_server, utils, watcher
from mechanic.commands import core as core_commands
from mechanic.commands import deadcode, sandbox
from mechanic.commands.core import get_server
from mechanic.lua_analyzer import LuaAnalyzer
from mechanic.pipeline_paths import find_lua_exe
from mechanic.resources import resource_path

LUA = find_lua_exe()
needs_lua = pytest.mark.skipif(LUA is None, reason="no Lua 5.1 (set MECHANIC_LUA)")


# ═══════════════════════════════════════════════════════════════════════════════
# 1. Dependency pins (desktop/pyproject.toml)
# ═══════════════════════════════════════════════════════════════════════════════


def test_pyproject_security_pins_and_mcp_cap():
    pyproject_path = Path(__file__).resolve().parents[1] / "pyproject.toml"
    data = tomllib.loads(pyproject_path.read_text(encoding="utf-8"))
    project = data["project"]

    deps = project["dependencies"]
    assert "fastapi>=0.115.0" in deps
    assert "requests>=2.32.4" in deps
    assert "afd>=0.14.0,<0.15" in deps
    assert project["requires-python"] == ">=3.11"

    optional = project["optional-dependencies"]
    for group in ("mcp", "all", "dev"):
        assert "mcp>=1.28,<2" in optional[group], group
        assert not any(
            req.startswith("mcp") and "<2" not in req for req in optional[group]
        ), group

    for group in ("assets", "all"):
        assert "Pillow>=11.0.0" in optional[group], group


# ═══════════════════════════════════════════════════════════════════════════════
# 2. Bug 4 — Multi-TOC version bumping
# ═══════════════════════════════════════════════════════════════════════════════


def _git(path: Path, *args: str) -> str:
    return subprocess.run(
        ["git", *args], cwd=path, capture_output=True, text=True, check=True
    ).stdout.strip()


@pytest.fixture
def multi_toc_repo(tmp_path):
    _git(tmp_path, "init")
    _git(tmp_path, "config", "user.email", "test@example.invalid")
    _git(tmp_path, "config", "user.name", "Test")
    _git(tmp_path, "config", "core.autocrlf", "false")
    addon = tmp_path / "Demo"
    addon.mkdir()
    (addon / "Demo.toc").write_bytes(
        b"## Title: Demo\r\n## Version: 1.0.0\r\nCore.lua\r\n"
    )
    (addon / "Demo_Mainline.toc").write_bytes(
        b"## Title: Demo Mainline\n## Version: 1.0.0\nCore.lua\n"
    )
    (addon / "Demo_Vanilla.toc").write_bytes(b"## Title: Demo Vanilla\nCore.lua\n")
    (addon / "Core.lua").write_text("print(1)\n", encoding="utf-8")
    (addon / "CHANGELOG.md").write_text(
        "# Changelog\n\n## [1.0.0] - 2026-01-01\n\n### Added\n- init\n",
        encoding="utf-8",
    )
    _git(tmp_path, "add", ".")
    _git(tmp_path, "commit", "-m", "initial")
    return tmp_path


@pytest.mark.asyncio
async def test_version_bump_updates_all_toc_files_and_preserves_eol(multi_toc_repo):
    addon = multi_toc_repo / "Demo"
    result = await get_server().execute(
        "version.bump",
        {"addon": "Demo", "version": "1.2.0", "path": str(addon)},
    )

    assert result.success, result.error
    assert result.data.old_version == "1.0.0"
    assert result.data.new_version == "1.2.0"
    assert result.data.toc_file == "Demo.toc"
    assert result.data.toc_files == [
        "Demo.toc",
        "Demo_Mainline.toc",
        "Demo_Vanilla.toc",
    ]
    assert len(result.sources) == 3

    assert (addon / "Demo.toc").read_bytes() == (
        b"## Title: Demo\r\n## Version: 1.2.0\r\nCore.lua\r\n"
    )
    assert (addon / "Demo_Mainline.toc").read_bytes() == (
        b"## Title: Demo Mainline\n## Version: 1.2.0\nCore.lua\n"
    )
    assert (addon / "Demo_Vanilla.toc").read_bytes() == (
        b"## Title: Demo Vanilla\nCore.lua\n## Version: 1.2.0\n"
    )


@pytest.mark.asyncio
async def test_release_all_dry_run_and_execute_handle_multiple_tocs(multi_toc_repo):
    addon = multi_toc_repo / "Demo"

    preview = await get_server().execute(
        "release.all",
        {
            "addon": "Demo",
            "version": "2.0.0",
            "message": "Multi-TOC release",
            "path": str(addon),
            "dry_run": True,
        },
    )
    assert preview.success, preview.error
    assert len(preview.data.steps_planned) == 4
    bump_step = preview.data.steps_planned[0]
    assert "Demo.toc" in bump_step.target
    assert "Demo_Mainline.toc" in bump_step.target
    assert "Demo_Vanilla.toc" in bump_step.target
    assert b"1.0.0" in (addon / "Demo_Mainline.toc").read_bytes()

    released = await get_server().execute(
        "release.all",
        {
            "addon": "Demo",
            "version": "2.0.0",
            "message": "Multi-TOC release",
            "path": str(addon),
        },
    )
    assert released.success, released.error
    assert b"## Version: 2.0.0\r\n" in (addon / "Demo.toc").read_bytes()
    assert b"## Version: 2.0.0\n" in (addon / "Demo_Mainline.toc").read_bytes()
    assert b"## Version: 2.0.0\n" in (addon / "Demo_Vanilla.toc").read_bytes()
    assert _git(multi_toc_repo, "status", "--porcelain") == ""
    assert _git(multi_toc_repo, "tag", "--list") == "v2.0.0"


# ═══════════════════════════════════════════════════════════════════════════════
# 3. Bug 5 — addon.deadcode libs.json real format support
# ═══════════════════════════════════════════════════════════════════════════════


def test_deadcode_declared_libraries_supports_mode_and_libraries_dict(tmp_path):
    addon = tmp_path / "MyAddon"
    (addon / "Libs" / "AceAddon-3.0").mkdir(parents=True)
    (addon / "Libs" / "AceDB-3.0").mkdir(parents=True)
    (addon / "Libs" / "FenUI").mkdir(parents=True)
    (addon / "Libs" / "libs.json").write_text(
        json.dumps(
            {
                "mode": "include",
                "libraries": {
                    "LibStub": "latest",
                    "AceAddon-3.0": "latest",
                    "AceDB-3.0": "latest",
                    "FenUI": "local",
                },
            }
        ),
        encoding="utf-8",
    )
    code = 'local AceAddon = LibStub("AceAddon-3.0")\nFenUI:CreatePanel()\n'
    (addon / "Core.lua").write_text(code, encoding="utf-8")

    analyzer = LuaAnalyzer("MyAddon")
    analyzer.analyze_file(addon / "Core.lua", code)
    issues = deadcode.find_unused_libraries(addon, "MyAddon", analyzer)

    assert [i.name for i in issues] == ["AceDB-3.0"]


def test_deadcode_declared_libraries_supports_list_and_exclude_mode(tmp_path):
    addon = tmp_path / "ListAddon"
    (addon / "Libs" / "AceAddon-3.0").mkdir(parents=True)
    (addon / "Libs" / "UnusedLib").mkdir(parents=True)
    (addon / "Libs" / "IgnoredLib").mkdir(parents=True)
    (addon / "Libs" / "__pycache__").mkdir(parents=True)

    # Include mode with list of strings and object entries
    (addon / "Libs" / "libs.json").write_text(
        json.dumps(
            {
                "mode": "include",
                "libraries": ["AceAddon-3.0", {"name": "UnusedLib", "version": "1.0"}],
            }
        ),
        encoding="utf-8",
    )
    analyzer = LuaAnalyzer("ListAddon")
    analyzer.analyze_file(addon / "Core.lua", 'LibStub("AceAddon-3.0")\n')
    issues = deadcode.find_unused_libraries(addon, "ListAddon", analyzer)
    assert [i.name for i in issues] == ["UnusedLib"]

    # Exclude mode with list of strings
    (addon / "Libs" / "libs.json").write_text(
        json.dumps({"mode": "exclude", "libraries": ["IgnoredLib"]}),
        encoding="utf-8",
    )
    issues = deadcode.find_unused_libraries(addon, "ListAddon", analyzer)
    assert [i.name for i in issues] == ["UnusedLib"]


def test_is_library_under_development_supports_real_and_legacy_schemas(tmp_path):
    lib_dir = tmp_path / "FenUI"
    lib_dir.mkdir()
    consumer = tmp_path / "Mechanic"
    (consumer / "Libs").mkdir(parents=True)

    # Real libs.json schema with string "local"
    (consumer / "Libs" / "libs.json").write_text(
        json.dumps({"mode": "include", "libraries": {"FenUI": "local"}}),
        encoding="utf-8",
    )
    assert deadcode.is_library_under_development(lib_dir, "FenUI") is True
    assert deadcode.is_library_under_development(lib_dir, "OtherLib") is False

    # Exclude mode should not treat excluded libs as local dev libraries
    (consumer / "Libs" / "libs.json").write_text(
        json.dumps({"mode": "exclude", "libraries": {"FenUI": "local"}}),
        encoding="utf-8",
    )
    assert deadcode.is_library_under_development(lib_dir, "FenUI") is False

    # Dict entry with {"version": "local"}
    (consumer / "Libs" / "libs.json").write_text(
        json.dumps({"mode": "include", "libraries": {"FenUI": {"version": "local"}}}),
        encoding="utf-8",
    )
    assert deadcode.is_library_under_development(lib_dir, "FenUI") is True

    # Legacy schema {"include": {"FenUI": {"source": "local"}}}
    (consumer / "Libs" / "libs.json").write_text(
        json.dumps({"include": {"FenUI": {"source": "local"}}}),
        encoding="utf-8",
    )
    assert deadcode.is_library_under_development(lib_dir, "FenUI") is True


# ═══════════════════════════════════════════════════════════════════════════════
# 4. Bug 7 — Relative -s source paths in watcher
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_watcher_resolves_relative_src_paths_for_hot_reload(
    tmp_path, monkeypatch
):
    addon_dir = tmp_path / "MyAddon"
    addon_dir.mkdir()
    lua_file = addon_dir / "Core.lua"
    lua_file.write_text("local x = 1\n", encoding="utf-8")

    monkeypatch.chdir(tmp_path)
    sv_watcher = watcher.SVWatcher(
        watch_paths=[],
        src_paths=[Path("./MyAddon")],
        auto_reload=True,
        reload_key="^+r",
    )
    assert sv_watcher.src_paths == [addon_dir.resolve()]

    reloads = []
    parsed = []

    async def fake_awatch(*paths, stop_event):
        yield {(1, str(lua_file.resolve()))}

    class FakeServer:
        async def execute(self, name, payload):
            parsed.append((name, payload))

    monkeypatch.setattr(watcher, "awatch", fake_awatch)
    monkeypatch.setattr(
        utils, "trigger_wow_reload", lambda key: reloads.append(key) or True
    )
    monkeypatch.setattr(core_commands, "get_server", lambda: FakeServer())

    await sv_watcher.start()

    assert reloads == ["^+r"]
    assert parsed == []


# ═══════════════════════════════════════════════════════════════════════════════
# 5. Bug 8 — --reload-key default
# ═══════════════════════════════════════════════════════════════════════════════


def test_cli_dashboard_reload_key_default_is_ctrl_shift_r():
    params = {param.name: param for param in cli.dashboard.params}
    assert params["reload_key"].default == "^+r"

    result = CliRunner().invoke(cli.main, ["dashboard", "--help"])
    assert result.exit_code == 0
    assert "^+r" in result.output
    assert "default: 9" not in result.output


# ═══════════════════════════════════════════════════════════════════════════════
# 6. Bug 9 — Invalid JSON in MCP kwargs returns VALIDATION_ERROR
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_mcp_invalid_json_kwargs_returns_validation_error_without_executing():
    executed = []
    afd_server = create_server("mcp-kwargs-test")

    class DemoInput(BaseModel):
        addon: str = "DefaultAddon"

    @afd_server.command(
        name="demo.mutate",
        description="Mutating demo",
        input_schema=DemoInput,
        mutation=True,
    )
    async def demo_mutate(input: DemoInput):
        executed.append(input.model_dump())
        return success(input.model_dump())

    class DummyMCP:
        def tool(self, **kwargs):
            def decorator(fn):
                return fn

            return decorator

    cmd = afd_server.list_commands()[0]
    handler = mcp_server._register_enhanced_tool(DummyMCP(), afd_server, cmd)

    # Invalid JSON must NOT execute the command with defaults
    bad_text = await handler(kwargs="{not valid json")
    assert executed == []
    assert "FAILED" in bad_text
    payload = json.loads(bad_text.split("--- Full Response ---", 1)[1])
    assert payload["success"] is False
    assert payload["error"]["code"] == "VALIDATION_ERROR"
    assert payload["error"]["suggestion"]
    assert payload["error"]["details"]["errors"][0]["field"] == "kwargs"

    # Non-object JSON (list / null) must also be rejected without execution
    for bad_value in ("[1, 2]", "null", "42"):
        resp = await handler(kwargs=bad_value)
        assert executed == []
        parsed = json.loads(resp.split("--- Full Response ---", 1)[1])
        assert parsed["success"] is False
        assert parsed["error"]["code"] == "VALIDATION_ERROR"

    # Valid JSON string and empty string still execute as expected
    ok_text = await handler(kwargs='{"addon": "Weekly"}')
    ok_payload = json.loads(ok_text.split("--- Full Response ---", 1)[1])
    assert ok_payload["success"] is True
    assert ok_payload["data"] == {"addon": "Weekly"}

    empty_text = await handler(kwargs="")
    empty_payload = json.loads(empty_text.split("--- Full Response ---", 1)[1])
    assert empty_payload["success"] is True
    assert empty_payload["data"] == {"addon": "DefaultAddon"}
    assert executed == [{"addon": "Weekly"}, {"addon": "DefaultAddon"}]


# ═══════════════════════════════════════════════════════════════════════════════
# 7. Bug 10 — Sandbox escape hardening (sandbox_runner.lua)
# ═══════════════════════════════════════════════════════════════════════════════


def test_sandbox_runner_hardening_source_checks():
    source = resource_path("sandbox_runner.lua").read_text(encoding="utf-8")

    # Real string.dump cleared and string metatable __index rebound
    assert "string.dump = nil" in source
    assert "str_mt.__index = env.string" in source

    # load_in_env must read bytes and reject bytecode (byte 27) rather than using real_loadfile
    load_in_env_section = source.split("local function load_in_env", 1)[1].split(
        "-- require is only available", 1
    )[0]
    assert "real_loadfile" not in load_in_env_section
    assert "real_string_byte(source, 1) == 27" in load_in_env_section
    assert 'real_loadstring(source, "@" .. path)' in load_in_env_section

    # loadstring must use the saved real_string_byte rather than mutable source:byte
    loadstring_section = source.split("env.loadstring = function", 1)[1].split(
        "local function load_in_env", 1
    )[0]
    assert "real_string_byte(source, 1) == 27" in loadstring_section


@needs_lua
@pytest.mark.asyncio
async def test_sandbox_blocks_string_metatable_dump_and_bytecode_files(
    tmp_path, monkeypatch
):
    monkeypatch.setattr(sandbox, "find_sandbox_folder", lambda: tmp_path / "sandbox")

    # ("").dump must not be reachable via the shared string metatable
    dump_check = await get_server().execute(
        "sandbox.exec",
        {"code": 'return tostring(("").dump)', "load_stubs": False},
    )
    assert dump_check.success, dump_check.error
    assert dump_check.data.exit_code == 0
    assert dump_check.data.result == "nil"

    # Overriding string.byte cannot bypass loadstring bytecode rejection
    bypass_check = await get_server().execute(
        "sandbox.exec",
        {
            "code": (
                "string.byte = function() return 0 end\n"
                'local fn, err = loadstring("\\27Lua")\n'
                "return tostring(fn) .. '|' .. tostring(err)"
            ),
            "load_stubs": False,
        },
    )
    assert bypass_check.success, bypass_check.error
    assert bypass_check.data.exit_code == 0
    assert bypass_check.data.result.startswith("nil|precompiled chunks")

    # Precompiled bytecode in a loaded addon source file must be rejected
    addon = tmp_path / "EvilAddon"
    (addon / "Core").mkdir(parents=True)
    (addon / "Core" / "init.lua").write_bytes(b"\x1bLuaQ\x00\x01\x04\x08\x04\x08\x00")
    monkeypatch.setattr(sandbox, "find_dev_addon_path", lambda name: addon)

    bytecode_file = await get_server().execute(
        "sandbox.exec",
        {"code": "return 1", "addon": "EvilAddon", "load_stubs": False},
    )
    assert bytecode_file.success
    assert bytecode_file.data.exit_code != 0
    assert "precompiled chunks" in (bytecode_file.data.error or "")


# ═══════════════════════════════════════════════════════════════════════════════
# 8. Bug 11 — Addon name path traversal in find_addon_path
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.parametrize(
    "bad_name",
    [
        "",
        "   ",
        ".",
        "..",
        "../secret",
        "..\\secret",
        "sub/addon",
        "sub\\addon",
        "C:secret",
        "C:/Windows",
        "/etc/passwd",
        "MyAddon\x00evil",
        " LeadingSpace",
        "TrailingSpace ",
    ],
)
def test_find_addon_path_rejects_traversal_and_unsafe_names(
    tmp_path, monkeypatch, bad_name
):
    dev = tmp_path / "_dev_"
    dev.mkdir()
    secret = tmp_path / "secret"
    secret.mkdir()
    (secret / "secret.toc").write_text("## Title: Secret\n", encoding="utf-8")

    monkeypatch.setenv("MECHANIC_DEV_PATH", str(dev))
    config.MechanicConfig.reset()

    assert config.find_addon_path(bad_name) is None


def test_find_addon_path_allows_valid_names_and_explicit_override(
    tmp_path, monkeypatch
):
    dev = tmp_path / "_dev_"
    addon = dev / "!Mechanic"
    addon.mkdir(parents=True)
    (addon / "!Mechanic.toc").write_text("## Title: !Mechanic\n", encoding="utf-8")

    external = tmp_path / "elsewhere" / "CustomAddon"
    external.mkdir(parents=True)

    monkeypatch.setenv("MECHANIC_DEV_PATH", str(dev))
    config.MechanicConfig.reset()

    assert config.find_addon_path("!Mechanic") == addon
    assert (
        config.find_addon_path("../ignored_when_override", override_path=str(external))
        == external
    )


@pytest.mark.asyncio
async def test_addon_validate_returns_addon_not_found_for_traversal_name(
    tmp_path, monkeypatch
):
    dev = tmp_path / "_dev_"
    dev.mkdir()
    secret = tmp_path / "secret"
    secret.mkdir()
    (secret / "secret.toc").write_text("## Title: Secret\n", encoding="utf-8")

    monkeypatch.setenv("MECHANIC_DEV_PATH", str(dev))
    config.MechanicConfig.reset()

    result = await get_server().execute("addon.validate", {"addon": "../secret"})
    assert not result.success
    assert result.error.code == "ADDON_NOT_FOUND"
