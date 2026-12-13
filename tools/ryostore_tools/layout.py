from __future__ import annotations

from pathlib import Path


CREDIT_FILES = {"LICENSE", "NOTICE", "PROVENANCE.txt"}
SHELL_FILES = {"item.toml", "README.md", "preview.webp", "manifest.json"} | CREDIT_FILES
SHELL_DIRS = {"screenshots", "qml", "bin", "data", "tests", "adapters"}

def layout_problems(category: str, item_dir: Path, label: str) -> list[str]:
    files, dirs = SHELL_FILES, SHELL_DIRS
    problems: list[str] = []
    for entry in sorted(item_dir.iterdir(), key=lambda path: path.name):
        if entry.is_symlink():
            continue
        if entry.is_dir():
            if entry.name not in dirs:
                problems.append(f"{label}/{entry.name}/: folder is not part of the item layout; allowed: {', '.join(sorted(dirs))}")
        elif entry.name not in files:
            problems.append(f"{label}/{entry.name}: file is not part of the item layout; allowed: {', '.join(sorted(files))}")
    return problems
