"""Tests for Freefall -> Nimbus migration, CLI shim, and brand token consistency."""

from __future__ import annotations

import json
from pathlib import Path

import pytest

from nimbus import cli, config, migrate


def test_migrate_legacy_dirs_is_non_destructive(tmp_path):
    old_data = tmp_path / ".freefall"
    old_data.mkdir()
    (old_data / "app-notes.json").write_text('{"version": 1, "apps": {}}', encoding="utf-8")

    old_cfg = tmp_path / ".config" / "freefall"
    old_cfg.mkdir(parents=True)
    (old_cfg / "config.toml").write_text("max_turns = 7\n", encoding="utf-8")

    migrated = migrate.migrate_legacy_dirs(home=tmp_path)
    assert len(migrated) >= 2
    assert (tmp_path / ".nimbus" / "app-notes.json").is_file()
    assert (tmp_path / ".config" / "nimbus" / "config.toml").read_text(encoding="utf-8") == "max_turns = 7\n"
    # Non-destructive: old directories remain intact.
    assert old_data.is_dir() and old_cfg.is_dir()


def test_migrate_legacy_dirs_does_not_overwrite_existing(tmp_path):
    old_data = tmp_path / ".freefall"
    old_data.mkdir()
    (old_data / "marker.txt").write_text("old", encoding="utf-8")

    new_data = tmp_path / ".nimbus"
    new_data.mkdir()
    (new_data / "marker.txt").write_text("new", encoding="utf-8")

    migrate.migrate_legacy_dirs(home=tmp_path)
    assert (new_data / "marker.txt").read_text(encoding="utf-8") == "new"


def test_env_fallback_and_nimbus_precedence(monkeypatch, capsys, tmp_path):
    monkeypatch.setenv("HOME", str(tmp_path))
    monkeypatch.setenv("USERPROFILE", str(tmp_path))
    monkeypatch.setattr(config, "CONFIG_PATHS", [tmp_path / "absent.toml"])
    monkeypatch.setattr(migrate, "_WARNED_ENVS", set())
    monkeypatch.delenv("NIMBUS_MAX_TURNS", raising=False)
    monkeypatch.setenv("FREEFALL_MAX_TURNS", "11")

    cfg = config.load_config()
    assert cfg.max_turns == 11
    err = capsys.readouterr().err
    assert "FREEFALL_MAX_TURNS is deprecated" in err

    monkeypatch.setenv("NIMBUS_MAX_TURNS", "15")
    cfg2 = config.load_config()
    assert cfg2.max_turns == 15


def test_legacy_freefall_cli_shim(capsys):
    with pytest.raises(SystemExit) as exc:
        cli.legacy_main(["--version"])
    assert exc.value.code == 0
    captured = capsys.readouterr()
    assert "nimbus" in captured.out.lower()
    assert "freefall is now nimbus" in captured.err.lower()


def test_brand_tokens_are_synced_to_css_and_swift():
    root = Path(__file__).resolve().parent.parent
    tokens = json.loads((root / "brand" / "tokens.json").read_text(encoding="utf-8"))
    assert tokens["brand"]["name"] == "Nimbus"
    assert tokens["brand"]["slug"] == "nimbus"
    assert "PLACEHOLDER" not in tokens["brand"]["description"]

    css = (root / "docs" / "tokens.css").read_text(encoding="utf-8")
    swift = (root / "app" / "Sources" / "NimbusClient" / "UI" / "NimbusTokens.swift").read_text(encoding="utf-8")
    for key in ("ink", "ultramarine", "sky", "paper", "flare", "slate", "success", "warning", "error"):
        hex_val = tokens["color"][key]
        assert hex_val in css
        assert hex_val.lstrip("#") in swift
