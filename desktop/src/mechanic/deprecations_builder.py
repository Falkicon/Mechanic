"""Generate ``resources/deprecated_apis.json`` from Blizzard's UI source.

Usage::

    python -m mechanic.deprecations_builder <wow-ui-source-dir> [output.json]

Sources (read-only):

* ``Blizzard_Deprecated*/**/Deprecated*.lua`` and
  ``Deprecated_*/**/Deprecated*.lua`` (excluding ``Classic/`` subdirectories and
  Classic flavor files such as ``*_Vanilla.lua``) - the shims behind
  ``loadDeprecationFallbacks``. They alias a removed global to its replacement
  (``GetAddOnInfo = C_AddOns.GetAddOnInfo``) or re-implement it in a function
  whose body calls the replacement. A leading ``-- Use X instead`` comment is
  honoured. In-place compatibility wrappers that save and wrap a current API
  (``local orig = C_X.Foo; C_X.Foo = function(...) ... orig(...) ... end``)
  are skipped so current symbols are not flagged as deprecated.
* ``*TransitionGuide.lua`` - the "Converted Functions" lines of Blizzard's
  migration guides (``IsUsableSpell(spellID/name) = C_Spell.IsSpellUsable(...)``).
* ``Blizzard_APIDocumentationGenerated/*.lua`` (when present) - validates
  ``C_*`` replacement targets against Blizzard's public API docs so shims
  pointing at methods absent from public docs or relocated to ``SecureOnly``
  namespaces keep the deprecation warning while omitting unsupported replacement
  suggestions.

A few well-known moves whose shims no longer exist in the source are listed in
``CURATED`` and marked ``"origin": "curated"``.
"""

import json
import re
import subprocess
import sys
from datetime import date
from pathlib import Path
from typing import Dict, List, Optional, Set, Tuple

from .resources import resource_path

_NAME = r"[A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*"
_ALIAS = re.compile(rf"^\t?({_NAME})\s*=\s*({_NAME})\s*;?\s*(?:--.*)?$")
_LOCAL_SAVE = re.compile(
    rf"^\s*local\s+([A-Za-z_]\w*)\s*=\s*({_NAME})\s*;?\s*(?:--.*)?$"
)
_FUNCTION = re.compile(rf"^\t?function\s+({_NAME})\s*\(")
_ASSIGN_FUNCTION = re.compile(rf"^\t?({_NAME})\s*=\s*function\s*\(")
_USE_INSTEAD = re.compile(rf"\bUse\s+({_NAME})\s+instead", re.IGNORECASE)
_C_CALL = re.compile(r"\b(C_[A-Za-z0-9_]+\.[A-Za-z0-9_]+)\s*\(")
_RETURN_CALL = re.compile(rf"^\s*return\s+({_NAME})\s*\(")
_FIRST_CALL = re.compile(r"^\s*([A-Za-z_]\w*(?:[.:][A-Za-z_]\w*)+)\s*\(")
_GUIDE_LINE = re.compile(
    rf"^({_NAME})\([^)]*\)\s*=\s*(C_[A-Za-z0-9_]+\.[A-Za-z0-9_]+)\("
)
_VERSION_IN_NAME = re.compile(r"(\d+)_(\d+)_(\d+)")
_VERSION_IN_TEXT = re.compile(r"deprecated in (\d+\.\d+\.\d+)", re.IGNORECASE)
_DOC_NAMESPACE = re.compile(r'Namespace\s*=\s*"([^"]+)"')
_DOC_ENVIRONMENT = re.compile(r'Environment\s*=\s*"([^"]+)"')
_DOC_FUNCTION = re.compile(r'Name\s*=\s*"([A-Za-z0-9_]+)"\s*,\s+Type\s*=\s*"Function"')
_LITERALS = {"nil", "true", "false"}
_CLASSIC_FLAVOR_SUFFIXES = ("_vanilla", "_tbc", "_wrath", "_cata", "_mists")

