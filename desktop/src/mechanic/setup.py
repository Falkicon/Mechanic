"""
Tool setup module for downloading and installing development tools.
Supports Windows (direct download) and macOS (direct download with architecture
resolution, plus Homebrew/LuaRocks instructions).
"""

import hashlib
import io
import json
import os
import platform
import re
import shutil
import stat
import sys
import zipfile
from pathlib import Path
from typing import Optional, Dict, Any, List, Tuple
from urllib.request import urlopen, Request
from urllib.error import URLError, HTTPError

from .resources import resource_path


def _resolve_bin_dir() -> Tuple[Path, bool]:
    """Where tools are installed, and whether that is a source checkout.

    In a checkout tools live in ``desktop/bin`` (git-ignored binaries). An
    installed wheel has no such directory, so tools go to ``~/.mechanic/bin``.
    """
    root = Path(__file__).resolve().parent.parent.parent
    if (root / "pyproject.toml").is_file():
        return root / "bin", True
    return Path.home() / ".mechanic" / "bin", False


# Paths
BIN_DIR, IN_CHECKOUT = _resolve_bin_dir()
CHECKSUMS_FILE = resource_path("checksums.json")
_SHA256 = re.compile(r"^[0-9a-fA-F]{64}$")


def get_platform() -> str:
    """Get current platform: 'windows' or 'darwin'."""
    if sys.platform == "win32":
        return "windows"
    elif sys.platform == "darwin":
        return "darwin"
    else:
        return "linux"  # Unsupported but handle gracefully


def load_checksums() -> Dict[str, Any]:
    """Load the checksums manifest file."""
    if CHECKSUMS_FILE.exists():
        return json.loads(CHECKSUMS_FILE.read_text(encoding="utf-8"))
    return {}


def is_valid_sha256(value: Any) -> bool:
    """True for a real 64-hex-digit digest (not ``skip``/``placeholder``/missing)."""
    return isinstance(value, str) and bool(_SHA256.match(value))


def verify_checksum(file_path: Path, expected_hash: Any) -> bool:
    """Verify the SHA256 checksum of a file; unverifiable hashes never pass."""
    if not is_valid_sha256(expected_hash):
        return False

    sha256 = hashlib.sha256()
    with open(file_path, "rb") as f:
        for chunk in iter(lambda: f.read(8192), b""):
            sha256.update(chunk)
    return sha256.hexdigest().lower() == expected_hash.lower()


def download_file(url: str, timeout: int = 60) -> bytes:
    """Download a file from URL and return its contents."""
    headers = {"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) Mechanic/1.0"}
    request = Request(url, headers=headers)
    with urlopen(request, timeout=timeout) as response:
        return response.read()


def extract_from_zip(zip_content: bytes, archive_path: str) -> bytes:
    """Extract a specific file from a zip archive."""
    with zipfile.ZipFile(io.BytesIO(zip_content), "r") as zf:
        # Try exact path first
        if archive_path in zf.namelist():
            return zf.read(archive_path)

        # Try finding the file by name (in case it's nested)
        for member in zf.namelist():
            if member.endswith("/" + archive_path):
                return zf.read(member)

        raise FileNotFoundError(
            f"'{archive_path}' not found in archive. Contents: {zf.namelist()}"
        )


def _write_atomic(target: Path, content: bytes) -> None:
    """Write via a temporary sibling so an interrupted write never leaves a partial tool."""
    target.parent.mkdir(parents=True, exist_ok=True)
    tmp = target.with_name(target.name + ".part")
    tmp.write_bytes(content)
    os.replace(tmp, target)


def _matches_sha256(content: bytes, expected_hash: str) -> bool:
    """Compare raw bytes against a verified hex SHA-256 digest."""
    return hashlib.sha256(content).hexdigest().lower() == expected_hash.lower()


def _make_executable(path: Path) -> None:
    """Ensure the installed binary has executable permission bits set."""
    mode = path.stat().st_mode
    path.chmod(mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)


def is_apple_silicon() -> bool:
    """True when running on ARM64 / Apple Silicon."""
    return platform.machine().lower() in ("arm64", "aarch64")


