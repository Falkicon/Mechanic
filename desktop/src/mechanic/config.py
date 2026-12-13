"""
Centralized configuration for Mechanic Desktop.

Handles WoW installation discovery, addon path resolution, and user configuration.
All paths are determined dynamically - no hardcoded user-specific paths.

Environment variables can be set via:
1. System environment variables (highest priority)
2. .env file in desktop/ directory
3. ~/.mechanic/.env (user-level defaults)
"""

import json
import os
import sys
from pathlib import Path
from typing import Dict, List, Optional, Any

from dotenv import load_dotenv


def load_environment(desktop_env: Path, user_env: Path) -> None:
    """Load project defaults before user defaults, preserving system overrides."""
    for path in (desktop_env, user_env):
        if path.exists():
            load_dotenv(path, override=False)


def _checkout_root() -> Optional[Path]:
    """The ``desktop/`` directory when running from a source checkout, else None.

    An installed wheel has no such directory; walking up from ``__file__`` there
    would land in site-packages' parent and pick up unrelated files.
    """
    root = Path(__file__).resolve().parent.parent.parent
    return root if (root / "pyproject.toml").is_file() else None


_checkout = _checkout_root()
load_environment(
    (_checkout / ".env") if _checkout else Path.home() / ".mechanic" / ".env",
    Path.home() / ".mechanic" / ".env",
)


# ═══════════════════════════════════════════════════════════════════════════════
# PATH DISCOVERY
# ═══════════════════════════════════════════════════════════════════════════════


def get_common_wow_roots() -> List[Path]:
    """
    Get common WoW installation paths based on the operating system.
    These are fallback locations to search if no config is provided.
    """
    if sys.platform == "win32":
        # Common Windows installation paths
        return [
            Path("C:/Program Files (x86)/World of Warcraft"),
            Path("C:/Program Files/World of Warcraft"),
            Path("D:/Games/World of Warcraft"),
            Path("D:/World of Warcraft"),
            Path("E:/Games/World of Warcraft"),
        ]
    elif sys.platform == "darwin":
        # macOS paths
        return [
            Path("/Applications/World of Warcraft"),
            Path.home() / "Applications" / "World of Warcraft",
        ]
    else:
        # Linux (Wine/Lutris)
        return [
            Path.home()
            / ".wine"
            / "drive_c"
            / "Program Files (x86)"
            / "World of Warcraft",
            Path.home() / "Games" / "World of Warcraft",
        ]


def get_config_paths() -> List[Path]:
    """Get possible config file locations in order of priority."""
    paths = []

    # 1. User home config (highest priority)
    paths.append(Path.home() / ".mechanic" / "config.json")

    # 2. XDG config on Linux/macOS
    if sys.platform != "win32":
        xdg_config = os.environ.get("XDG_CONFIG_HOME", Path.home() / ".config")
        paths.append(Path(xdg_config) / "mechanic" / "config.json")

    # 3. Current working directory
    paths.append(Path.cwd() / "mechanic.config.json")

    return paths


def get_data_dir(*, create: bool = True) -> Path:
    """Resolve the data directory; readers can opt out of initialization."""
    if "MECHANIC_DATA_DIR" in os.environ:
        data_dir = Path(os.environ["MECHANIC_DATA_DIR"]).expanduser()
    else:
        data_dir = Path.home() / ".mechanic" / "data"
    if create:
        data_dir.mkdir(parents=True, exist_ok=True)
    return data_dir


# ═══════════════════════════════════════════════════════════════════════════════
# CONFIGURATION CLASS
# ═══════════════════════════════════════════════════════════════════════════════


