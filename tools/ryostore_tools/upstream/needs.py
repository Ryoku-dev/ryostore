"""What an update asks of the computer that the port did not use before and a fresh Ryoku does not have.

A missing QML module takes a whole component down and a missing program fails quietly, so a reviewer must read about
both first. Read statically, so it is a lead to follow and not proof: a name a script computes is not seen."""
from __future__ import annotations

import ast
from pathlib import Path
import re
import sys

from ..imports import _COMMENTS, js_import, qml_header, qmldir_import, reserved
from ..platform import PLATFORM_MODULES, SHIPPED_PROGRAMS, SHIPPED_PYTHON


# The store's own check reports every direct compositor call.
COMPOSITORS = {"hyprctl", "niri"}
MODULE, PROGRAM, PYTHON, SERVICE = "QML module", "program", "Python package", "service"
CONFIGURATION = "Quickshell configuration"
# The configurations a Ryoku install has: the folders with a shell.qml under ~/.config/quickshell.
RYOKU_CONFIGS = frozenset({"hub", "keys-hint", "reload-cover", "ryopin", "ryoshot", "shell", "welcome"})
# `qs -c name` in a command line, and the same as a list, `["qs", "-c", "name"]`. A computed name is not seen.
_QS_LINE = re.compile(r"""(?<![\w.-])(?:qs|quickshell)(?:[ \t]+-[abd-z]+)*[ \t]+(?:-[a-z]*c|--config)(?:[ \t]+|=)\\?["']?([A-Za-z][\w-]*)(?![\w$-])""")
_QS_LIST = re.compile(r"""["'](?:qs|quickshell)["']\s*,\s*(?:["']-[abd-z]+["']\s*,\s*)*["'](?:-[a-z]*c|--config)["']\s*,\s*["']([A-Za-z][\w-]*)["']""")
_QUOTED = r""""(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*'|`(?:[^`\\]|\\.)*`"""
_NAME = r"[a-z0-9][\w.+-]*\w\+*"
_RUN = re.compile(r"(?:\bcommand\s*[:=]|\bexecDetached\(|\.exec\()([^\n]*(?:\n[^\n;{}]*){0,2})")
_FIRST = re.compile(rf"(?:^|[?:]|\|\|)\s*\[\s*[\"'](?:/usr/bin/|/bin/)?({_NAME})[\"']")
_HEAD = re.compile(r"(?:^|[?:]|\|\|)\s*\[\s*(?:\w+\.)*(\w+)\s*[,\]]")
_DECLARED = re.compile(r"\bproperty\s+(?:string|var)\s+(\w+)\s*:\s*([^\n]+)")
_SCRIPT = re.compile(rf"[\"'](?:/bin/|/usr/bin/)?(?:ba|da|z|fi)?sh[\"']\s*,\s*[\"']-\w*c[\"']\s*,\s*({_QUOTED})")
_PROBE = re.compile(rf"\b(?:command -v|which|type -P)\s+[\"']?({_NAME})(?![\w.+-]*[$/{{])")
_PYTHON_RUN = re.compile(rf"\bsubprocess\.(?:run|Popen|call|check_call|check_output)\(\s*\[\s*[\"'](?:/usr/bin/|/bin/)?({_NAME})[\"']")
_PYTHON_PROBE = re.compile(rf"\bwhich\(\s*[\"']({_NAME})[\"']")
_WORD = re.compile(r"[\"'`]([a-z][a-z0-9_-]{2,})[\"'`]")
_TALK = re.compile(r"(?i)\b(?:needs|requires?|install|run)\s+[`'\"]?([a-z][a-z0-9_-]{2,})|\b([a-z][a-z0-9_-]{2,})[`'\"]?\s+(?:is(?:n't| not)|was not|not)\s+(?:installed|found|available|on the)|\b([a-z][a-z0-9_-]{2,}) from the PATH")
_UNIT = re.compile(r"\bsystemctl[\"',\s]+(?:-[\w=-]+[\"',\s]+)*(?:start|restart|enable|is-active|is-enabled|try-restart|reload)[\"',\s]+(?:-[\w=-]+[\"',\s]+)*([a-zA-Z][\w@.-]+)")
_BUS = re.compile(r"\b(?:busctl|gdbus|dbus-send|qdbus6?)\b[^\n]*?\b((?:org|com|net|io)\.[\w-]+(?:\.[\w-]+)+)")
_HEREDOC = re.compile(r"<<-?\s*[\"']?(\w+)[\"']?[^\n]*\n.*?^\s*\1\s*$", re.DOTALL | re.MULTILINE)
_ARRAY = re.compile(r"\b\w+\+?=\([^()]*\)|\(\([^()]*(?:\([^()]*\)[^()]*)*\)\)")
_LABEL = re.compile(r"(?m)^\s*\(?[^\s()|;&<>]+(?:\s*\|\s*[^\s()|;&<>]+)*\)")
_QUOTES = re.compile(r"""'[^']*'|"(?:[^"\\]|\\.)*"|(?:(?<=\s)|(?<=^))#[^\n]*""", re.MULTILINE)
_FUNCTION = re.compile(r"(?m)^\s*(?:function\s+)?([\w.-]+)\s*\(\)|^\s*function\s+([\w.-]+)")
_COMMAND = re.compile(rf"(?:^|[|&;({{`]|\b(?:then|do|else|if|elif|while|until|exec|sudo|nohup|setsid|env|time)\s)[ \t]*(?:!\s+)?(?:\w+=[^\s(]*[ \t]+)*(?:/usr/bin/|/bin/)?({_NAME})(?=[ \t\n;|&)]|$)(?!\s*\)|=)", re.MULTILINE)
_SHELL = frozenset("""alias bg bind break builtin caller case cd command compgen complete continue coproc declare dirs disown do done echo elif else
 enable esac eval exec exit export false fg fi for function getopts hash help history if in jobs kill let local logout mapfile popd printf pushd
 pwd read readarray readonly return select set shift shopt source test then time times trap true type typeset ulimit umask unalias unset until
 wait while sudo nohup setsid env""".split())


