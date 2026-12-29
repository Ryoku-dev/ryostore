"""Ryoku's service bridges run in a headless qs over stand-ins for shell.services and the shared modules."""
import json
import os
import shutil
import socket
import subprocess
import tempfile
import threading
import unittest
from pathlib import Path

ITEM = Path(__file__).resolve().parents[1]
INIR = ITEM / "qml/inir"
QS = shutil.which("qs")

# A Config that keeps options as a plain tree, the way the bridges read and write it.
CONFIG = """
property var options: ({})
property bool ready: true
property var writes: []
property string shellConfigPath: "/dev/null"
property string filePath: "/dev/null"
property int revision: 0
function getNestedValue(path, fallback) { let at = options; for (const part of path.split(".")) at = at?.[part]; return at === undefined ? fallback : at }
function setNestedValue(path, value) { const next = JSON.parse(JSON.stringify(options)); let at = next
    const parts = path.split("."); for (const part of parts.slice(0, -1)) at = (at[part] = at[part] ?? {}); at[parts[parts.length - 1]] = value
    options = next; writes.push([path, value]) }
function setNestedValues(map) { for (const key in map) setNestedValue(key, map[key]) }
"""
TRANSLATION = "function tr(text) { return text }"


def run(bridges, stubs, probe, env=None, files=None):
    """bridges: names copied into inir/services. stubs: "module/Name" -> body. probe: JS returning the result."""
    with tempfile.TemporaryDirectory(prefix="shima-bridge-") as directory:
        root = Path(directory)
        (root / "home").mkdir()
        (root / "runtime").mkdir(mode=0o700)
        for relative, content in (files or {}).items():
            path = root / relative
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(content)
        modules = {}
        for relative in (files or {}):
            if relative.endswith("qmldir"):
                modules.setdefault(relative.rsplit("/", 1)[0], None)
        for name in bridges:
            modules.setdefault("inir/services", []).append(name)
            (root / "inir/services").mkdir(parents=True, exist_ok=True)
            shutil.copyfile(INIR / "services" / f"{name}.qml", root / "inir/services" / f"{name}.qml")
        for key, body in stubs.items():
            module, name = key.rsplit("/", 1)
            modules.setdefault(module, []).append(name)
            (root / module).mkdir(parents=True, exist_ok=True)
            if isinstance(body, Path):
                shutil.copyfile(body, root / module / f"{name}.qml")
                continue
            imports, body = body.split("\n", 1) if body.startswith("import ") else ("", body)
            (root / module / f"{name}.qml").write_text(
                f"pragma Singleton\nimport QtQuick\nimport Quickshell\n{imports}\nSingleton {{ id: stub\n{body}\n}}\n")
        for module, names in modules.items():
            if names is None:
                continue
            (root / module).mkdir(parents=True, exist_ok=True)
            (root / module / "qmldir").write_text("module " + module.replace("/", ".") + "\n"
                                                  + "".join(f"singleton {n} 1.0 {n}.qml\n" for n in names))
        imports = "".join(f"import {m.replace('/', '.')}{' as Ryoku' if m == 'shell/services' else ''}\n" for m in modules)
        (root / "probe.qml").write_text(
            "import QtQuick\nimport Quickshell\n" + imports +
            "ShellRoot {\n id: probe\n property var steps: []\n property int at: 0\n"
            " function finish(value) { console.log('PROBE ' + JSON.stringify(value)); Qt.quit() }\n"
            " property var result\n function later(value) { result = value; settle.start() }\n"
            " Timer { id: settle; interval: 600; onTriggered: probe.finish(probe.result) }\n"
            " Timer { interval: 50; running: true; onTriggered: {\n"
            f"  try {{ {probe} }} catch (e) {{ console.log('PROBE_ERROR ' + e + ' ' + e.stack); Qt.quit() }}\n }} }}\n}}\n")
        environment = {"PATH": f"{root}/bin:/usr/bin:/bin", "HOME": str(root / "home"), "XDG_RUNTIME_DIR": str(root / "runtime"),
                       "QT_QPA_PLATFORM": "offscreen", "QT_QUICK_BACKEND": "software", "LANG": "C.UTF-8",
                       "QML_IMPORT_PATH": str(root), "QML2_IMPORT_PATH": str(root)}
        environment.update({k: v.replace("{root}", str(root)) for k, v in (env or {}).items()})
        for path in [*root.glob("bin/*"), *root.glob("inir/services/ryoku-*")]:
            path.chmod(0o755)
        result = subprocess.run([QS, "-p", str(root / "probe.qml")], env=environment, capture_output=True,
                                text=True, timeout=20)
        output = result.stdout + result.stderr
        rows = [line.split("PROBE ", 1)[1] for line in output.splitlines() if "PROBE " in line]
        if len(rows) != 1:
            raise AssertionError(output)
        value = json.loads(rows[0])
        log = root / "calls.log"
        if isinstance(value, dict) and log.exists():
            value["calls"] = log.read_text().splitlines()
        return value


