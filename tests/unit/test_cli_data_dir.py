"""La CLI del Cercafonti usa la cartella dati del checkout principale, anche da un worktree."""

from __future__ import annotations

from pathlib import Path

import pytest

from scripts.sources import cli


def _worktree(tmp_path: Path) -> tuple[Path, Path]:
    main, copy = tmp_path / "main", tmp_path / "copia"
    (main / ".git" / "worktrees" / "copia").mkdir(parents=True)
    copy.mkdir()
    (copy / ".git").write_text(f"gitdir: {main / '.git' / 'worktrees' / 'copia'}\n", "utf-8")
    return main, copy


def test_a_worktree_uses_the_data_of_the_main_checkout(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.delenv(cli.DATA_ENV, raising=False)
    main, copy = _worktree(tmp_path)
    expected = main / ".local" / "cercafonti"
    assert cli.data_dir(copy) == expected == cli.data_dir(main)


def test_the_environment_variable_overrides_the_folder(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    _, copy = _worktree(tmp_path)
    monkeypatch.setenv(cli.DATA_ENV, str(tmp_path / "altrove"))
    assert cli.data_dir(copy) == tmp_path / "altrove"


def test_the_default_of_this_checkout_is_the_main_one() -> None:
    from scripts.requests.turno import main_checkout

    root = Path(cli.__file__).resolve().parents[2]
    assert main_checkout(root) / ".local" / "cercafonti" == cli.data_dir(root)