CATEGORY_BY_NAMESPACE = {
    "C_AddOns": "addons",
    "C_Spell": "spells",
    "C_SpellBook": "spells",
    "C_SpecializationInfo": "specialization",
    "C_Item": "items",
    "C_ItemSocketInfo": "items",
    "C_Container": "containers",
    "C_ChatInfo": "chat",
    "C_PvP": "pvp",
    "C_PetInfo": "pets",
}
CATEGORY_BY_FOLDER = {
    "actionbar": "actionbar",
    "autocomplete": "autocomplete",
    "battlenet": "battlenet",
    "chatinfo": "chat",
    "combatlog": "combatlog",
    "currencyscript": "currency",
    "guildscript": "guild",
    "instanceencounter": "instanceencounter",
    "itemscript": "items",
    "itemsocketinfo": "items",
    "lfg": "lfg",
    "paperdoll": "paperdoll",
    "partyinfo": "partyinfo",
    "petinfo": "pets",
    "pvpscript": "pvp",
    "raidwarning": "raidwarning",
    "soundscript": "sound",
    "specialization": "specialization",
    "spellbook": "spells",
    "spellscript": "spells",
    "tradeinfo": "trade",
    "transmog": "transmog",
    "unitscript": "units",
}

# Moves that are well known but whose shims are no longer in the source. The
# replacements exist in Blizzard_APIDocumentationGenerated.
CURATED = [
    ("GetSpellInfo", "C_Spell.GetSpellInfo", "spells", "11.0.0"),
    ("GetAddOnInfo", "C_AddOns.GetAddOnInfo", "addons", "10.2.0"),
    ("IsAddOnLoaded", "C_AddOns.IsAddOnLoaded", "addons", "10.2.0"),
    ("LoadAddOn", "C_AddOns.LoadAddOn", "addons", "10.2.0"),
]


def _category(old: str, new: str, folder: str = "") -> str:
    for name in (new, old):
        namespace = name.split(".", 1)[0]
        if namespace.startswith("C_") and "." in name:
            return CATEGORY_BY_NAMESPACE.get(
                namespace, namespace.removeprefix("C_").lower()
            )
    key = (
        folder.removeprefix("Blizzard_Deprecated")
        .removeprefix("Deprecated")
        .strip("_")
        .lower()
    )
    return CATEGORY_BY_FOLDER.get(key, "general")


def _entry(old: str, new: str, since: str, folder: str, origin: str, notes: str = ""):
    return {
        "old": old,
        "new": new,
        "severity": "warning",
        "category": _category(old, new, folder),
        "since": since,
        "notes": notes,
        "origin": origin,
    }


def _too_generic(old: str) -> bool:
    """Plain lowercase words (``message``) would flag every addon local of that name."""
    return old.islower() and "." not in old


def _since(text: str, source_name: str) -> str:
    match = _VERSION_IN_TEXT.search(text)
    if match:
        return match.group(1)
    match = _VERSION_IN_NAME.search(source_name)
    return ".".join(match.groups()) if match else ""


def _block_end(lines: List[str], start: int, indent: str) -> int:
    """Index of the ``end`` closing the function opened at ``lines[start]``."""
    for index in range(start + 1, len(lines)):
        if (
            lines[index].startswith(indent + "end")
            and not lines[index][len(indent) + 3 : len(indent) + 4].isalnum()
        ):
            return index
    return len(lines) - 1


def _leading_comment(lines: List[str], index: int) -> str:
    collected: List[str] = []
    while index > 0 and lines[index - 1].strip().startswith("--"):
        index -= 1
        collected.insert(0, lines[index].strip().lstrip("-").strip())
    return " ".join(c for c in collected if c)[:200]


