"""Fixed rules for upstream changes behind files Ryoku owns: those that need no person, and nothing else.

A rule answers only when the result is right every time; anything less stays a row."""
from __future__ import annotations

import difflib
import posixpath
import re


def _lines(data: bytes | None) -> list[str]:
    return [line.strip() for line in (data or b"").decode(errors="replace").splitlines() if line.strip()]


def _within(block: list[str], lines: list[str]) -> bool:
    return any(lines[at:at + len(block)] == block for at in range(len(lines) - len(block) + 1))


def applied(base: bytes | None, theirs: bytes, ours: bytes) -> bool:
    """Every change upstream made is already in `ours`: the new lines stand between the same two neighbours on each
    side, and the old form is gone. A line that only exists somewhere else in the file does not count."""
    old, new, mine = (["^", "^", *_lines(data), "$", "$"] for data in (base, theirs, ours))
    changes = [op for op in difflib.SequenceMatcher(a=old, b=new, autojunk=False).get_opcodes() if op[0] != "equal"]
    return bool(changes) and all(_within(new[j1 - 2:j2 + 2], mine) and not _within(old[i1 - 2:i2 + 2], mine) for _, i1, i2, j1, j2 in changes)


def entry(line: str, folder: str) -> str | None:
    """The file a `[singleton] Type 1.0 File.qml` line lists."""
    words = line.split()
    return posixpath.normpath(posixpath.join(folder, words[-1])) if len(words) > 1 and words[-1].endswith((".qml", ".js", ".mjs")) else None


def type_name(line: str) -> str:
    words = line.split()
    return words[1] if len(words) > 2 and words[0] in ("singleton", "internal") else words[0]


def with_line(text: str, line: str) -> str:
    return text + ("" if not text or text.endswith("\n") else "\n") + line + "\n"


def qmldir(base: bytes | None, theirs: bytes, ours: str | None, folder: str, present, excluded):
    """(new text, lines added, lines left out on purpose, lines still missing) for upstream's change to a `qmldir`,
    or None when upstream removed or changed a line Ryoku still has. `present(file)` says the port holds it."""
    def rows(data) -> list[str]:
        return [" ".join(line.split()) for line in data if line.strip() and not line.lstrip().startswith("#")]

    before, after, mine = rows(_lines(base)), rows(_lines(theirs)), rows((ours or "").splitlines())
    if any(line in mine for line in before if line not in after):
        return None
    text, added, left, missing = ours, [], [], []
    names = {type_name(line) for line in mine if entry(line, folder)}
    for line in after:
        # `qs` is Quickshell's own module name, so a port never carries that line.
        if line in before or line in mine or re.match(r"module qs(\.|$)", line):
            continue
        file = entry(line, folder)
        if file and excluded(file):
            left.append(line)
        elif file and present(file) and text is not None and type_name(line) not in names:
            text = with_line(text, line)
            added.append(line)
            names.add(type_name(line))
        else:
            missing.append(line)
    return text, added, left, missing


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
