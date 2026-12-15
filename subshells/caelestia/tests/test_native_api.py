"""Fails when a carried upstream file uses something the port's adapters do not provide.

Upstream's shell leans on a native plugin (Caelestia.*) and on Quickshell.Hyprland; here
QML adapters under qml/port and qml/config answer for both. An update that starts using a
new type, member, config key or import would otherwise load as undefined, or not at all.
"""
import fnmatch
import json
import re
import sys
import unittest
from functools import lru_cache
from pathlib import Path

ITEM = Path(__file__).resolve().parents[1]
QML = ITEM / "qml"
sys.path.insert(0, str(ITEM.parents[1] / "tools"))

KEYWORDS = set("if else for while do switch case default return function var let const new typeof in of break continue "
               "try catch finally throw import property readonly required signal alias enum component pragma as on".split())

# What an adapter inherits from its Qt or Quickshell root type.
OBJECT = "objectName Component destroy toString parent".split()
ITEM_API = OBJECT + ("x y z width height implicitWidth implicitHeight opacity visible enabled scale rotation transform transformOrigin "
                     "anchors layer clip focus activeFocus activeFocusOnTab smooth antialiasing baselineOffset state states transitions "
                     "data children resources childrenRect left right top bottom horizontalCenter verticalCenter containmentMask "
                     "mapToItem mapFromItem mapToGlobal mapFromGlobal contains forceActiveFocus nextItemInFocusChain grabToImage "
                     "childAt palette").split()
BASES = {
    "QtObject": OBJECT, "Scope": OBJECT + ["reloadableId", "children"], "Singleton": OBJECT + ["reloadableId", "children"],
    "PersistentProperties": OBJECT + ["reloadableId", "loaded", "reloaded"], "Item": ITEM_API, "Rectangle": ITEM_API + "color radius border gradient".split(),
    "ShaderEffect": ITEM_API + "fragmentShader vertexShader blending mesh cullMode status log".split(),
    "ScriptModel": OBJECT + ["values", "objectProp"], "ListModel": OBJECT + "count get append insert remove move set setProperty clear".split(),
    "Shape": ITEM_API + "preferredRendererType asynchronous fillMode status containsMode rendererType boundingRect".split(),
}
# Types from Qt and Quickshell modules that carried files use. A new one here is a person's
# glance, not a fault: it may come from a module this port replaces.
EXTERNAL = set("""
AnchorAnimation AnchorChanges AnimatedImage Animation Array Behavior Binding BlobGroup BlobInvertedRect BlobRect
Bluetooth BluetoothDeviceState BusyIndicator ButtonGroup ClippingWrapperRectangle ColorAnimation Column ColumnLayout
Component Connections Date DayOfWeekRow DelegateChoice DelegateChooser DelegateModel DesktopEntries DoubleSpinBox Drag
Easing ElapsedTimer ExclusionMode FileView FileViewError Flickable FloatingWindow FocusScope Font FrameAnimation
Gradient GradientStop GridLayout GridView HoverHandler IconImage Image Instantiator Intersection IpcHandler Item
KeyNavigation Keys Layout LazyLoader LinearGradient ListView Loader Locale LoggingCategory Math Matrix4x4 MonthGrid
MouseArea Mpris MprisLoopState MultiEffect NotificationServer NotificationUrgency Number NumberAnimation Object
PanelWindow ParallelAnimation Path PathAngleArc PathArc PathAttribute PathCubic PathLine PathMove PathSvg PathView
PauseAnimation PerformanceDegradationReason PersistentProperties Pipewire PowerProfile PowerProfiles Process
ProgressBar PropertyAction PropertyAnimation PropertyChanges PwObjectTracker QsMenuOpener QsWindow Qt QtObject
Quickshell RadialGradient RadioButton Rectangle RectangularShadow Region Repeater Rotation RotationAnimation Row
RowLayout Scale Scope ScreencopyView ScriptAction ScriptModel ScrollBar SequentialAnimation ShaderEffect
ShaderEffectSource Shape ShapePath ShellScreen Singleton Slider SplitParser StackView State Status StdioCollector
Switch SystemClock SystemTray TabBar TabButton TapHandler Text TextField TextInput TextMetrics Timer ToolTip
TransformWatcher Transition Translate Variants WlrKeyboardFocus WlrLayer WlrLayershell WrapperMouseArea
""".split())