NOTIFS = """
property var popups: []
property var inbox: []
property var arrivalMs: ({})
property var log: []
function removePopup(n) { log.push("removePopup " + n.id); popups = popups.filter(p => p.id !== n.id) }
function dismiss(n) { log.push("dismiss " + n.id); popups = popups.filter(p => p.id !== n.id); inbox = inbox.filter(p => p.id !== n.id) }
function clearAll() { log.push("clearAll"); popups = []; inbox = [] }
function cancelPopupTimeout(id) { log.push("cancel " + id) }
function post(n) { arrivalMs = Object.assign({}, arrivalMs, { [n.id]: 1000 + n.id }); inbox = [n].concat(inbox); popups = [n].concat(popups) }
"""


PATHS = {"inir/modules/common/Directories": 'property string genericCache: "file:///home/x/.cache"',
         "inir/modules/common/functions/FileUtils": "function trimFileProtocol(p) { return String(p).replace('file://', '') }"}


@unittest.skipUnless(QS, "bridge runtime tests need Quickshell")
class Notifications(unittest.TestCase):
    def test_upstream_shape_over_ryokus_server(self):
        stubs = {
            "shell/services/Notifs": NOTIFS,
            "shell/services/Flags": "property bool dnd: false",
            "inir/modules/common/Config": CONFIG,
            **PATHS,
            "inir/GlobalStates": "property bool sidebarRightOpen: false\nproperty bool familyNotificationsOpen: false",
            "inir/services/DateTime": "property var clock: ({ date: new Date() })",
            "inir/services/Translation": TRANSLATION,
            "inir/services/GameMode": "property bool active: false\nproperty bool suppressNotifications: true",
            "inir/services/CompositorService": "property bool isNiri: false",
            "inir/services/NiriService": "property var windows: []",
            "inir/services/AppSearch": "function lookupDesktopEntry(x) { return null }\nfunction launchEntry(e) {}",
            "inir/services/LiveActivities": "function follow(n, id) { return n.summary === 'job' }",
            "inir/services/Plugins": "property string active: 'iris'\nfunction flag(a, b) { return b === 'liveJobs' }",
        }
        result = run(["Notifications"], stubs, """
            const R = Ryoku.Notifs, out = {}
            let announced = []
            Notifications.notify.connect(w => announced.push(w.summary))
            R.post({ id: 1, appName: "Chat App", summary: "one", urgency: 2, actions: [] })
            R.post({ id: 2, appName: "Chat App", summary: "two", urgency: 1, actions: [] })
            const g = Notifications.groupsByAppName["Chat App"]
            out.names = Notifications.appNameList
            out.group = [g.notifications.map(n => n.summary), g.hasCritical]
            out.urgency = Notifications.list[0].urgency
            out.announced = announced.slice()
            out.match = Notifications.appNamesMatching("two")
            out.count = Notifications.countForApp(["chat-app"])
            Notifications.timeoutNotification(1)
            out.afterTimeout = [Notifications.popupList.length, Notifications.list.length]
            out.unread = [Notifications.unread]                            // a banner that left was not read
            Config.setNestedValue("notifications.useLegacyCounter", false)
            out.unread.push(Notifications.unread)
            Config.setNestedValue("notifications.useLegacyCounter", true)
            Notifications.discardNotification(2)
            out.afterDiscard = Notifications.list.length
            out.unread.push(Notifications.unread)
            Notifications.markAllRead()
            out.unread.push(Notifications.unread)
            Notifications.toggleSilent()
            out.dnd = [Flags.dnd, Config.getNestedValue("notifications.silent"), Notifications.manualDndActive]
            Flags.dnd = false
            out.back = Notifications.silent
            Config.setNestedValue("notifications.blockedApps", ["spamapp"])
            R.post({ id: 3, appName: "Spam App", summary: "no", actions: [] })
            out.blocked = Notifications.list.map(n => n.notificationId)
            out.log = R.log
            R.post({ id: 9, appName: "Copy", summary: "job", urgency: 1, actions: [] })
            out.job = [Notifications.list.some(w => w.notificationId === 9), Notifications.popupList.some(w => w.notificationId === 9)]
            probe.finish(out)
        """.replace("Flags.", "Ryoku.Flags."))
        self.assertEqual(result["names"], ["Chat App"])
        self.assertEqual(result["group"], [["one", "two"], True])
        self.assertEqual(result["urgency"], 2)
        self.assertEqual(result["announced"], ["one", "two"])
        self.assertEqual(result["match"], ["Chat App"])
        self.assertEqual(result["count"], 2)
        self.assertEqual(result["afterTimeout"], [1, 2])
        self.assertEqual(result["afterDiscard"], 1)
        self.assertEqual(result["unread"], [2, 1, 1, 0])
        self.assertEqual(result["dnd"], [True, True, True])
        self.assertFalse(result["back"])
        self.assertEqual(result["blocked"], [1])
        self.assertIn("removePopup 1", result["log"])
        self.assertEqual(result["job"], [True, False])  # a live job is listed without a popup


    def test_window_preview_pictures_raise_no_notification(self):
        stubs = {
            "shell/services/Notifs": NOTIFS,
            "shell/services/Flags": "property bool dnd: false",
            "inir/modules/common/Config": CONFIG,
            **PATHS,
            "inir/GlobalStates": "property bool sidebarRightOpen: false\nproperty bool familyNotificationsOpen: false\n"
                                 "property bool windowPreviewCaptureActive: false",
            "inir/services/DateTime": "property var clock: ({ date: new Date() })",
            "inir/services/Translation": TRANSLATION,
            "inir/services/GameMode": "property bool active: false\nproperty bool suppressNotifications: true",
            "inir/services/CompositorService": "property bool isNiri: false",
            "inir/services/NiriService": "property var windows: []",
            "inir/services/AppSearch": "function lookupDesktopEntry(x) { return null }\nfunction launchEntry(e) {}",
            "inir/services/LiveActivities": "function follow(n, id) { return false }",
            "inir/services/Plugins": "property string active: 'waffle'\nfunction flag(a, b) { return false }",
        }
        result = run(["Notifications"], stubs, """
            const R = Ryoku.Notifs
            const shot = (id, extra) => R.post(Object.assign({ id: id, appName: "niri", summary: "Screenshot captured",
                body: "You can paste the image from the clipboard.", actions: [] }, extra))
            const listed = []
            Notifications.notify.connect(w => listed.push(w.notificationId))
            shot(1, {})
            GlobalStates.windowPreviewCaptureActive = true
            shot(2, {})
            GlobalStates.windowPreviewCaptureActive = false
            shot(3, { image: "file:///home/x/.cache/inir/window-previews/.window-3.part.png" })
            Qt.callLater(() => probe.later({ listed: listed, kept: Notifications.list.map(w => w.notificationId), log: R.log }))
        """)
        self.assertEqual(result["listed"], [1])  # a screenshot the person took still shows
        self.assertEqual(result["kept"], [1])
        # Once each: Quickshell logs an ERROR for a second close, and a new notification rebuilds twice.
        self.assertEqual(sorted(result["log"]), ["dismiss 2", "dismiss 3"])


