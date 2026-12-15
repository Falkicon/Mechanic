r"""Streaming Lua literals shared by SavedVariables and offline API definitions.

Nothing here executes Lua. ``parse_savedvariables`` accepts the subset of Lua
5.1 that the WoW client writes to SavedVariables files:

* a sequence of top-level ``Name = value`` statements, separated by whitespace,
  ``--`` line comments, ``--[==[ ]==]`` block comments or ``;``;
* values: ``nil``, ``true``, ``false``, decimal/hex/exponent numbers with an
  optional leading ``-``, ``"..."``/``'...'`` strings with Lua 5.1 escapes
  (``\ddd`` up to 255, escaped newlines), ``[==[ ]==]`` long strings at any
  level, and table constructors with ``[key] =``, ``name =`` and positional
  fields separated by ``,`` or ``;``;
* a bare identifier value is kept as the placeholder ``"<identifier>"``.

Anything else (function calls, operators, dotted assignments) is not evaluated.
A statement that cannot be read stores a ``"<parse error: ...>"`` placeholder
for its variable; reading then resumes at the next line that starts with
``Name =`` outside any string or comment. Assignment-looking text inside long
strings or block comments is never treated as a statement.
"""

import re

from .lua_tokenizer import KEYWORDS, next_lexeme

_ESCAPES = {"a": "\a", "b": "\b", "f": "\f", "n": "\n", "r": "\r", "t": "\t", "v": "\v"}
_SPACE = re.compile(r"\s*")


class LuaParseError(ValueError):
    """A documentation table could not be parsed without executing Lua."""


def _skip(text, pos):
    while True:
        pos = _SPACE.match(text, pos).end()
        if not text.startswith("--", pos):
            return pos
        _, _, pos = next_lexeme(text, pos)


def _quoted(text, pos):
    quote = text[pos]
    end = pos + 1
    parts = []
    while end < len(text):
        if text[end] == "\\":
            end += 1
            if end >= len(text):
                break
            escaped = text[end]
            if escaped in "0123456789":
                start = end
                while end < min(start + 3, len(text)) and text[end] in "0123456789":
                    end += 1
                code = int(text[start:end])
                if code > 255:
                    raise ValueError(f"Invalid decimal escape at position {start}")
                parts.append(chr(code))
                continue
            if escaped in "\r\n":
                if (
                    end + 1 < len(text)
                    and text[end + 1] in "\r\n"
                    and text[end + 1] != escaped
                ):
                    end += 1
                parts.append("\n")
            else:
                # Lua 5.1 also accepts escaped punctuation and unknown letters.
                parts.append(_ESCAPES.get(escaped, escaped))
            end += 1
        elif text[end] == quote:
            return "".join(parts), end + 1
        else:
            parts.append(text[end])
            end += 1
    raise ValueError(f"Unterminated string at position {pos}")


def _expression(text, start):
    """Keep unsupported documentation expressions opaque, including nested calls."""
    pos = start
    closing = []
    pairs = {"(": ")", "[": "]", "{": "}"}
    while pos < len(text):
        kind, token, end = next_lexeme(text, pos)
        if kind == "op":
            if not closing and token in {",", ";", "}", "]"}:
                break
            if token in pairs:
                closing.append(pairs[token])
            elif token in ")]}" and (not closing or closing.pop() != token):
                raise LuaParseError(f"Unbalanced expression at position {pos}")
        pos = end
    if start == pos or closing:
        raise LuaParseError(f"Incomplete expression at position {start}")
    return "expr:" + text[start:pos].strip(), pos


def parse_lua_value(text, pos=0, *, documentation=False):
    """Return a literal and its end offset, without evaluating Lua code."""
    start = pos = _skip(text, pos)
    if pos >= len(text):
        raise ValueError(f"Expected value at position {pos}")
    if text[pos] in ("'", '"'):
        value, pos = _quoted(text, pos)
    elif text[pos] == "{":
        return parse_lua_table(text, pos, documentation=documentation)
    else:
        negative = text[pos] == "-"
        kind, raw, pos = next_lexeme(text, pos + int(negative))
        if kind == "number":
            if raw.lower().startswith("0x"):
                value = int(raw, 16)
            else:
                value = float(raw) if "." in raw or "e" in raw.lower() else int(raw)
            if negative:
                value = -value
        elif kind == "longstr" and not negative:
            value = raw
        elif kind == "name" and not negative and raw in ("true", "false", "nil"):
            value = {"true": True, "false": False, "nil": None}[raw]
        elif documentation:
            return _expression(text, start)
        elif kind == "name" and not negative:
            return f"<{raw}>", pos
        else:
            raise ValueError(
                f"Unexpected character {text[start]!r} at position {start}"
            )
    if documentation:
        following = _skip(text, pos)
        if following < len(text) and text[following] not in ",;}]":
            return _expression(text, start)
    return value, pos


