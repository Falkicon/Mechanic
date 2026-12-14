"""Regression coverage for SavedVariables parser integrity and linear scanning."""

import pytest

from mechanic.parsers import parse_lua_table, parse_lua_value, parse_savedvariables


def test_savedvariables_decodes_lua_escapes_and_preserves_unicode():
    source = r"""MechanicDB = { message = "héllo\n\t\"quoted\"\\path\065\010end", ['it\'s'] = true }"""
    assert parse_savedvariables(source) == {
        "MechanicDB": {"message": 'héllo\n\t"quoted"\\pathA\nend', "it's": True}
    }


def test_decimal_escape_consumes_at_most_three_digits():
    assert parse_lua_value(r'"\0654"')[0] == "A4"
    with pytest.raises(ValueError, match="Invalid decimal escape"):
        parse_lua_value(r'"\256"')


def test_escaped_physical_newlines_are_normalized():
    assert parse_lua_value('"line\\\r\nnext"')[0] == "line\nnext"


@pytest.mark.parametrize(
    "source",
    [
        "{",
        "{1, 2",
        "{ key =",
        "{ key = {1}",
        "{ -- tail",
        '{["key" = 1}',
        '{["key"] 1}',
    ],
)
def test_incomplete_tables_and_invalid_keys_raise(source):
    with pytest.raises(ValueError):
        parse_lua_table(source)


def test_truncated_savedvariables_reports_error_instead_of_partial_data():
    parsed = parse_savedvariables("MechanicDB = { complete = 1, incomplete = {2}")
    assert parsed["MechanicDB"].startswith("<parse error:")


def test_existing_table_shapes_and_identifier_references_are_preserved():
    assert parse_lua_value("{}")[0] == {}
    assert parse_lua_value("{1, false, nil}")[0] == [1, False, None]
    assert parse_lua_value("{[1] = 7, [2] = 9}")[0] == {1: 7, 2: 9}
    assert parse_lua_value("{trueValue, nilReference}")[0] == [
        "<trueValue>",
        "<nilReference>",
    ]


def test_large_table_scans_without_copying_remaining_input_per_token():
    class NoSuffixCopies(str):
        def __getitem__(self, key):
            if isinstance(key, slice) and key.stop is None:
                raise AssertionError("token parser copied the remaining document")
            return super().__getitem__(key)

    source = NoSuffixCopies(
        "{" + ",".join(f"entry{i} = {i}" for i in range(5000)) + "}"
    )
    parsed, end = parse_lua_table(source)
    assert len(parsed) == 5000 and parsed["entry4999"] == 4999
    assert end == len(source)


def test_shared_literal_reader_keeps_documentation_expressions_opaque():
    from mechanic.parsers import parse_lua_table_literal

    source = r"""-- { ignored }
        local x = { text = [=[a}--b]=], n = -0x10, --[[ comment } ]]
                    value = call(1, { "}", 2 }), tail = "\065" }"""
    assert parse_lua_table_literal(source) == {
        "text": "a}--b",
        "n": -16,
        "value": 'expr:call(1, { "}", 2 })',
        "tail": "A",
    }
    assert parse_lua_table_literal("{ args = {} }") == {"args": []}
    assert parse_lua_table("{ args = {} }")[0] == {"args": {}}


def test_api_entries_use_the_same_string_and_comment_rules():
    from mechanic.commands.api import parse_lua_table_simple

    api = parse_lua_table_simple(r"""APIDefs["C_Test.\065"] = {
        -- } should not end this table
        name = "A", note = [[brace }]], count = 3,
    }""")
    assert api["C_Test.A"]["note"] == "brace }"
    assert api["C_Test.A"]["count"] == 3


def test_invalid_api_key_escape_does_not_discard_other_entries():
    from mechanic.commands.api import parse_lua_table_simple

    entries = parse_lua_table_simple(r"""APIDefs["\999"] = { name = "bad" }
APIDefs["ok"] = { name = "ok" }""")
    assert list(entries) == ["ok"]


# --- SavedVariables statement grammar (#11) ----------------------------------


def test_assignment_text_inside_long_strings_and_block_comments_is_not_a_variable():
    source = (
        "A = {\n"
        '  ["note"] = [[\n'
        "B = 1\n"
        "]],\n"
        '  ["deep"] = [==[\n'
        "C = [[ ]] still inside\n"
        "]==],\n"
        "}\n"
        "--[[\n"
        "D = 2\n"
        "]]\n"
        "--[=[ E = 3 ]] F = 4 ]=]\n"
        "G = 5\n"
    )
    assert parse_savedvariables(source) == {
        "A": {"note": "\nB = 1\n", "deep": "\nC = [[ ]] still inside\n"},
        "G": 5,
    }


def test_assignment_text_inside_quoted_strings_and_line_comments_is_ignored():
    source = (
        'A = "x\\\nB = 1"\n'  # escaped newline keeps the string open
        "-- C = 2\n"
        "D = 'E = 3' -- F = 4\n"
    )
    assert parse_savedvariables(source) == {"A": "x\nB = 1", "D": "E = 3"}


def test_nested_delimiters_and_escapes_round_trip():
    source = (
        "DB = {\n"
        '\t["a]]b"] = "}{",\n'
        '\t["q"] = "\\"\\\\\\065\\n",\n'
        "\t[1] = { { {} } },\n"
        '\t["x"] = -0x10;\n'
        "}\n"
        "Other = [=[]]]=]\n"
    )
    assert parse_savedvariables(source) == {
        "DB": {"a]]b": "}{", "q": '"\\A\n', 1: [[{}]], "x": -16},
        "Other": "]]",
    }


def test_statements_may_share_a_line_and_use_semicolons():
    assert parse_savedvariables("\ufeffA = 1; B = true C = nil\n") == {
        "A": 1,
        "B": True,
        "C": None,
    }


def test_damaged_variable_is_reported_and_following_variables_still_read():
    source = "Bad = { 1, = 2 }\nGood = { ok = true }\n"
    parsed = parse_savedvariables(source)
    assert parsed["Bad"].startswith("<parse error:")
    assert parsed["Good"] == {"ok": True}


def test_recovery_does_not_resume_inside_strings_of_the_damaged_value():
    source = 'Bad = { "x" "y", [[\nFake = 1\n]] }\nGood = 2\n'
    parsed = parse_savedvariables(source)
    assert set(parsed) == {"Bad", "Good"} and parsed["Good"] == 2


@pytest.mark.parametrize(
    "source",
    [
        "A = [[never closed\nB = 1\n",
        "A = 1\n--[[ never closed\nB = 2\n",
    ],
)
def test_unterminated_long_brackets_stop_reading_without_inventing_variables(source):
    parsed = parse_savedvariables(source)
    assert "B" not in parsed
    if source.startswith("A = 1"):
        assert parsed == {"A": 1}
    else:
        assert parsed["A"].startswith("<parse error:")


def test_unsupported_statements_are_skipped_not_executed():
    source = "print('x')\nlocal L = 1\nA.b = 2\nReal = 3\n"
    assert parse_savedvariables(source) == {"Real": 3}


def test_comparison_is_not_an_assignment():
    assert parse_savedvariables("A == 1\nB = 2\n") == {"B": 2}