def resolve_macos_config(
    info: Dict[str, Any], arch: Optional[str] = None
) -> Dict[str, Any]:
    """Resolve the darwin tool configuration for the current (or given) CPU architecture.

    On Apple Silicon (``arm64`` / ``aarch64``), merges any ``arm64`` sub-dict
    (such as ``url``, ``sha256``, ``archive_path``, ``filename``) over the base
    ``darwin`` entry.
    """
    darwin_info = info.get("darwin") or {}
    if not darwin_info:
        return {}

    resolved = {k: v for k, v in darwin_info.items() if k != "arm64"}
    machine = (arch if arch is not None else platform.machine()).lower()
    arm64_override = darwin_info.get("arm64")
    if machine in ("arm64", "aarch64") and isinstance(arm64_override, dict):
        resolved.update(arm64_override)
    return resolved


def find_tool(name: str) -> Optional[Path]:
    """
    Find a tool, checking Mechanic bin/ first, then system PATH.

    Args:
        name: Tool name without extension (e.g., 'luacheck')

    Returns:
        Path to the tool if found, None otherwise.
    """
    # Platform-specific executable extensions
    extensions = [".exe", ".bat", ".cmd", ""] if sys.platform == "win32" else [""]

    # 1. Check Mechanic bin/
    for ext in extensions:
        tool_path = BIN_DIR / f"{name}{ext}"
        if tool_path.exists():
            return tool_path

    # 2. Check system PATH
    result = shutil.which(name)
    if result:
        return Path(result)

    return None


def get_tool_version(tool_path: Path, name: str) -> Optional[str]:
    """Try to get the version of an installed tool."""
    import subprocess

    version_flags = {
        "luacheck": ["--version"],
        "stylua": ["--version"],
        "lua": ["-v"],
    }

    flags = version_flags.get(name, ["--version"])

    try:
        result = subprocess.run(
            [str(tool_path)] + flags,
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=5,
        )
        output = result.stdout or result.stderr
        # Extract version from first line
        if output:
            return output.strip().split("\n")[0]
    except Exception:
        pass

    return None


def _install_downloaded_tool(
    name: str,
    info: Dict[str, Any],
    platform_info: Dict[str, Any],
    *,
    force: bool = False,
    make_executable: bool = False,
) -> Tuple[bool, str]:
    """Download, verify SHA-256, extract, and install a tool executable."""
    filename = platform_info["filename"]
    target = BIN_DIR / filename
    extras = platform_info.get("extra_files") or []
    url = platform_info["url"]

    expected_hash = platform_info.get("sha256")
    if not is_valid_sha256(expected_hash):
        return False, (
            f"No verified checksum for {name}; refusing to download an "
            "unverifiable executable. Install it manually."
        )

    # Skip if already installed and valid
    if (
        target.exists()
        and not force
        and verify_checksum(target, expected_hash)
        and all((BIN_DIR / extra).exists() for extra in extras)
    ):
        return True, f"Already installed: {filename}"

    archive_path = platform_info.get("archive_path")

    try:
        raw_content = download_file(url)

        # Accept either a checksum of the downloaded zip archive (e.g. GitHub
        # release asset digests) or a checksum of the extracted executable.
        archive = raw_content if archive_path else None
        if archive is not None:
            archive_verified = _matches_sha256(archive, expected_hash)
            if platform_info.get("verify_archive") and not archive_verified:
                return False, f"Checksum mismatch for {filename}; nothing was installed"
            content = extract_from_zip(archive, archive_path)
            if not archive_verified and not _matches_sha256(content, expected_hash):
                return False, f"Checksum mismatch for {filename}; nothing was installed"
        else:
            content = raw_content
            if not _matches_sha256(content, expected_hash):
                return False, f"Checksum mismatch for {filename}; nothing was installed"

        companions = {}
        for extra in extras:
            if archive is None:
                return False, f"Cannot install {extra}: {name} is not a zip archive"
            # Windows searches for the manifest beside the renamed executable.
            dest = (
                filename + ".manifest" if extra == archive_path + ".manifest" else extra
            )
            companions[dest] = extract_from_zip(archive, extra)

        for extra, data in companions.items():
            _write_atomic(BIN_DIR / extra, data)
        _write_atomic(target, content)
        if make_executable:
            _make_executable(target)
        return True, f"Installed: {filename} v{info.get('version', '?')}"

    except HTTPError as e:
        return False, f"Download failed ({e.code}): {url}"
    except URLError as e:
        return False, f"Network error: {e.reason}"
    except Exception as e:
        return False, f"Error: {str(e)}"


