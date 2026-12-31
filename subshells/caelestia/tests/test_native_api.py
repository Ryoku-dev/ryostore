"""Fails when a carried upstream file uses something the port's adapters do not provide.

Upstream's shell leans on a native plugin (Caelestia.*) and on Quickshell.Hyprland; here
QML adapters under qml/port and qml/config answer for both. An update that starts using a
new type, member, config key or import would otherwise load as undefined, or not at all.
"""
import fnmatch
import json
import os
import re
import subprocess
import sys
import tempfile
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
PanelWindow ParallelAnimation Path PathAngleArc PathArc PathAttribute PathCubic PathLine PathMove PathPolyline PathSvg PathView
PauseAnimation PerformanceDegradationReason PersistentProperties Pipewire PowerProfile PowerProfiles Process
ProgressBar PropertyAction PropertyAnimation PropertyChanges PwObjectTracker QsMenuOpener QsWindow Qt QtObject
Quickshell RadialGradient RadioButton Rectangle RectangularShadow Region Repeater Rotation RotationAnimation Row
RowLayout Scale Scope ScreencopyView ScriptAction ScriptModel ScrollBar SequentialAnimation ShaderEffect
ShaderEffectSource Shape ShapePath ShellScreen Singleton Slider SplitParser StackView StandardPaths State Status StdioCollector
Switch SystemClock SystemTray TabBar TabButton TapHandler Text TextArea TextEdit TextField TextInput TextMetrics Timer ToolTip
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

    def test_io_types_are_imported(self):
        """The d4880a2b About page lost its Quickshell.Io import in a merge and took the whole frame with it."""
        problems = []
        for path in self.carried:
            file = load(path)
            used = {kind.kind for kind in file.objects} & {"FileView", "IpcHandler", "Process", "SplitParser", "StdioCollector"}
            if used and "Quickshell.Io" not in file.modules:
                problems.append(f"{self.label(path)}: {', '.join(sorted(used))} needs import Quickshell.Io")
        self.report(problems)

    def test_file_entries_can_be_held(self):
        """d4880a2b's file dialog keeps its selection alive with ref/unref, which the adapter lacked."""
        source = (QML / "port/models/FileSystemEntry.qml").read_text(encoding="utf-8")
        self.assertIn("function ref(", source)
        self.assertIn("function unref(", source)

    def run_qml(self, probe):
        with tempfile.TemporaryDirectory() as folder:
            file = Path(folder) / "probe.qml"
            file.write_text(probe)
            run = subprocess.run(["/usr/lib/qt6/bin/qml", str(file)], capture_output=True, text=True, timeout=30,
                                 env={**os.environ, "QT_QPA_PLATFORM": "offscreen", "QT_FORCE_STDERR_LOGGING": "1"})
        self.assertEqual(run.returncode, 0, run.stderr)

    @unittest.skipUnless(Path("/usr/lib/qt6/bin/qml").exists(), "needs Qt's qml runner")
    def test_each_notification_row_keeps_its_own_body(self):
        # One shared TextMetrics made every row follow the last body elided.
        source = (QML / "port/core/CUtils.qml").read_text()
        block = source[source.index("    function elideMarkdown("):source.index("    function copyFile(")]
        self.run_qml("""import QtQuick
Item {
    id: root
%s
    Text { id: first; text: root.elideMarkdown("**one**", font, 500) }
    Text { id: second; text: root.elideMarkdown("two", font, 500) }
    Timer { running: true; interval: 100; onTriggered: Qt.exit(first.text === "one" && second.text === "two" ? 0 : 3) }
}
""" % block)

    @unittest.skipUnless(Path("/usr/lib/qt6/bin/qml").exists(), "needs Qt's qml runner")
    def test_a_notification_body_cannot_bring_markup(self):
        # The row shows it as rich text: an <img> there was fetched, and <int> vanished.
        source = (QML / "port/core/CUtils.qml").read_text()
        block = source[source.index("    function elideMarkdown("):source.index("    function copyFile(")]
        self.run_qml("""import QtQuick
Item {
    id: root
%s
    function same(body, shown) { return root.elideMarkdown(body, probe.font, 900) === shown; }
    Text { id: probe }
    Timer {
        running: true
        interval: 100
        onTriggered: Qt.exit(root.same("use vector<int> now", "use vector&lt;int> now")
            && root.same('<img src="http://127.0.0.1:1/x.png">hi <b>there</b>', "hi there")
            && root.same("a &amp; b &lt;img src=x>", "a &amp; b &lt;img src=x>")
            && root.same("<img src=x", "&lt;img src=x") ? 0 : 3)
    }
}
""" % block)

    @unittest.skipUnless(Path("/usr/lib/qt6/bin/qml").exists(), "needs Qt's qml runner")
    def test_a_lazy_list_takes_rows_without_an_index(self):
        # Upstream's popup rows declare none. Assigning it anyway threw, and no popup ever showed.
        probe = """import QtQuick
import "file://%s"
Item {
    LazyListView {
        id: list
        model: QtObject { property var values: [1, 2] }
        delegate: Item {
            required property var modelData
            readonly property LazyItem lazy: LazyItem {}
            implicitHeight: 20
        }
    }
    Timer { running: true; interval: 100; onTriggered: Qt.exit(list.count === 2 && list.layoutHeight === 40 ? 0 : 3) }
}
""" % (QML / "port/components")
        self.run_qml(probe)

    @unittest.skipUnless(Path("/usr/lib/qt6/bin/qml").exists(), "needs Qt's qml runner")
    def test_a_repeater_over_a_number_makes_its_first_items(self):
        # The file dialog's path bar gives it one: it was blank on open and kept segments going up.
        self.run_qml("""import QtQuick
import "file://%s"
Item {
    Row {
        AnimatedRepeater {
            id: repeater
            model: 2
            delegate: Item { required property int index }
        }
    }
    function holds(n) {
        if (repeater.count !== n) return false;
        for (let i = 0; i < n; i++) if (!repeater.itemAt(i)) return false;
        return true;
    }
    Timer {
        running: true
        interval: 100
        onTriggered: {
            let ok = holds(2);
            repeater.model = 3; ok = ok && holds(3);
            repeater.model = 1; ok = ok && holds(1);
            Qt.exit(ok ? 0 : 3);
        }
    }
}
""" % (QML / "port/components"))

    @unittest.skipUnless(Path("/usr/lib/qt6/bin/qml").exists(), "needs Qt's qml runner")
    def test_a_grid_row_holds_the_tallest_entry(self):
        # File names wrap to any number of lines: a fixed row cut them or left wide gaps.
        self.run_qml("""import QtQuick
import "file://%s"
Item {
    LazyGridView {
        id: grid
        width: 400
        cellWidth: 100
        viewport: Qt.rect(0, 0, 400, 1000)
        removeDuration: 150
        model: ListModel { id: entries
            ListElement { h: 90 }
            ListElement { h: 180 }
            ListElement { h: 90 }
        }
        delegate: Item {
            required property int h
            implicitHeight: h
        }
    }
    property bool held
    Timer { running: true; interval: 100; onTriggered: { held = grid.contentHeight === 180; entries.remove(1); } }
    Timer { running: true; interval: 400; onTriggered: Qt.exit(held && grid.contentHeight === 90 ? 0 : 3) }
}
""" % (QML / "port/components"))

    @unittest.skipUnless(Path("/usr/lib/qt6/bin/qml").exists(), "needs Qt's qml runner")
    def test_a_grid_scrolls_back_to_its_first_entry(self):
        # A taller entry scrolling into view moved the grid's origin, and the top of the folder was lost.
        self.run_qml("""import QtQuick
import "file://%s"
Item {
    id: root
    property real scrolled
    LazyGridView {
        id: grid
        width: 400
        cellWidth: 100
        viewport: Qt.rect(0, root.scrolled, 400, 600)
        model: 300
        delegate: Item {
            required property int index
            implicitHeight: index === 200 ? 180 : 90
        }
    }
    property int step
    Timer {
        running: true
        repeat: true
        interval: 60
        onTriggered: {
            const down = [600, 1200, 2400, 3600, 4400, 4700, 3000, 1500, 0];
            if (root.step < down.length) { root.scrolled = down[root.step++]; return; }
            const view = grid.children[0];
            Qt.exit(view.indexAt(5, view.contentY + 5) === 0 ? 0 : 3);
        }
    }
}
""" % (QML / "port/components"))

    @unittest.skipUnless(Path("/usr/lib/qt6/bin/qml").exists(), "needs Qt's qml runner")
    def test_a_grid_that_narrows_keeps_every_entry_inside(self):
        # The dialog fills its grid before it has its final width; entries stayed in the wider columns.
        self.run_qml("""import QtQuick
import "file://%s"
Item {
    id: root
    width: 0
    height: 0
    Flickable {
        id: view
        width: root.width
        height: root.height
        contentWidth: width
        contentHeight: grid.implicitHeight
        LazyGridView {
            id: grid
            width: view.width
            height: implicitHeight
            implicitHeight: contentHeight
            cellWidth: 140
            columnSpacing: 5
            removeDuration: 200
            viewport: Qt.rect(0, view.contentY, width, view.height)
            model: ListModel { id: files }
            delegate: Item { implicitWidth: 140; implicitHeight: 90 + label.implicitHeight; Text { id: label; text: "x" } }
        }
    }
    property int step
    Timer {
        running: true
        repeat: true
        interval: 100
        onTriggered: {
            const s = root.step++;
            if (s === 0) {
                root.width = 900;
                root.height = 700;
                for (let i = 0; i < 6; i++)
                    files.append({ n: i });
            }
            if (s === 1)
                root.width = 600;
            if (s === 8) {
                const shown = grid.children[0];
                const out = Array.from(shown.contentItem.children).filter(c => c.implicitHeight > 0 && c.x >= shown.width);
                Qt.exit(out.length ? 3 : 0);
            }
        }
    }
}
""" % (QML / "port/components"))

    @unittest.skipUnless(Path("/usr/lib/qt6/bin/qml").exists(), "needs Qt's qml runner")
    def test_the_lock_keys_are_read_without_a_lock_state(self):
        # The desktop has no LockKeys.lockState: reading it threw, and caps and num lock never showed.
        source = (QML / "port/services/HyprExtras.qml").read_text()
        block = source[source.index("    function refreshDevices("):source.index("    Component.onCompleted: refreshDevices()")]
        self.run_qml("""import QtQuick
Item {
    id: root
    property var ryoku: ({ LockKeys: { boardState: { board: { caps: true, num: true } } } })
    property var keyboard: ({ capsLock: false, numLock: false })
%s
    Component.onCompleted: refreshDevices()
    Timer { running: true; interval: 100; onTriggered: Qt.exit(root.keyboard.capsLock && root.keyboard.numLock ? 0 : 3) }
}
""" % block.replace("Ryoku.", "root.ryoku."))

    @unittest.skipUnless(Path("/usr/lib/qt6/bin/qml").exists(), "needs Qt's qml runner")
    def test_the_smart_scheme_reads_a_wallpaper(self):
        # A flat white wallpaper has no colour, a flat red one has plenty.
        self.run_qml("""import QtQuick
import "file://%s" as Smart
Item {
    function fill(r, g, b) { const d = []; for (let i = 0; i < 64; i++) d.push(r, g, b, 255); return d; }
    Component.onCompleted: Qt.callLater(Qt.exit, Smart.variant(fill(255, 0, 0)) === "tonal-spot" && Smart.variant(fill(255, 255, 255)) === "neutral" ? 0 : 3)
}
""" % (QML / "port/scheme/smart.js"))

    def smart_scheme(self, variant, *steps):
        # Each step is the script's arguments, or a variant the person picks by hand in Settings.
        with tempfile.TemporaryDirectory() as tmp:
            hub = Path(tmp, "ryoku-hub")
            hub.write_text('''#!/bin/sh
if [ "$3" = get ]; then [ -s "$T" ] && printf '{"schemeType":"%s"}' "$(cat "$T")" || :
else printf %s "$4" | sed 's/.*"schemeType":"//;s/".*//' >"$T"; fi
''')
            hub.chmod(0o755)
            current = Path(tmp, "current")
            current.write_text(variant)
            env = dict(os.environ, PATH=f"{tmp}:{os.environ['PATH']}", T=str(current), XDG_STATE_HOME=f"{tmp}/state")
            for step, expected in steps:
                if isinstance(step, str):
                    current.write_text(step)
                else:
                    subprocess.run([str(ITEM / "bin/smart-scheme"), *step], env=env, check=True)
                self.assertEqual(current.read_text(), expected, step)

    def test_the_smart_flavour_gives_the_variant_back(self):
        # Switching away restarts the shell, so the person's own variant has to outlive it on disk.
        self.smart_scheme("scheme-fidelity", (["set", "scheme-neutral"], "scheme-neutral"),
                          (["set", "scheme-content"], "scheme-content"), ([], "scheme-fidelity"), ([], "scheme-fidelity"))

    def test_a_variant_picked_by_hand_stays(self):
        self.smart_scheme("scheme-fidelity", (["set", "scheme-neutral"], "scheme-neutral"),
                          ("scheme-rainbow", "scheme-rainbow"), ([], "scheme-rainbow"))
        # A later wallpaper replaces it, and then it is the one given back.
        self.smart_scheme("scheme-fidelity", (["set", "scheme-neutral"], "scheme-neutral"),
                          ("scheme-rainbow", "scheme-rainbow"), (["set", "scheme-content"], "scheme-content"),
                          ([], "scheme-rainbow"))

    def test_the_smart_flavour_writes_nothing_it_cannot_give_back(self):
        self.smart_scheme("", (["set", "scheme-neutral"], ""), (["set", "scheme-content"], ""), ([], ""))

    @unittest.skipUnless(Path("/usr/lib/qt6/bin/qml").exists(), "needs Qt's qml runner")
    def test_the_smart_scheme_opens_any_file_name(self):
        # "city #2.png" was cut at the '#' and never loaded.
        line = next(l for l in (QML / "port/scheme/SmartScheme.qml").read_text().splitlines() if "property url source:" in l)
        self.run_qml("""import QtQuick
Item {
    id: root
    property string path: "/a/city #2?.png"
    %s
    Component.onCompleted: Qt.callLater(Qt.exit, source.toString().indexOf("#") < 0 && source.toString().indexOf("?") < 0 ? 0 : 3)
}
""" % line.strip().replace("root.path", "root.path"))

    @unittest.skipUnless(Path("/usr/lib/qt6/bin/qml").exists(), "needs Qt's qml runner")
    def test_a_transition_opens_the_desktops_picture_address(self):
        # "red.png?v=4" was opened as a file of that name, so no transition showed.
        source = (QML / "port/WallpaperTransitions.qml").read_text()
        start = source.index("    function path(url: url)")
        self.run_qml("""import QtQuick
Item {
%s
    Component.onCompleted: Qt.callLater(Qt.exit, path("file:///a/city%%20%%231.png?v=4") === "/a/city #1.png" ? 0 : 3)
}
""" % source[start:source.index("\n    }\n", start) + 7])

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

    def test_every_wallpaper_transition_has_its_shader(self):
        names = re.search(r'wallpaperTransition: root\._e\([^\[]*\[[^\]]*\], \[([^\]]*)\]',
                          (QML / "config/GlobalConfig.qml").read_text())[1]
        shaders = QML / "port/shaders"
        files = dict(re.findall(r'property var (\w+): \(\{\s*url: Qt\.resolvedUrl\("([^"]+)"\)',
                                (shaders / "Shaders.qml").read_text()))
        for name in re.findall(r'"(\w+)"', names):
            file = files.get(name[0].lower() + name[1:])
            self.assertTrue(file and (shaders / file).is_file(), name)


if __name__ == "__main__":
    unittest.main()
