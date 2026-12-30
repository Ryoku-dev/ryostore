"""Static rewrites applied to upstream bytes before they are compared or merged with the port.

- `imports:qs->inir` renames a module prefix (`import qs.a` becomes `import inir.a`). In a file named `qmldir` it
  also renames the module on the `module`, `import`, `optional import` and `depends` lines; no other rule does.
- `imports:qs->relative:qml` turns `import qs.a.b` into the quoted directory import of `qml/a/b`, relative to the target file.
- `imports:QtQuick@6.11` adds a version to a bare `import QtQuick`.
- `imports:drop-same-folder-qml` removes lines such as `import "./Card.qml"` or `import "Card.qml"`: a quoted
  import of one `.qml` file in the same folder, without `as`. Same-folder types resolve implicitly, and such an
  import fails under Ryoku's file:// load.
- `imports:root-uri->inir:qml/inir` turns upstream's shell-root import (`import "root:"`, `import
  "root:services"`, `import "root:a/b.js" as B`) into the payload's own module or a relative file import, since
  upstream's root folder is a subfolder of the item here.
- `words:iNiR->Shima` replaces a whole word in what a person reads: string literals of `.qml` and `.js`, and `.json` lines.
  Paths, ids and longer names keep it, and so does a string that names the author (`snowarch`), which is the credit,
  or asks to support the project: the money goes to its author.
- `names:Quickshell.shellPath->Host.shellPath@inir.host` replaces a whole name (single or dotted) in `.qml` files,
  never inside a string, comment or regex literal and never as part of a longer name. Where it replaced something
  it adds `import inir.host` after the last import line, unless the module is imported already.
- `ipc:hub->shimaHub` renames `target: "hub"` written directly inside an `IpcHandler` object; qualified names and
  wrapper types ending in `IpcHandler` count, the target of any other object does not.

Rules run in order on `.qml`, `.js` and `.mjs` files. Nothing upstream is executed.
"""
from __future__ import annotations

import posixpath
import re

from ..parts import _lex
from .model import TRANSFORM


TEXT = (".qml", ".js", ".mjs")
IMPORT = r"(?m)^([ \t]*\.?import[ \t]+){module}((?:\.[A-Za-z_][A-Za-z0-9_]*)*)(?=[ \t;]|$)"
QMLDIR = r"(?m)^([ \t]*(?:module|optional[ \t]+import|import|depends)[ \t]+){module}((?:\.[A-Za-z_][A-Za-z0-9_]*)*)(?=[ \t;]|$)"
BARE = r"(?m)^([ \t]*import[ \t]+{module})(?=[ \t]*(?:as\b|;|$))"
SAME_FOLDER_QML = re.compile(r"""(?m)^[ \t]*import[ \t]+(["'])(?:\./)?[A-Za-z0-9_.-]+\.qml\1[ \t]*;?[ \t]*(?://[^\n]*)?(?:\r?\n|$)""")
HANDLER = re.compile(r"\b\w*IpcHandler\s*\{")


def _blank(out: list, start: int, end: int) -> None:
    for k in range(start, min(end, len(out))):
        if out[k] != "\n":
            out[k] = " "


def _skip_string(out: list, i: int) -> int:
    """Blank the quoted string at i. A `"` or `'` string never crosses a line end unless a backslash carries it."""
    quote, j = out[i], i + 1
    while j < len(out) and out[j] != quote:
        if out[j] == "\n":
            break
        j += 2 if out[j] == "\\" else 1
    _blank(out, i, j + 1)
    return j + 1


def _skip_regex(out: list, i: int) -> int:
    """Blank the regex literal whose `/` is at i; a slash that opens none (no closing `/` on the line) is left."""
    j, n, class_open = i + 1, len(out), False
    while j < n:
        c = out[j]
        if c == "\\":
            j += 2
        elif c == "[":
            class_open = True
            j += 1
        elif c == "]":
            class_open = False
            j += 1
        elif c == "/" and not class_open:
            _blank(out, i, j + 1)
            return j + 1
        elif c == "\n":
            return i + 1
        else:
            j += 1
    return i + 1