def parse_deprecated_lua(
    text: str, source_name: str = "", folder: str = ""
) -> List[dict]:
    """Extract deprecation entries from one ``Deprecated*.lua`` file."""
    current_since = _since("", source_name)
    lines = text.splitlines()
    entries: Dict[str, dict] = {}
    saved_originals: Dict[str, Set[str]] = {}

    def add(old: str, new: str, notes: str) -> None:
        if _too_generic(old):
            return
        if old != new and ":" not in old and old not in entries:
            entries[old] = _entry(
                old, new, current_since, folder, "blizzard-deprecated", notes
            )

    index = 0
    while index < len(lines):
        line = lines[index]
        stripped = line.strip()
        if stripped.startswith("--"):
            ver = _VERSION_IN_TEXT.search(stripped)
            if ver:
                current_since = ver.group(1)
            index += 1
            continue
        saved = _LOCAL_SAVE.match(line)
        if saved and saved.group(2) not in _LITERALS:
            saved_originals.setdefault(saved.group(2), set()).add(saved.group(1))
            index += 1
            continue
        function = _FUNCTION.match(line) or _ASSIGN_FUNCTION.match(line)
        if function:
            name = function.group(1)
            indent = "\t" if line.startswith("\t") else ""
            one_liner = re.search(r"\)\s.*\bend\s*;?\s*(?:--.*)?$", line)
            end = index if one_liner else _block_end(lines, index, indent)
            body = [line] if one_liner else lines[index + 1 : end]
            body_text = "\n".join(body)
            # In-place compatibility wrappers save ``local orig = C_X.Foo`` and
            # reassign ``C_X.Foo = function(...) ... orig(...) ... end``. The
            # symbol itself is still a current API, not a deprecated one.
            if name in saved_originals and any(
                re.search(rf"\b{re.escape(var)}\s*\(", body_text)
                for var in saved_originals[name]
            ):
                index = end + 1
                continue
            comment = _leading_comment(lines, index)
            hint = _USE_INSTEAD.search(comment) or next(
                (m for m in map(_USE_INSTEAD.search, body) if m), None
            )
            replacement = hint.group(1) if hint else ""
            if not replacement:
                for body_line in body:
                    call = _C_CALL.search(body_line)
                    if call:
                        replacement = call.group(1)
                        break
            if not replacement:
                for body_line in body:
                    ret = _RETURN_CALL.match(body_line)
                    if ret and ret.group(1) != name:
                        replacement = ret.group(1)
                        break
            if not replacement:
                for body_line in body:
                    first = _FIRST_CALL.match(body_line)
                    if first:
                        replacement = first.group(1)
                        break
            if not replacement:
                comment = (
                    comment + " No direct replacement; Blizzard re-implements it."
                ).strip()
            add(name, replacement, comment)
            index = end + 1
            continue
        alias = _ALIAS.match(line)
        if alias and alias.group(2) not in _LITERALS:
            add(alias.group(1), alias.group(2), _leading_comment(lines, index))
        index += 1
    return list(entries.values())


def parse_transition_guide(text: str, source_name: str = "") -> List[dict]:
    """``Old(args) = C_X.New(args)`` lines of a Blizzard migration guide."""
    since = _since("", source_name)
    entries: Dict[str, dict] = {}
    for line in text.splitlines():
        match = _GUIDE_LINE.match(line)
        if not match:
            continue
        old, new = match.groups()
        if old in entries:
            if new != entries[old]["new"] and new not in entries[old]["notes"]:
                entries[old]["notes"] = f"{entries[old]['notes']} Also: {new}".strip()
            continue
        entries[old] = _entry(old, new, since, "", "transition-guide")
    return list(entries.values())


def _source_version(source_dir: Path) -> Optional[str]:
    for candidate in (source_dir, *source_dir.glob("*")):
        version = candidate / "version.txt"
        if version.is_file():
            return version.read_text(encoding="utf-8", errors="replace").strip()
    return None


def _deprecated_addon_dir(path: Path, source_dir: Path) -> Optional[Path]:
    """Return the enclosing ``Blizzard_Deprecated*`` or ``Deprecated_*`` addon dir."""
    rel = path.relative_to(source_dir)
    current = source_dir
    for part in rel.parts[:-1]:
        current = current / part
        if part.startswith(("Blizzard_Deprecated", "Deprecated_")):
            return current
    return None


