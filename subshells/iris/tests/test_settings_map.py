"""Every upstream option has a decision in data/settings-map.json.

`python3 test_settings_map.py --write-doc` rewrites data/SETTINGS.md from the map.
"""
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import unittest


ITEM = Path(__file__).resolve().parents[1]
MAP = ITEM / "data/settings-map.json"
DOC = ITEM / "data/SETTINGS.md"
BRIDGE = ITEM / "qml/inir/services/ryoku/SettingsBridge.js"
HIDDEN = ITEM / "qml/inir/services/ryoku/HiddenSettings.js"
CLONES = Path.home() / ".cache/inir-port"
NODE = shutil.which("node")
KINDS = ("shared", "ryoku", "none", "own")
TYPES = {"bool": bool, "int": int, "string": str, "list": list}
# Ryoku Settings page ids, from hub/quickshell/registry/registry.js at 85713af00
PAGES = frozenset("""ryoku-account style wallpaper-colours bar dock launcher window-style fonts-icons animations lock-screen
subshells subshell-settings parts desktop-dock quick-settings notifications sounds clipboard game-bar window-behaviour
shortcuts app-rules window-manager hyprdrive displays keyboard mouse-touchpad wifi ethernet vpn dns bluetooth phone
ryoku-apps oni-helper installed-apps default-apps startup-apps terminal screen-capture voice-typing add-ons users sign-in
power graphics performance time-language backup-import system-check about updates""".split())
# The titles Ryoku Settings gives its pages, for the row that leads there (the same registry.js).
TITLES = {"bluetooth": "Bluetooth", "default-apps": "Default apps", "displays": "Displays", "ethernet": "Ethernet",
          "lock-screen": "Lock screen", "performance": "Performance", "power": "Power & battery",
          "sign-in": "Sign-in & security", "time-language": "Time & language", "updates": "Updates", "users": "Users",
          "wallpaper-colours": "Wallpaper & colours", "wifi": "Wi-Fi & internet", "window-behaviour": "Window behaviour"}

TOKEN = re.compile(r"//[^\n]*|/\*.*?\*/|\"(?:\\.|[^\"\\\n])*\"|'(?:\\.|[^'\\\n])*'|`(?:\\.|[^`\\])*`", re.S)
PART = re.compile(r"property\s+([\w<>]+)\s+(\w+)(\s*:\s*JsonObject\s*\{)?|JsonObject\s*\{|JsonAdapter\s*\{|[{(\[})\]]")


def schema_options(path, prefix=""):
    """{option path: the schema's comment on it} for one JsonAdapter/JsonObject schema."""
    source = path.read_text()
    code = TOKEN.sub(lambda m: "\n" * m[0].count("\n") if m[0].startswith("/") else '""', source)
    lines, out, stack = source.split("\n"), {}, []
    for match in PART.finditer(code):
        token, kind, name, group = match[0], match[1], match[2], match[3]
        if name:
            if any(level is None for level in stack):
                if group:
                    stack.append(None)
                continue
            if group:
                stack.append(name)
                continue
            # an object property without a value is a family's slot, not an option
            if kind == "JsonObject" and not code[match.end():].split("\n", 1)[0].strip().startswith(":"):
                continue
            line = lines[code.count("\n", 0, match.start())]
            comment = line.split("//", 1)[1].strip() if "//" in line and "://" not in line else ""
            out[prefix + ".".join([level for level in stack if level] + [name])] = comment
        elif len(token) > 1:
            stack.append("" if not stack else None)
        elif token in "{([":
            stack.append(None)
        else:
            stack.pop()
    assert not stack, f"{path}: unbalanced"
    return out


def schema_files():
    """[(slot prefix, schema)] from the item, else from the upstream clones, else []."""
    modules = ITEM / "qml/inir/modules"
    if (modules / "common/ConfigOptions.qml").is_file():
        base, plugins = modules / "common/ConfigOptions.qml", sorted(modules.glob("*/plugin.json"))
    else:
        base = CLONES / "iNiR/modules/common/ConfigOptions.qml"
        plugins = sorted((CLONES / "inir-hub/families").glob("*/plugin.json"))
        if not base.is_file() or not plugins:
            return []
    found = [("", base)]
    for manifest in plugins:
        data = json.loads(manifest.read_text())
        found.append((data["configKey"] + ".", manifest.parent / data["parts"]["config"]))
    return found


