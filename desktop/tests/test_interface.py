"""End-to-end coverage for the preview-first TOC updater."""

import pytest

from mechanic.commands import interface
from mechanic.commands.core import get_server

pytestmark = pytest.mark.asyncio


@pytest.fixture
def addon(tmp_path):
    folder = tmp_path / "Sample"
    folder.mkdir()
    (folder / "Sample.toc").write_bytes(
        b"\xef\xbb\xbf## Interface: 120100, 16001\r\n## Notes: 120100\r\n"
    )
    (folder / "Sample_Mainline.toc").write_bytes(b"## Interface: 120100\nCore.lua")
    (folder / "Sample_Vanilla.toc").write_bytes(b"## Interface: 11508\n")
    return {
        "addon": "Sample",
        "path": str(folder),
        "from_version": "120100",
        "to_version": "120107",
    }


def snapshot(folder):
    return {p.name: p.read_bytes() for p in folder.iterdir()}


async def test_preview_apply_and_repeat(addon, tmp_path):
    root = tmp_path / "Sample"
    server = get_server()
    before = snapshot(root)
    preview = await server.execute("addon.interface", addon)
    assert preview.success and preview.data.dry_run and snapshot(root) == before
    assert [c.file for c in preview.data.changes] == [
        "Sample.toc",
        "Sample_Mainline.toc",
    ]
    result = await server.execute("addon.interface", dict(addon, dry_run=False))
    assert result.success and result.data.changes == preview.data.changes
    assert snapshot(root) == {
        name: data.replace(b"120100", b"120107", 1) for name, data in before.items()
    }
    again = await server.execute("addon.interface", dict(addon, dry_run=False))
    assert again.success and not again.data.changes


async def test_reference_ambiguity_and_client_selection(addon, tmp_path):
    reference = tmp_path / "reference.toc"
    reference.write_text("## Interface: 16001, 120107, 120200\n")
    addon["reference_toc"] = str(reference)
    server = get_server()
    explicit = await server.execute("addon.interface", addon)
    assert explicit.success and explicit.data.to_version == "120107"
    del addon["to_version"]
    ambiguous = await server.execute("addon.interface", addon)
    assert not ambiguous.success and ambiguous.error.code == "INTERFACE_UPDATE_FAILED"
    reference.write_text("## Interface: 16001, 120107\n")
    inferred = await server.execute("addon.interface", addon)
    assert inferred.success and inferred.data.to_version == "120107"


@pytest.mark.parametrize(
    "version", ["16001", "120099", "123", "120107\n## Title: changed"]
)
async def test_invalid_or_cross_client_update_never_writes(addon, tmp_path, version):
    root = tmp_path / "Sample"
    before = snapshot(root)
    result = await get_server().execute(
        "addon.interface", dict(addon, dry_run=False, to_version=version)
    )
    assert not result.success and snapshot(root) == before


async def test_bad_secondary_file_prevents_all_writes(addon, tmp_path):
    root = tmp_path / "Sample"
    (root / "Sample_Vanilla.toc").write_text("## Interface: broken\n")
    before = snapshot(root)
    result = await get_server().execute("addon.interface", dict(addon, dry_run=False))
    assert not result.success and snapshot(root) == before


async def test_replace_error_restores_prior_files(addon, tmp_path, monkeypatch):
    root = tmp_path / "Sample"
    before = snapshot(root)
    replace = interface._replace

    def fail_second(path, data):
        if path.name == "Sample_Mainline.toc":
            raise PermissionError("locked")
        replace(path, data)

    monkeypatch.setattr(interface, "_replace", fail_second)
    result = await get_server().execute("addon.interface", dict(addon, dry_run=False))
    assert not result.success and result.error.details["unrestored"] == []
    assert snapshot(root) == before


async def test_only_exact_tokens_change_and_existing_target_is_not_duplicated(
    addon, tmp_path
):
    path = tmp_path / "Sample" / "Sample.toc"
    path.write_text("## Interface: 120100, 12010, 12011\n")
    updated = await get_server().execute(
        "addon.interface",
        dict(addon, from_version="12010", to_version="12011", dry_run=False),
    )
    assert updated.success and path.read_text() == "## Interface: 120100, 12011\n"
