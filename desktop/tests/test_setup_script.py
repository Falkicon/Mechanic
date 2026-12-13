"""Exercise setup scripts and cross-platform tool installation without network access."""

import hashlib
import io
import os
from pathlib import Path
import struct
import subprocess
import zipfile

import pytest

from mechanic import setup as tool_setup


@pytest.mark.skipif(os.name != "nt", reason="Windows batch setup script")
@pytest.mark.parametrize(
    "machine,expected", [(0x14C, "x86"), (0x8664, "x64"), (0, "unknown")]
)
def test_architecture_probe_handles_quoted_paths(tmp_path, machine, expected):
    script = Path(__file__).resolve().parents[1] / "scripts" / "setup_dev_env.bat"
    # Run the actual probe line through cmd, leaving all installation steps out.
    probe = next(
        line for line in script.read_text().splitlines() if line.startswith("for /f ")
    )
    executable = tmp_path / "O'Brien (test)" / "lua.exe"
    executable.parent.mkdir()
    data = bytearray(128)
    struct.pack_into("<I", data, 0x3C, 64)
    struct.pack_into("<H", data, 68, machine)
    executable.write_bytes(data)
    harness = tmp_path / "probe.bat"
    harness.write_text(
        '@echo off\nset "LUA_ARCH="\n' + probe + "\necho ARCH=%LUA_ARCH%\n"
    )
    env = os.environ.copy()
    env["LUA_EXE"] = str(executable)
    result = subprocess.run(
        ["cmd.exe", "/d", "/c", str(harness)],
        env=env,
        capture_output=True,
        text=True,
        timeout=30,
    )
    assert result.returncode == 0, result.stderr
    assert f"ARCH={expected}" in result.stdout, (result.stdout, result.stderr)


@pytest.mark.skipif(os.name != "nt", reason="Windows batch setup script")
@pytest.mark.parametrize("missing", [True, False])
def test_setup_preflight_errors_with_parentheses_in_path(tmp_path, missing):
    source = Path(__file__).resolve().parents[1] / "scripts" / "setup_dev_env.bat"
    desktop = tmp_path / "O'Brien (test)" / "desktop"
    (desktop / "scripts").mkdir(parents=True)
    script = desktop / "scripts" / "setup_dev_env.bat"
    script.write_bytes(source.read_bytes())
    if not missing:
        (desktop / "bin").mkdir()
        data = bytearray(128)
        struct.pack_into("<I", data, 0x3C, 64)
        (desktop / "bin" / "lua.exe").write_bytes(data)
    result = subprocess.run(
        ["cmd.exe", "/d", "/c", str(script)],
        capture_output=True,
        text=True,
        timeout=30,
    )
    assert result.returncode == 1
    assert "[ERROR]" in result.stdout
    assert "unexpected" not in result.stderr.lower()


def _zip_bytes(**entries: bytes) -> bytes:
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w") as zf:
        for name, data in entries.items():
            zf.writestr(name, data)
    return buf.getvalue()


def test_macos_download_verifies_archive_sha256_extracts_and_chmods(
    tmp_path, monkeypatch
):
    binary = b"#!/bin/sh\nexit 0\n"
    archive = _zip_bytes(stylua=binary)
    tool_info = {
        "version": "2.6.0",
        "darwin": {
            "url": "https://example.invalid/stylua-macos-x86_64.zip",
            "sha256": "0" * 64,
            "filename": "stylua",
            "archive_path": "stylua",
            "arm64": {
                "url": "https://example.invalid/stylua-macos-aarch64.zip",
                "sha256": hashlib.sha256(archive).hexdigest(),
            },
        },
    }

    chmod_calls = []
    orig_make_exec = tool_setup._make_executable

    def track_make_exec(path: Path) -> None:
        chmod_calls.append(path)
        orig_make_exec(path)

    monkeypatch.setattr(tool_setup, "BIN_DIR", tmp_path / "bin")
    monkeypatch.setattr(tool_setup.platform, "machine", lambda: "arm64")
    monkeypatch.setattr(tool_setup, "download_file", lambda url: archive)
    monkeypatch.setattr(tool_setup, "_make_executable", track_make_exec)

    ok, message = tool_setup.download_tool_macos("stylua", tool_info)
    assert ok is True, message
    installed = tmp_path / "bin" / "stylua"
    assert installed.read_bytes() == binary
    assert chmod_calls == [installed]