class MechanicConfig:
    """
    Central configuration manager for Mechanic Desktop.

    Configuration is loaded from (in priority order):
    1. Environment variables (MECHANIC_*)
    2. User config file (~/.mechanic/config.json)
    3. Auto-discovered paths
    """

    _instance: Optional["MechanicConfig"] = None

    def __init__(self):
        self._config: Dict[str, Any] = {}
        self._wow_root: Optional[Path] = None
        self._dev_path: Optional[Path] = None
        self._loaded = False

    @classmethod
    def get(cls) -> "MechanicConfig":
        """Get the singleton config instance."""
        if cls._instance is None:
            cls._instance = cls()
            cls._instance._load()
        return cls._instance

    @classmethod
    def reset(cls):
        """Reset the singleton (useful for testing)."""
        cls._instance = None

    def _load(self):
        """Load configuration from file and environment."""
        if self._loaded:
            return

        # Load from config file
        for config_path in get_config_paths():
            if config_path.exists():
                try:
                    loaded = json.loads(config_path.read_text(encoding="utf-8"))
                    if not isinstance(loaded, dict):
                        continue
                    self._config = loaded
                    break
                except (json.JSONDecodeError, IOError):
                    continue

        # Override with environment variables
        if "MECHANIC_WOW_ROOT" in os.environ:
            self._config["wow_root"] = os.environ["MECHANIC_WOW_ROOT"]
        if "MECHANIC_DEV_PATH" in os.environ:
            self._config["dev_path"] = os.environ["MECHANIC_DEV_PATH"]
        if "MECHANIC_ADDITIONAL_WOW_ROOTS" in os.environ:
            self._config["additional_wow_roots"] = [
                part
                for part in os.environ["MECHANIC_ADDITIONAL_WOW_ROOTS"].split(
                    os.pathsep
                )
                if part.strip()
            ]

        self._loaded = True

    def _path_setting(self, key: str) -> Optional[Path]:
        """A configured path, or None when unset/null/not a non-empty string."""
        value = self._config.get(key)
        if isinstance(value, str) and value.strip():
            return Path(value)
        return None

    @property
    def wow_root(self) -> Optional[Path]:
        """
        Get the WoW installation root directory.

        Searches in order:
        1. Config file / environment variable
        2. Common installation paths
        """
        if self._wow_root is not None:
            return self._wow_root

        # Check config
        path = self._path_setting("wow_root")
        if path is not None and path.exists():
            self._wow_root = path
            return self._wow_root

        # Auto-discover
        for root in get_common_wow_roots():
            if root.exists():
                # Verify it's actually a WoW installation
                if any(
                    (root / flavor).exists()
                    for flavor in ("_retail_", "_classic_", "_classic_beta_")
                ):
                    self._wow_root = root
                    return self._wow_root

        return None

    @property
    def additional_wow_roots(self) -> List[Path]:
        """
        Extra WoW installations searched for diagnostic data, for example a
        client installed on another drive (``D:/Programs/World of Warcraft``).

        Set ``additional_wow_roots`` to a list of paths in the user config, or
        ``MECHANIC_ADDITIONAL_WOW_ROOTS`` to paths separated by ``os.pathsep``.
        Entries that are not non-empty strings are ignored.
        """
        value = self._config.get("additional_wow_roots")
        if not isinstance(value, list):
            return []
        return [Path(item) for item in value if isinstance(item, str) and item.strip()]

    def all_wow_roots(self) -> List[Path]:
        """The primary root, the additional roots, then common locations, without duplicates."""
        roots: List[Path] = []
        for root in (
            self.wow_root,
            *self.additional_wow_roots,
            *get_common_wow_roots(),
        ):
            if root is not None and root not in roots:
                roots.append(root)
        return roots

    @property
    def dev_path(self) -> Optional[Path]:
        """
        Get the development addons path (_dev_ folder).

        This is where source addons are stored for development.
        """
        if self._dev_path is not None:
            return self._dev_path

        # Check config
        path = self._path_setting("dev_path")
        if path is not None and path.exists():
            self._dev_path = path
            return self._dev_path

        # Default: wow_root/_dev_
        if self.wow_root:
            dev = self.wow_root / "_dev_"
            if dev.exists():
                self._dev_path = dev
                return self._dev_path

        return None

    @property
    def flavors(self) -> List[str]:
        """Get WoW flavors to target (e.g., _retail_, _beta_, _ptr_)."""
        return self._config.get(
            "flavors", ["_retail_", "_beta_", "_ptr_", "_classic_beta_"]
        )

    @property
    def command_modules(self) -> List[str]:
        """Importable modules that add commands to the server.

        Each module exposes ``register_commands(server)`` and may declare the audit
        sets ``READ_ONLY`` and ``MUTATING`` (command names). Set with the config key
        ``command_modules`` or the MECHANIC_COMMAND_MODULES environment variable
        (comma separated).
        """
        mods = list(self._config.get("command_modules", []))
        env = os.environ.get("MECHANIC_COMMAND_MODULES", "")
        mods.extend(m.strip() for m in env.split(",") if m.strip())
        seen: List[str] = []
        for m in mods:
            if m not in seen:
                seen.append(m)
        return seen

    @property
    def template_path(self) -> Optional[Path]:
        """Get the path to the addon template."""
        path = self._path_setting("template_path")
        if path is not None and path.exists():
            return path

        # Default: Look for _TemplateAddon in dev_path or common locations
        if self.dev_path:
            # Check for Mechanic/_TemplateAddon
            mechanic_template = self.dev_path / "Mechanic" / "_TemplateAddon"
            if mechanic_template.exists():
                return mechanic_template

            # Check for standalone _TemplateAddon
            standalone = self.dev_path / "_TemplateAddon"
            if standalone.exists():
                return standalone

        return None

    @property
    def data_dir(self) -> Path:
        """Get the data directory for databases and cache."""
        return get_data_dir()

    def get_addon_search_paths(self) -> List[Path]:
        """
        Get all paths to search for addons.

        Returns paths in priority order:
        1. Configured dev_path
        2. wow_root/_dev_
        3. Any additional paths from config
        """
        paths = []

        # Primary dev path
        if self.dev_path:
            paths.append(self.dev_path)

        # Additional search paths from config
        for extra in self._config.get("addon_search_paths", []):
            path = Path(extra)
            if path.exists() and path not in paths:
                paths.append(path)

        return paths

    def to_dict(self) -> Dict[str, Any]:
        """Export current configuration as a dictionary."""
        return {
            "wow_root": str(self.wow_root) if self.wow_root else None,
            "additional_wow_roots": [str(p) for p in self.additional_wow_roots],
            "dev_path": str(self.dev_path) if self.dev_path else None,
            "template_path": str(self.template_path) if self.template_path else None,
            "flavors": self.flavors,
            "data_dir": str(self.data_dir),
            "addon_search_paths": [str(p) for p in self.get_addon_search_paths()],
        }

    def save_user_config(self, config: Dict[str, Any]):
        """Merge ``config`` into the user config file.

        Existing keys that are not mentioned are kept, and ``None`` values are
        dropped (they mean "not detected"; persisting them would later make
        path properties fail and would freeze auto-discovery).
        """
        config_path = Path.home() / ".mechanic" / "config.json"
        config_path.parent.mkdir(parents=True, exist_ok=True)
        merged: Dict[str, Any] = {}
        if config_path.exists():
            try:
                existing = json.loads(config_path.read_text(encoding="utf-8"))
                if isinstance(existing, dict):
                    merged.update(existing)
            except (ValueError, OSError):
                pass
        merged.update({k: v for k, v in config.items() if v is not None})
        config_path.write_text(json.dumps(merged, indent=2), encoding="utf-8")

        # Reload
        self._loaded = False
        self._wow_root = None
        self._dev_path = None
        self._load()


