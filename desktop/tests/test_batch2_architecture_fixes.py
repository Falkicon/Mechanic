"""Regression tests for Batch 2 / Slice 2 architecture fixes.

Covers:
- Unified Lua literal encoder (``lua_strings.encode_lua_value`` & ``api._lua_encode``)
- Unified TOC discovery (``analysis_common.find_addon_tocs`` & secondary TOC validation)
- Tokenizer-based ``development.scan_lua_text``
- UTF-8 subprocess decoding in ``release`` and ``development``
"""

from pathlib import Path
from types import SimpleNamespace

import pytest

from mechanic import setup
from mechanic.analysis_common import find_addon_tocs, find_main_toc
from mechanic.commands import api, development, release
from mechanic.commands.core import get_server
from mechanic.lua_strings import encode_lua_value, quote_lua_string


# ═══════════════════════════════════════════════════════════════════════════════
# 1. Unified Lua literal encoder
# ═══════════════════════════════════════════════════════════════════════════════


class TestEncodeLuaValue:
    def test_primitives_and_strings(self):
        assert encode_lua_value(None) == "nil"
        assert encode_lua_value(True) == "true"
        assert encode_lua_value(False) == "false"
        assert encode_lua_value(0) == "0"
        assert encode_lua_value(-42) == "-42"
        assert encode_lua_value(3.5) == "3.5"
        assert encode_lua_value('a"b\nc') == quote_lua_string('a"b\nc')

    def test_nested_containers(self):
        encoded = encode_lua_value(
            {
                "spell": 8690,
                "flags": [True, False, None, (1, "two")],
                'k"] = x': {"inner": 2.25},
            }
        )
        assert '["spell"] = 8690' in encoded
        assert '["flags"] = { true, false, nil, { 1, "two" } }' in encoded
        assert '["k\\"] = x"] = { ["inner"] = 2.25 }' in encoded

    @pytest.mark.parametrize("bad", [float("nan"), float("inf"), float("-inf")])
    def test_rejects_non_finite_floats(self, bad):
        with pytest.raises(ValueError, match="NaN or infinity"):
            encode_lua_value(bad)
        with pytest.raises(ValueError, match="NaN or infinity"):
            encode_lua_value({"x": [bad]})

    def test_unsupported_type_strict_and_permissive(self):
        unsupported = object()
        with pytest.raises(ValueError, match="Unsupported Lua value type: object"):
            encode_lua_value(unsupported)

        assert encode_lua_value(unsupported, allow_unsupported_as_nil=True) == "nil"
        assert (
            encode_lua_value(
                {"ok": 1, "bad": {1, 2}, "seq": [unsupported]},
                allow_unsupported_as_nil=True,
            )
            == '{ ["ok"] = 1, ["bad"] = nil, ["seq"] = { nil } }'
        )

    def test_api_lua_encode_delegates_to_encode_lua_value(self):
        sample = {"a": [1, True, None, "hi"]}
        assert api._lua_encode(sample) == encode_lua_value(sample)
        with pytest.raises(ValueError, match="NaN or infinity"):
            api._lua_encode(float("inf"))


# ═══════════════════════════════════════════════════════════════════════════════
# 2. Unified TOC discovery and secondary TOC validation
# ═══════════════════════════════════════════════════════════════════════════════


