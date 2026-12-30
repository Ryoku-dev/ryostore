"""A part that names a file by a fixed path but does not hold it gets that exact file in `[shell] shared`."""
from __future__ import annotations

import json
import re
import tomllib


_LOAD = re.compile(r"""^subshells/(?P<item>[^/]+)/(?P<file>.+?):\d+: (?P<q>['"])(?P<text>.*)(?P=q) may load one of (?P<path>[^ ,]+), which part """)
# A plain string, or a fixed folder in front of one. Anything else is built from variables.
_LITERAL = re.compile(r"(?:\$\{(?:Directories|root)\.\w+\}/[\w./-]+|/[\w.-]+/[\w./-]+|[\w.-][\w./-]*)")


# a new script is somebody's to read before every part carries it (one of them clones and runs a repository)
_DATA = (".png", ".jpg", ".jpeg", ".webp", ".gif", ".svg", ".wav", ".ogg", ".mp3", ".ttf", ".otf", ".json", ".txt")


def literal_loads(problems: str, item: str, shipped=lambda path: False) -> dict[str, str]:
    """Each file a check says a fixed path reaches and a part lacks -> the file that names it."""
    found = {}
    for line in problems.splitlines():
        match = _LOAD.match(line)
        # QML and JavaScript would drag everything they load into every part
        if (match and match["item"] == item and _LITERAL.fullmatch(match["text"]) and not match["path"].endswith((".qml", ".js", ".mjs"))
                and (match["path"].endswith(_DATA) or shipped(match["path"]))):
            found.setdefault(match["path"], match["file"])
    return found


def declare(metadata: str, paths: list[str]) -> str:
    """item.toml with `paths` added to `[shell] shared`, leaving every other line as it was."""
    shared = tomllib.loads(metadata).get("shell", {}).get("shared", [])
    line = "shared = " + json.dumps(shared + [p for p in paths if p not in shared])
    table = re.search(r"(?ms)^\[shell\]\n(?:(?!^\[).)*", metadata)
    if not table:
        return metadata
    body, count = re.subn(r"(?ms)^shared\s*=\s*\[.*?\]", lambda m: line, table[0], count=1)
    if not count:
        body = table[0].replace("\n", "\n" + line + "\n", 1)
    return metadata[:table.start()] + body + metadata[table.end():]
