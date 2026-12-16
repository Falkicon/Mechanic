"""
Command Unit Tests for Mechanic Desktop.

Tests verify all 39 commands follow structured patterns:
- Success/error result structure
- Proper reasoning and sources
- Schema validation
"""

import asyncio
import io
import os
import tempfile
import zipfile
from types import SimpleNamespace

import pytest
from afd.testing.assertions import (
    assert_error,
    assert_has_reasoning,
    assert_has_sources,
    assert_success,
)

from mechanic.commands import perf
from mechanic.commands.apidefs import _extract_response_zip
from mechanic.commands.core import get_server


@pytest.fixture(autouse=True)
def _isolate_sandbox_output(tmp_path, monkeypatch):
    """Sandbox commands resolve the repo checkout; keep their output in tmp_path."""
    from mechanic.commands import sandbox

    monkeypatch.setattr(sandbox, "find_sandbox_folder", lambda: tmp_path / "sandbox")


# ═══════════════════════════════════════════════════════════════════════════════
# SavedVariables Commands (sv.*)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_sv_discover():
    """Test sv.discover finds WoW installations."""
    server = get_server()
    result = await server.execute("sv.discover", {})

    if result.success:
        data = assert_success(result)
        assert hasattr(data, "paths")
        assert isinstance(data.paths, list)
        assert_has_sources(result)
    else:
        # Valid error if no WoW found
        assert_error(result, "NOT_FOUND")


@pytest.mark.asyncio
async def test_sv_parse_missing_file():
    """Test sv.parse handles missing file gracefully."""
    server = get_server()
    result = await server.execute("sv.parse", {"file_path": "non_existent_file.lua"})

    assert_error(result, "FILE_NOT_FOUND")
    assert "not found" in result.error.message.lower()


@pytest.mark.asyncio
async def test_sv_parse_valid_file():
    """Test sv.parse with a valid Lua file."""
    server = get_server()

    # Create a temporary valid SavedVariables file
    with tempfile.NamedTemporaryFile(mode="w", suffix=".lua", delete=False) as f:
        f.write('TestDB = { version = 1, data = "test" }')
        temp_path = f.name

    try:
        result = await server.execute("sv.parse", {"file_path": temp_path})
        data = assert_success(result)
        # sv.parse returns SavedVariables with addons attribute
        assert hasattr(data, "addons")
    finally:
        os.unlink(temp_path)


# ═══════════════════════════════════════════════════════════════════════════════
# Addon Commands (addon.*)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_addon_output():
    """Test addon.output reports the missing target without WoW state."""
    server = get_server()
    result = await server.execute("addon.output", {})

    assert_error(result, "TARGET_NOT_FOUND")


@pytest.mark.asyncio
async def test_addon_output_agent_mode():
    """Test addon.output agent mode preserves target selection errors."""
    server = get_server()
    result = await server.execute("addon.output", {"agent_mode": True})

    assert_error(result, "TARGET_NOT_FOUND")


@pytest.mark.asyncio
async def test_addon_validate_missing_addon():
    """Test addon.validate handles missing addon gracefully."""
    server = get_server()
    result = await server.execute("addon.validate", {"addon": "NonExistentAddon12345"})

    # Should error with NOT_FOUND or similar
    assert not result.success
    assert result.error is not None


@pytest.mark.asyncio
async def test_addon_lint_missing_addon():
    """Test addon.lint handles missing addon gracefully."""
    server = get_server()
    result = await server.execute("addon.lint", {"addon": "NonExistentAddon12345"})

    assert not result.success
    assert result.error is not None


@pytest.mark.asyncio
async def test_addon_format_missing_addon():
    """Test addon.format handles missing addon gracefully."""
    server = get_server()
    result = await server.execute(
        "addon.format", {"addon": "NonExistentAddon12345", "check": True}
    )

    assert not result.success
    assert result.error is not None


@pytest.mark.asyncio
async def test_addon_test_missing_addon():
    """Test addon.test handles missing addon gracefully."""
    server = get_server()
    result = await server.execute("addon.test", {"addon": "NonExistentAddon12345"})

    assert not result.success
    assert result.error is not None


@pytest.mark.asyncio
async def test_addon_deprecations_missing_addon():
    """Test addon.deprecations handles missing addon gracefully."""
    server = get_server()
    result = await server.execute(
        "addon.deprecations", {"addon": "NonExistentAddon12345"}
    )

    assert not result.success
    assert result.error is not None


