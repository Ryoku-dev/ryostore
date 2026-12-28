"""Fixed rules for upstream changes behind files Ryoku owns: those that need no person, and nothing else.

A rule answers only when the result is right every time; anything less stays a row."""
from __future__ import annotations

import posixpath
import re


def _names(path: str, text: str) -> bool:
    """Whether `text` may load `path`: its file name, a Python import, a QML type, or its folder plus a computed name."""
    folder, file = posixpath.split(path)
    stem, suffix = posixpath.splitext(file)
    patterns = [rf"(?<![\w-]){re.escape(file)}(?![\w-])"]
    if folder:
        patterns.append(rf"(?<![\w-]){re.escape(posixpath.basename(folder))}/(?:[$*{{%]|[\"']\s*\+)")
    if suffix == ".py":
        patterns.append(rf"\b(?:from\s+[\w.]*\b{re.escape(stem)}\b|import\s+(?:[\w.]+\s*,\s*)*(?:[\w]+\.)*{re.escape(stem)}\b)")
    if suffix == ".qml":
        patterns.append(rf"\b{re.escape(stem)}\b")
    return any(re.search(pattern, text) for pattern in patterns)


def unnamed(candidates: dict[str, bytes], texts: list[str]) -> set[str]:
    """The candidates that nothing in `texts` names, directly or through another candidate that something does."""
    left, pending = set(candidates), "\n".join(texts)
    while found := {path for path in left if _names(path, pending)}:
        left -= found
        pending = "\n".join(candidates[path].decode(errors="replace") for path in found)
    return left
