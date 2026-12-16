"""One-time, non-destructive migration from legacy Freefall paths and env vars."""

from __future__ import annotations

import os
import shutil
import sys
from pathlib import Path

_WARNED_ENVS: set[str] = set()


def get_env(name: str, default: str | None = None) -> str | None:
    """Return `name` from os.environ, falling back to `FREEFALL_*` with a warning."""
    if name in os.environ:
        return os.environ[name]
    if name.startswith("NIMBUS_"):
        legacy = "FREEFALL_" + name[7:]
        if legacy in os.environ:
            if legacy not in _WARNED_ENVS:
                _WARNED_ENVS.add(legacy)
                print(
                    f"warning: {legacy} is deprecated; use {name} instead.",
                    file=sys.stderr,
                    flush=True,
                )
            return os.environ[legacy]
    return default


def legacy_dir_pairs(home: Path | None = None) -> list[tuple[Path, Path]]:
    """Return (old_dir, new_dir) pairs for user data and config directories."""
    base = home if home is not None else Path.home()
    pairs = [
        (base / ".freefall", base / ".nimbus"),
        (base / ".config" / "freefall", base / ".config" / "nimbus"),
    ]
    if sys.platform == "win32":
        appdata = os.environ.get("APPDATA")
        if appdata:
            ap = Path(appdata)
            pairs.append((ap / "freefall", ap / "nimbus"))
    return pairs


def migrate_legacy_dirs(home: Path | None = None) -> list[tuple[Path, Path]]:
    """Copy legacy Freefall directories to Nimbus paths once, non-destructively."""
    migrated: list[tuple[Path, Path]] = []
    for old_dir, new_dir in legacy_dir_pairs(home):
        if old_dir.is_dir() and not new_dir.exists():
            try:
                new_dir.parent.mkdir(parents=True, exist_ok=True)
                shutil.copytree(old_dir, new_dir, symlinks=True)
                migrated.append((old_dir, new_dir))
            except OSError:
                # Non-destructive: never delete the old directory on failure.
                pass
    return migrated
