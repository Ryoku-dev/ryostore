"""Ryoku's service bridges offer every member of upstream's service that the payload calls."""
import json
import re
import subprocess
import unittest
from pathlib import Path

ITEM = Path(__file__).resolve().parents[1]
QML = ITEM / "qml"
SERVICES = QML / "inir/services"
LIST = Path(__file__).with_name("bridges_upstream.json")
CLONE = Path.home() / ".cache/inir-port/iNiR"


def mask(text, strings=True):
    """Blank comments (and string and regex bodies) so braces and names can be read."""
    out, i, last = list(text), 0, "("
    while i < len(text):
        c, pair = text[i], text[i:i + 2]
        if pair == "//":
            end = text.find("\n", i)
            end = len(text) if end < 0 else end
        elif pair == "/*":
            end = text.find("*/", i + 2)
            end = len(text) if end < 0 else end + 2
        elif c in "\"'`" or (c == "/" and last in "(,=:[!&|?{};+"):
            end, inside = i + 1, False
            while end < len(text) and (text[end] != c or inside) and (c == "`" or text[end] != "\n"):
                if text[end] == "\\":
                    end += 1
                elif c == "/" and text[end] in "[]":
                    inside = text[end] == "["
                end += 1
            end += 1
            if strings:
                out[i + 1:end - 1] = "".join(x if x == "\n" else " " for x in text[i + 1:end - 1])
            last, i = "a", end
            continue
        else:
            if not c.isspace():
                last = c
            i += 1
            continue
        out[i:end] = "".join(x if x == "\n" else " " for x in text[i:end])
        i = end
    return "".join(out)


def parameters(source):
    return len([p for p in source.split(",") if p.strip()])


def members(text):
    """name -> [kind, parameter count] of the root object, plus `target.function` for its IPC handlers."""
    clean, plain = mask(text), mask(text, strings=False)
    found, depth, ipc, position = {}, 0, None, 0
    declaration = re.compile(
        r"(?P<brace>[{}])"
        r"|\bIpcHandler\s*(?=\{)(?P<ipc>)"
        r"|\b(?:(?:readonly|default|required)\s+)*property\s+(?:alias\s+|list<[\w.]+>\s+|[\w.]+\s+)(?P<property>\w+)"
        r"|\b(?P<kind>function|signal)\s+(?P<name>\w+)\s*(?:\((?P<params>[^()]*(?:\([^()]*\))?[^()]*)\))?"
        r"|\benum\s+(?P<enum>\w+)")
    for match in declaration.finditer(clean):
        if match["brace"]:
            depth += 1 if match["brace"] == "{" else -1
            if ipc is not None and depth < ipc[0]:
                ipc = None
        elif match["ipc"] is not None:
            target = re.compile(r"\btarget\s*:\s*\"([^\"]+)\"").search(plain, match.end())
            ipc = (depth + 1, target[1] if target else "")
        elif ipc is not None:
            if depth == ipc[0] and match["kind"] == "function":
                found[f"{ipc[1]}.{match['name']}"] = ["ipc", parameters(match["params"] or "")]
        elif depth == 1:
            if match["property"]:
                found[match["property"]] = ["property", 0]
            elif match["kind"]:
                found[match["name"]] = [match["kind"], parameters(match["params"] or "")]
            else:
                found[match["enum"]] = ["enum", 0]
    return found


def payload():
    return {path: mask(path.read_text(errors="replace"), strings=False)
            for path in sorted(QML.rglob("*")) if path.suffix in (".qml", ".js")}


def used(service, offered, sources):
    """The members of `offered` that any other file of the payload reaches."""
    names = set()
    own = SERVICES / f"{service}.qml"
    for path, text in sources.items():
        if path == own:
            continue
        if service in text:
            aliases = [service] + re.findall(
                rf"\b(?:const|let|var|property\s+var)\s+(\w+)\s*[=:]\s*{service}\b(?![.\w?(])", text)
            for alias in aliases:
                names.update(re.findall(rf"(?<![\w.]){alias}\??\.(\w+)", text))
                names.update(re.findall(rf"\b{service}\??\.(\w+)", text))
            for block in re.finditer(rf"\btarget\s*:[^\n;{{}}]*\b{service}\b[^\n;{{}}]*", text):
                end, depth = block.end(), 1
                while end < len(text) and depth:
                    depth += {"{": 1, "}": -1}.get(text[end], 0)
                    end += 1
                for handler in re.findall(r"(?:function\s+|^\s*)on([A-Z_]\w*)\s*[(:]", text[block.end():end], re.M):
                    name = handler[0].lower() + handler[1:]
                    names.add(name[:-7] if name.endswith("Changed") and name[:-7] in offered else name)
        for name, (kind, _) in offered.items():
            if kind == "ipc":
                target, function = name.split(".", 1)
                if re.search(rf"[\s\"'`]{re.escape(target)}[\"']?\s*,?\s*[\"']?{function}\b[\"'`]", text):
                    names.add(name)
    return names & set(offered)