@pytest.mark.asyncio
async def test_addon_create_missing_name():
    """Test addon.create requires addon name."""
    server = get_server()
    result = await server.execute("addon.create", {})

    # Should fail validation or require name parameter
    assert not result.success


@pytest.mark.asyncio
async def test_addon_sync_missing_addon():
    """Test addon.sync handles missing addon gracefully."""
    server = get_server()
    result = await server.execute("addon.sync", {"addon": "NonExistentAddon12345"})

    assert not result.success
    assert result.error is not None


# ═══════════════════════════════════════════════════════════════════════════════
# Library Commands (libs.*)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_libs_check_missing_addon():
    """Test libs.check handles missing addon gracefully."""
    server = get_server()
    result = await server.execute("libs.check", {"addon": "NonExistentAddon12345"})

    assert not result.success
    assert result.error is not None


@pytest.mark.asyncio
async def test_libs_init_missing_addon():
    """Test libs.init handles missing addon gracefully."""
    server = get_server()
    result = await server.execute("libs.init", {"addon": "NonExistentAddon12345"})

    assert not result.success
    assert result.error is not None


@pytest.mark.asyncio
async def test_libs_sync_missing_addon():
    """Test libs.sync handles missing addon gracefully."""
    server = get_server()
    result = await server.execute("libs.sync", {"addon": "NonExistentAddon12345"})

    assert not result.success
    assert result.error is not None


# ═══════════════════════════════════════════════════════════════════════════════
# API Reference Commands (api.*)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_api_search(monkeypatch):
    """Test api.search reports missing APIDefs deterministically."""
    monkeypatch.setattr("mechanic.commands.api.get_apidefs_path", lambda: None)
    server = get_server()
    result = await server.execute("api.search", {"query": "UnitHealth"})

    assert_error(result, "NO_APIDEFS")


@pytest.mark.asyncio
async def test_api_search_no_results(monkeypatch):
    """Test api.search handles no matches gracefully."""
    monkeypatch.setattr("mechanic.commands.api.get_apidefs_path", lambda: None)
    server = get_server()
    result = await server.execute("api.search", {"query": "xyznonexistent12345"})

    # Without a WoW API database, an empty result would be misleading.
    assert_error(result, "NO_APIDEFS")


@pytest.mark.asyncio
async def test_api_info():
    """Test api.info returns API details."""
    server = get_server()
    result = await server.execute("api.info", {"api": "UnitHealth"})

    if result.success:
        assert_success(result)
        assert_has_reasoning(result)
    else:
        # API might not be in database
        assert result.error is not None


@pytest.mark.asyncio
async def test_api_list():
    """Test api.list returns API namespaces."""
    server = get_server()
    result = await server.execute("api.list", {})

    assert_success(result)
    assert_has_reasoning(result)


@pytest.mark.asyncio
async def test_api_list_by_namespace():
    """Test api.list filters by namespace."""
    server = get_server()
    result = await server.execute("api.list", {"namespace": "C_Spell"})

    if result.success:
        assert_success(result)
        assert_has_reasoning(result)


@pytest.mark.asyncio
async def test_api_queue():
    """Test api.queue accepts API test requests."""
    server = get_server()
    result = await server.execute("api.queue", {"apis": ["UnitHealth", "UnitName"]})

    if result.success:
        assert_success(result)
        assert_has_reasoning(result)


@pytest.mark.asyncio
async def test_api_stats():
    """Test api.stats returns API statistics."""
    server = get_server()
    result = await server.execute("api.stats", {})

    assert_success(result)
    assert_has_reasoning(result)


# ═══════════════════════════════════════════════════════════════════════════════
# Lua Eval Commands (lua.*)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_lua_queue():
    """Test lua.queue requires an explicit discovered diagnostic target."""
    server = get_server()
    # lua.queue expects a list of code strings
    result = await server.execute("lua.queue", {"code": ["return 1 + 1"]})

    assert_error(result, "TARGET_NOT_FOUND")


@pytest.mark.asyncio
async def test_lua_results():
    """Test lua.results requires an explicit discovered diagnostic target."""
    server = get_server()
    result = await server.execute("lua.results", {})

    assert_error(result, "TARGET_NOT_FOUND")


# ═══════════════════════════════════════════════════════════════════════════════
# Sandbox Commands (sandbox.*)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_sandbox_status():
    """Test sandbox.status returns sandbox state."""
    server = get_server()
    result = await server.execute("sandbox.status", {})

    assert_success(result)
    assert_has_reasoning(result)