def parse_lua_table(text, pos=0, *, documentation=False):
    """Read a table without expanding sparse numeric keys into a large list."""
    if pos >= len(text) or text[pos] != "{":
        raise ValueError(f"Expected '{{' at position {pos}")
    pos += 1
    result = {}
    index = 1
    keyed = False
    while True:
        pos = _skip(text, pos)
        if pos >= len(text):
            raise ValueError(f"Unterminated table at position {pos}")
        if text[pos] == "}":
            # SavedVariables uses {} as an empty mapping, API docs use an array.
            if not keyed and (result or documentation):
                return list(result.values()), pos + 1
            return result, pos + 1
        if text[pos] in ",;":
            pos += 1
            continue

        kind, raw, end = next_lexeme(text, pos)
        if kind == "op" and raw == "[":
            key, pos = parse_lua_value(text, end, documentation=documentation)
            for expected in "]=":
                pos = _skip(text, pos)
                if pos >= len(text) or text[pos] != expected:
                    raise ValueError(f"Expected {expected!r} at position {pos}")
                pos += 1
            keyed = True
        elif (
            kind == "name"
            and text.startswith("=", equal := _skip(text, end))
            and not text.startswith("==", equal)
        ):
            key, pos, keyed = raw, equal + 1, True
        else:
            key = index
            index += 1
        value, pos = parse_lua_value(text, pos, documentation=documentation)
        if isinstance(key, (dict, list)):
            raise ValueError("Table keys must be scalars")
        result[key] = value


def parse_lua_table_literal(content: str, pos: int = 0):
    """Read the first table outside comments/strings in Blizzard documentation."""
    try:
        while pos < len(content):
            kind, raw, end = next_lexeme(content, pos)
            if kind == "op" and raw == "{":
                return parse_lua_table(content, pos, documentation=True)[0]
            pos = end
    except (ValueError, RecursionError) as exc:
        raise LuaParseError(str(exc)) from exc
    raise LuaParseError("No table constructor found")


PARSE_ERROR_PREFIX = "<parse error:"


def is_parse_error(value) -> bool:
    """True when a variable value is the placeholder left by a failed parse."""
    return isinstance(value, str) and value.startswith(PARSE_ERROR_PREFIX)


def _assignment(text, pos):
    """``(name, value_start)`` when a ``Name =`` statement starts at ``pos``."""
    kind, raw, end = next_lexeme(text, pos)
    if kind != "name" or raw in KEYWORDS:
        return None
    equal = _skip(text, end)
    if not text.startswith("=", equal) or text.startswith("==", equal):
        return None
    return raw, equal + 1


def _resync(text, pos):
    """Position of the next ``Name =`` at a line start, skipping strings/comments."""
    while pos < len(text):
        kind, _, end = next_lexeme(text, pos)
        if kind == "eof":
            break
        if (
            kind == "name"
            and (pos == 0 or text[pos - 1] in "\r\n")
            and _assignment(text, pos) is not None
        ):
            return pos
        pos = end
    return len(text)


def _parse_savedvariables(content):
    """Parse a SavedVariables file content. Returns variable_name -> value."""
    variables = {}
    text = content[1:] if content.startswith("\ufeff") else content
    pos = 0
    try:
        while True:
            pos = _skip(text, pos)
            if pos >= len(text):
                break
            if text[pos] == ";":
                pos += 1
                continue
            statement = _assignment(text, pos)
            if statement is None:
                # Not a statement this reader supports: skip to the next one.
                pos = _resync(text, next_lexeme(text, pos)[2])
                continue
            name, value_start = statement
            try:
                variables[name], pos = parse_lua_value(text, value_start)
            except (ValueError, RecursionError) as e:
                variables[name] = f"{PARSE_ERROR_PREFIX} {e}>"
                pos = _resync(text, value_start)
    except (ValueError, RecursionError):
        # An unterminated long string or comment outside any value: nothing
        # further can be located reliably.
        pass
    return variables


def parse_savedvariables(content):
    """Measure parsing without retaining any SavedVariables data."""
    from .telemetry import metrics

    token = metrics.begin("parser:savedvariables")
    failed = True
    try:
        result = _parse_savedvariables(content)
        failed = any(is_parse_error(value) for value in result.values())
        return result
    finally:
        metrics.finish(token, failed=failed)