def test_macos_download_rejects_tampered_archive_without_writing(tmp_path, monkeypatch):
    archive = _zip_bytes(stylua=b"tampered")
    tool_info = {
        "version": "2.6.0",
        "darwin": {
            "url": "https://example.invalid/stylua-macos-x86_64.zip",
            "sha256": "a" * 64,
            "filename": "stylua",
            "archive_path": "stylua",
        },
    }

    monkeypatch.setattr(tool_setup, "BIN_DIR", tmp_path / "bin")
    monkeypatch.setattr(tool_setup.platform, "machine", lambda: "x86_64")
    monkeypatch.setattr(tool_setup, "download_file", lambda url: archive)

    ok, message = tool_setup.download_tool_macos("stylua", tool_info)
    assert ok is False
    assert "Checksum mismatch" in message
    assert not (tmp_path / "bin" / "stylua").exists()


def test_setup_tools_on_macos_downloads_url_tools_and_instructs_brew_tools(
    tmp_path, monkeypatch
):
    binary = b"#!/bin/sh\necho stylua 2.6.0\n"
    archive = _zip_bytes(stylua=binary)
    manifest = {
        "tools": {
            "stylua": {
                "version": "2.6.0",
                "required": True,
                "darwin": {
                    "url": "https://example.invalid/stylua-macos-x86_64.zip",
                    "sha256": "1" * 64,
                    "filename": "stylua",
                    "archive_path": "stylua",
                    "arm64": {
                        "url": "https://example.invalid/stylua-macos-aarch64.zip",
                        "sha256": hashlib.sha256(archive).hexdigest(),
                    },
                },
            },
            "luacheck": {
                "version": "0.23.0",
                "required": True,
                "darwin": {
                    "install_cmd": "luarocks install luacheck",
                    "verify_cmd": "luacheck --version",
                },
            },
        }
    }

    downloaded = []
    monkeypatch.setattr(tool_setup, "BIN_DIR", tmp_path / "bin")
    monkeypatch.setattr(tool_setup, "get_platform", lambda: "darwin")
    monkeypatch.setattr(tool_setup.platform, "machine", lambda: "arm64")
    monkeypatch.setattr(tool_setup, "load_checksums", lambda: manifest)
    monkeypatch.setattr(
        tool_setup,
        "download_file",
        lambda url: downloaded.append(url) or archive,
    )
    monkeypatch.setattr(tool_setup.shutil, "which", lambda name: None)

    results = {entry["name"]: entry for entry in tool_setup.setup_tools()}
    assert downloaded == ["https://example.invalid/stylua-macos-aarch64.zip"]
    assert results["stylua"]["installed"] is True
    assert results["luacheck"]["installed"] is False
    assert "luarocks install luacheck" in results["luacheck"]["message"]


def test_windows_lua_download_verifies_whole_archive_and_installs_runtime(
    tmp_path, monkeypatch
):
    info = tool_setup.load_checksums()["tools"]["lua"]
    win = info["windows"]
    assert win["url"].endswith(".zip/download")
    assert win["archive_path"] == "lua5.1.exe" and win["verify_archive"]
    entries = {name: name.encode() for name in win["extra_files"]}
    entries["lua5.1.exe"] = b"lua"
    data = _zip_bytes(**entries)
    win["sha256"] = hashlib.sha256(data).hexdigest()
    monkeypatch.setattr(tool_setup, "BIN_DIR", tmp_path)
    monkeypatch.setattr(tool_setup, "download_file", lambda url: data)
    ok, message = tool_setup.download_tool_windows("lua", info)
    assert ok, message
    assert (tmp_path / "lua.exe").read_bytes() == b"lua"
    assert (tmp_path / "lua.exe.manifest").read_bytes() == b"lua5.1.exe.manifest"
    assert (tmp_path / "Microsoft.VC80.CRT/msvcr80.dll").is_file()
    entries["lua5.1.dll"] = b"changed"
    data = _zip_bytes(**entries)
    ok, message = tool_setup.download_tool_windows("lua", info, force=True)
    assert not ok and "Checksum mismatch" in message
    assert (tmp_path / "lua5.1.dll").read_bytes() == b"lua5.1.dll"


def test_luacheck_uses_maintained_release_on_both_platforms():
    info = tool_setup.load_checksums()["tools"]["luacheck"]
    assert info["version"] == "1.2.0"
    assert "/lunarmodules/luacheck/releases/download/v1.2.0/" in info["windows"]["url"]
    assert info["darwin"]["install_cmd"].endswith("1.2.0-1")