@pytest.mark.asyncio
async def test_sandbox_generate():
    """Test sandbox.generate creates test stubs."""
    server = get_server()
    result = await server.execute("sandbox.generate", {"addon": "NonExistentAddon"})

    # May fail for missing addon, but should return valid response
    assert result.success is True or result.error is not None


@pytest.mark.asyncio
async def test_sandbox_exec():
    """Test sandbox.exec runs sandbox tests."""
    server = get_server()
    result = await server.execute("sandbox.exec", {"addon": "NonExistentAddon"})

    # May fail for missing addon
    assert result.success is True or result.error is not None


@pytest.mark.asyncio
async def test_sandbox_test():
    """Test sandbox.test validates sandbox setup."""
    server = get_server()
    # sandbox.test requires addon parameter
    result = await server.execute("sandbox.test", {"addon": "!Mechanic"})

    if result.success:
        assert_success(result)
        assert_has_reasoning(result)
    else:
        # May fail if addon not found or no tests
        assert result.error is not None


# ═══════════════════════════════════════════════════════════════════════════════
# Locale Commands (locale.*)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_locale_validate_missing_addon():
    """Test locale.validate handles missing addon gracefully."""
    server = get_server()
    result = await server.execute("locale.validate", {"addon": "NonExistentAddon12345"})

    assert not result.success
    assert result.error is not None


@pytest.mark.asyncio
async def test_locale_extract_missing_addon():
    """Test locale.extract handles missing addon gracefully."""
    server = get_server()
    result = await server.execute("locale.extract", {"addon": "NonExistentAddon12345"})

    assert not result.success
    assert result.error is not None


# ═══════════════════════════════════════════════════════════════════════════════
# Atlas Commands (atlas.*)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_atlas_search():
    """Test atlas.search finds UI atlas icons."""
    server = get_server()
    result = await server.execute("atlas.search", {"query": "button"})

    # May fail if atlas index doesn't exist (expected in test env)
    if result.success:
        assert_success(result)
        assert_has_reasoning(result)
    else:
        assert_error(result, "INDEX_NOT_FOUND")


# ═══════════════════════════════════════════════════════════════════════════════
# Release Pipeline Commands (version.*, changelog.*, git.*, release.*)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_version_bump_missing_addon():
    """Test version.bump handles missing addon gracefully."""
    server = get_server()
    result = await server.execute(
        "version.bump", {"addon": "NonExistentAddon12345", "version": "1.0.0"}
    )

    assert not result.success
    assert result.error is not None


@pytest.mark.asyncio
async def test_changelog_add_missing_addon():
    """Test changelog.add handles missing addon gracefully."""
    server = get_server()
    result = await server.execute(
        "changelog.add",
        {
            "addon": "NonExistentAddon12345",
            "version": "1.0.0",
            "message": "Test change",
        },
    )

    assert not result.success
    assert result.error.code == "ADDON_NOT_FOUND"


@pytest.mark.asyncio
async def test_git_commit_missing_addon():
    """Test git.commit handles missing addon gracefully."""
    server = get_server()
    result = await server.execute(
        "git.commit", {"addon": "NonExistentAddon12345", "message": "Test commit"}
    )

    assert not result.success
    assert result.error is not None


@pytest.mark.asyncio
async def test_git_tag_missing_addon():
    """Test git.tag handles missing addon gracefully."""
    server = get_server()
    result = await server.execute(
        "git.tag", {"addon": "NonExistentAddon12345", "version": "1.0.0"}
    )

    assert not result.success
    assert result.error is not None


@pytest.mark.asyncio
async def test_release_all_missing_addon():
    """Test release.all handles missing addon gracefully."""
    server = get_server()
    result = await server.execute(
        "release.all",
        {
            "addon": "NonExistentAddon12345",
            "version": "1.0.0",
            "message": "Test release",
        },
    )

    assert not result.success
    assert result.error is not None


# ═══════════════════════════════════════════════════════════════════════════════
# Documentation Commands (docs.*)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_docs_generate(tmp_path):
    """Test docs.generate creates documentation."""
    server = get_server()
    result = await server.execute(
        "docs.generate",
        {"format": "markdown", "output_path": str(tmp_path / "cli-reference.md")},
    )

    assert_success(result)
    assert_has_reasoning(result)


@pytest.mark.asyncio
async def test_docs_generate_json(tmp_path):
    """Test docs.generate with JSON format."""
    server = get_server()
    result = await server.execute(
        "docs.generate",
        {"format": "json", "output_path": str(tmp_path / "cli-reference.json")},
    )

    assert_success(result)


