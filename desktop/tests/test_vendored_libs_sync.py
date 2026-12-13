"""Regression tests for checksums manifest, macOS arch selection, vendored library parity, and TOC validation."""

import hashlib
import io
import re
import zipfile
from pathlib import Path

import pytest
from afd.testing.assertions import assert_success

from mechanic import setup as tool_setup
from mechanic.commands.core import get_server

REPO_ROOT = Path(__file__).resolve().parents[2]

_MINOR_PATTERNS = (
    re.compile(
        r"^\s*local\s+(?:\w+_)?MAJOR\s*,\s*(?:\w+_)?MINOR\s*=\s*['\"][^'\"]+['\"]\s*,\s*(\d+)"
    ),
    re.compile(r"^\s*local\s+(?:\w+_)?MINOR\s*=\s*(\d+)"),
)


def _extract_minor(lua_path: Path) -> int:
    """Extract the numeric MINOR library revision from a WoW Lua library file."""
    for line in lua_path.read_text(encoding="utf-8", errors="replace").splitlines():
        for pattern in _MINOR_PATTERNS:
            match = pattern.match(line)
            if match:
                return int(match.group(1))
    raise AssertionError(f"Could not find MINOR revision declaration in {lua_path}")


def _make_zip(**entries: bytes) -> bytes:
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w") as zf:
        for name, data in entries.items():
            zf.writestr(name, data)
    return buf.getvalue()


def test_checksums_all_downloadable_assets_have_valid_sha256():
    manifest = tool_setup.load_checksums()
    tools = manifest.get("tools", {})
    assert tools

    stylua = tools["stylua"]
    assert stylua["version"] == "2.6.0"
    assert "arm64" in stylua["darwin"]

    luacheck = tools["luacheck"]
    assert luacheck["windows"]["url"]
    assert "luarocks install luacheck" in luacheck["darwin"]["install_cmd"]

    checked_urls = []

    def _check_entry(label: str, entry: dict) -> None:
        if entry.get("url"):
            sha = entry.get("sha256")
            assert tool_setup.is_valid_sha256(sha), (
                f"{label} must have a valid 64-hex SHA-256 digest, got {sha!r}"
            )
            checked_urls.append(label)
        for key, value in entry.items():
            if isinstance(value, dict):
                _check_entry(f"{label}.{key}", value)

    for tool_name, info in tools.items():
        for plat in ("windows", "darwin"):
            if isinstance(info.get(plat), dict):
                _check_entry(f"{tool_name}.{plat}", info[plat])

    assert "stylua.windows" in checked_urls
    assert "stylua.darwin" in checked_urls
    assert "stylua.darwin.arm64" in checked_urls


@pytest.mark.parametrize(
    "machine,expected_asset",
    [
        ("arm64", "stylua-macos-aarch64.zip"),
        ("aarch64", "stylua-macos-aarch64.zip"),
        ("x86_64", "stylua-macos-x86_64.zip"),
    ],
)
def test_macos_setup_selects_arch_specific_stylua_asset(
    tmp_path, monkeypatch, machine, expected_asset
):
    stylua_info = tool_setup.load_checksums()["tools"]["stylua"]
    monkeypatch.setattr(tool_setup.platform, "machine", lambda: machine)

    resolved = tool_setup.resolve_macos_config(stylua_info)
    assert resolved["url"].endswith(f"/{expected_asset}")
    assert tool_setup.is_valid_sha256(resolved["sha256"])
    assert resolved["filename"] == "stylua"
    assert resolved["archive_path"] == "stylua"
    assert "arm64" not in resolved
    assert expected_asset in tool_setup.get_macos_instructions("stylua", stylua_info)

    # Also verify download_tool_macos requests the architecture-specific URL.
    fake_binary = b"#!/bin/sh\necho stylua 2.6.0\n"
    archive = _make_zip(stylua=fake_binary)
    test_info = {
        "version": "2.6.0",
        "darwin": {
            "url": stylua_info["darwin"]["url"],
            "sha256": hashlib.sha256(archive).hexdigest(),
            "filename": "stylua",
            "archive_path": "stylua",
            "arm64": {
                "url": stylua_info["darwin"]["arm64"]["url"],
                "sha256": hashlib.sha256(archive).hexdigest(),
            },
        },
    }
    seen_urls = []

    def fake_download(url: str) -> bytes:
        seen_urls.append(url)
        return archive

    monkeypatch.setattr(tool_setup, "BIN_DIR", tmp_path / "bin")
    monkeypatch.setattr(tool_setup, "download_file", fake_download)

    ok, message = tool_setup.download_tool_macos("stylua", test_info)
    assert ok is True, message
    assert len(seen_urls) == 1
    assert seen_urls[0].endswith(f"/{expected_asset}")
    assert (tmp_path / "bin" / "stylua").read_bytes() == fake_binary