# Records what a bridge asks Ryoku to run.
def commands(*names):
    return {f"bin/{n}": f'#!/bin/sh\necho "{n} $*" >> "$HOME/../calls.log"\n' for n in names}


@unittest.skipUnless(QS, "bridge runtime tests need Quickshell")
class Theme(unittest.TestCase):
    def test_colours_come_from_ryoku_and_choices_go_back(self):
        preset = lambda name, mode: {"id": "iris-" + name, "data": {"system": {"colorscheme": "iris-" + name, "mode": mode}}}
        stubs = {
            "shell/services/Scheme": 'property var roles: ({ background: "#101010", primary: "#ff0000", color1: "#00ff00" })\n'
                                     "function reload() {}",
            "shell/services/Shells": "property var index: null\nfunction item(id) { return { provides: { preset: "
                                     + json.dumps([preset("angel", "light")]) + " } } }",
            "shell/services/Config": "property bool matchWallpaper: true\nproperty var frame: ({ theme: { theme: 'Wallpaper' } })\n"
                                     "function settingsFrame() { return frame }",
            "inir/modules/common/Config": CONFIG,
            "inir/modules/common/Appearance": "property QtObject m3colors: QtObject { property bool darkmode: false; "
                                              "property color m3background: 'white'; property color m3primary: 'white'; property color term1: 'white'; "
                                              "property color m3onBackground: '#e3e6f0'; property color m3success: '#b5ccba' }",
            "inir/modules/common/ThemePresets": "property var presets: [{ id: 'angel', colors: {} }, { id: 'auto' }]",
            "inir/services/Plugins": "property string active: 'ii'\nproperty bool ready: true\n"
                                     "function settingKey(a, b) { return '' }\nfunction setting(a, b, c) { return c }",
        }
        result = run(["ThemeService", "MaterialThemeLoader"], stubs, """
            MaterialThemeLoader.reapplyTheme()
            const c = Appearance.m3colors, out = {}
            out.worn = [String(c.m3primary), String(c.term1), c.darkmode, MaterialThemeLoader.ready]
            Ryoku.Scheme.roles = { background: "#f0f0f0", primary: "#0000ff", onSurface: "#101010" }
            out.light = [String(c.m3primary), c.darkmode, String(c.m3onBackground), String(c.m3success)]
            out.current = [ThemeService.currentTheme]
            Ryoku.Config.frame = { theme: { theme: "Default" } }
            out.current.push(ThemeService.currentTheme)
            Ryoku.Config.frame = { theme: { theme: "iris-angel" } }
            out.current.push(ThemeService.currentTheme)
            Config.setNestedValue("panelFamily", "ii")
            ThemeService.setTheme("angel")
            ThemeService.setTheme("auto")
            Config.setNestedValue("panelFamily", "iris")
            ThemeService.setTheme("angel")
            MaterialThemeLoader.applySchemeVariant("#123456", "scheme-content", "dark")
            probe.later(out)
        """, files=commands("ryoku-shell", "ryoku-hub", "ryogami"))
        self.assertEqual(result["worn"], ["#ff0000", "#00ff00", True, True])
        self.assertEqual(result["light"], ["#0000ff", False, "#101010", "#4f6354"])
        self.assertEqual(result["current"], ["auto", "auto", "angel"])
        calls = sorted(result["calls"])
        self.assertEqual(calls, sorted([
            "ryoku-shell theme iris-angel", 'ryoku-hub matugen set {"mode":"light"}', "ryoku-shell theme Wallpaper",
            "ryoku-shell shells apply iris iris-angel", 'ryoku-hub matugen set {"schemeType":"scheme-content","mode":"dark"}']))

    def test_a_familys_scheme_and_the_desktops_mode_go_together(self):
        stubs = {
            "shell/services/Scheme": "property var roles: ({ background: '#101010' })\nfunction reload() {}",
            "shell/services/Shells": "function item(id) { return null }",
            "shell/services/Config": "property bool matchWallpaper: true\nfunction settingsFrame() { return { theme: { theme: 'Wallpaper' } } }",
            "inir/modules/common/Config": CONFIG.replace("options: ({})", "options: ({ panelFamily: 'iris', iris: { scheme: 'ink' } })"),
            "inir/modules/common/Appearance": "property QtObject m3colors: QtObject { property bool darkmode: true; property color m3background: 'white' }",
            "inir/modules/common/ThemePresets": "property var presets: []",
            "inir/services/Plugins": "import inir.modules.common\nreadonly property string active: Config.options.panelFamily\nproperty bool ready: true\n"
                                     "function settingKey(id, slot) { return id === 'iris' ? 'iris.scheme' : '' }\n"
                                     "function setting(id, slot, other) { return id === 'iris' ? Config.getNestedValue('iris.scheme', other) : other }",
        }
        result = run(["ThemeService", "MaterialThemeLoader"], stubs, """
            const out = { schemes: [] }, scheme = () => out.schemes.push(Config.getNestedValue("iris.scheme"))
            const mode = dark => { Appearance.m3colors.darkmode = dark }, wear = id => Config.setNestedValue("panelFamily", id)
            const steps = [
                () => { void ThemeService.familyScheme },                       // what was kept at start changes nothing
                () => Config.setNestedValue("iris.scheme", "light"),            // a pick is the desktop's mode
                () => { mode(false); MaterialThemeLoader.setDarkMode(true); scheme() },
                () => { mode(true); wear("ii") },
                () => mode(false),                                              // light, from Ryoku's own settings
                () => wear("iris"),                                             // the kept dark comes with its family
                () => { mode(true); wear("ii") },                               // and light is back in the next one
                () => { mode(false); Config.setNestedValue("iris.scheme", "ink"); wear("iris") },
                () => { MaterialThemeLoader.setDarkMode(false); scheme() },     // ink is a light one already
            ]
            // Spaced: each call is a process of its own, and their order is what is checked.
            const beat = Qt.createQmlObject("import QtQuick; Timer { interval: 150; repeat: true; running: true }", probe)
            beat.triggered.connect(() => { const step = steps.shift(); if (step) step(); else { beat.stop(); probe.later(out) } })
        """, files=commands("ryoku-hub"))
        self.assertEqual(result["schemes"], ["dark", "ink"])
        self.assertEqual([json.loads(call.split("set ", 1)[1])["mode"] for call in result["calls"]], ["light", "dark", "dark", "light", "light"])

    def test_the_apps_wear_what_the_family_hands_over(self):
        layers = {f"colLayer{n}Base": f"#10{n}000" for n in range(5)} | {f"colOnLayer{n}": "#eeffee" for n in range(5)}
        look = layers | {"colPrimary": "#33ff66", "colOnPrimary": "#001100", "colPrimaryContainer": "#114422",
                         "colOnPrimaryContainer": "#eeffee", "colOutline": "#80eeffee", "colOutlineVariant": "#445544"}
        stubs = {
            "inir/modules/common/Directories": 'property string genericCachePath: Quickshell.env("HOME") + "/.cache"\n'
                                               'property string stateUserPath: Quickshell.env("HOME") + "/state"',
            "inir/modules/common/FamilyStyle": f"property var appPalette: null\nproperty var terminalPalette: null\nproperty bool overTheme: false\n"
                                               f"readonly property var look: ({json.dumps(look)})",
            "inir/modules/common/functions/ColorUtils": INIR / "modules/common/functions/ColorUtils.qml",
            "inir/services/ThemeService": "property bool isAutoTheme: true\nproperty string panelFamily: 'ansi'",
            "inir/services/MaterialThemeLoader": "function colorToHex(c) { return String(Qt.rgba(c.r, c.g, c.b, 1)) }",
        }
        iris = {"seed": "#1e0f0a", "accent": "", "roles": {"primary": "#a1c6ff", "surfaceContainerLow": "#251610"}}
        result = run([], stubs, """
            const made = Qt.createComponent("AppsPalette.qml").createObject(probe), out = {}, worn = () => JSON.parse(made.wanted)
            out.none = worn()
            FamilyStyle.appPalette = FamilyStyle.look
            FamilyStyle.terminalPalette = { term1: "#ff0000" }
            out.ansi = worn().colors
            ThemeService.isAutoTheme = false                    // a colour theme is on
            out.theme = Object.keys(worn().colors)
            FamilyStyle.overTheme = true                        // but this palette was picked in the family
            out.over = worn().colors.primary
            ThemeService.isAutoTheme = true
            ThemeService.panelFamily = "iris"
            FamilyStyle.appPalette = FamilyStyle.terminalPalette = null
            const beat = Qt.createQmlObject("import QtQuick; Timer { interval: 200; running: true }", probe)
            beat.triggered.connect(() => { out.iris = worn().colors; probe.finish(out) })
        """, files={"AppsPalette.qml": (INIR / "services/ryoku/AppsPalette.qml").read_text(),
                    "home/state/generated/iris-surface.json": json.dumps(iris)})
        self.assertEqual(result["none"], {"subshell": "iris", "colors": {}})
        self.assertEqual({k: result["ansi"][k] for k in ("primary", "surface", "surface_container_high", "color1")},
                         {"primary": "#33ff66", "surface": "#100000", "surface_container_high": "#103000", "color1": "#ff0000"})
        self.assertEqual(result["ansi"]["outline"], "#7f8877")  # half ink on its ground: app files hold whole colours
        self.assertEqual(result["theme"], ["color1"])
        self.assertEqual(result["over"], "#33ff66")
        self.assertEqual(result["iris"], {"primary": "#a1c6ff", "surface_container_low": "#251610"})