class TestUnifiedTocDiscovery:
    def test_find_addon_tocs_orders_primary_first_and_sorts_secondary(self, tmp_path):
        (tmp_path / "MyAddon_Vanilla.toc").write_text("## Title: V\n", encoding="utf-8")
        (tmp_path / "MyAddon_Mainline.toc").write_text(
            "## Title: M\n", encoding="utf-8"
        )
        (tmp_path / "MyAddon.toc").write_text("## Title: Main\n", encoding="utf-8")
        (tmp_path / "A_Extra.toc").write_text("## Title: A\n", encoding="utf-8")
        (tmp_path / "NotAFile.toc").mkdir()

        ordered = find_addon_tocs(tmp_path, "MyAddon")
        assert [p.name for p in ordered] == [
            "MyAddon.toc",
            "A_Extra.toc",
            "MyAddon_Mainline.toc",
            "MyAddon_Vanilla.toc",
        ]
        assert find_main_toc(tmp_path, "MyAddon").name == "MyAddon.toc"
        assert [p.name for p in find_addon_tocs(tmp_path)] == [
            "A_Extra.toc",
            "MyAddon.toc",
            "MyAddon_Mainline.toc",
            "MyAddon_Vanilla.toc",
        ]

    def test_find_addon_tocs_bang_prefix_preference(self, tmp_path):
        (tmp_path / "Other.toc").write_text("## Title: O\n", encoding="utf-8")
        (tmp_path / "Mech.toc").write_text("## Title: M\n", encoding="utf-8")
        assert find_main_toc(tmp_path, "!Mech").name == "Mech.toc"

        (tmp_path / "!Mech.toc").write_text("## Title: Bang\n", encoding="utf-8")
        assert find_main_toc(tmp_path, "!Mech").name == "!Mech.toc"

    def test_release_helpers_delegate(self, tmp_path):
        (tmp_path / "Demo_Vanilla.toc").write_text("## Title: V\n", encoding="utf-8")
        (tmp_path / "Demo.toc").write_text("## Title: D\n", encoding="utf-8")
        assert [p.name for p in release.find_tocs(tmp_path)] == [
            "Demo.toc",
            "Demo_Vanilla.toc",
        ]
        assert release.pick_toc(tmp_path, "Demo").name == "Demo.toc"

    @pytest.mark.asyncio
    async def test_addon_validate_accepts_valid_flavour_tocs(self, tmp_path):
        addon = tmp_path / "MyAddon"
        addon.mkdir()
        (addon / "Core.lua").write_text("local x = 1\n", encoding="utf-8")
        (addon / "Vanilla.lua").write_text("local v = 1\n", encoding="utf-8")
        (addon / "MyAddon.toc").write_text(
            "## Interface: 120100\n## Title: MyAddon\n## Version: 1.0.0\n"
            "## Notes: Main\n## Author: Dev\n\nCore.lua\n",
            encoding="utf-8",
        )
        (addon / "MyAddon_Vanilla.toc").write_text(
            "## Interface: 11508\n## Title: MyAddon\n## Version: 1.0.0\n"
            "## Notes: Classic Era\n## Author: Dev\n\nCore.lua\nVanilla.lua\n",
            encoding="utf-8",
        )
        (addon / "MyAddon_Mainline.toc").write_text(
            "## Interface: 120100\n## Title: MyAddon\n## Version: 1.0.0\n"
            "## Notes: Retail\n## Author: Dev\n\nCore.lua\n",
            encoding="utf-8",
        )

        result = await get_server().execute(
            "addon.validate", {"addon": "MyAddon", "path": str(addon)}
        )

        assert result.success, result.error
        assert result.data.valid, result.data.errors
        assert result.data.errors == []
        assert result.data.warnings == []

    @pytest.mark.asyncio
    async def test_addon_validate_flags_secondary_toc_issues_with_prefix(
        self, tmp_path
    ):
        addon = tmp_path / "MyAddon"
        addon.mkdir()
        (addon / "Core.lua").write_text("local x = 1\n", encoding="utf-8")
        (addon / "MyAddon.toc").write_text(
            "## Interface: 120100\n## Title: MyAddon\n## Version: 1.0.0\n"
            "## Notes: Main\n## Author: Dev\n\nCore.lua\n",
            encoding="utf-8",
        )
        (addon / "MyAddon_Vanilla.toc").write_text(
            "## Interface: 100207\n## Title: MyAddon\n"
            "## SavedVariables: WrongDB\n\nCore.lua\nMissingClassic.lua\n",
            encoding="utf-8",
        )

        result = await get_server().execute(
            "addon.validate", {"addon": "MyAddon", "path": str(addon)}
        )

        assert result.success, result.error
        assert not result.data.valid
        errors = result.data.errors
        warnings = result.data.warnings
        assert any(
            e.startswith("[MyAddon_Vanilla.toc] Interface version outdated")
            for e in errors
        )
        assert "[MyAddon_Vanilla.toc] Missing required field: ## Version" in errors
        assert "[MyAddon_Vanilla.toc] Missing files: MissingClassic.lua" in errors
        assert "[MyAddon_Vanilla.toc] Missing recommended field: ## Notes" in warnings
        assert "[MyAddon_Vanilla.toc] Missing recommended field: ## Author" in warnings
        assert any(
            w.startswith("[MyAddon_Vanilla.toc] SavedVariables 'WrongDB'")
            for w in warnings
        )


# ═══════════════════════════════════════════════════════════════════════════════
# 3. Tokenizer-based scan_lua_text
# ═══════════════════════════════════════════════════════════════════════════════


