"""Exercise setup scripts and cross-platform tool installation without network access."""

import hashlib
import io
import os
from pathlib import Path
import shutil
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


_SCRIPTS = Path(__file__).resolve().parents[1] / "scripts"
_WINDOWS_ONLY = pytest.mark.skipif(os.name != "nt", reason="Windows setup script")
_X86, _X64 = 0x14C, 0x8664


def _pe(machine: int) -> bytes:
    data = bytearray(128)
    struct.pack_into("<I", data, 0x3C, 64)
    struct.pack_into("<H", data, 68, machine)
    return bytes(data)


def _ar_member(name: str, body: bytes) -> bytes:
    header = f"{name:<16}{0:<12}{0:<6}{0:<6}{644:<8}{len(body):<10}`\n"
    assert len(header) == 60
    return header.encode() + body + (b"\n" if len(body) % 2 else b"")


def _coff(machine: int) -> bytes:
    return struct.pack("<HHIIIHH", machine, 0, 0, 0, 0, 0, 0)


def _short_import(machine: int) -> bytes:
    return struct.pack("<HHHHIIHH", 0, 0xFFFF, 0, machine, 0, 4, 0, 0) + b"f\0d\0"


def _import_lib(*objects: bytes) -> bytes:
    # A linker member and long-name table first, as MSVC writes them.
    members = [_ar_member("/", b"\x00\x00\x00\x00"), _ar_member("//", b"x.dll/\n")]
    members += [_ar_member(f"/{i}", obj) for i, obj in enumerate(objects)]
    return b"!<arch>\n" + b"".join(members)


def _probe(*args: str, env=None) -> str:
    result = subprocess.run(
        [
            "powershell",
            "-NoProfile",
            "-ExecutionPolicy",
            "Bypass",
            "-File",
            str(_SCRIPTS / "setup_probe.ps1"),
            *args,
        ],
        capture_output=True,
        text=True,
        timeout=60,
        env=env,
    )
    assert result.returncode == 0, result.stderr
    return result.stdout.strip()


@_WINDOWS_ONLY
@pytest.mark.parametrize(
    "objects,expected",
    [
        ((_coff(_X64), _coff(_X64)), "x64"),
        ((_coff(_X86),), "x86"),
        ((_short_import(_X86), _short_import(_X86)), "x86"),
        ((_short_import(0xAA64),), "arm64"),
        ((_coff(_X64), _short_import(_X86)), "mixed"),
        ((), "unknown"),
    ],
)
def test_import_library_architecture_probe(tmp_path, objects, expected):
    lib = tmp_path / "O'Brien (lib)" / "lua5.1.lib"
    lib.parent.mkdir()
    lib.write_bytes(_import_lib(*objects))
    assert _probe("-Action", "libarch", "-Path", str(lib)) == expected


@_WINDOWS_ONLY
@pytest.mark.parametrize("data", [b"", b"not an archive", b"!<arch>\n/    garbage"])
def test_import_library_probe_rejects_non_archives(tmp_path, data):
    lib = tmp_path / "lua5.1.lib"
    lib.write_bytes(data)
    assert _probe("-Action", "libarch", "-Path", str(lib)) == "unknown"


def _program_files(tmp_path: Path):
    pf64 = tmp_path / "Program Files"
    pf86 = tmp_path / "Program Files (x86)"
    pf64.mkdir()
    pf86.mkdir()
    env = os.environ.copy()
    # 64-bit processes rebuild ProgramFiles from ProgramW6432.
    env["PROGRAMFILES"] = env["PROGRAMW6432"] = str(pf64)
    env["PROGRAMFILES(X86)"] = str(pf86)
    return pf64, pf86, env


def _vcvars(root: Path, year: str, edition: str, name: str, body: str = "") -> Path:
    path = (
        root / "Microsoft Visual Studio" / year / edition / "VC/Auxiliary/Build" / name
    )
    path.parent.mkdir(parents=True)
    path.write_text(body or "@echo off\n")
    return path


@_WINDOWS_ONLY
def test_vcvars_probe_finds_default_64bit_program_files_install(tmp_path):
    pf64, pf86, env = _program_files(tmp_path)
    # VS 2022+ installs to 64-bit Program Files by default; any edition counts.
    expected = _vcvars(pf64, "2022", "Professional", "vcvars64.bat")
    _vcvars(pf86, "2019", "BuildTools", "vcvars64.bat")
    assert _probe("-Action", "vcvars", "-Arch", "x64", env=env) == str(expected)
    assert _probe("-Action", "vcvars", "-Arch", "x86", env=env) == ""


