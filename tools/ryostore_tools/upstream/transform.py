"""Static rewrites applied to upstream bytes before they are compared or merged with the port.

- `imports:qs->inir` renames a module prefix (`import qs.a` becomes `import inir.a`).
- `imports:qs->relative:qml` turns `import qs.a.b` into the quoted directory import of `qml/a/b`, relative to the target file.
- `imports:QtQuick@6.11` adds a version to a bare `import QtQuick`.
- `imports:drop-same-folder-qml` removes lines such as `import "./Card.qml"` or `import "Card.qml"`: a quoted
  import of one `.qml` file in the same folder, without `as`. Same-folder types resolve implicitly, and such an
  import fails under Ryoku's file:// load.

Rules run in order on `.qml`, `.js` and `.mjs` files. Nothing upstream is executed.
"""
from __future__ import annotations

import posixpath
import re

from .model import TRANSFORM


TEXT = (".qml", ".js", ".mjs")
IMPORT = r"(?m)^([ \t]*\.?import[ \t]+){module}((?:\.[A-Za-z_][A-Za-z0-9_]*)*)(?=[ \t;]|$)"
BARE = r"(?m)^([ \t]*import[ \t]+{module})(?=[ \t]*(?:as\b|;|$))"
SAME_FOLDER_QML = re.compile(r"""(?m)^[ \t]*import[ \t]+(["'])(?:\./)?[A-Za-z0-9_.-]+\.qml\1[ \t]*;?[ \t]*(?://[^\n]*)?(?:\r?\n|$)""")


def _rewrite(text: str, rule: str, target: str) -> str:
    drop, source, module, root, version = TRANSFORM.fullmatch(rule).groups()
    if drop:
        return SAME_FOLDER_QML.sub("", text)
    if version:
        return re.sub(BARE.format(module=re.escape(source)), lambda m: m[1] + " " + version, text)
    pattern = IMPORT.format(module=re.escape(source))
    if module:
        return re.sub(pattern, lambda m: m[1] + module + m[2], text)

    def relative(match: re.Match) -> str:
        destination = posixpath.join(root, *[p for p in match[2].split(".") if p])
        path = posixpath.relpath(destination, posixpath.dirname(target) or ".")
        return f'{match[1]}"{path}"'

    return re.sub(pattern, relative, text)


def apply(transforms: list[str], target: str, data: bytes | None) -> bytes | None:
    if data is None or not transforms or not target.endswith(TEXT) or b"\0" in data:
        return data
    try:
        text = data.decode()
    except UnicodeDecodeError:
        return data
    for rule in transforms:
        text = _rewrite(text, rule, target)
    return text.encode()