class TestScanLuaTextTokenizer:
    def test_ignores_strings_comments_and_member_calls_while_catching_real_calls(self):
        pattern = development.compile_deprecation_pattern(
            ["GetSpellInfo", "GetAddOnInfo", "C_TaskQuest.GetQuestsForPlayerByMapID"]
        )
        assert pattern is not None

        lua_source = "\n".join(
            [
                'local s1 = "GetSpellInfo(1)"',
                "local s2 = 'GetSpellInfo(2)'",
                "local s3 = [[ GetSpellInfo(3) ]]",
                "local s4 = [=[ GetSpellInfo(4) ]=]",
                "-- GetSpellInfo(5)",
                "local x = 1 -- GetSpellInfo(6)",
                "--[[ GetSpellInfo(7) ]]",
                "--[=[",
                "GetSpellInfo(8)",
                "]=]",
                "local ok1 = C_Spell.GetSpellInfo(9)",
                "local ok2 = obj:GetSpellInfo(10)",
                "local ok3 = getTbl().GetSpellInfo(11)",
                "local function GetSpellInfo(id) return id end",
                "local ig1 = GetSpellInfo(12) -- @scan-ignore: legacy",
                "local ig2 = GetSpellInfo(13) -- @scan-ignore allowed",
                "local hit1 = GetSpellInfo(14)",
                "local hit2 = GetSpellInfo (15)",
                "local hit3 = GetSpellInfo",
                "    (16)",
                "local hit4 = GetSpellInfo(GetAddOnInfo(17))",
                "local hit5 = C_TaskQuest.GetQuestsForPlayerByMapID(18)",
                "local ok4 = other.C_TaskQuest.GetQuestsForPlayerByMapID(19)",
                "local ok5 = obj:C_TaskQuest.GetQuestsForPlayerByMapID(20)",
                "--[[ block ]] local hit6 = GetSpellInfo(21)",
                'local hit7 = GetSpellInfo("@scan-ignore: in string")',
            ]
        )

        hits = development.scan_lua_text(lua_source, pattern)

        assert hits == [
            (17, "GetSpellInfo"),
            (18, "GetSpellInfo"),
            (19, "GetSpellInfo"),
            (21, "GetSpellInfo"),
            (21, "GetAddOnInfo"),
            (22, "C_TaskQuest.GetQuestsForPlayerByMapID"),
            (25, "GetSpellInfo"),
            (26, "GetSpellInfo"),
        ]

    def test_multiline_call_respects_scan_ignore_on_either_line(self):
        pattern = development.compile_deprecation_pattern(["GetSpellInfo"])
        assert pattern is not None

        lua_source = (
            "local a = GetSpellInfo -- @scan-ignore: line1\n"
            "    (1)\n"
            "local b = GetSpellInfo\n"
            "    (2) -- @scan-ignore: line2\n"
        )
        assert development.scan_lua_text(lua_source, pattern) == []


# ═══════════════════════════════════════════════════════════════════════════════
# 4. UTF-8 subprocess decoding
# ═══════════════════════════════════════════════════════════════════════════════


class TestUtf8SubprocessDecoding:
    @pytest.mark.asyncio
    async def test_release_git_uses_utf8_replace(self, tmp_path, monkeypatch):
        seen = {}

        def fake_run(cmd, **kwargs):
            seen.update(kwargs)
            return SimpleNamespace(returncode=0, stdout="", stderr="")

        monkeypatch.setattr(release.subprocess, "run", fake_run)
        await release._git(tmp_path, "status")

        assert seen["text"] is True
        assert seen["encoding"] == "utf-8"
        assert seen["errors"] == "replace"

    @pytest.mark.asyncio
    async def test_development_tools_use_utf8_replace(self, tmp_path, monkeypatch):
        addon = tmp_path / "Demo"
        addon.mkdir()
        (addon / "Demo.toc").write_text(
            "## Interface: 120100\n## Title: Demo\n## Version: 1.0\nCore.lua\n",
            encoding="utf-8",
        )
        (addon / "Core.lua").write_text("local x = 1\n", encoding="utf-8")
        (addon / "Tests").mkdir()
        (addon / "Tests" / "core_spec.lua").write_text("", encoding="utf-8")

        calls = []

        def fake_run(cmd, **kwargs):
            calls.append((cmd[0], kwargs))
            return SimpleNamespace(
                returncode=0,
                stdout='{"successes": [], "failures": [], "errors": []}',
                stderr="",
            )

        monkeypatch.setattr(setup, "find_tool", lambda name: Path(f"C:/bin/{name}.exe"))
        monkeypatch.setattr(development.shutil, "which", lambda name: None)
        monkeypatch.setattr(development.subprocess, "run", fake_run)

        server = get_server()
        await server.execute("addon.lint", {"addon": "Demo", "path": str(addon)})
        await server.execute(
            "addon.format", {"addon": "Demo", "path": str(addon), "check": True}
        )
        await server.execute("addon.test", {"addon": "Demo", "path": str(addon)})

        assert len(calls) == 3
        for _, kwargs in calls:
            assert kwargs["text"] is True
            assert kwargs["encoding"] == "utf-8"
            assert kwargs["errors"] == "replace"
