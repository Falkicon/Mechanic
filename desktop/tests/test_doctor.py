"""Offline local diagnosis through the registry and Click shortcut."""

import json

import pytest
from afd import error, success
from afd.testing.assertions import assert_success
from click.testing import CliRunner

from mechanic import setup
from mechanic.cli import main
from mechanic.commands.catalog import READ_ONLY
from mechanic.commands.core import get_server


@pytest.fixture
def local_checks(tmp_path, monkeypatch):
    root = tmp_path / "wow"
    (root / "_retail_").mkdir(parents=True)
    monkeypatch.setenv("MECHANIC_WOW_ROOT", str(root))
    monkeypatch.setenv("MECHANIC_DATA_DIR", str(tmp_path / "data"))
    tools = [{"name": "lua", "installed": True, "required": True}]

    def verify(*, verify_only):
        assert verify_only is True
        return tools

    monkeypatch.setattr(setup, "setup_tools", verify)
    return tools


def test_doctor_local_only(local_checks, tmp_path):
    assert "diagnostic.doctor" in READ_ONLY
    result = CliRunner().invoke(main, ["doctor"])
    assert result.exit_code == 0, result.output
    assert "Environment [ok]" in result.output and "_retail_" in result.output
    assert "Tools [ok]" in result.output
    assert not (tmp_path / "data").exists()


@pytest.mark.parametrize("required", [True, False])
def test_doctor_missing_tool(local_checks, required):
    local_checks.append({"name": "busted", "installed": False, "required": required})
    result = CliRunner().invoke(main, ["--json", "doctor"])
    assert result.exit_code == int(required)
    report = json.loads(result.output)["data"]
    assert report["environment"]["status"] == "ok"
    assert report["tools"]["status"] == ("missing" if required else "ok")
    assert "busted" in report["tools"]["message"]


@pytest.mark.asyncio
async def test_doctor_missing_client(local_checks, tmp_path):
    (tmp_path / "wow" / "_retail_").rmdir()
    result = await get_server().execute("diagnostic.doctor", {})
    assert_success(result)
    assert result.data.environment.status == "missing"
    assert result.data.tools.status == "ok"


@pytest.mark.asyncio
@pytest.mark.parametrize("source", ["env.status", "tools.status"])
@pytest.mark.parametrize(
    ("evidence", "status"),
    [
        (error(code="UNAVAILABLE", message="Unavailable"), "failed"),
        (error(code="SKIPPED", message="Skipped"), "skipped"),
        (error(code="UNKNOWN", message="Unknown"), "unknown"),
        (success(data={}), "unknown"),
        (None, "unknown"),
    ],
)
async def test_doctor_preserves_other_check(
    local_checks, monkeypatch, source, evidence, status
):
    server = get_server()
    execute = server.execute

    async def substitute(name, payload, context=None):
        if name == source:
            return evidence
        return await execute(name, payload, context)

    monkeypatch.setattr(server, "execute", substitute)
    result = await server.execute("diagnostic.doctor", {})
    assert_success(result)
    assert result.data.environment.status == (
        status if source == "env.status" else "ok"
    )
    assert result.data.tools.status == (status if source == "tools.status" else "ok")
    assert not result.data.healthy


@pytest.mark.parametrize(
    ("catalog", "status"), [(None, "failed"), ({"tools": {}}, "unknown")]
)
def test_doctor_no_tool_inventory(tmp_path, monkeypatch, catalog, status):
    (tmp_path / "_retail_").mkdir()
    monkeypatch.setenv("MECHANIC_WOW_ROOT", str(tmp_path))
    monkeypatch.setattr(setup, "load_checksums", lambda: catalog)
    result = CliRunner().invoke(main, ["doctor"])
    assert result.exit_code == 1
    assert "Environment [ok]" in result.output
    assert f"Tools [{status}]" in result.output
    if catalog is None:
        assert "checksums.json" in result.output