def test_mechaniclib_is_byte_identical_between_bootstrap_and_main():
    bootstrap_lib = REPO_ROOT / "!Mechanic" / "Libs" / "MechanicLib" / "MechanicLib.lua"
    main_lib = REPO_ROOT / "Mechanic" / "Libs" / "MechanicLib" / "MechanicLib.lua"

    assert bootstrap_lib.is_file(), f"Missing {bootstrap_lib}"
    assert main_lib.is_file(), f"Missing {main_lib}"
    assert bootstrap_lib.read_bytes() == main_lib.read_bytes()


SHARED_TEMPLATE_LIBS = [
    "AceAddon-3.0/AceAddon-3.0.lua",
    "AceConfig-3.0/AceConfig-3.0.lua",
    "AceConfig-3.0/AceConfigCmd-3.0/AceConfigCmd-3.0.lua",
    "AceConfig-3.0/AceConfigDialog-3.0/AceConfigDialog-3.0.lua",
    "AceConfig-3.0/AceConfigRegistry-3.0/AceConfigRegistry-3.0.lua",
    "AceConsole-3.0/AceConsole-3.0.lua",
    "AceDB-3.0/AceDB-3.0.lua",
    "AceEvent-3.0/AceEvent-3.0.lua",
    "AceLocale-3.0/AceLocale-3.0.lua",
    "CallbackHandler-1.0/CallbackHandler-1.0.lua",
    "LibStub/LibStub.lua",
]


@pytest.mark.parametrize("rel_path", SHARED_TEMPLATE_LIBS)
def test_shared_vendored_libs_have_matching_minor_revisions(rel_path):
    mechanic_lib = REPO_ROOT / "Mechanic" / "Libs" / rel_path
    template_lib = REPO_ROOT / "_TemplateAddon" / "TemplateAddon" / "Libs" / rel_path

    assert mechanic_lib.is_file(), f"Missing {mechanic_lib}"
    assert template_lib.is_file(), f"Missing {template_lib}"

    mech_minor = _extract_minor(mechanic_lib)
    tmpl_minor = _extract_minor(template_lib)
    assert mech_minor == tmpl_minor, (
        f"MINOR revision drift for {rel_path}: "
        f"Mechanic={mech_minor}, TemplateAddon={tmpl_minor}"
    )


def test_bootstrap_libstub_matches_mechanic_minor_revision():
    bootstrap_libstub = REPO_ROOT / "!Mechanic" / "Libs" / "LibStub" / "LibStub.lua"
    mechanic_libstub = REPO_ROOT / "Mechanic" / "Libs" / "LibStub" / "LibStub.lua"

    assert _extract_minor(bootstrap_libstub) == _extract_minor(mechanic_libstub)


@pytest.mark.asyncio
@pytest.mark.parametrize(
    "addon_name,addon_dir",
    [
        ("!Mechanic", REPO_ROOT / "!Mechanic"),
        ("Mechanic", REPO_ROOT / "Mechanic"),
        ("TemplateAddon", REPO_ROOT / "_TemplateAddon" / "TemplateAddon"),
    ],
)
async def test_repository_addon_tocs_pass_addon_validate(addon_name, addon_dir):
    server = get_server()
    result = await server.execute(
        "addon.validate", {"addon": addon_name, "path": str(addon_dir)}
    )
    assert_success(result)
    assert result.data.valid, result.data.errors
    assert result.data.errors == []
    assert result.data.interface_version is not None
    assert "120107" in result.data.interface_version


@pytest.mark.parametrize(
    ("path", "minimum"),
    [
        ("AceDB-3.0/AceDB-3.0.lua", 40),
        ("AceConfig-3.0/AceConfigDialog-3.0/AceConfigDialog-3.0.lua", 94),
        ("LibDBIcon-1.0/LibDBIcon-1.0.lua", 57),
    ],
)
def test_vendored_revision_floor(path, minimum):
    assert int(_extract_minor(REPO_ROOT / "Mechanic" / "Libs" / path)) >= minimum