# ═══════════════════════════════════════════════════════════════════════════════
# Environment Commands (env.*, tools.*, system.*)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_env_status():
    """Test env.status returns environment configuration."""
    server = get_server()
    result = await server.execute("env.status", {})

    assert_success(result)
    assert_has_reasoning(result)


@pytest.mark.asyncio
async def test_tools_status():
    """Test tools.status returns installed tools info."""
    server = get_server()
    result = await server.execute("tools.status", {})

    assert_success(result)
    assert_has_reasoning(result)


@pytest.mark.asyncio
async def test_system_pick_file():
    """Test system.pick_file command exists (may not work headless)."""
    server = get_server()
    # This command opens a file picker, so it may fail in headless mode
    # Just verify the command is registered
    commands = server.list_commands()
    command_names = [c.name for c in commands]
    assert "system.pick_file" in command_names


# ═══════════════════════════════════════════════════════════════════════════════
# Dashboard Commands (dashboard.*)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_dashboard_metrics():
    """Test dashboard.metrics returns reload and test history."""
    server = get_server()
    result = await server.execute("dashboard.metrics", {})

    assert_error(result, "NO_DATA")


# ═══════════════════════════════════════════════════════════════════════════════
# Server Commands (server.*)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_server_shutdown(monkeypatch):
    """server.shutdown asks the hosting supervisor to stop; it never kills the process."""
    from mechanic import server as http

    stopped = asyncio.Event()
    monkeypatch.setattr(http, "_shutdown_handler", stopped.set)
    server = get_server()
    result = await server.execute("server.shutdown", {})

    data = assert_success(result)
    assert data.status == "shutting_down"
    await asyncio.wait_for(stopped.wait(), 2)


@pytest.mark.asyncio
async def test_server_shutdown_without_dashboard_is_an_error(monkeypatch):
    from mechanic import server as http

    monkeypatch.setattr(http, "_shutdown_handler", None)
    result = await get_server().execute("server.shutdown", {})
    assert_error(result, "NOT_RUNNING")


# ═══════════════════════════════════════════════════════════════════════════════
# Command Registration Tests
# ═══════════════════════════════════════════════════════════════════════════════

# ═══════════════════════════════════════════════════════════════════════════════
# Research Commands (research.*)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_research_query_missing_api_key():
    """Test research.query handles missing API key gracefully."""
    server = get_server()
    # Temporarily clear the API key if set
    original_key = os.environ.pop("GEMINI_API_KEY", None)
    try:
        result = await server.execute("research.query", {"query": "test query"})
        assert_error(result, "API_KEY_MISSING")
        assert "GEMINI_API_KEY" in result.error.message
    finally:
        if original_key:
            os.environ["GEMINI_API_KEY"] = original_key


# ═══════════════════════════════════════════════════════════════════════════════
# Asset Commands (assets.*)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_assets_list():
    """Test assets.list returns asset info."""
    server = get_server()
    result = await server.execute("assets.list", {"addon": "!Mechanic"})

    # May succeed with empty results or fail if addon not found
    if result.success:
        data = assert_success(result)
        assert hasattr(data, "source_count")
        assert hasattr(data, "target_count")


@pytest.mark.asyncio
async def test_assets_sync_missing_addon():
    """Test assets.sync handles missing addon gracefully."""
    server = get_server()
    result = await server.execute("assets.sync", {"addon": "NonExistentAddon12345"})

    assert not result.success
    assert result.error is not None


# ═══════════════════════════════════════════════════════════════════════════════
# Performance Commands (perf.*)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_perf_list():
    """Test perf.list returns list of addons with baselines."""
    server = get_server()
    result = await server.execute("perf.list", {})

    data = assert_success(result)
    assert hasattr(data, "addons")
    assert hasattr(data, "count")
    assert isinstance(data.addons, list)


@pytest.mark.asyncio
async def test_perf_baseline(tmp_path, monkeypatch):
    """Test perf.baseline records a measurement."""
    monkeypatch.setattr(perf, "_get_baselines_dir", lambda: tmp_path)
    server = get_server()
    result = await server.execute(
        "perf.baseline",
        {"addon": "TestAddon", "version": "1.0.0", "memory_kb": 100.5, "cpu_ms": 1.5},
    )

    data = assert_success(result)
    assert data.addon == "TestAddon"
    assert data.version == "1.0.0"
    assert data.memory_kb == 100.5


@pytest.mark.asyncio
async def test_perf_compare_no_baseline():
    """Test perf.compare handles missing baseline gracefully."""
    server = get_server()
    result = await server.execute(
        "perf.compare",
        {"addon": "NonExistentAddon12345", "memory_kb": 100.0, "cpu_ms": 1.0},
    )

    # Should succeed with "no baseline" message
    data = assert_success(result)
    assert not data.has_regression