@unittest.skipUnless(QS, "bridge runtime tests need Quickshell")
class Wallpaper(unittest.TestCase):
    def parts(self):
        common = INIR / "modules/common"
        stubs = {
            "shell/services/Session": 'property string wallpaper: "/w/old.png"\nproperty string livePoster: ""',
            "inir/GlobalStates": "property bool screenLocked: false\nproperty bool wallpaperSelectorOpen: false\n"
                                 "property string wallpaperSelectionTarget: 'main'",
            "inir/modules/common/Config": CONFIG,
            "inir/modules/common/Appearance": "property QtObject m3colors: QtObject { property bool darkmode: true }\n"
                                              "property bool animationsEnabled: true\nfunction calcEffectiveDuration(ms) { return ms }",
            "inir/modules/common/Directories": "property string stateUserPath: '/nonexistent'\nproperty string statePath: '/nonexistent'\n"
                                               "property string assetsPath: '/nonexistent'\nproperty string wallpapersPath: '/nonexistent'\n"
                                               "property string genericCachePath: '/nonexistent'\nproperty string homePath: '/nonexistent'\n"
                                               "property string accelPath: 'true'",
            "inir/modules/common/functions/FileUtils": common / "functions/FileUtils.qml",
            "inir/services/Wallpapers": INIR / "services/Wallpapers.qml",
            "inir/services/AwwwBackend": INIR / "services/AwwwBackend.qml",
            "inir/services/Translation": TRANSLATION,
            "inir/services/Plugins": "property string active: 'ii'\nfunction settingKey(a, b) { return '' }",
            "inir/services/Battery": "property bool onBattery: false",
            "inir/services/CompositorService": "property bool isNiri: false\nproperty bool isJay: false\n"
                                              "function setJayGeometryConsumer(a, b) {}",
            "inir/services/GameMode": "property bool active: false",
            "inir/services/WallpaperListener": "property bool multiMonitorEnabled: false\nfunction getMonitorName(s) { return s?.name ?? '' }",
        }
        files = commands("ryogami", "ryoku-shell")
        files["inir/modules/common/functions/WallpaperTransitions.js"] = (common / "functions/WallpaperTransitions.js").read_text()
        files["inir/modules/common/models/FolderListModelWithHistory.qml"] = (common / "models/FolderListModelWithHistory.qml").read_text()
        files["inir/modules/common/models/qmldir"] = "module inir.modules.common.models\nFolderListModelWithHistory 1.0 FolderListModelWithHistory.qml\n"
        return stubs, files

    def test_picks_and_previews_go_to_ryogami(self):
        stubs, files = self.parts()
        result = run([], stubs, """
            const out = {}
            Wallpapers.previewWallpaper("/w/try.png", "")
            Wallpapers.previewWallpaper("/w/clip.mp4", "DP-1")
            out.previewing = [Wallpapers.internalPreviewActive, Wallpapers.effectiveWallpaperPath]
            Wallpapers.cancelWallpaperPreview()
            out.after = [Wallpapers.internalPreviewActive, Wallpapers.effectiveWallpaperPath]
            Wallpapers.select("/w/new.png", true, "")
            Wallpapers.applySelectionTarget("/w/back.png", "backdrop", true, "DP-1")
            out.recent = Wallpapers.recentWallpapers.slice(0, 2)
            Ryoku.Session.wallpaper = "/w/new.png"
            out.worn = Wallpapers.effectiveWallpaperPath
            out.writes = Config.writes.map(w => w[0])
            probe.later(out)
        """, files=files)
        self.assertEqual(result["previewing"], [True, "/w/old.png"])
        self.assertEqual(result["after"], [False, "/w/old.png"])
        self.assertEqual(result["recent"], ["/w/back.png", "/w/new.png"])
        self.assertEqual(result["worn"], "/w/new.png")
        self.assertEqual(result["writes"], [])
        self.assertEqual(sorted(result["calls"]), sorted([
            "ryogami wallpaper preview /w/try.png", "ryogami wallpaper preview-clear", "ryogami wallpaper set /w/new.png",
            "ryogami wallpaper set /w/back.png --screen DP-1"]))

    def test_the_gallery_opens_the_folder_by_its_name_and_says_when_it_is_missing(self):
        stubs, files = self.parts()
        stubs["inir/modules/common/Directories"] = stubs["inir/modules/common/Directories"].replace("'true'", "'folder-kind'") \
            + "\nfunction shortHomePath(path) { return path }"
        files.update(commands("notify-send"))
        files["bin/folder-kind"] = '#!/bin/sh\ncase "$3" in *gone*) exit 2;; esac\n'
        directories = stubs["inir/modules/common/Directories"].replace("homePath: '/nonexistent'", "homePath: Quickshell.env('HOME')")
        for name, start in (("a #1 100%? été", "there"), ("a%20b", "gone at start")):
            with self.subTest(name):
                stubs["inir/modules/common/Directories"] = directories.replace("wallpapersPath: '/nonexistent'", f"wallpapersPath: Quickshell.env('HOME') + '/{start}'")
                files[f"home/{name}/one.png"] = files[f"home/{name}/sub #2/two.png"] = files["home/there/one.png"] = ""
                result = run([], stubs, """
                    const out = {}
                    Wallpapers.load()
                    const timer = Qt.createQmlObject("import QtQuick; Timer { interval: 300; repeat: true; running: true; property int n: 0 }", probe)
                    timer.triggered.connect(() => {
                        timer.n += 1
                        if (timer.n === 1) Directories.wallpapersPath = Directories.homePath + "/" + %s
                        if (timer.n === 2) { out.opened = Wallpapers.effectiveDirectory.split("/home/")[1]; out.count = Wallpapers.folderModel.count; Directories.wallpapersPath = "/w/gone" }
                        if (timer.n === 3) { out.kept = Wallpapers.effectiveDirectory.split("/home/")[1]; Wallpapers.setDirectory(Wallpapers.effectiveDirectory + "/sub #2") }
                        if (timer.n === 4) { out.below = Wallpapers.effectiveDirectory.split("/home/")[1]; Wallpapers.navigateUp() }
                        if (timer.n === 5) { out.up = [Wallpapers.effectiveDirectory.split("/home/")[1], Wallpapers.folderModel.count]; probe.later(out) }
                    })
                """ % json.dumps(name), files=files)
                self.assertEqual((result["opened"], result["kept"], result["count"], result["below"], result["up"]),
                                 (name, name, 2, name + "/sub #2", [name, 2]))
                self.assertEqual([c for c in result["calls"] if c.startswith("notify-send")],
                                 ["notify-send -a Shima -i image-missing No wallpapers in this folder /w/gone"])


