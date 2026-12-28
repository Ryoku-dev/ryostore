"""Every type name a payload .qml uses, and whether the file can see it."""
import re
from pathlib import Path

QML = Path(__file__).resolve().parents[1] / "qml"
INIR = QML / "inir"
TOKEN = re.compile(r'//[^\n]*|/\*.*?\*/|"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'|`(?:\\.|[^`\\])*`'
                   r'|(?<=[=(,:?&|!])[ \t]*/(?![/*])(?:\\.|\[(?:\\.|[^\]\n])*\]|[^/\\\n])+/', re.S)
IMPORT = re.compile(r'^\s*import\s+("[^"]+"|[\w.]+)(?:[ \t]+[\d.]+)?(?:[ \t]+as[ \t]+(\w+))?', re.M)


def bare(source):
    return TOKEN.sub(lambda m: '""' if m[0][0] in "\"'`" else " ", source)


def defined(folder):
    """The names a folder offers: its .qml files and what its qmldir lists."""
    names = {p.stem for p in folder.glob("*.qml") if p.stem[0].isupper()}
    listing = folder / "qmldir"
    if listing.is_file():
        for line in listing.read_text().splitlines():
            words = line.split()
            if words and words[0] == "singleton":
                words = words[1:]
            if len(words) >= 2 and words[0][0].isupper() and (folder / words[-1]).is_file():
                names.add(words[0])
    return names


def used(code):
    """Object types, property and signal types, casts and the heads of `Name.member`."""
    names = set()
    for pattern in (r'(?<![\w.])(?<!enum )((?:[A-Z]\w*\.)?[A-Z]\w*)\s*\{',
                    r'(?<![\w.])((?:[A-Z]\w*\.)?[A-Z]\w*)\s+on\s+[\w.]+\s*\{',
                    r'\bproperty\s+(?:list<)?((?:[A-Z]\w*\.)?[A-Z]\w*)\b',
                    r'(?<![\w.])([A-Z]\w*)\.[a-zA-Z_]'):
        names.update(re.findall(pattern, code))
    return names


def unresolved():
    """{(file, name)} for every name neither the payload nor a JavaScript import gives the file."""
    modules = {"inir": INIR}
    for folder in [d for d in INIR.rglob("*") if d.is_dir()]:
        modules["inir." + ".".join(folder.relative_to(INIR).parts)] = folder
    cache = {}
    offers = lambda folder: cache.setdefault(folder, defined(folder))
    missing = set()
    for path in sorted(QML.rglob("*.qml")):
        source = path.read_text(errors="replace")
        code = bare(source)
        visible = set(offers(path.parent))
        aliases = {}
        for target, alias in IMPORT.findall(re.sub(r'/\*.*?\*/', '', source, flags=re.S)):
            folder = None
            if target.startswith('"'):
                local = (path.parent / target.strip('"')).resolve()
                if local.suffix == ".js":
                    aliases[alias] = None
                    continue
                folder = local
            elif target == "inir" or target.startswith("inir."):
                folder = modules.get(target)
                if folder is None:
                    missing.add((path.relative_to(QML).as_posix(), "import " + target))
                    continue
            if alias:
                aliases[alias] = offers(folder) if folder else None
            elif folder:
                visible |= offers(folder)
        visible |= set(re.findall(r'\bcomponent\s+(\w+)\s*:', code)) | set(re.findall(r'\benum\s+(\w+)', code))
        for name in used(code):
            head, _, tail = name.partition(".")
            if head in aliases:
                # An alias of a module outside the payload answers for its own names.
                if tail and aliases[head] is not None and tail not in aliases[head]:
                    missing.add((path.relative_to(QML).as_posix(), name))
                continue
            if head not in visible:
                missing.add((path.relative_to(QML).as_posix(), head))
    return missing


# The product word in prose: capitalised, not part of an identifier, path or module name.
BRAND = re.compile(r'(?<![\w./:-])(iNiR|iRiS|Inir|Iris|INIR|IRIS)(?![\w./:(_-])')
STRING = re.compile(r'//[^\n]*|/\*.*?\*/|("(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'|`(?:\\.|[^`\\])*`)', re.S)


def literals(source):
    """(line, start, end, text) of every string literal, comments skipped."""
    for found in STRING.finditer(source):
        if found[1]:
            yield source.count("\n", 0, found.start()) + 1, found.start(), found.end(), found[1][1:-1]
