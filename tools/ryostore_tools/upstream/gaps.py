"""Find members that merged upstream files expect from a file Ryoku keeps different and that it does not have.

An adapter is never merged, and a merge or a held row can keep Ryoku's text of any other file, so an upstream
file can start using a property or function that upstream added there. That parses, and then fails while the
shell runs."""
from __future__ import annotations

import re

_COMMENT = re.compile(r"//[^\n]*|/\*.*?\*/", re.DOTALL)
_MEMBER = re.compile(
    r"^[ \t]*(?:(?:default|required|readonly)[ \t]+)*(?:property[ \t]+(?:alias|[\w.]+(?:<[\w.]+>)?)[ \t]+(\w+)"
    r"|signal[ \t]+(\w+)|function[ \t]+(\w+))", re.MULTILINE)
_NAME = re.compile(r"[A-Z]\w*")


def declared(text: str) -> set[str]:
    return {name for groups in _MEMBER.findall(_COMMENT.sub("", text)) for name in groups if name}


def _own_text(text: str, start: int) -> str:
    """The direct content of the braces opening at `start`, without nested blocks."""
    depth, kept = 0, []
    for character in text[start:]:
        if character == "}":
            depth -= 1
            if depth == 0:
                break
        if depth == 1:
            kept.append(character)
        if character == "{":
            depth += 1
    return "".join(kept)


def used(text: str, name: str, members: set[str]) -> set[str]:
    """The `members` that `text` reads from the singleton `name` or sets on a `name { }` object."""
    text = _COMMENT.sub("", text)
    found = {m for m in re.findall(rf"\b{name}\.(\w+)", text) if m in members}
    handlers = {"on" + m[:1].upper() + m[1:]: m for m in members}
    for match in re.finditer(rf"\b{name}\s*\{{", text):
        for key in re.findall(r"(?:^|[;{\n])[ \t]*(\w+)[ \t]*:", _own_text(text, match.end() - 1)):
            if key in members or key in handlers:
                found.add(handlers.get(key, key))
    return found


def adapter_gaps(kept: dict[str, tuple[str, str]], files: dict[str, tuple[str, str]], own=()) -> dict[str, dict[str, list[str]]]:
    """kept file -> missing member -> files that newly use it. `kept` maps a port file to Ryoku's and upstream's
    text; `files` maps a merged port file to its previous and new text. Uses that were there before are not news,
    and neither are uses in the adapters (`own`)."""
    result: dict[str, dict[str, list[str]]] = {}
    for target, (ours, theirs) in kept.items():
        name = target.rsplit("/", 1)[-1].removesuffix(".qml")
        lacking = declared(theirs) - declared(ours) if _NAME.fullmatch(name) else set()
        if not lacking:
            continue
        for path, (before, after) in files.items():
            if path == target or path in own or name not in after:
                continue
            for member in used(after, name, lacking) - used(before, name, lacking):
                result.setdefault(target, {}).setdefault(member, []).append(path)
    return result