def download_tool_windows(
    name: str, info: Dict[str, Any], force: bool = False
) -> Tuple[bool, str]:
    """
    Download and install a tool on Windows.

    Returns:
        Tuple of (success, message)
    """
    platform_info = info.get("windows", {})
    if not platform_info:
        return False, f"No Windows configuration for {name}"

    filename = platform_info["filename"]
    target = BIN_DIR / filename

    url = platform_info.get("url")
    if not url:
        # Tools without a download (busted) are generated or installed manually.
        if target.exists():
            return True, f"Already present: {filename}"
        return False, platform_info.get(
            "message"
        ) or f"Manual install required for {name}"

    return _install_downloaded_tool(
        name, info, platform_info, force=force, make_executable=False
    )


def download_tool_macos(
    name: str, info: Dict[str, Any], force: bool = False
) -> Tuple[bool, str]:
    """
    Download and install a tool on macOS, resolving Apple Silicon vs Intel URLs.

    Returns:
        Tuple of (success, message)
    """
    platform_info = resolve_macos_config(info)
    if not platform_info:
        return False, f"No macOS configuration for {name}"

    url = platform_info.get("url")
    if not url:
        if find_tool(name):
            return True, f"Already installed: {name}"
        return False, get_macos_instructions(name, info)

    return _install_downloaded_tool(
        name, info, platform_info, force=force, make_executable=True
    )


def get_macos_instructions(name: str, info: Dict[str, Any]) -> str:
    """Get macOS installation instructions for a tool."""
    platform_info = resolve_macos_config(info)
    if not platform_info:
        return f"No macOS configuration for {name}"

    if "install_cmd" in platform_info:
        return f"Run: {platform_info['install_cmd']}"
    elif "url" in platform_info:
        return f"Download from: {platform_info['url']}"
    else:
        return "See documentation for installation"


def setup_tools(force: bool = False, verify_only: bool = False) -> List[Dict[str, Any]]:
    """
    Download and install all required tools.

    Args:
        force: Re-download even if tools exist
        verify_only: Only check if tools are installed, don't download

    Returns:
        List of tool status dictionaries
    """
    checksums = load_checksums()
    if not checksums:
        return [
            {
                "name": "error",
                "installed": False,
                "message": "checksums.json resource not found in this installation",
            }
        ]

    current_platform = get_platform()
    tools = checksums.get("tools", {})
    results = []

    for name, info in tools.items():
        required = info.get("required", True)

        if verify_only:
            # Just check if tool exists
            tool_path = find_tool(name)
            if tool_path:
                version = get_tool_version(tool_path, name)
                results.append(
                    {
                        "name": name,
                        "installed": True,
                        "path": str(tool_path),
                        "version": version or info.get("version"),
                        "required": required,
                    }
                )
            else:
                results.append(
                    {
                        "name": name,
                        "installed": False,
                        "path": None,
                        "version": None,
                        "required": required,
                        "message": "Not found",
                    }
                )
        else:
            # Download/install
            if current_platform == "windows":
                success, message = download_tool_windows(name, info, force)
                tool_path = find_tool(name)
                results.append(
                    {
                        "name": name,
                        "installed": success,
                        "path": str(tool_path) if tool_path else None,
                        "version": info.get("version"),
                        "required": required,
                        "message": message,
                    }
                )
            elif current_platform == "darwin":
                darwin_info = resolve_macos_config(info)
                if darwin_info.get("url"):
                    success, message = download_tool_macos(name, info, force)
                    tool_path = find_tool(name)
                    results.append(
                        {
                            "name": name,
                            "installed": success,
                            "path": str(tool_path) if tool_path else None,
                            "version": info.get("version"),
                            "required": required,
                            "message": message,
                        }
                    )
                else:
                    # macOS: Check if installed, otherwise provide instructions
                    tool_path = find_tool(name)
                    if tool_path:
                        results.append(
                            {
                                "name": name,
                                "installed": True,
                                "path": str(tool_path),
                                "version": get_tool_version(tool_path, name)
                                or info.get("version"),
                                "required": required,
                            }
                        )
                    else:
                        instructions = get_macos_instructions(name, info)
                        results.append(
                            {
                                "name": name,
                                "installed": False,
                                "path": None,
                                "version": None,
                                "required": required,
                                "message": instructions,
                            }
                        )
            else:
                results.append(
                    {
                        "name": name,
                        "installed": False,
                        "path": None,
                        "version": None,
                        "required": required,
                        "message": "Platform not supported",
                    }
                )

    return results