def options():
    out = {}
    for prefix, path in schema_files():
        out.update(schema_options(path, prefix))
    return out


def matches(row, option):
    return option.startswith(row[:-2]) if row.endswith(".**") else row == option


def assign(rows, names):
    """{option: winning row path}; the longest match wins."""
    exact = {row["path"] for row in rows if "*" not in row["path"]}
    globs = sorted((row["path"] for row in rows if "*" in row["path"]), key=len, reverse=True)
    out = {}
    for option in names:
        out[option] = option if option in exact else next((g for g in globs if matches(g, option)), None)
    return out


def labels():
    """{option: what a settings page of upstream calls it}."""
    found = {}
    pair = re.compile(r'\b(?:path|key): "([\w.]+)"')
    called = re.compile(r'\b(?:label|title): (?:Translation\.tr\()?"([^"]+)"')
    listed = re.compile(r'\brow\("([\w.]+)", "([^"]+)"')
    for path in sorted((ITEM / "qml/inir/modules").rglob("*")):
        if path.suffix not in (".qml", ".js"):
            continue
        for line in path.read_text().splitlines():
            for option, label in listed.findall(line):
                found.setdefault(option, label)
            key, label = pair.search(line), called.search(line)
            if key and label:
                found.setdefault(key[1], label[1])
    return found


def document(data):
    comments, names = options(), labels()

    def what(row):
        path = row["path"]
        if "*" in path:
            return row["reason"]
        words = re.sub(r"(?<=[a-z0-9])(?=[A-Z])", " ", path.split(".")[-1]).capitalize()
        return names.get(path) or comments.get(path) or words

    def cell(text):
        return str(text).replace("|", "\\|")

    out = ["# Shima's settings on Ryoku", "",
           "Generated from `settings-map.json` by `tests/test_settings_map.py --write-doc`; do not edit.", ""]
    heads = {"shared": "Shared: one value, changed from either side",
             "ryoku": "Ryoku's: Shima's Settings opens the page",
             "none": "No meaning here",
             "own": "Shima's own"}
    for kind in KINDS:
        rows = [row for row in data["rows"] if row["kind"] == kind]
        out += [f"## {heads[kind]} ({len(rows)} rows)", "",
                "| Option | What it does | Ryoku setting | Page |", "| --- | --- | --- | --- |"]
        for row in rows:
            setting = f"`{row['ryoku']}`" if "ryoku" in row else ""
            text = what(row)
            if kind in ("ryoku", "none") and row["reason"] not in text:
                text = f"{text}. {row['reason']}"
            out.append(f"| `{row['path']}` | {cell(text)} | {setting} | {row.get('page', '')} |")
        out.append("")
    return "\n".join(out)


def hidden_table(data):
    """services/ryoku/HiddenSettings.js: the rows a settings page must not show as its own."""
    rows = {row["path"]: row.get("page", "") for row in data["rows"] if row["kind"] in ("ryoku", "none")}
    titles = {page: TITLES[page] for page in sorted(set(rows.values()) - {""})}
    lines = lambda table: ",\n".join(f"    {json.dumps(k)}: {json.dumps(v)}" for k, v in table.items())
    return f""".pragma library
// Generated from data/settings-map.json by tests/test_settings_map.py --write-doc; do not edit.
// The options a page must not offer: "" does nothing on Ryoku, else the Ryoku Settings page that owns it.
var rows = {{
{lines(rows)}
}}
var titles = {{
{lines(titles)}
}}
""" + HIDDEN_CODE