def _is_classic_path(path: Path, addon_dir: Path) -> bool:
    """True for Classic-only subdirectories or Classic flavor specialization files."""
    rel = path.relative_to(addon_dir)
    if any(part.lower() == "classic" for part in rel.parts[:-1]):
        return True
    return path.stem.lower().endswith(_CLASSIC_FLAVOR_SUFFIXES)


def _provenance_path(path: Path, source_dir: Path, addon_dir: Optional[Path]) -> str:
    if addon_dir is not None:
        return f"{addon_dir.name}/{path.relative_to(addon_dir).as_posix()}"
    return path.relative_to(source_dir).as_posix()


def _follow_chain(name: str, apis: Dict[str, dict], origin: str) -> str:
    seen = {origin}
    target = name
    while target and target in apis and target not in seen:
        seen.add(target)
        target = apis[target]["new"]
    return target


def _resolve_chained_replacements(apis: Dict[str, dict]) -> None:
    """Resolve entries whose replacement is itself deprecated in ``apis``."""
    for entry in apis.values():
        target = entry["new"]
        if target and target in apis:
            resolved = _follow_chain(target, apis, entry["old"])
            if resolved and resolved not in apis:
                entry["new"] = resolved
                entry["category"] = _category(entry["old"], resolved, "")
            elif resolved == "":
                entry["new"] = ""
                if "No direct replacement" not in entry["notes"]:
                    entry["notes"] = (
                        f"{entry['notes']} No direct replacement; Blizzard re-implements it."
                    ).strip()
        if "Also: " in entry["notes"]:
            origin = entry["old"]
            entry["notes"] = re.sub(
                rf"Also: ({_NAME})",
                lambda m, orig=origin: (
                    f"Also: {r}"
                    if m.group(1) in apis
                    and (r := _follow_chain(m.group(1), apis, orig))
                    and r not in apis
                    else m.group(0)
                ),
                entry["notes"],
            )


def _load_api_doc_index(
    source_dir: Path,
) -> Tuple[Dict[str, Set[str]], Dict[str, Set[str]]]:
    """Index documented ``C_*`` functions by namespace into public vs ``SecureOnly``."""
    public_by_ns: Dict[str, Set[str]] = {}
    secure_by_ns: Dict[str, Set[str]] = {}
    doc_dirs = sorted(
        p for p in source_dir.rglob("Blizzard_APIDocumentationGenerated") if p.is_dir()
    )
    for doc_dir in doc_dirs:
        for doc_file in sorted(doc_dir.glob("*.lua")):
            text = doc_file.read_text(encoding="utf-8", errors="replace")
            ns_match = _DOC_NAMESPACE.search(text)
            if not ns_match:
                continue
            namespace = ns_match.group(1)
            if not namespace.startswith("C_"):
                continue
            env_match = _DOC_ENVIRONMENT.search(text)
            env = env_match.group(1) if env_match else "All"
            target_index = secure_by_ns if env == "SecureOnly" else public_by_ns
            target_index.setdefault(namespace, set()).update(
                _DOC_FUNCTION.findall(text)
            )
    return public_by_ns, secure_by_ns


def _strip_unavailable_replacements(apis: Dict[str, dict], source_dir: Path) -> None:
    """Clear ``C_*`` replacement suggestions absent from public API docs or ``SecureOnly``."""
    public_by_ns, secure_by_ns = _load_api_doc_index(source_dir)
    if not public_by_ns and not secure_by_ns:
        return

    secure_note = (
        "No public addon replacement; Blizzard relocated this functionality "
        "to the secure environment."
    )
    missing_note = "No public replacement documented in Blizzard API documentation."

    def unavailable_reason(target: str) -> Optional[str]:
        if not target.startswith("C_") or "." not in target:
            return None
        namespace, func_name = target.split(".", 1)
        if namespace in secure_by_ns and func_name in secure_by_ns[namespace]:
            return secure_note
        if namespace in public_by_ns and func_name not in public_by_ns[namespace]:
            if func_name in secure_by_ns.get(f"{namespace}Secure", ()):
                return secure_note
            return missing_note
        return None

    for entry in apis.values():
        reason = unavailable_reason(entry["new"])
        if reason:
            entry["new"] = ""
            if reason not in entry["notes"]:
                entry["notes"] = f"{entry['notes']} {reason}".strip()
        if "Also: " in entry["notes"]:
            cleaned = re.sub(
                rf"\s*Also: ({_NAME})",
                lambda m: "" if unavailable_reason(m.group(1)) else m.group(0),
                entry["notes"],
            )
            entry["notes"] = cleaned.strip()