def _bare(match: re.Match) -> str:
    """Quoted text keeps only the commands substituted inside it; a comment keeps nothing."""
    text = match[0]
    return '"" ' + " ".join(re.findall(r"\$\([^()]*\)", text)) if text[0] == '"' else "''" if text[0] == "'" else ""


def shell_programs(script: str) -> set[str]:
    """Names in command position."""
    text = _QUOTES.sub(_bare, _HEREDOC.sub("\n", script.replace("\\\n", " ")))
    text = _LABEL.sub("", _ARRAY.sub("", re.sub(r"\[\[.*?\]\]", "true", text)))
    own = {name for pair in _FUNCTION.findall(text) for name in pair if name}
    return {name for name in _PROBE.findall(text) + _COMMAND.findall(text) if name not in own | _SHELL and not name.isdigit()}


def spoken_programs(texts: dict[str, str], seen: set[str]) -> dict[str, list[str]]:
    """Programs a file only keeps as a word, `"gcalcli"` in one place and "run gcalcli init" in another -> their files."""
    words: dict[str, list[str]] = {}
    for path, text in texts.items():
        for word in set(_WORD.findall(text)) - seen:
            words.setdefault(word, []).append(path)
    spoken = {word.lower() for text in texts.values() for groups in _TALK.findall(text) for word in groups}
    return {word: paths for word, paths in words.items() if word in spoken}


def kept_programs(texts: dict[str, str]) -> dict[str, list[str]]:
    """Programs a command starts through a property, `[Directories.tool, "x"]`, by the name the property holds."""
    held: dict[str, set[str]] = {}
    for text in texts.values():
        for name, value in _DECLARED.findall(text):
            words = [quoted[1:-1] for quoted in re.findall(_QUOTED, value)]
            words = [word.rsplit("/", 1)[1] for word in words if "/" in word] or (words if len(words) == 1 else [])
            held.setdefault(name, set()).update(word for word in words if re.fullmatch(_NAME, word) and "." not in word)
    found: dict[str, list[str]] = {}
    for path, text in texts.items():
        for head in {head for run in _RUN.findall(text) for head in _HEAD.findall(run)}:
            for program in held.get(head, ()):
                found.setdefault(program, []).append(path)
    return found


def _python_imports(text: str) -> set[str]:
    try:
        tree = ast.parse(text)
    except (SyntaxError, ValueError):
        return set()
    return {name.split(".")[0] for node in ast.walk(tree) for name in
            ([a.name for a in node.names] if isinstance(node, ast.Import) else [node.module or ""] if isinstance(node, ast.ImportFrom) and not node.level else []) if name}


def _started(text: str) -> set[str]:
    """The first word of each command the code starts itself. A list inside another list, as in
    `[..., ...(id ? ["uuid", id] : [])]`, is arguments."""
    return {found[1] for run in _RUN.findall(text) for found in _FIRST.finditer(run)
            if run[:found.start()].count("[") == run[:found.start()].count("]")}