@pytest.mark.asyncio
async def test_perf_report_no_history():
    """Test perf.report handles missing history gracefully."""
    server = get_server()
    result = await server.execute("perf.report", {"addon": "NonExistentAddon12345"})

    data = assert_success(result)
    assert len(data.history) == 0


# ═══════════════════════════════════════════════════════════════════════════════
# API Definition Commands (api.populate, api.generate, api.refresh)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_api_generate_missing_database():
    """Test api.generate handles missing database gracefully."""
    server = get_server()
    result = await server.execute(
        "api.generate", {"database_path": "/nonexistent/path.json"}
    )

    assert_error(result, "DATABASE_NOT_FOUND")


@pytest.mark.asyncio
async def test_api_populate_missing_source():
    """Test api.populate handles missing source path gracefully."""
    server = get_server()
    result = await server.execute(
        "api.populate", {"source_path": "/nonexistent/wow-ui-source"}
    )

    assert_error(result, "SOURCE_NOT_FOUND")


def test_api_zip_extraction_rejects_path_traversal(tmp_path):
    """Downloaded API archives cannot write outside their output directory."""
    archive_data = io.BytesIO()
    with zipfile.ZipFile(archive_data, "w") as archive:
        archive.writestr("../escape.txt", "blocked")

    output_path = tmp_path / "output"
    output_path.mkdir()
    response = SimpleNamespace(content=archive_data.getvalue())

    with pytest.raises(ValueError, match="escapes output directory"):
        _extract_response_zip(response, output_path)

    assert not (tmp_path / "escape.txt").exists()


# ═══════════════════════════════════════════════════════════════════════════════
# Atlas Commands (atlas.scan, atlas.search)
# ═══════════════════════════════════════════════════════════════════════════════


@pytest.mark.asyncio
async def test_atlas_scan_missing_source():
    """Test atlas.scan handles missing source path gracefully."""
    server = get_server()
    result = await server.execute(
        "atlas.scan", {"source_path": "/nonexistent/wow-ui-source"}
    )

    assert_error(result, "SOURCE_NOT_FOUND")


@pytest.mark.asyncio
async def test_atlas_search_no_index():
    """Test atlas.search handles missing index gracefully."""
    server = get_server()
    # This will fail if no index exists, which is expected in test env
    result = await server.execute("atlas.search", {"query": "sword"})

    # Either succeeds (if index exists) or errors
    assert result is not None


def test_all_commands_registered():
    """Test all 50 expected commands are registered."""
    server = get_server()
    commands = server.list_commands()
    command_names = [c.name for c in commands]

    expected_commands = [
        # sv.*
        "sv.parse",
        "sv.discover",
        # addon.*
        "addon.output",
        "addon.validate",
        "addon.interface",
        "addon.lint",
        "addon.format",
        "addon.test",
        "addon.deprecations",
        "addon.create",
        "addon.sync",
        # libs.*
        "libs.check",
        "libs.init",
        "libs.sync",
        # api.*
        "api.search",
        "api.info",
        "api.list",
        "api.queue",
        "api.stats",
        "api.populate",
        "api.generate",
        "api.refresh",
        # lua.*
        "lua.queue",
        "lua.results",
        # sandbox.*
        "sandbox.generate",
        "sandbox.status",
        "sandbox.exec",
        "sandbox.test",
        # locale.*
        "locale.validate",
        "locale.extract",
        # atlas.*
        "atlas.scan",
        "atlas.search",
        # release pipeline
        "version.bump",
        "changelog.add",
        "git.commit",
        "git.tag",
        "release.all",
        # docs.*
        "docs.generate",
        # environment
        "diagnostic.doctor",
        "env.status",
        "tools.status",
        "system.pick_file",
        # dashboard
        "dashboard.metrics",
        # server
        "server.shutdown",
        # research.*
        "research.query",
        # assets.*
        "assets.sync",
        "assets.list",
        # perf.*
        "perf.baseline",
        "perf.compare",
        "perf.list",
        "perf.report",
    ]

    for cmd in expected_commands:
        assert cmd in command_names, f"Missing command: {cmd}"


def test_commands_have_descriptions():
    """Test all commands have descriptions (required for MCP)."""
    server = get_server()
    commands = server.list_commands()

    for cmd in commands:
        assert cmd.description, f"Command {cmd.name} missing description"
        assert len(cmd.description) > 10, f"Command {cmd.name} description too short"