HIDDEN_CODE = """
// null: the row is Shima's (or shared); "": no row; "<page>": a link to that page.
function page(path) {
    var at = String(path || "")
    if (rows[at] !== undefined) return rows[at]
    for (var dot = at.lastIndexOf("."); dot > 0; dot = at.lastIndexOf(".", dot - 1)) {
        var group = rows[at.slice(0, dot) + ".**"]
        if (group !== undefined) return group
    }
    return null
}

// For a control over one path or several: hidden only when every one of them is.
function pageOf(paths) {
    var list = typeof paths === "string" ? [paths] : Array.from(paths || [])
    var found = list.map(page)
    if (list.length === 0 || found.some(function (value) { return value === null })) return null
    return found.find(function (value) { return value !== "" }) || ""
}

function title(at) { return titles[at] || at }
function command(at) { return ["ryoku-shell", "hub", "open", at] }

// What a group of hand-written rows holds: its rows that are not shown (their Ryoku pages and names), and how much is
// left to use. A row says so through `ryoku` (RyokuGate); a group that is emptied says it the same way.
function scan(item) {
    var held = { hidden: 0, kept: 0, pages: [], names: [] }
    var walk = function (node) {
        var kids = node.children
        for (var i = 0; kids && i < kids.length; i++) {
            var kid = kids[i], gate = kid.ryoku
            if (gate && gate.page !== null) {
                held.hidden++
                var pages = gate.pages || [gate.page], names = gate.names || [kid.text || kid.title || kid.label || ""]
                for (var p = 0; p < pages.length; p++)
                    if (pages[p] && held.pages.indexOf(pages[p]) < 0) held.pages.push(pages[p])
                for (var n = 0; n < names.length; n++)
                    if (pages[0] && names[n]) held.names.push(String(names[n]))
            } else if (gate || kid.clicked !== undefined || kid.valueModified !== undefined || kid.accepted !== undefined)
                held.kept++
            else walk(kid)
        }
    }
    walk(item)
    return held
}

// A list of rows as a page shows it: rows of no effect gone, the rows of one Ryoku page replaced by `link(page, rows)`
// where the first of them stood. `paths(row)` answers the option paths a row sets; `group(row)` keeps links apart.
function cut(list, paths, group, link) {
    var out = [], held = Object.create(null)
    for (var i = 0; i < list.length; i++) {
        var row = list[i], at = pageOf(paths(row))
        if (at === null) out.push(row)
        else if (at !== "") {
            var key = group(row) + "\\u0000" + at
            if (held[key] === undefined) { held[key] = { page: at, at: out.length, rows: [] }; out.push(null) }
            held[key].rows.push(row)
        }
    }
    for (var name in held) out[held[name].at] = link(held[name].page, held[name].rows)
    return out
}

// The row a list-driven family (ANSi, NiHiL) puts where Ryoku's rows stood.
function row(at, replaced) {
    return { type: "action", key: "", base: true, act: "ryoku:" + at, label: title(at), note: "Set in Ryoku Settings", button: "Open",
        keywords: replaced.reduce(function (all, one) { return all.concat(one.label || [], one.keywords || []) }, []) }
}

// The pages of such a family: every section cut, and a section or a page left with nothing not listed. A row's key is
// under the family unless it says `base`; a row or section without one names what it stands for in `ryoku`.
function pages(list, family) {
    function path(one) { return one.ryoku || (one.key && one.type !== "compositor" ? (one.base ? "" : family + ".") + one.key : "") }
    return list.filter(function (entry) {
        if (!entry.sections) return true
        entry.sections = entry.sections.filter(function (section) {
            if (section.ryoku !== undefined) return page(section.ryoku) === null
            var had = (section.rows || []).length
            if (had) section.rows = cut(section.rows, path, function () { return "" }, row)
            return !had || section.rows.length > 0 || !!(section.group || section.live)
        })
        return entry.sections.length > 0 || !!entry.view
    })
}
"""


def blocks(source):
    """(bare source, [(type, start, end)]) of the QML objects in it; comments and strings are blanked for counting."""
    def blank(match):
        text = match[0]
        if text[0] == "/":
            return re.sub(r"[^\n]", " ", text)
        return text[0] + re.sub(r"[^\n]", "_", text[1:-1]) + text[-1]
    bare, stack, found = TOKEN.sub(blank, source), [], []
    for at, char in enumerate(bare):
        if char == "{":
            name = re.search(r"(?<![\w.])([A-Z]\w*(?:\.[A-Z]\w*)?)\s*$", bare[max(0, at - 60):at])
            stack.append((name[1] if name else None, at))
        elif char == "}" and stack:
            name, start = stack.pop()
            if name:
                found.append((name, start, at))
    return bare, found