@unittest.skipUnless(QS, "bridge runtime tests need Quickshell")
class Desktop(unittest.TestCase):
    def test_icon_theme_and_recorder_profile_go_to_ryoku(self):
        stubs = {
            "shell/services/Recorder": "property bool active: false\nproperty bool available: true\nproperty int recorderPid: 0\n"
                                       "property string activeAudioMode: 'none'\nproperty bool audioFallback: false\n"
                                       "property bool live: false\nproperty real startedAt: 0\nproperty int elapsedSec: 0\n"
                                       "property var log: []\nfunction refreshStatus() {}\nfunction setSetting(k, v) { log.push(k + '=' + v) }",
            "inir/modules/common/Config": CONFIG,
            "inir/services/AppSearch": "function lookupDesktopEntry(x) { return null }\nfunction guessIcon(x) { return x }",
        }
        files = {"bin/ryoku-hub": '#!/bin/sh\necho "ryoku-hub $*" >> "$HOME/../calls.log"\n'
                                  'case "$*" in\n"desktop icons") echo \'[{"code":"Papirus","name":"Papirus"}]\';;\n'
                                  '"desktop icon-theme") echo \'{"theme":"Adwaita"}\';;\nesac\n'}
        result = run(["IconThemeService", "RecorderStatus"], stubs, """
            const out = {}
            RecorderStatus.applyQualityPreset("master")
            IconThemeService.availableThemesChanged.connect(() => out.listed = IconThemeService.availableThemes)
            IconThemeService.currentThemeChanged.connect(() => {
                if (out.was !== undefined) return
                out.was = IconThemeService.currentTheme
                IconThemeService.setTheme("Papirus")
                IconThemeService.setDockTheme("Papirus")
                out.now = [IconThemeService.currentTheme, IconThemeService.dockTheme]
                out.recorder = Ryoku.Recorder.log
                out.kept = Config.getNestedValue("screenRecord.qualityPreset")
            })
            IconThemeService.ensureInitialized()
            probe.later(out)
        """, files=files)
        self.assertEqual(result["listed"], ["Papirus"])
        self.assertEqual(result["was"], "Adwaita")
        self.assertEqual(result["now"], ["Papirus", "Papirus"])
        self.assertEqual(result["kept"], "master")
        self.assertIn("quality=ultra", result["recorder"])
        self.assertIn("fps=60", result["recorder"])
        self.assertIn("ryoku-hub desktop icon-theme set Papirus", result["calls"])

    def test_rest_screen_and_compositor_facts(self):
        stubs = {
            "shell/services/Flags": "property bool keepAwake: false",
            "shell/services/Battery": "property bool onAc: true",
            "inir/modules/common/Config": CONFIG,
            "inir/GlobalStates": "property bool screenLocked: false\nproperty bool sessionOpen: false\nproperty bool restOpen: false",
            "inir/services/Translation": TRANSLATION,
            "inir/modules/common/Directories": "property string configPath: '/nonexistent'",
            "Ryoku/Ui/Singletons/Wm": "property string provider: 'niri'\nproperty bool ready: true\nproperty var caps: ({})\n"
                                      "signal outputsChanged()",
            "Ryoku/Ui/Singletons/Spawn": "property var log: []\nfunction run(argv) { log.push(argv.join(' ')) }",
        }
        result = run(["Idle", "CompositorConfig"], stubs, """
            const out = {}
            Idle.showRest()
            out.shown = GlobalStates.restOpen
            Idle.hideRest()
            GlobalStates.screenLocked = true
            Idle.showRest()
            out.locked = GlobalStates.restOpen
            out.bound = [CompositorConfig.bind("Mod+X", "close-window"), Spawn.log, CompositorConfig.appRules]
            out.facts = CompositorConfig.displayFacts({ enabled: true, current_resolution: "1920x1080", current_rate: 60,
                scale: 1.25, vrr_supported: true, vrr_enabled: false }).map(f => f.key + " " + f.value)
            probe.finish(out)
        """)
        self.assertEqual((result["shown"], result["locked"]), (True, False))
        self.assertEqual(result["bound"], [False, ["ryoku-shell hub open shortcuts"], None])
        self.assertEqual(result["facts"], ["resolution 1920 × 1080", "rate 60 Hz", "scale 125 %", "vrr Off"])