def build_database(source_dir: Path, source_commit: Optional[str] = None) -> dict:
    source_dir = Path(source_dir)
    apis: Dict[str, dict] = {}
    deprecated_items = []
    for path in source_dir.rglob("Deprecated*.lua"):
        addon_dir = _deprecated_addon_dir(path, source_dir)
        if addon_dir is None or _is_classic_path(path, addon_dir):
            continue
        prov = _provenance_path(path, source_dir, addon_dir)
        deprecated_items.append((prov, path, addon_dir))
    deprecated_items.sort(key=lambda item: item[0])

    guide_items = []
    for path in source_dir.rglob("*TransitionGuide.lua"):
        addon_dir = _deprecated_addon_dir(path, source_dir)
        if addon_dir is not None and _is_classic_path(path, addon_dir):
            continue
        prov = _provenance_path(path, source_dir, addon_dir)
        guide_items.append((prov, path))
    guide_items.sort(key=lambda item: item[0])

    for _prov, path, addon_dir in deprecated_items:
        text = path.read_text(encoding="utf-8", errors="replace")
        for entry in parse_deprecated_lua(text, path.name, addon_dir.name):
            apis.setdefault(entry["old"], entry)
    for _prov, path in guide_items:
        text = path.read_text(encoding="utf-8", errors="replace")
        for entry in parse_transition_guide(text, path.name):
            apis.setdefault(entry["old"], entry)
    sourced = len(apis)
    for old, new, category, since in CURATED:
        apis.setdefault(
            old, _entry(old, new, since, "", "curated") | {"category": category}
        )
    _resolve_chained_replacements(apis)
    _strip_unavailable_replacements(apis, source_dir)

    ui_version = _source_version(source_dir)
    return {
        "version": date.today().isoformat()
        + (f"+ui-{ui_version}" if ui_version else "")
        + (f"+{source_commit[:10]}" if source_commit else ""),
        "complete": sourced > 0,
        "source": {
            "path": source_dir.name,
            "ui_version": ui_version,
            "commit": source_commit,
            "files": [prov for prov, _path, _dir in deprecated_items]
            + [prov for prov, _path in guide_items],
            "from_source": sourced,
            "curated": len(apis) - sourced,
        },
        "apis": sorted(apis.values(), key=lambda e: e["old"]),
    }


def _git_commit(directory: Path) -> Optional[str]:
    try:
        out = subprocess.run(
            ["git", "-C", str(directory), "rev-parse", "HEAD"],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=10,
        )
    except (OSError, subprocess.TimeoutExpired):
        return None
    return out.stdout.strip() if out.returncode == 0 else None


def render(database: dict) -> str:
    """JSON with one API per line so regenerated files diff cleanly."""
    header = {k: v for k, v in database.items() if k != "apis"}
    head = json.dumps(header, indent=2)[:-2]  # drop the closing "\n}"
    rows = ",\n".join(
        "    " + json.dumps(entry, ensure_ascii=False) for entry in database["apis"]
    )
    return f'{head},\n  "apis": [\n{rows}\n  ]\n}}\n'


def main(argv: List[str]) -> int:
    if not argv:
        print(__doc__)
        return 2
    source = Path(argv[0])
    target = Path(argv[1]) if len(argv) > 1 else resource_path("deprecated_apis.json")
    database = build_database(source, _git_commit(source))
    if not database["source"]["from_source"]:
        print(f"No deprecated API shims found under {source}", file=sys.stderr)
        return 1
    target.write_text(render(database), encoding="utf-8")
    print(
        f"Wrote {len(database['apis'])} APIs to {target} "
        f"({database['source']['from_source']} from source, "
        f"{database['source']['curated']} curated)"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