def gated(bare, start, end):
    """The object names what it stands for, or is switched off outright, at its own depth."""
    depth = 0
    for token in re.finditer(r"[{}]|(?<![\w.])(?:setting:|visible: false\b)", bare[start + 1:end]):
        if token[0] == "{":
            depth += 1
        elif token[0] == "}":
            depth -= 1
        elif depth == 0:
            return True
    return False


# Hidden options a hand-written page names outside a gated row, and why nothing of it is shown.
NOT_A_ROW = {
    ("BackgroundConfig.qml", "background.parallax."): "helpers of the Parallax section, which is gated whole",
    ("CustomThemeEditor.qml", "appearance.customTheme."): "loaded only inside the gated Custom Theme Editor section",
    ("QuickConfig.qml", "background.backdrop."): "the backdrop view, reachable only from the hidden monitor panel",
    ("ToolsConfig.qml", "screenRecord.qualityPreset"): "written beside the recorder's own options",
    ("WInterfacePage.qml", "screenRecord.qualityPreset"): "written beside the recorder's own options",
    ("WPowerPage.qml", "idle.onBattery.enable"): "a card that draws no switch (toggle: false)",
}
# Pages no family lists: MascotCatalog.packAvailable is false.
UNLISTED = {"MascotConfig.qml", "WMascotPage.qml"}


