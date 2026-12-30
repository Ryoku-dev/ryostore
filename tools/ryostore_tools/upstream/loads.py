"""Whether a merge gave a QML component two things of one name. Such a file never loads."""
from __future__ import annotations

from collections import Counter
import re

from ..parts import _lex


TOKEN = re.compile(r"""(?mx) (?P<open>\{) | (?P<close>\})
    | (?<![\w.])id[ \t]*:[ \t]*(?P<id>[a-z_]\w*)(?=[ \t\r]*(?:$|[;}]))
    | ^[ \t]*(?:(?:default|required|readonly)[ \t]+)*(?:property[ \t]+[\w.<>]+|function|signal)[ \t]+(?P<member>[A-Za-z_]\w*)
    | ^[ \t]*(?!id\b)(?P<bound>[A-Za-z_][\w.]*)[ \t]*:""")
# What opens a new set of ids: an explicit, inline or delegate component.
SCOPE = re.compile(r"(?:\bComponent|\bcomponent\s+\w+\s*:\s*[\w.]+|\b(?:delegate|sourceComponent)\s*:\s*[\w.]+)\s*$")


def _twice(data: bytes) -> set[tuple[str, str]]:
    code = _lex(data.decode(errors="replace"))[0]
    seen: Counter = Counter()
    scopes, blocks = [0], [0]
    for number, found in enumerate(TOKEN.finditer(code), 1):
        if found["open"]:
            blocks.append(number)
            line = code[code.rfind("\n", 0, found.start()) + 1:found.start()]
            scopes.append(number if SCOPE.search(line) else scopes[-1])
        elif found["close"]:
            if len(blocks) > 1:
                blocks.pop()
                scopes.pop()
        elif found["id"]:
            seen["id", scopes[-1], found["id"]] += 1
        elif found["member"]:
            seen["member", blocks[-1], found["member"]] += 1
        else:
            seen["bound", blocks[-1], found["bound"]] += 1
    return {(kind, name) for (kind, _, name), count in seen.items() if count > 1}


def repeats(path: str, merged: bytes, ours: bytes, theirs: bytes | None) -> list[str]:
    """Names `merged` declares twice in one place although neither side did."""
    if not path.endswith(".qml"):
        return []
    return sorted({name for _, name in _twice(merged) - _twice(ours) - _twice(theirs or b"")})