def strip(text):
    """Blank comments and string contents, keeping the code inside template `${}`."""
    out, i, n, modes = [], 0, len(text), []
    while i < n:
        c, two = text[i], text[i:i + 2]
        if modes and modes[-1] == "`":
            if c == "\\":
                i += 2
            elif c == "`":
                modes.pop(); out.append('"'); i += 1
            elif two == "${":
                modes.append("{"); out.append(" ("); i += 2
            else:
                out.append("\n" if c == "\n" else ""); i += 1
            continue
        if two == "//":
            i = text.find("\n", i) if "\n" in text[i:] else n
        elif two == "/*":
            end = text.index("*/", i) + 2
            out.append("\n" * text.count("\n", i, end)); i = end
        elif c == "`":
            modes.append("`"); out.append('"'); i += 1
        elif c in "\"'":
            j = i + 1
            while text[j] != c:
                j += 2 if text[j] == "\\" else 1
            out.append('""'); i = j + 1
        elif c == "/" and re.search(r"[(,=:\[!&|?{};]\s*$|\breturn\s*$", "".join(out[-40:])):
            j, cls = i + 1, False
            while text[j] != "/" or cls:
                cls = text[j] == "[" or (cls and text[j] != "]")
                j += 2 if text[j] == "\\" else 1
            out.append('""'); i = j + 1
        else:
            if modes and c == "{":
                modes.append("{")
            elif modes and c == "}":
                modes.pop()
                if modes and modes[-1] == "`":
                    out.append(") "); i += 1
                    continue
            out.append(c); i += 1
    return "".join(out)


class Node:
    def __init__(self, kind, parent=None):
        self.kind, self.parent = kind, parent
        self.members, self.types, self.values, self.bound, self.enums = {}, {}, {}, [], set()


OBJ = re.compile(r"([A-Z]\w*(?:\.[A-Z]\w*)?)\s*(?:on\s+[\w.]+\s*)?$")
DECL = re.compile(r"^(?:(?:default|required|readonly|final)\s+)*property\s+(?:alias\s+|([\w.<>]+)\s+)(\w+)\s*(:?)")


class File:
    """Objects, what each declares and binds, and the code of one QML file."""

    def __init__(self, path):
        self.path = path
        self.raw = path.read_text(encoding="utf-8")
        self.code = strip(self.raw)
        self.imports = [(m[1] or "", m[2] or "") for m in re.finditer(
            r'^import\s+(?:"([^"]+)"|[\w.]+(?:\s+[\d.]+)?)(?:\s+as\s+(\w+))?', self.raw, re.M)]
        self.modules = re.findall(r"^import\s+([A-Za-z][\w.]*)", self.raw, re.M)
        self.components = set(re.findall(r"\bcomponent\s+(\w+)\s*:", self.code))
        self.objects, self.root = [], None
        self._parse()

    def _parse(self):
        stack, start = [], 0
        body = re.sub(r"^(import|pragma)\b.*$", "", self.code, flags=re.M)
        self.body = body
        parens = 0
        for m in re.finditer(r"[{}()\[\];\n]", body):
            token, statement = m[0], body[start:m.start()].strip()
            if token in "([":
                parens += 1
                continue
            if token in ")]":
                parens -= 1
                continue
            top = stack[-1] if stack else None
            if token == "\n":
                # An expression that clearly goes on keeps its statement open.
                if parens or not statement or re.search(r"([?:&|+\-*,=<>]|\b(?:on|as))$", statement) or re.match(r"\s*[?:&|+*.]", body[m.end():]):
                    continue
            if statement and isinstance(top, Node) and (token == "{" or not parens):
                self._statement(top, statement)
            if token == "{":
                made = OBJ.search(statement)
                enum = re.match(r"enum\s+(\w+)", statement)
                if made and not enum:
                    node = Node(made[1], top if isinstance(top, Node) else None)
                    node.declared = DECL.match(statement)
                    self.objects.append(node)
                    if isinstance(top, Node) and node.declared:
                        top.members[node.declared[2]] = node
                    self.root = self.root or node
                    stack.append(node)
                elif enum and isinstance(top, Node):
                    close = body.index("}", m.end())
                    names = re.findall(r"\b([A-Z]\w*)", body[m.end():close])
                    top.enums.update(names + [enum[1]])
                    stack.append(None)
                else:
                    stack.append(None)
            elif token == "}" and stack:
                stack.pop()
            start = m.end()

    def _statement(self, node, text):
        if m := DECL.match(text):
            node.members.setdefault(m[2], None)
            if m[1]:
                node.types[m[2]] = m[1]
            node.values[m[2]] = text[m.end():].strip()
        elif m := re.match(r"(?:function|signal)\s+(\w+)", text):
            node.members.setdefault(m[1], None)
        elif m := re.match(r"([a-z_]\w*)(?:\.\w+)*\s*:", text):
            node.bound.append(m[1])


