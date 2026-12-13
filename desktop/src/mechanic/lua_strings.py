"""Helpers for safely embedding data literals in generated Lua source."""

import math
from typing import Any


def quote_lua_string(value: str) -> str:
    """Encode arbitrary text as a Lua quoted string."""
    escapes = {
        "\\": "\\\\",
        '"': '\\"',
        "\n": "\\n",
        "\r": "\\r",
        "\t": "\\t",
        "\b": "\\b",
        "\f": "\\f",
        "\v": "\\v",
    }
    encoded = []
    for char in value:
        if char in escapes:
            encoded.append(escapes[char])
        elif ord(char) < 32 or ord(char) == 127:
            encoded.append(f"\\{ord(char):03d}")
        else:
            encoded.append(char)
    return '"' + "".join(encoded) + '"'


def encode_lua_value(value: Any, *, allow_unsupported_as_nil: bool = False) -> str:
    """Encode a Python primitive or nested container as a Lua literal."""
    if value is None:
        return "nil"
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, str):
        return quote_lua_string(value)
    if isinstance(value, int):
        return str(value)
    if isinstance(value, float):
        if not math.isfinite(value):
            raise ValueError("Lua values cannot contain NaN or infinity")
        return repr(value)
    if isinstance(value, dict):
        items = [
            f"[{quote_lua_string(str(key))}] = "
            f"{encode_lua_value(item, allow_unsupported_as_nil=allow_unsupported_as_nil)}"
            for key, item in value.items()
        ]
        return "{ " + ", ".join(items) + " }"
    if isinstance(value, (list, tuple)):
        return (
            "{ "
            + ", ".join(
                encode_lua_value(
                    item, allow_unsupported_as_nil=allow_unsupported_as_nil
                )
                for item in value
            )
            + " }"
        )
    if allow_unsupported_as_nil:
        return "nil"
    raise ValueError(f"Unsupported Lua value type: {type(value).__name__}")