@_WINDOWS_ONLY
def test_vcvars_probe_prefers_newest_version_and_matches_architecture(tmp_path):
    pf64, pf86, env = _program_files(tmp_path)
    _vcvars(pf86, "2019", "Community", "vcvars32.bat")
    newest = _vcvars(pf64, "18", "Enterprise", "vcvars32.bat")
    _vcvars(pf64, "2022", "Community", "vcvars32.bat")
    assert _probe("-Action", "vcvars", "-Arch", "x86", env=env) == str(newest)


def _fake_desktop(tmp_path: Path, lib_machine: int, luarocks_fails: str = ""):
    """A desktop tree, fake VS environment and luarocks.bat launcher."""
    desktop = tmp_path / "O'Brien (dev)" / "desktop"
    (desktop / "scripts").mkdir(parents=True)
    for name in ("setup_dev_env.bat", "setup_probe.ps1"):
        (desktop / "scripts" / name).write_bytes((_SCRIPTS / name).read_bytes())
    (desktop / "bin").mkdir()
    (desktop / "bin" / "lua.exe").write_bytes(_pe(_X64))
    (desktop / "include/lua/5.1").mkdir(parents=True)
    (desktop / "include/lua/5.1/lua.h").write_text("")
    (desktop / "lib").mkdir()
    (desktop / "lib/lua5.1.lib").write_bytes(_import_lib(_coff(lib_machine)))

    pf64, _, env = _program_files(tmp_path)
    tools = tmp_path / "msvc (bin)"
    tools.mkdir()
    (tools / "cl.bat").write_text("@echo off\n")
    _vcvars(pf64, "2022", "BuildTools", "vcvars64.bat", f'@set "PATH={tools};%PATH%"\n')

    # A .bat launcher: without `call` the setup script would never resume.
    rocks = tmp_path / "rocks"
    rocks.mkdir()
    (rocks / "luarocks.bat").write_text(
        "@echo off\n"
        'echo luarocks %*>>"%~dp0calls.txt"\n'
        + (
            f'echo %* | "%SystemRoot%\\System32\\findstr.exe" /C:"{luarocks_fails}" >nul'
            " && exit /b 3\n"
            if luarocks_fails
            else ""
        )
        + "exit /b 0\n"
    )
    env["PATH"] = str(rocks) + os.pathsep + env["PATH"]
    return desktop, rocks, env


def _run_setup(desktop: Path, env):
    return subprocess.run(
        ["cmd.exe", "/d", "/c", str(desktop / "scripts" / "setup_dev_env.bat")],
        capture_output=True,
        text=True,
        timeout=120,
        env=env,
    )


@_WINDOWS_ONLY
def test_setup_completes_with_vs_in_64bit_program_files_and_bat_luarocks(tmp_path):
    desktop, rocks, env = _fake_desktop(tmp_path, _X64)
    result = _run_setup(desktop, env)
    assert result.returncode == 0, (result.stdout, result.stderr)
    assert "lua5.1.lib is x64" in result.stdout
    assert "SUCCESS!" in result.stdout
    calls = (rocks / "calls.txt").read_text().splitlines()
    assert [c.split()[2] for c in calls] == ["config", "config", "install"]


@_WINDOWS_ONLY
@pytest.mark.parametrize("failing", ["install", "LUA_INCDIR", "LUA_LIBDIR"])
def test_setup_stops_when_luarocks_fails(tmp_path, failing):
    desktop, rocks, env = _fake_desktop(tmp_path, _X64, luarocks_fails=failing)
    result = _run_setup(desktop, env)
    assert result.returncode == 1, (result.stdout, result.stderr)
    assert "[ERROR]" in result.stdout and "exit code 3" in result.stdout
    assert "SUCCESS" not in result.stdout
    if failing == "LUA_INCDIR":
        assert "install" not in (rocks / "calls.txt").read_text()


@_WINDOWS_ONLY
def test_setup_rejects_import_library_for_other_architecture(tmp_path):
    desktop, rocks, env = _fake_desktop(tmp_path, _X86)
    result = _run_setup(desktop, env)
    assert result.returncode == 1, (result.stdout, result.stderr)
    assert "lua5.1.lib is x86 but bundled lua.exe is x64" in result.stdout
    assert not (rocks / "calls.txt").exists()
    assert "unexpected" not in result.stderr.lower()


@_WINDOWS_ONLY
def test_setup_reports_missing_visual_studio(tmp_path):
    desktop, _rocks, env = _fake_desktop(tmp_path, _X64)
    shutil.rmtree(Path(env["PROGRAMFILES"]) / "Microsoft Visual Studio")
    result = _run_setup(desktop, env)
    assert result.returncode == 1
    assert (
        "Could not find Visual Studio Build Tools for Lua architecture x64"
        in result.stdout
    )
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