# Ryoku's history as its daemon keeps it on disk, newest first.
HISTORY = {"nextID": 3, "entries": [
    {"id": 3, "kind": "image", "mime": "image/png", "size": 4, "w": 20, "h": 10, "hash": 18446744073709551615},
    {"id": 2, "kind": "text", "mime": "text/plain", "size": 130, "preview": "two\n  lines " + "x" * 120, "hash": 2}]}


def keep_history(state, history=HISTORY):
    data = state / "ryoku/clipboard/data"
    data.mkdir(parents=True, exist_ok=True)
    (data / "ffffffffffffffff.bin").write_bytes(b"\x89PNG")
    (data / "0000000000000002.bin").write_bytes(b"whole text")
    (state / "ryoku/clipboard/index.json").write_text(json.dumps(history))


class ClipboardHistory(unittest.TestCase):
    """The program upstream's Cliphist runs instead of cliphist."""

    def test_cliphists_commands_over_ryokus_history(self):
        shim = INIR / "services/deferred/ryoku-cliphist"
        self.assertTrue(os.access(shim, os.X_OK))
        with tempfile.TemporaryDirectory(prefix="shima-clip-") as directory:
            root = Path(directory)
            keep_history(root)
            env = {"PATH": "/usr/bin:/bin", "XDG_STATE_HOME": directory, "XDG_RUNTIME_DIR": directory}
            sent, server = [], socket.socket(socket.AF_UNIX)
            server.bind(str(root / "ryoku-shell.sock"))
            server.listen()

            def serve():
                for _ in range(2):
                    connection, _address = server.accept()
                    with connection:
                        sent.append(connection.makefile().readline())
                        connection.sendall(b'{"ok":true}\n')

            threading.Thread(target=serve, daemon=True).start()

            def ask(*argv, stdin=b""):
                return subprocess.run([str(shim), *argv], input=stdin, env=env, capture_output=True, timeout=10)

            listed = ask("list").stdout.decode().splitlines()
            self.assertEqual(listed[0], "3\t[[ binary data 4 B png 20x10 ]]")
            self.assertEqual(listed[1], "2\t" + ("two lines " + "x" * 90))
            self.assertEqual(ask("decode", stdin=(listed[0] + "\n").encode()).stdout, b"\x89PNG")
            self.assertEqual(ask("decode", "2").stdout, b"whole text")
            self.assertNotEqual(ask("decode", "7").returncode, 0)
            self.assertEqual(ask("delete", stdin=(listed[1] + "\n").encode()).returncode, 0)
            self.assertEqual(ask("wipe").returncode, 0)
            server.close()
        self.assertEqual(sent, ['call clipboard.delete {"entry": 2}\n', "call clipboard.clear {}\n"])

    @unittest.skipUnless(QS, "bridge runtime tests need Quickshell")
    def test_cliphist_follows_ryokus_history(self):
        common = INIR / "modules/common"
        with tempfile.TemporaryDirectory(prefix="shima-clip-state-") as directory:
            state = Path(directory)
            keep_history(state)
            stubs = {
                "shell/services/Clipboard": "property var entries: []",
                "inir/modules/common/Config": CONFIG,
                "inir/services/Cliphist": INIR / "services/deferred/Cliphist.qml",
                "inir/services/Translation": TRANSLATION,
                "inir/services/Undo": "function offer(a, b, c) {}",
                "inir/modules/common/Directories": "property string inir: 'true'\nproperty string accelPath: 'true'",
                "inir/modules/common/functions/FileUtils": common / "functions/FileUtils.qml",
                "inir/modules/common/functions/StringUtils": "function stripHtmlTags(t) { return t }",
                "inir/modules/common/functions/Fuzzy": "function prepare(t) { return t }\nfunction go(a, b, c) { return [] }",
                "inir/modules/common/functions/Levendist": "function computeTextMatchScore(a, b) { return 0 }",
            }
            files = {"inir/services/ryoku-cliphist": (INIR / "services/deferred/ryoku-cliphist").read_text()}
            result = run([], stubs, """
                const out = {}
                Cliphist.entriesChanged.connect(() => {
                    out.ids = Cliphist.entries.map(e => Cliphist.entryId(e))
                    out.images = Cliphist.entries.map(e => Cliphist.entryIsImage(e))
                    probe.later(out)
                })
                Ryoku.Clipboard.entries = [{ id: 3 }]
            """, files=files, env={"XDG_STATE_HOME": directory})
        self.assertEqual(result, {"ids": ["3", "2"], "images": [True, False]})


if __name__ == "__main__":
    unittest.main()