def uses(path: str, text: str) -> set[tuple[str, str]]:
    """(kind, name) of everything outside the item that `text`, a file or a piece of one, asks for."""
    found: set[tuple[str, str]] = set()
    if path.endswith((".qml", ".js", ".mjs")):
        text = _COMMENTS.sub("", text)
    if path.endswith(".qml"):
        found |= {(MODULE, row.uri) for row in qml_header(text) if row.uri}
    elif path.endswith((".js", ".mjs")):
        found |= {(MODULE, row[1]) for line in text.splitlines() if (row := js_import(line)) and row[1]}
    elif path.endswith("/qmldir"):
        found |= {(MODULE, uri) for line in text.splitlines() if (uri := qmldir_import(line))}
    elif path.endswith(".py"):
        found |= {(PYTHON, name) for name in _python_imports(text)}
    script = path.endswith((".sh", ".bash")) or not path.endswith(".py") and bool(re.match(r"#!.*\b(?:ba|da|z)?sh\b", text))
    if script:
        found |= {(PROGRAM, name) for name in shell_programs(text)}
    elif path.endswith((".qml", ".js", ".mjs")):
        found |= {(PROGRAM, name) for name in _started(text)}
        for quoted in _SCRIPT.findall(text):
            found |= {(PROGRAM, name) for name in shell_programs(re.sub(r"\\(.)", lambda m: {"n": "\n", "t": " "}.get(m[1], m[1]), quoted[1:-1]))}
    elif path.endswith(".py"):
        found |= {(PROGRAM, name) for name in _PYTHON_PROBE.findall(text) + _PYTHON_RUN.findall(text)}
    if not path.endswith(".md"):
        code = re.sub(r"(?m)^[ \t]*#.*$", "", text) if script or path.endswith(".py") else text
        found |= {(CONFIGURATION, name) for name in _QS_LINE.findall(code) + _QS_LIST.findall(code) if name not in RYOKU_CONFIGS}
    if script or path.endswith((".qml", ".js", ".mjs", ".py")):
        found |= {(SERVICE, name) for name in _UNIT.findall(text) + _BUS.findall(text)}
    return found


def new_needs(item: Path, incoming: dict[str, list[str]], modules: list[str]) -> list[dict]:
    """The needs of `incoming`, port file -> its new text in one or more pieces, that are new and not Ryoku's."""
    wanted: dict[tuple[str, str], list[str]] = {}
    incoming = {path: pieces if path.endswith(".qml") else ["\n".join(pieces)] for path, pieces in incoming.items() if "/tests/" not in path}
    own = {module.replace("/", ".").split(".")[0] for module in modules}
    for path, pieces in sorted(incoming.items()):
        for need in {need for piece in pieces for need in uses(path, piece)}:
            wanted.setdefault(need, []).append(path)
    files = [p for p in item.rglob("*") if p.is_file() and not p.is_symlink() and p.stat().st_size < 1 << 20]
    here = {p.stem for p in files} | {p.name for p in files} | {Path(path).stem for path in incoming} | {Path(path).name for path in incoming}
    before = {p.relative_to(item).as_posix(): p.read_text(errors="replace") for p in files if "data/upstream" not in p.as_posix()}
    known = {need for path, text in before.items() for need in uses(path, text)}
    seen = {word for text in before.values() for word in _WORD.findall(text)}
    code = (".qml", ".js", ".mjs")
    old = {path: _COMMENTS.sub("", text) for path, text in before.items() if path.endswith(code)}
    texts = {path: _COMMENTS.sub("", "\n".join(pieces)) for path, pieces in incoming.items() if path.endswith(code)}
    known |= {(PROGRAM, name) for name in kept_programs(old)}
    kept = kept_programs(old | texts)
    # Only these are certainly programs. A word from a message or a script's own names may be anything.
    certain = set(kept).union(*map(_started, texts.values()), *(_PYTHON_RUN.findall("\n".join(p)) for path, p in incoming.items() if path.endswith(".py")))
    for word, paths in (kept | spoken_programs(texts, seen)).items():
        wanted.setdefault((PROGRAM, word), [path for path in paths if path in texts] or paths)
    rows = []
    for (kind, name), paths in sorted(wanted.items()):
        if (kind, name) in known or kind != CONFIGURATION and name in here:
            continue
        if kind == MODULE and (name in PLATFORM_MODULES or reserved(name) or name.split(".")[0] in own):
            continue
        if kind == PROGRAM and name in SHIPPED_PROGRAMS | COMPOSITORS or kind == PYTHON and (name in SHIPPED_PYTHON or name in sys.stdlib_module_names):
            continue
        rows.append({"kind": kind, "name": name, "files": paths} | ({"run": True} if kind == PROGRAM and name in certain else {}))
    return rows