@unittest.skipUnless(schema_files(), "no schemas in the item and no clones in ~/.cache/inir-port")
class SettingsMapTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = json.loads(MAP.read_text())
        cls.rows = cls.data["rows"]
        cls.options = options()
        cls.winner = assign(cls.rows, cls.options)

    def test_the_parser_sees_the_schemas(self):
        self.assertIn("time.format", self.options)
        self.assertIn("iris.dock.magnifySize", self.options)
        self.assertIn("background.widgets.clock.enable", self.options)
        self.assertNotIn("iris", self.options)
        self.assertGreater(len(self.options), 3000)

    def test_every_option_has_a_row(self):
        self.assertEqual([], sorted(o for o, row in self.winner.items() if row is None))

    def test_every_row_decides_an_option(self):
        used = set(self.winner.values())
        self.assertEqual([], [r["path"] for r in self.rows if r["path"] not in used])

    def test_rows_are_well_formed(self):
        paths = [r["path"] for r in self.rows]
        self.assertEqual(sorted(set(paths)), paths)
        bad = [r["path"] for r in self.rows
               if r["kind"] not in KINDS or not r["reason"].strip()
               or "*" in r["path"].removesuffix(".**")
               or (r["kind"] == "shared") != ("ryoku" in r and "via" in r)
               or ("convert" in r and "ryoku" not in r)
               or (r["kind"] == "ryoku" and "page" not in r)
               or r.get("page", "dock") not in PAGES]
        self.assertEqual([], bad)

    def test_base_options_outside_look_sections_are_written_out(self):
        looks = {"orbit.**", "mascot.**", "appearance.glyph.**", "appearance.liquid.**", "background.widgets.**",
                 "background.edgeWidgets.**", "background.effects.glyphs.**", "background.effects.ripple.**",
                 "background.autoWallpaper.**"}
        families = {prefix for prefix, _ in schema_files() if prefix}
        self.assertEqual([], [r["path"] for r in self.rows if "*" in r["path"] and r["path"] not in looks
                              and not r["path"].startswith(tuple(families))])

    def test_shared_rows_name_a_known_ryoku_key(self):
        keys = {k["name"]: k for k in self.data["ryokuKeys"]}
        # a "ryoku" row with a key is read from Ryoku too: its page is Ryoku's, its value reaches the shell
        shared = [r for r in self.rows if "ryoku" in r]
        self.assertEqual([], [r["path"] for r in shared if r["ryoku"] not in keys])
        self.assertEqual([], sorted(set(keys) - {r["ryoku"] for r in shared}))
        for key in keys.values():
            self.assertRegex(key["commit"], r"^[0-9a-f]{40}$", key["name"])
            self.assertIs(type(key["default"]), TYPES[key["type"]], key["name"])

    def test_converters_have_rules_and_examples_of_the_right_type(self):
        converters = self.data["converters"]
        used = {r["convert"] for r in self.rows if "convert" in r}
        self.assertEqual(used, set(converters))
        keys = {k["name"]: k for k in self.data["ryokuKeys"]}
        for name, converter in converters.items():
            self.assertTrue(converter["rule"].strip(), name)
            self.assertTrue(converter["examples"], name)
        for row in self.rows:
            for _, value in converters.get(row.get("convert"), {}).get("examples", []):
                self.assertIs(type(value), TYPES[keys[row["ryoku"]]["type"]], row["path"])

    @unittest.skipUnless(NODE, "the converters need node")
    def test_converter_examples_convert_both_ways(self):
        source = BRIDGE.read_text()
        self.assertNotRegex(source, r"(?m)^\s*(\.import|import )")
        script = source.replace(".pragma library", "") + """
const given = JSON.parse(require("fs").readFileSync(0, "utf8"))
const bad = []
for (const [name, c] of Object.entries(given))
    for (const [up, ryoku] of c.examples) {
        const there = toRyoku(name, up), back = fromRyoku(name, ryoku)
        if (JSON.stringify(there) !== JSON.stringify(ryoku) || JSON.stringify(back) !== JSON.stringify(up))
            bad.push([name, up, ryoku, there, back])
    }
console.log(JSON.stringify({ bad, names: Object.keys(converters).sort(), plain: toRyoku(undefined, 7),
    lost: [toRyoku("clock24", "h:mm AP"), toRyoku("language", "kl_GL"), toRyoku("idleSeconds", 90),
           toRyoku("soundFile", "orbit"), toRyoku("soundFile", "file:///a.oga"), toRyoku("videoCodec", "auto"),
           fromRyoku("screenEdge", "auto"), fromRyoku("dockIconSize", 72), fromRyoku("tempUnit", "auto", { fahrenheit: true })] }))
"""
        result = subprocess.run([NODE, "-e", script], input=json.dumps(self.data["converters"]),
                                capture_output=True, text=True, timeout=60)
        self.assertEqual(0, result.returncode, result.stderr)
        seen = json.loads(result.stdout)
        self.assertEqual([], seen["bad"])
        self.assertEqual(sorted(self.data["converters"]), seen["names"])
        self.assertEqual(7, seen["plain"])
        self.assertEqual([False, "auto", 120, "", "/a.oga", "h264", "bottom", 64, True], seen["lost"])

    @unittest.skipUnless(NODE, "the bridge is JavaScript")
    def test_the_bridge_holds_the_shared_rows(self):
        source = (ITEM / "qml/inir/services/ryoku/SettingsBridge.js").read_text().replace(".pragma library", "")
        out = subprocess.run([NODE, "-e", source + "\nprocess.stdout.write(JSON.stringify([shared, defaults]))"],
                             capture_output=True, text=True, check=True).stdout
        shared, defaults = json.loads(out)
        data = json.loads((ITEM / "data/settings-map.json").read_text())
        rows = {r["path"]: [r["ryoku"], r.get("convert", "")] for r in data["rows"] if "ryoku" in r}
        self.assertEqual(shared, rows)
        keys = {k["name"]: k["default"] for k in data["ryokuKeys"]}
        self.assertEqual(defaults, {key: keys[key] for key, _ in rows.values()})

    def test_the_table_of_hidden_rows_is_current(self):
        self.assertEqual(hidden_table(self.data), HIDDEN.read_text(), "run test_settings_map.py --write-doc")

    @unittest.skipUnless(NODE, "the table is JavaScript")
    def test_the_table_answers_every_option_as_the_map_does(self):
        source = HIDDEN.read_text().replace(".pragma library", "")
        script = source + """
const names = JSON.parse(require("fs").readFileSync(0, "utf8"))
process.stdout.write(JSON.stringify([names.map(page),
    scan({children: [{ryoku: {page: "wifi"}, text: "Band"}, {children: [{ryoku: {page: ""}, text: "Gone"}, {ryoku: {page: null}}]},
                     {clicked: 1}, {ryoku: {page: "wifi", pages: ["wifi", "power"], names: ["Sleep"]}}]}),
    pages([{sections: [{rows: [{key: "apps.update", base: true}, {key: "bar.x"}]}, {rows: [{key: "lock.x"}]}, {ryoku: "mascot.enable", live: "a", rows: []}]},
           {sections: [{rows: [{key: "lock.x"}, {key: "lock.y"}]}]}, {sections: [{rows: [{key: "mascot.enable", base: true}]}]}], "ansi")
        .map(p => p.sections.map(s => s.rows.map(r => r.key || r.act))),
    cut([{p: "apps.update", g: 1}, {p: "bar.x", g: 1}, {p: "mascot.enable", g: 1}, {p: "updates.checkInterval", g: 1},
         {p: "apps.update", g: 2}, {p: ["apps.update", "bar.x"], g: 2}],
        r => r.p, r => r.g, (at, rows) => at + ":" + rows.length).map(r => typeof r === "string" ? r : r.p)]))
"""
        names = sorted(self.options)
        out = subprocess.run([NODE, "-e", script], input=json.dumps(names), capture_output=True, text=True,
                             check=True, timeout=60).stdout
        pages, held, families, cut = json.loads(out)
        self.assertEqual({"hidden": 3, "kept": 2, "pages": ["wifi", "power"], "names": ["Band", "Sleep"]}, held)
        self.assertEqual([[["ryoku:updates", "bar.x"], ["ryoku:lock-screen"]], [["ryoku:lock-screen"]]], families)
        decided = {row["path"]: row for row in self.rows}
        want = [decided[self.winner[n]] for n in names]
        self.assertEqual([r.get("page", "") if r["kind"] in ("ryoku", "none") else None for r in want], pages)
        self.assertEqual(["updates:2", "bar.x", "updates:1", ["apps.update", "bar.x"]], cut)

    def test_hand_written_pages_offer_no_ryoku_or_dead_option(self):
        decided = {row["path"]: row for row in self.rows}
        hidden = {name for name, row in self.winner.items() if decided[row]["kind"] in ("ryoku", "none")}
        literal = re.compile(r"""["'`]([a-z]\w*(?:\.\w+)+)["'`]""")
        shown, prose = [], []
        for folder in ("ii/settings", "waffle/settings"):
            for path in sorted((ITEM / "qml/inir/modules" / folder).rglob("*.qml")):
                if path.name in UNLISTED:
                    continue
                source = path.read_text()
                bare, found = blocks(source)
                for match in literal.finditer(source):
                    option, line = match[1], source.rfind("\n", 0, match.start()) + 1
                    if option not in hidden or source[line:match.start()].lstrip().startswith(("setting:", "//")):
                        continue
                    if any(gated(bare, start, end) for _, start, end in found if start < match.start() < end):
                        continue
                    if not any(path.name == file and option.startswith(under) for file, under in NOT_A_ROW):
                        shown.append(f"{path.name}:{source.count(chr(10), 0, match.start()) + 1} {option}")
                # A section whose every option is gone leaves its heading and help text behind unless it goes whole.
                for name, start, end in found:
                    if name != "SettingsCardSection" or gated(bare, start, end):
                        continue
                    body = source[start:end]
                    options = [o for o in literal.findall(body) if o in self.options]
                    if options and all(o in hidden for o in options) and "ContentSubsectionLabel" in body:
                        prose.append(f"{path.name}:{source.count(chr(10), 0, start) + 1}")
        self.assertEqual([], shown)
        self.assertEqual([], prose)

    def test_every_family_picker_describes_the_family(self):
        modules = ITEM / "qml/inir/modules"
        for manifest in modules.glob("*/plugin.json"):
            data = json.loads(manifest.read_text())
            if data.get("kind") == "family":
                self.assertTrue(data.get("tagline"), manifest.parent.name)
        for picker in ("ii/settings/FamilyPicker.qml", "waffle/settings/WFamilyRow.qml", "nihil/settings/FamilyTiles.qml",
                       "ansi/settings/FamilyLine.qml", "iris/settings/IrisOptions.qml"):
            self.assertIn("Plugins.taglineOf(", (modules / picker).read_text(), picker)

    def test_no_family_lists_the_mascot(self):
        source = (ITEM / "qml/inir/modules/common/MascotCatalog.qml").read_text()
        self.assertIn("readonly property bool packAvailable: false", source)

    @unittest.skipUnless(NODE, "the lists are JavaScript")
    def test_the_list_families_offer_no_ryoku_or_dead_option(self):
        script = """
const fs = require("fs"), path = require("path"), vm = require("vm"), cache = {}
function load(file) {
    if (cache[file]) return cache[file]
    const ctx = vm.createContext({})
    const code = fs.readFileSync(file, "utf8").replace(/^\\.pragma library.*$/m, "")
        .replace(/^\\.import "([^"]+)" as (\\w+)$/gm, (m, to, name) => { ctx[name] = load(path.join(path.dirname(file), to)); return "" })
    vm.runInContext(code, ctx)
    return cache[file] = ctx
}
const out = {}
for (const [family, file] of JSON.parse(process.argv[1])) out[family] = load(file).allRows()
    .filter(r => r.key && r.type !== "compositor").map(r => (r.base ? "" : family + ".") + r.key)
process.stdout.write(JSON.stringify(out))
"""
        modules = ITEM / "qml/inir/modules"
        lists = [["ansi", str(modules / "ansi/settings/Options.js")], ["nihil", str(modules / "nihil/settings/NihilOptions.js")]]
        offered = json.loads(subprocess.run([NODE, "-e", script, json.dumps(lists)], capture_output=True, text=True,
                                            check=True, timeout=60).stdout)
        dead = {o for o, row in self.winner.items() for r in self.rows if r["path"] == row and r["kind"] in ("ryoku", "none")}
        for family, keys in offered.items():
            self.assertGreater(len(keys), 200, family)
            self.assertEqual([], sorted(dead.intersection(keys)), family)

    def test_the_niri_file_page_is_never_listed(self):
        registry = (ITEM / "qml/inir/modules/ii/settings/SettingsPageRegistry.qml").read_text()
        self.assertEqual(2, len(re.findall(r'compositor === "niri"\) return false', registry)))

    def test_an_open_settings_window_is_rebuilt_for_a_new_page(self):
        states = (ITEM / "qml/inir/GlobalStates.qml").read_text()
        body = states[states.index("function openSettingsWindow"):]
        self.assertIn("Qt.callLater(() => root.settingsWindowOpen = true)", body[:body.index("\n    }")])

    def test_ryokus_sound_cues_are_played_once(self):
        services = ITEM / "qml/inir/services"
        # A cue whose file the bridge hands to Ryoku is played by its daemon. Ours to ask for: "screenshot",
        # and "volume", which only sounds with Shima's interface sounds on.
        bridge = (services / "ryoku/SettingsBridge.js").read_text()
        theirs = set(re.findall(r'"sounds\.events\.(\w+)":', bridge)) - {"screenshot", "volume"}
        self.assertIn("powerPlug", theirs)
        for path in services.rglob("*.qml"):
            for event in theirs | {"batteryCritical"}:
                if (path.name, event) != ("Audio.qml", "notification"):
                    self.assertNotRegex(path.read_text(), rf'playEvent\([^)]*"{event}"', path.name)

    def test_no_page_edits_ryokus_lock_or_login_screen(self):
        iris = ITEM / "qml/inir/modules/iris"
        for panel in ("prism/PrismPanel.qml", "album/settings/FolioPanel.qml"):
            self.assertNotRegex((iris / panel).read_text(), r"(lock|login): (lock|login)Hero")
        self.assertIn("property bool rehearses: false", (iris / "settings/IrisSettings.qml").read_text())
        self.assertRegex((iris / "settings/IrisOptions.qml").read_text(),
                         r'label: "Edit login screen \(experimental\)", ryoku: "lock\.loginScreen"')
        for page in ("ii/settings/GeneralConfig.qml", "waffle/settings/pages/WInterfacePage.qml",
                     "ansi/settings/SystemOptions.js", "nihil/settings/NihilOptions.js"):
            with self.subTest(page):
                self.assertNotRegex((iris.parent / page).read_text(), r'Edit login screen|"editLogin"')

    def test_a_read_only_key_map_offers_no_change(self):
        source = (ITEM / "qml/inir/modules/iris/settings/IrisBindInspector.qml").read_text()
        self.assertRegex(source, r'root\.canEdit \? Translation\.tr\("Point at a key to see what it does, pick it to change it')

    def test_the_readable_table_is_current(self):
        self.assertEqual(document(self.data), DOC.read_text(), "run test_settings_map.py --write-doc")


if __name__ == "__main__":
    if "--write-doc" in sys.argv:
        data = json.loads(MAP.read_text())
        DOC.write_text(document(data))
        HIDDEN.write_text(hidden_table(data))
    else:
        unittest.main()