def _skip_code(out: list, i: int, stop_at_brace: bool = False) -> int:
    """Blank strings, comments, regex literals and templates in code; with stop_at_brace, stop after the
    `}` closing a `${...}`. A slash is a regex only where a value can start, judged by the last code token."""
    depth, n, prev = 0, len(out), None
    while i < n:
        c = out[i]
        if c.isspace():
            i += 1
            continue
        if out[i:i + 2] == ["/", "/"]:
            j = i
            while j < n and out[j] != "\n":
                j += 1
            _blank(out, i, j)
            i = j
        elif out[i:i + 2] == ["/", "*"]:
            j = i
            while j + 1 < n and out[j:j + 2] != ["*", "/"]:
                j += 1
            _blank(out, i, j + 2)
            i = j + 2
        elif c == "/" and (prev is None or prev in "(,=:[!&|?;{}+-*%^~<>"):
            i, prev = _skip_regex(out, i), "/"
        elif c in "\"'":
            i, prev = _skip_string(out, i), c
        elif c == "`":
            i, prev = _skip_template(out, i), c
        elif c == "{":
            depth, i, prev = depth + 1, i + 1, c
        elif c == "}":
            if stop_at_brace and depth == 0:
                return i + 1
            depth, i, prev = depth - 1, i + 1, c
        else:
            i, prev = i + 1, c
    return i


def _skip_template(out: list, i: int) -> int:
    """Blank the literal parts of the template whose backtick is at i; a `${...}` part stays code."""
    chunk = j = i + 1
    while j < len(out) and out[j] != "`":
        if out[j] == "\\":
            j += 2
        elif out[j:j + 2] == ["$", "{"]:
            _blank(out, chunk, j)
            j = chunk = _skip_code(out, j + 2, True)
        else:
            j += 1
    _blank(out, chunk, j + 1)
    return j + 1


def _mask(text: str) -> str:
    """A copy with string and comment bodies blanked to spaces; newlines keep their line and the `${...}` of a
    template literal stays code, so only real code is left to match."""
    out = list(text)
    _skip_code(out, 0)
    return "".join(out)


_mask_slot: list = [None, None]


def _masked(text: str) -> str:
    """`_mask` with a one-slot cache keyed by object identity: the rules of one apply() run mask the same
    text object more than once, and masking is the expensive part of a rewrite."""
    if _mask_slot[0] is not text:
        _mask_slot[0] = text
        _mask_slot[1] = _mask(text)
    return _mask_slot[1]


def _add_import(text: str, module: str) -> str:
    masked = _masked(text)
    if re.search(rf"(?m)^[ \t]*\.?import[ \t]+{re.escape(module)}(?![\w.])[ \t]*(?:as[ \t]+\w+[ \t]*)?;?[ \t]*(?://[^\r\n]*)?\r?$", masked):
        return text
    nl = "\r\n" if "\r\n" in text else "\n"
    anchor = None
    for shape in (r"(?m)^[ \t]*\.?import[ \t].*", r"(?m)^[ \t]*pragma[ \t].*"):
        for m in re.finditer(shape, masked):
            anchor = m.end()
        if anchor is not None:
            break
    if anchor is None:
        return f"import {module}{nl}{text}"
    if masked[anchor - 1:anchor] == "\r":
        anchor -= 1
    return f"{text[:anchor]}{nl}import {module}{text[anchor:]}"


def _names(text: str, target: str, source: str, name: str, module: str) -> str:
    if not target.endswith(".qml") or source not in text:
        return text
    hits = list(re.compile(rf"(?<![\w$.]){re.escape(source)}(?![\w$])").finditer(_masked(text)))
    if not hits:
        return text
    parts, last = [], 0
    for m in hits:
        parts.append(text[last:m.start()])
        parts.append(name)
        last = m.end()
    parts.append(text[last:])
    return _add_import("".join(parts), module)