# ═══════════════════════════════════════════════════════════════════════════════
# CONVENIENCE FUNCTIONS
# ═══════════════════════════════════════════════════════════════════════════════


def get_config() -> MechanicConfig:
    """Get the global config instance."""
    return MechanicConfig.get()


def _is_safe_addon_name(addon_name: Any) -> bool:
    """True when ``addon_name`` is a single folder name with no traversal or path syntax."""
    if (
        not isinstance(addon_name, str)
        or not addon_name
        or addon_name != addon_name.strip()
    ):
        return False
    if addon_name in (".", ".."):
        return False
    if any(ch in addon_name for ch in ("/", "\\", ":", "\x00")):
        return False
    candidate = Path(addon_name)
    return not candidate.is_absolute() and candidate.name == addon_name


def find_addon_path(
    addon_name: str, override_path: Optional[str] = None
) -> Optional[Path]:
    """
    Find the path to an addon folder.

    Prioritizes folders containing a .toc file (actual addon) over repo folders.
    Supports nested structures like: _dev_/MyAddon/MyAddon/MyAddon.toc

    Args:
        addon_name: Name of the addon to find
        override_path: Optional explicit path (takes priority)

    Returns:
        Path to the addon folder, or None if not found
    """
    # Explicit override takes priority
    if override_path:
        p = Path(override_path)
        if p.exists():
            return p
        return None

    if not _is_safe_addon_name(addon_name):
        return None

    config = get_config()
    candidates = []

    for search_path in config.get_addon_search_paths():
        if not search_path.exists():
            continue

        # Direct match (e.g., _dev_/MyAddon)
        addon_path = search_path / addon_name
        if addon_path.exists():
            candidates.append(addon_path)

        # Nested structure (e.g., _dev_/MyAddon/MyAddon)
        for subdir in search_path.iterdir():
            if subdir.is_dir():
                nested = subdir / addon_name
                if nested.exists():
                    candidates.append(nested)

    if not candidates:
        return None

    # Prioritize paths with .toc files (actual addons vs repo folders)
    for candidate in candidates:
        toc_file = candidate / f"{addon_name}.toc"
        if toc_file.exists():
            return candidate

    # Fall back to first match if no .toc found
    return candidates[0]


def discover_saved_variables() -> List[Path]:
    """
    Discover SavedVariables folders for accounts where !Mechanic is installed.

    Returns:
        List of paths to SavedVariables folders
    """
    config = get_config()
    found_paths = set()

    wow_roots = config.all_wow_roots()

    flavors = config.flavors + ["_dev_"]

    for root in wow_roots:
        if not root.exists():
            continue

        for flavor in flavors:
            wtf_path = root / flavor / "WTF" / "Account"
            if not wtf_path.exists():
                continue

            try:
                for account_dir in wtf_path.iterdir():
                    if not account_dir.is_dir():
                        continue

                    sv_path = account_dir / "SavedVariables"
                    if sv_path.exists():
                        # Check if !Mechanic is installed
                        if (sv_path / "!Mechanic.lua").exists():
                            found_paths.add(sv_path)
            except (PermissionError, OSError):
                continue

    return sorted(list(found_paths))


# ═══════════════════════════════════════════════════════════════════════════════
# API KEY HELPERS
# ═══════════════════════════════════════════════════════════════════════════════


def get_gemini_api_key() -> Optional[str]:
    """
    Get the Gemini API key from environment.

    Returns:
        The API key if set, None otherwise
    """
    return os.environ.get("GEMINI_API_KEY")


def require_gemini_api_key() -> str:
    """
    Get the Gemini API key, raising an error if not configured.

    Returns:
        The API key

    Raises:
        ValueError: If GEMINI_API_KEY is not set
    """
    key = get_gemini_api_key()
    if not key:
        raise ValueError(
            "GEMINI_API_KEY not found. "
            "Set it in your environment or add it to desktop/.env file. "
            "See .env.example for details."
        )
    return key
