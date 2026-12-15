"""
Mechanic Desktop - Local companion tool for WoW addon development.
"""

# Single source of the package version; pyproject.toml reads it (dynamic version).
__version__ = "0.5.0"

from .config import MechanicConfig, find_addon_path, get_config

__all__ = ["MechanicConfig", "__version__", "find_addon_path", "get_config"]