def get_setup_summary(results: List[Dict[str, Any]]) -> Dict[str, Any]:
    """Generate a summary of setup results."""
    installed = [r for r in results if r.get("installed")]
    missing = [r for r in results if not r.get("installed")]
    required_missing = [r for r in missing if r.get("required")]

    return {
        "success": len(required_missing) == 0,
        "installed_count": len(installed),
        "missing_count": len(missing),
        "required_missing": len(required_missing),
        "platform": get_platform(),
        "bin_dir": str(BIN_DIR),
        "source_checkout": IN_CHECKOUT,
        "tools": results,
    }


# ═══════════════════════════════════════════════════════════════════════════════
# LUAROCKS / BUSTED SETUP
# ═══════════════════════════════════════════════════════════════════════════════


def find_luarocks_paths() -> Optional[Dict[str, Path]]:
    """
    Find LuaRocks installation and return relevant paths.

    Returns dict with:
        - luarocks_home: LuaRocks user directory
        - share_path: Lua modules path
        - lib_path: Native libraries path
        - busted_bin: Path to busted script
    """
    import os

    # Check common locations
    home = Path.home()

    candidates = [
        # User install (most common on Windows)
        home / "AppData" / "Roaming" / "luarocks",
        # System install
        Path("C:/Program Files/luarocks"),
        Path("C:/Program Files (x86)/luarocks"),
    ]

    # Also check LUAROCKS_HOME env var
    if "LUAROCKS_HOME" in os.environ:
        candidates.insert(0, Path(os.environ["LUAROCKS_HOME"]))

    for luarocks_home in candidates:
        if not luarocks_home.exists():
            continue

        share_path = luarocks_home / "share" / "lua" / "5.1"
        lib_path = luarocks_home / "lib" / "lua" / "5.1"

        # Find busted in rocks directory
        rocks_dir = luarocks_home / "lib" / "luarocks" / "rocks-5.1" / "busted"
        if rocks_dir.exists():
            # Get highest version
            versions = list(rocks_dir.iterdir())
            if versions:
                latest = sorted(versions)[-1]
                busted_bin = latest / "bin" / "busted"
                if busted_bin.exists():
                    return {
                        "luarocks_home": luarocks_home,
                        "share_path": share_path,
                        "lib_path": lib_path,
                        "busted_bin": busted_bin,
                        "busted_version": latest.name,
                    }

    return None


def generate_busted_bat(output_path: Optional[Path] = None) -> Tuple[bool, str]:
    """
    Generate busted.bat with correct paths for this user's LuaRocks install.

    Args:
        output_path: Where to write busted.bat (default: BIN_DIR/busted.bat)

    Returns:
        Tuple of (success, message)
    """
    if get_platform() != "windows":
        return False, "busted.bat generation is Windows-only"

    # Find LuaRocks
    paths = find_luarocks_paths()
    if not paths:
        return False, "LuaRocks not found. Install busted via: luarocks install busted"

    # Find Lua in our bin/
    lua_path = find_tool("lua")
    if not lua_path:
        return False, "lua.exe not found in bin/. Run 'mech setup' first."

    # Build the bat file content
    share_path = paths["share_path"]
    lib_path = paths["lib_path"]
    busted_bin = paths["busted_bin"]

    # Escape backslashes for Lua string
    share_lua = str(share_path).replace("\\", "\\\\")
    lib_lua = str(lib_path).replace("\\", "\\\\")
    busted_lua = str(busted_bin).replace("\\", "\\\\")

    bat_content = f'''@echo off
setlocal
set "LUAROCKS_SYSCONFDIR=C:\\Program Files\\luarocks"
"{lua_path}" -e "package.path=\\"{share_lua}\\\\?.lua;{share_lua}\\\\?\\\\init.lua;\\"..package.path;package.cpath=\\"{lib_lua}\\\\?.dll;\\"..package.cpath;local k,l,_=pcall(require,'luarocks.loader') _=k and l.add_context('busted','{paths["busted_version"]}')" "{busted_lua}" %*
exit /b %ERRORLEVEL%
'''

    # Write file
    target = output_path or (BIN_DIR / "busted.bat")
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(bat_content, encoding="utf-8")

    return True, f"Generated {target}"


def setup_busted() -> Tuple[bool, str]:
    """
    Setup busted test runner by generating busted.bat.

    This should be called after luarocks install busted.
    """
    return generate_busted_bat()
