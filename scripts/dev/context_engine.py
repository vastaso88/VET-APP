"""Read-only, deterministic development context resolver for QUOKKA."""

from __future__ import annotations

import argparse
import json
import sys
from collections.abc import Sequence
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MANDATORY = (
    "AGENTS.md",
    "CLAUDE.md",
    "docs/governance/DEVELOPMENT_PROTOCOL.md",
)


class ContextError(ValueError):
    """Missing or unsafe context; do not emit a partial bundle."""


@dataclass(frozen=True)
class ContextFile:
    path: str
    content: str

    def render(self) -> str:
        return f"## Context: {self.path}\n\n{self.content.rstrip()}\n"


@dataclass(frozen=True)
class ContextBundle:
    files: tuple[ContextFile, ...]

    def render(self) -> str:
        return "\n".join(item.render() for item in self.files)

    def manifest(self) -> dict[str, object]:
        return {
            "files": [{"path": item.path, "characters": len(item.content)} for item in self.files],
            "rendered_characters": len(self.render()),
        }


def _safe_path(root: Path, relative: Path) -> Path:
    """Reject potentially ambiguous or private paths, including symlinks."""
    if (
        relative.is_absolute()
        or relative.drive
        or relative.root  # "/tmp/x" on Windows: rooted but not absolute
        or any(
            part == ".." or part.startswith(".") or any(ord(char) < 32 for char in part)
            for part in relative.parts
        )
    ):
        raise ContextError(f"Expected a visible repository-relative path: {relative!s}")
    current = root
    for part in relative.parts:
        if current.exists() and not current.is_dir():
            raise ContextError(f"Non-directory path ancestor: {current.relative_to(root)}")
        current /= part
        if current.is_symlink():
            raise ContextError(f"Symlinks are not allowed: {current.relative_to(root)}")
    return current


def _read_context(root: Path, relative: Path) -> ContextFile:
    path = _safe_path(root, relative)
    if not path.is_file():
        raise ContextError(f"Required context file is missing: {relative.as_posix()}")
    try:
        return ContextFile(relative.as_posix(), path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError) as exc:
        raise ContextError(f"Cannot read context file: {relative.as_posix()}") from exc


def collect_context(
    root: Path,
    targets: Sequence[str],
    *,
    max_chars: int | None = None,
) -> ContextBundle:
    """Collect mandatory policies and only the target paths' AGENTS.md ancestors."""
    if not targets:
        raise ContextError("Specify at least one target (use . for global context)")
    if max_chars is not None and max_chars <= 0:
        raise ContextError("The character budget must be positive")

    root = root.resolve(strict=True)
    scopes: set[Path] = set()
    for target in targets:
        if not target.strip():
            raise ContextError("Target paths cannot be empty")
        path = _safe_path(root, Path(target))
        scope = path if path.is_dir() else path.parent
        while True:
            scopes.add(scope.relative_to(root))
            if scope == root:
                break
            scope = scope.parent

    files = [_read_context(root, Path(relative)) for relative in MANDATORY]
    included = {item.path for item in files}
    for scope in sorted(scopes, key=lambda item: (len(item.parts), item.as_posix())):
        override = scope / "AGENTS.override.md"
        if _safe_path(root, override).exists():
            raise ContextError(f"Unsupported context override: {override.as_posix()}")

        relative = scope / "AGENTS.md"
        if relative.as_posix() in included:
            continue
        if _safe_path(root, relative).exists():
            files.append(_read_context(root, relative))
            included.add(relative.as_posix())

    bundle = ContextBundle(tuple(files))
    if max_chars is not None:
        size = len(bundle.render())
        if size > max_chars:
            raise ContextError(
                f"Required context is {size} characters, exceeding budget {max_chars}; "
                "narrow the targets or raise the budget. No policies were omitted."
            )
    return bundle


def main(argv: Sequence[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("targets", nargs="+", help="Repository-relative files or directories")
    parser.add_argument("--manifest", action="store_true", help="List files and sizes as JSON")
    parser.add_argument("--max-chars", type=int, help="Fail if rendered context exceeds this size")
    args = parser.parse_args(argv)
    try:
        bundle = collect_context(ROOT, args.targets, max_chars=args.max_chars)
    except (ContextError, OSError) as exc:
        print(f"context-engine: {exc}", file=sys.stderr)
        return 2
    if args.manifest:
        print(json.dumps(bundle.manifest(), indent=2, ensure_ascii=False))
    else:
        print(bundle.render(), end="")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