@lru_cache(None)
def load(path):
    return File(path)


def adapters():
    data = json.loads((ITEM / "data/upstream/integration.json").read_text())
    return [a["target"] for a in data["adapters"] if a["target"].endswith((".qml", "**"))]


@lru_cache(None)
def directory(path):
    names = {p.stem: p for p in path.glob("*.qml") if p.stem[0].isupper()}
    if (path / "qmldir").is_file():
        for m in re.finditer(r"^(?:singleton\s+)?([A-Z]\w*)\s+[\d.]+\s+(\S+\.qml)$", (path / "qmldir").read_text(), re.M):
            names[m[1]] = path / m[2]
    return names


class NativeApi(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        patterns = adapters()
        files = sorted(QML.rglob("*.qml"))
        cls.adapter = {p for p in files if any(fnmatch.fnmatch(p.relative_to(ITEM).as_posix(), g) for g in patterns)}
        cls.carried = [p for p in files if p not in cls.adapter]
        assert cls.carried and cls.adapter

    def scope(self, file):
        """Type name -> its file, for the file's own folder and every folder it imports."""
        names = dict(directory(file.path.parent))
        for folder, alias in file.imports:
            if folder:
                found = directory((file.path.parent / folder).resolve())
                names.update({f"{alias}.{k}": v for k, v in found.items()} if alias else found)
        return names

    def api(self, path):
        """Members of an adapter: its own, then its base type's. None when the base is unknown."""
        file = load(path)
        root = file.root
        members = set(root.members) | root.enums | file.components
        base = self.scope(file).get(root.kind)
        if base and base != path:
            inherited = self.api(base)
        else:
            inherited = BASES.get(root.kind.split(".")[-1])
        return None if inherited is None else members | set(inherited)

    def provides(self, path, name):
        api = self.api(path)
        if api is None or name in api:
            return True
        if handler := re.fullmatch(r"on([A-Z]\w*?)(Changed)?", name):
            signal = handler[1][0].lower() + handler[1][1:]
            return signal in api or signal + (handler[2] or "") in api
        return name.endswith("Changed") and name[:-7] in api

    def report(self, problems):
        self.assertFalse(problems, "\n" + "\n".join(sorted(set(problems))))

    def label(self, path):
        return path.relative_to(QML).as_posix()

    def test_imports_resolve(self):
        problems = []
        for path in self.carried:
            file = load(path)
            for folder, _ in file.imports:
                if folder and not (path.parent / folder).resolve().exists():
                    problems.append(f"{self.label(path)}: imports missing {folder}")
            for module in file.modules:
                if re.match(r"Caelestia\b|M3Shapes\b|qs\b|Quickshell\.Hyprland\b", module):
                    problems.append(f"{self.label(path)}: imports {module}, which has no adapter")
        self.report(problems)

    def test_types_are_known(self):
        problems = []
        for path in self.carried:
            file = load(path)
            known = set(self.scope(file)) | file.components | EXTERNAL
            for kind in file.objects:
                if kind.kind not in known and not (("." in kind.kind) and kind.kind.split(".")[0] in known):
                    problems.append(f"{self.label(path)}: {kind.kind} is not provided")
            for name in re.findall(r"(?<![\w.])([A-Z][a-z]\w*)\??\.\w", file.body):
                aliases = {a for _, a in file.imports if a} | set(re.findall(r"^import .* as (\w+)", file.raw, re.M))
                if name not in known | aliases | set(re.findall(r"\benum\s+(\w+)", file.code)):
                    problems.append(f"{self.label(path)}: {name} is not provided")
        self.report(problems)

    def test_adapter_members(self):
        """Singleton.member, Type.Enum, values bound on an adapter, and members of typed properties."""
        problems = []
        for path in self.carried:
            file = load(path)
            scope = {k: v for k, v in self.scope(file).items() if v in self.adapter and k not in file.components}
            for name, member in re.findall(r"(?<![\w.])([A-Z]\w*(?:\.[A-Z]\w*)?)\??\.(\w+)", file.body):
                if name in scope and not self.provides(scope[name], member):
                    problems.append(f"{self.label(path)}: {name}.{member} is not provided")
            for node in file.objects:
                if node.kind in scope:
                    for name in node.bound:
                        if name != "id" and name not in node.members and not self.provides(scope[node.kind], name):
                            problems.append(f"{self.label(path)}: {node.kind} has no {name}")
                for name, kind in node.types.items():
                    if kind in scope:
                        for member in re.findall(rf"(?<![\w]){name}\??\.(\w+)", file.body):
                            if not self.provides(scope[kind], member):
                                problems.append(f"{self.label(path)}: {name}.{member} is not in {kind}")
        self.report(problems)

    def missing(self, scope, name, parts):
        """The first part of a config path that is not declared, following `Config.bar: GlobalConfig.bar`."""
        file = load(scope[name])
        node, here = file.root, name
        for at, part in enumerate(parts):
            here += "." + part
            if part not in node.members:
                return "" if part in OBJECT or (node is file.root and self.provides(scope[name], part)) else here
            value = re.fullmatch(r"(\w+)((?:\.\w+)+)", node.values.get(part, ""))
            if value and value[1] in self.scope(file):
                return self.missing(self.scope(file), value[1], re.findall(r"\w+", value[2]) + parts[at + 1:])
            node = node.members[part]
            if node is None or node.kind != "QtObject":
                return ""
        return ""

    def test_config_paths(self):
        """Every Config.a.b and Tokens.a.b that a file reads exists in the generated config."""
        problems = []
        for path in self.carried:
            file = load(path)
            scope = self.scope(file)
            for name, rest in re.findall(r"(?<!\w)(Config|GlobalConfig|Tokens|TokenConfig)((?:\??\.\w+)+)", file.body):
                if name not in scope:
                    continue
                missing = self.missing(scope, name, re.findall(r"\w+", rest))
                if missing:
                    problems.append(f"{self.label(path)}: {missing} is not in the config")
        self.report(problems)

    def test_generated_config_is_current(self):
        from ryostore_tools.upstream.extractors import caelestia_config
        self.assertEqual(caelestia_config.stale(ITEM), [], "run python3 -m ryostore_tools.upstream.extractors.caelestia_config")

    def test_the_reader_sees_faults(self):
        """The checks above are only worth something if they fail."""
        import tempfile
        with tempfile.TemporaryDirectory(dir=QML / "modules") as folder:
            probe = Path(folder) / "Probe.qml"
            probe.write_text('''import QtQuick
import "../../config"
import "../../port/components"
import "../../port/services"
import Caelestia.Newer

Item {
    property LazyListView list
    property string text: `${Cpu.frequency} ${Config.bar.nowhere}`

    LazyListView {
        id: view

        culling: true
        onRowsShuffled: {}
    }
    Hologram {}
    Component.onCompleted: list.explode()
}
''')
            self.carried = [probe]
            found = []
            for check in (self.test_imports_resolve, self.test_types_are_known, self.test_adapter_members, self.test_config_paths):
                with self.subTest(check.__name__), self.assertRaises(AssertionError) as caught:
                    check()
                found.append(str(caught.exception))
        text = "\n".join(found)
        for fault in ("Caelestia.Newer", "Hologram", "Cpu.frequency", "no culling", "no onRowsShuffled", "list.explode", "Config.bar.nowhere"):
            self.assertIn(fault, text)


if __name__ == "__main__":
    unittest.main()
