"""Regression tests for SSE remote-bind guard, AppleScript escaping, and UTF-8 subprocess decoding."""

from types import SimpleNamespace
from unittest.mock import MagicMock

import pytest
from click.testing import CliRunner

from mechanic import cli, deprecations_builder, setup, utils


@pytest.mark.parametrize(
    ("host", "expected"),
    [
        ("127.0.0.1", True),
        ("127.0.0.42", True),
        ("localhost", True),
        ("LOCALHOST", True),
        ("::1", True),
        ("[::1]", True),
        ("0.0.0.0", False),
        ("::", False),
        ("192.168.1.50", False),
        ("example.com", False),
        ("", False),
    ],
)
def test_is_loopback_host(host, expected):
    assert cli.is_loopback_host(host) is expected


def test_mcp_sse_refuses_non_loopback_host_without_allow_remote(monkeypatch):
    fake_mcp = MagicMock()
    fake_mcp.settings = SimpleNamespace(host="127.0.0.1", port=3101)
    monkeypatch.setattr(
        "mechanic.mcp_server.create_mcp_server", lambda server, verbose=False: fake_mcp
    )

    runner = CliRunner()
    result = runner.invoke(cli.main, ["mcp", "-t", "sse", "--host", "0.0.0.0"])

    assert result.exit_code == 2
    assert "non-loopback" in result.output.lower()
    assert "--allow-remote" in result.output
    fake_mcp.run.assert_not_called()


def test_mcp_sse_allows_non_loopback_host_with_explicit_allow_remote(monkeypatch):
    fake_mcp = MagicMock()
    fake_mcp.settings = SimpleNamespace(host="127.0.0.1", port=3101)
    monkeypatch.setattr(
        "mechanic.mcp_server.create_mcp_server", lambda server, verbose=False: fake_mcp
    )

    runner = CliRunner()
    result = runner.invoke(
        cli.main, ["mcp", "-t", "sse", "--host", "0.0.0.0", "--allow-remote"]
    )

    assert result.exit_code == 0, result.output
    assert fake_mcp.settings.host == "0.0.0.0"
    fake_mcp.run.assert_called_once_with(transport="sse")


def test_macos_reload_escapes_applescript_quotes_and_backslashes(monkeypatch):
    captured = {}

    def fake_run(cmd, **kwargs):
        captured["cmd"] = cmd
        captured["kwargs"] = kwargs
        return SimpleNamespace(returncode=0, stdout="", stderr="")

    monkeypatch.setattr(utils.subprocess, "run", fake_run)

    assert utils._trigger_reload_macos('^+"\\', 0.2) is True
    script = captured["cmd"][2]
    assert 'keystroke "\\"\\\\" using {control down, shift down}' in script
    assert captured["kwargs"]["encoding"] == "utf-8"
    assert captured["kwargs"]["errors"] == "replace"


@pytest.mark.parametrize(
    ("keys", "delay"),
    [
        ("", 0.1),
        ('^+r\ndo shell script "evil"', 0.1),
        ("^+r\r", 0.1),
        ("^+r\x00", 0.1),
        ("^+", 0.1),
        ("^+r", float("nan")),
        ("^+r", float("inf")),
        ("^+r", -1.0),
    ],
)
def test_macos_reload_rejects_control_characters_and_invalid_delay(
    monkeypatch, keys, delay
):
    called = False

    def fake_run(*args, **kwargs):
        nonlocal called
        called = True
        return SimpleNamespace(returncode=0)

    monkeypatch.setattr(utils.subprocess, "run", fake_run)

    assert utils._trigger_reload_macos(keys, delay) is False
    assert not called


def test_windows_reload_and_tool_subprocesses_use_utf8(monkeypatch, tmp_path):
    seen_kwargs = []

    def fake_run(cmd, **kwargs):
        seen_kwargs.append((cmd[0], kwargs))
        return SimpleNamespace(returncode=0, stdout="tool 1.0\n", stderr="")

    monkeypatch.setattr(utils.subprocess, "run", fake_run)
    monkeypatch.setattr("subprocess.run", fake_run)

    assert utils._trigger_reload_windows("^+r", 0.1) is True
    assert setup.get_tool_version(tmp_path / "luacheck.exe", "luacheck") == "tool 1.0"
    assert deprecations_builder._git_commit(tmp_path) == "tool 1.0"

    assert len(seen_kwargs) == 3
    for _, kwargs in seen_kwargs:
        assert kwargs.get("encoding") == "utf-8"
        assert kwargs.get("errors") == "replace"


def test_cli_stop_sends_session_token_header(monkeypatch, tmp_path):
    import json
    import urllib.request

    from mechanic import server as http_server

    monkeypatch.setenv("MECHANIC_DATA_DIR", str(tmp_path))
    cli._write_session_token_file(3199, "tok-secret-123")

    captured = {}

    class _FakeResp:
        def __enter__(self):
            return self

        def __exit__(self, *args):
            return False

        def read(self):
            return json.dumps({"success": True, "data": {"stopping": True}}).encode(
                "utf-8"
            )

    def fake_urlopen(req, timeout=2):
        captured["url"] = req.full_url
        captured["headers"] = {k.lower(): v for k, v in req.header_items()}
        return _FakeResp()

    monkeypatch.setattr(urllib.request, "urlopen", fake_urlopen)

    runner = CliRunner()
    result = runner.invoke(cli.main, ["stop", "--port", "3199"])

    assert result.exit_code == 0, result.output
    assert "Server stopping" in result.output
    assert captured["url"] == "http://127.0.0.1:3199/api/execute"
    assert (
        captured["headers"][http_server.SESSION_TOKEN_HEADER.lower()]
        == "tok-secret-123"
    )