def _ipc(text: str, source: str, name: str) -> str:
    if f'"{source}"' not in text and f"'{source}'" not in text:
        return text
    masked = _masked(text)
    value = re.compile(rf"""(?<![\w$.])target\s*:\s*(["']){re.escape(source)}\1""")
    parts, last = [], 0
    for decl in HANDLER.finditer(masked):
        brace, depth, i = decl.end() - 1, 0, decl.end() - 1
        while i < len(masked):
            if masked[i] == "{":
                depth += 1
            elif masked[i] == "}":
                depth -= 1
                if depth == 0:
                    break
            i += 1
        region = masked[brace:i + 1]
        for m in value.finditer(text[brace:i + 1]):
            if region.count("{", 0, m.start()) - region.count("}", 0, m.start()) != 1:
                continue
            start = brace + m.end(1)
            parts.append(text[last:start])
            parts.append(name)
            last = start + len(source)
    if last == 0:
        return text
    parts.append(text[last:])
    return "".join(parts)


ROOT_URI = re.compile(r"""(?m)^([ \t]*\.?import[ \t]+)(["'])root:([^"']*)\2(.*?);?[ \t]*$""")


def _root_uri(text: str, target: str, module: str, folder: str) -> str:
    """Rewrite upstream's `import "root:<tail>"`. Upstream's root is the <folder> here, so a folder names the
    module under <module> and a `.js` file names a path relative to the importing file."""
    def relative(match: re.Match) -> str:
        lead, _, tail, rest = match.groups()
        path = posixpath.normpath(posixpath.join(folder, tail))
        if not path.endswith((".js", ".mjs")) and not target.endswith((".js", ".mjs")):
            return f"{lead}{'.'.join([module] + [p for p in tail.split('/') if p and p != '.'])}{rest}"
        link = posixpath.relpath(path, posixpath.dirname(target) or ".")
        if not link.startswith(("../", "./")):
            link = "./" + link
        return f'{lead}"{link}"{rest}'

    return ROOT_URI.sub(relative, text)


def _words(text: str, target: str, word: str, name: str) -> str:
    if word not in text:
        return text
    # ASCII, for Korean and Japanese glue endings to the name; "an iNiR theme" becomes "a Shima theme".
    shown = re.compile(rf"(?:(?<![\w-])([Aa])n )?(?<![\w./@]){word}(?![\w/])", re.ASCII)
    new = lambda m: (f"{m[1]}{'n' if name[0] in 'AEIOUaeiou' else ''} " if m[1] else "") + name
    credit = re.compile(rf"snowarch|\bSupport {word}\b|\bsponsoring\b")
    change = lambda part: part if credit.search(part) else shown.sub(new, part)
    if target.endswith(".json"):
        # A record at a time: a generated index keeps all of them on one line.
        return "".join(change(record) for record in re.split(r"(\n|(?<=\}),(?=\{))", text))
    parts, last = [], 0
    for start, end, _ in _lex(text)[1]:
        parts += text[last:start], change(text[start:end])
        last = end
    return "".join(parts) + text[last:]


def _rewrite(text: str, rule: str, target: str) -> str:
    *_, word, shown = TRANSFORM.fullmatch(rule).groups()
    if word:
        return _words(text, target, word, shown)
    if target.endswith(".json"):
        return text
    rootmod, rootdir, drop, source, module, root, version, dotted, name, host, ipc_target, ipc_name = TRANSFORM.fullmatch(rule).groups()[:-2]
    if posixpath.basename(target) == "qmldir":
        # Only an `imports:A->B` rename touches a qmldir, and only its module lines, never its type listings.
        return re.sub(QMLDIR.format(module=re.escape(source)), lambda m: m[1] + module + m[2], text) if module else text
    if rootmod:
        return _root_uri(text, target, rootmod, rootdir)
    if drop:
        return SAME_FOLDER_QML.sub("", text)
    if dotted:
        return _names(text, target, dotted, name, host)
    if ipc_target:
        return _ipc(text, ipc_target, ipc_name)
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
    if data is None or not transforms or not (target.endswith((*TEXT, ".json")) or posixpath.basename(target) == "qmldir") or b"\0" in data:
        return data
    try:
        text = data.decode()
    except UnicodeDecodeError:
        return data
    for rule in transforms:
        text = rule(text, target) if callable(rule) else _rewrite(text, rule, target)
    return text.encode()