def upstream():
    """Upstream's offer per bridge: from the clone at the pinned revision, else the list beside this test."""
    record = json.loads((ITEM / "data/upstream/integration.json").read_text())
    revision = next(row["revision"] for row in record["upstreams"] if row["repo"] == "snowarch/iNiR")
    kept = json.loads(LIST.read_text()) if LIST.exists() else {}
    bridges = sorted(Path(row["target"]).stem for row in record["adapters"]
                     if re.fullmatch(r"qml/inir/services/\w+\.qml", row["target"]))
    # The bot renames the IPC targets Ryoku already uses.
    renames = dict(rule[4:].split("->") for rule in record["transform"] if rule.startswith("ipc:"))
    fresh = {}
    for service in bridges:
        try:
            shown = subprocess.run(["git", "-C", str(CLONE), "show", f"{revision}:services/{service}.qml"],
                                   capture_output=True, text=True)
        except OSError:
            return kept
        if shown.returncode == 0:
            text = shown.stdout
            for old, new in renames.items():
                text = text.replace(f'target: "{old}"', f'target: "{new}"')
            fresh[service] = members(text)
    if not fresh:
        return kept
    if fresh != kept:
        LIST.write_text(json.dumps(fresh, indent=1, sort_keys=True) + "\n")
    return fresh


class Bridges(unittest.TestCase):
    def test_bridges_offer_what_the_payload_calls(self):
        offer, sources = upstream(), payload()
        self.assertGreater(len(offer), 10)
        faults = []
        for service, offered in sorted(offer.items()):
            path = SERVICES / f"{service}.qml"
            have = members(path.read_text())
            for name in sorted(used(service, offered, sources)):
                kind, count = offered[name]
                if name not in have:
                    faults.append(f"{service}.{name}: missing ({kind})")
                elif kind in ("function", "signal", "ipc") and have[name] != [kind, count]:
                    faults.append(f"{service}.{name}: {have[name]} where upstream has {[kind, count]}")
        self.assertEqual(faults, [], "\n" + "\n".join(faults))

    def test_services_say_shima_and_call_renamed_targets(self):
        record = json.loads((ITEM / "data/upstream/integration.json").read_text())
        renamed = [rule[4:].split("->")[0] for rule in record["transform"] if rule.startswith("ipc:")]
        literal = re.compile(r"([\"'`])(?:(?!\1).)*iNiR(?:(?!\1).)*\1")
        # The picker's iNiR folder really is iNiR's: the maker's address, the folder's name and the failure
        # message credit them. Only these words are let through, never the rest of the file.
        credits = {"Wallpapers.qml": ("raw.githubusercontent.com/snowarch/iNiR/",
                                      'path: root.makerDir, label: "iNiR"',
                                      "iNiR's wallpapers could not be fetched.")}

        def shown(name, line):
            for words in credits.get(name, ()):
                line = line.replace(words, "")
            # A translated sentence keeps upstream's key and renames what comes out; user agents name the code's author.
            return bool(literal.search(line)) and not ('replace(/iNiR/g, "Shima")' in line or "root._does(" in line
                                                       or "UserAgent" in line)

        self.assertTrue(shown("Wallpapers.qml", 'title: "iNiR wallpapers"'))
        self.assertTrue(shown("Wallpapers.qml", 'label: "iNiR", url: "raw.githubusercontent.com/snowarch/iNiR/x"'))
        self.assertTrue(shown("Audio.qml", 'path: root.makerDir, label: "iNiR"'))
        faults = []
        for path in sorted(SERVICES.rglob("*.qml")):
            for number, line in enumerate(mask(path.read_text(), strings=False).splitlines(), 1):
                where = f"{path.relative_to(SERVICES)}:{number}: {line.strip()[:90]}"
                if shown(path.name, line) or any(re.search(rf'ipc\(\s*"{name}"', line) for name in renamed):
                    faults.append(where)
        self.assertEqual(faults, [], "\n" + "\n".join(faults))

    def test_the_reader_sees_members_and_callers(self):
        offered = members('Singleton {\n // property int no\n property string a: "{"\n function f(x: int, y) {}\n'
                          ' signal s(v: var)\n IpcHandler { target: "t"\n function g(): void {} }\n}')
        self.assertEqual(offered, {"a": ["property", 0], "f": ["function", 2], "s": ["signal", 1], "t.g": ["ipc", 0]})
        sources = {Path("x.qml"): 'const n = Svc; n?.f(1, 2)\n Connections { target: Svc\n function onS(v) {} }\n'
                                  'Quickshell.execDetached(["inir", "t", "g"])'}
        self.assertEqual(used("Svc", offered, sources), {"f", "s", "t.g"})


if __name__ == "__main__":
    unittest.main()
