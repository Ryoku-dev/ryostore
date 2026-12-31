from __future__ import annotations

import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from ryostore_tools.upstream.derive import derive
from ryostore_tools.upstream.extractors.jsliteral import Expr, I18nRef, LiteralError, ResolvedUrl, read_property
from ryostore_tools.upstream.extractors.model import DeriveError

# Excerpts of the real registries (ii-p3drovfx, Serpantinum, MacShell, iNiR 3.x).
II_REGISTRY = '''pragma Singleton
import QtQuick
import qs.services

Singleton {
    id: root

    // List of built-in widgets
    readonly property var builtinWidgets: [
        {
            "widgetId": "clock_cookie",
            "name": Translation.tr("Cookie Clock"),
            "category": "Clock",
            "qmlPath": Qt.resolvedUrl("clock/CookieClockWidget.qml"),
            "icon": "schedule",
            "description": Translation.tr("A beautiful analog clock with Material You shapes and customization."),
            "configPage": "widgets/DesktopClockWidgetConfig.qml"
        },
        {
            "widgetId": "resource_nothing_cpu",
            "name": Translation.tr("Nothing CPU Widget"),
            "category": "Resources",
            "qmlPath": Qt.resolvedUrl("utility/NothingCpuWidget.qml"),
            "icon": "memory",
            "description": Translation.tr("Nothing OS styled 1x0.5 CPU usage widget with segmented progress bar and Ndot font."),
            "configPage": ""
        },
        {
            "widgetId": "media_poster",
            "name": Translation.tr("Poster Media (1x2)"),
            "category": "Media",
            "qmlPath": Qt.resolvedUrl("media/PosterMediaWidget.qml"),
            "icon": "queue_music",
            "description": Translation.tr("Tall 1x2 player."),
            "configPage": "widgets/DesktopMediaPlayersConfig.qml"
        },
    ]

    property var extensionWidgets: WidgetExtensionManager.ready ? WidgetExtensionManager.getRegistryEntries() : []
}
'''

SERPANTINUM_REGISTRY = '''pragma Singleton
import QtQuick
QtObject {
    id: registry
    readonly property var standardKeys: ["id", "type"]
    function parseAnchors(item) {
        let s = rawAnchor.toLowerCase().trim().replace(/[-_]/g, " ");
    }
    property var types: ({
        "visualizer": {
            name: I18n.t("widgets.types.visualizer"),
            icon: String.fromCodePoint(0xF147D),
            defaultWidth: Math.round((Quickshell.screens && Quickshell.screens.length > 0 ? Quickshell.screens[0].width : 1920) / 2),
            defaultHeight: 180,
            defaultVariant: "bars",
            variants: {
                "bars": { file: "faces/visualizer/VisualizerFace.qml", icon: "1", label: I18n.t("widgets.variants.bars") },
                "continuous": { file: "faces/visualizer/VisualizerFaceContinuous.qml", icon: "2", label: I18n.t("widgets.variants.continuous") }
            },
            additionalSettings: [
                { id: "stretchWidth", icon: String.fromCodePoint(0xF0293), iconFontSize: 16, action: "stretchWidth", row: "top" }
            ]
        },
        "cpu": {
            name: I18n.t("quickactions.systemusage.cpu"),
            icon: String.fromCodePoint(0xF035B),
            defaultWidth: 180,
            defaultHeight: 130,
            defaultVariant: "default",
            variants: {
                "default": { file: "faces/usage/CpuFace.qml", icon: "1", label: I18n.t("widgets.variants.default") },
                "circle":  { file: "faces/usage/CpuFaceCircle.qml", icon: "2", label: I18n.t("widgets.variants.circle", "Circle") }
            },
            additionalSettings: registry.usageCircleSettings
        },
        "github": {
            name: typeof I18n !== "undefined" ? I18n.t("widgets.types.github", "GitHub") : "GitHub",
            icon: String.fromCodePoint(0xF02A4),
            defaultWidth: 540,
            defaultHeight: 180,
            defaultVariant: "default",
            variants: {
                "default": { file: "faces/github/GithubFace.qml", icon: "1", label: typeof I18n !== "undefined" ? I18n.t("widgets.variants.default", "Default") : "Default" }
            }
        }
    })
}
'''

MACSHELL = '''import QtQuick
Item {
    readonly property var styleNames: ({ liquid: "Liquid Glass", normal: "Normal", light: "Light", dark: "Dark" })
    readonly property var typeNames: ({ weather: "Weather", calendar: "Calendar", clock: "Clock", player: "Player", image: "Image" })
    readonly property var sizeNames: ({ small: "Small", medium: "Medium", large: "Large" })
}
'''

INIR_LIST = "weather\nclock\nworldClock\nmascot\ncontrols\n"

SERPANTINUM_THEME = {
    "name": "Ayu Dark",
    "colors": {
        "base": "#0f1419", "mantle": "#0a0e12", "crust": "#000000", "text": "#e6e1cf", "subtext0": "#5c6773",
        "subtext1": "#e6e1cf", "surface0": "#14191f", "surface1": "#14191f", "surface2": "#14191f",
        "overlay0": "#5c6773", "overlay1": "#5c6773", "overlay2": "#5c6773", "blue": "#59c2ff",
        "sapphire": "#36a3d9", "peach": "#ffb454", "green": "#c2d94c", "red": "#ff3333", "mauve": "#d2a6ff",
        "pink": "#f07178", "yellow": "#e6c446", "maroon": "#ff3333", "teal": "#95e6cb",
    },
}

OMARCHY_THEME = '''mode = "light"
accent = "#1e66f5"
selection = "#bcc0cc"
muted = "#9ca0b0"
background = "#eff1f5"
dark_background = "#e6e9ef"
darker_background = "#dce0e8"
lighter_background = "#ffffff"
foreground = "#4c4f69"
red = "#d20f39"
magenta = "#8839ef"
cyan = "#04a5e5"
hyprland_active_border = "rgba(26a269ee) rgba(2ec27eee) 45deg"
'''

# The smallest schema-2 integration the upstream model accepts, with one rule.
INTEGRATION = {
    "schema": 2, "enabled": True, "reason": "", "origin": "upstream",
    "upstreams": [{"repo": "example/shell", "branch": "main", "revision": "a" * 40}],
    "rules": [{"from": "src/**", "to": "qml/**"}],
    "exceptions": {}, "excluded": {}, "adapters": [], "identityExclusions": {}, "bindingSources": [],
}


def write(root: Path, relative: str, content: str = "import QtQuick\nItem {}\n") -> Path:
    path = root / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")
    return path


class LiteralTests(unittest.TestCase):
    def test_reads_ii_registry_subset(self):
        widgets = read_property(II_REGISTRY, "builtinWidgets")
        self.assertEqual(len(widgets), 3)
        self.assertEqual(widgets[0]["name"], "Cookie Clock")
        self.assertEqual(widgets[0]["qmlPath"], ResolvedUrl("clock/CookieClockWidget.qml"))

    def test_reads_serpantinum_types_and_keeps_expressions_opaque(self):
        types = read_property(SERPANTINUM_REGISTRY, "types")
        self.assertEqual(list(types), ["visualizer", "cpu", "github"])
        self.assertEqual(types["visualizer"]["icon"], "\U000F147D")
        self.assertEqual(types["visualizer"]["name"], I18nRef("widgets.types.visualizer", None))
        self.assertEqual(types["github"]["name"], I18nRef("widgets.types.github", "GitHub"))
        self.assertIsInstance(types["visualizer"]["defaultWidth"], Expr)
        self.assertEqual(types["cpu"]["additionalSettings"], Expr("registry.usageCircleSettings"))

    def test_reads_wrapped_object(self):
        self.assertEqual(read_property(MACSHELL, "sizeNames"), {"small": "Small", "medium": "Medium", "large": "Large"})

    def test_rejects_unrecognised_constructs(self):
        for body in ("{ a, b }", "{ ...base, a: 1 }", "{ a: 1, a: 2 }", "[1,,2]", "{ f() { return 1 } }", '{ a: "open }'):
            with self.subTest(body=body), self.assertRaises(LiteralError):
                read_property(f"Item {{\n    property var v: {body}\n}}\n", "v")
        with self.assertRaises(LiteralError):
            read_property("Item {}\n", "v")


class DeriveTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        root = Path(self.temp.name)
        self.upstream = root / "upstream"
        self.item = root / "demo"
        write(self.item, "item.toml", '[[provides.desktopWidgets]]\nid = "demo"\nroster = "qml/desktop/roster.json"\nwidget = "qml/desktop/Widget.qml"\n')

    def tearDown(self):
        self.temp.cleanup()

    def overrides(self, value: dict) -> None:
        write(self.item, "data/upstream/contrib-overrides.json", json.dumps(value))

    def test_ii_registry_from_upstream_tree(self):
        base = "modules/ii/background/widgets"
        write(self.upstream, f"{base}/WidgetsRegistry.qml", II_REGISTRY)
        write(self.upstream, f"{base}/clock/CookieClockWidget.qml")
        write(self.upstream, f"{base}/utility/NothingCpuWidget.qml")
        integration = {"derive": [{"extractor": "ii-widgets-registry", "from": f"{base}/WidgetsRegistry.qml", "prefix": "ii"}]}
        result = derive(self.item, integration, self.upstream, write=False)
        self.assertEqual([r["id"] for r in result["roster"]], ["clock_cookie", "resource_nothing_cpu"])
        cookie = result["roster"][0]
        self.assertEqual(cookie, {"id": "clock_cookie", "prefix": "iiClockCookie", "label": "Cookie Clock", "icon": "schedule",
                                  "kind": "face", "sizes": [], "style": "original", "category": "Clock", "configPage": "widgets/DesktopClockWidgetConfig.qml"})
        self.assertNotIn("configPage", result["roster"][1])
        self.assertTrue(any("media_poster" in w and "missing" in w for w in result["warnings"]))
        self.assertEqual(result["new"], ["widget clock_cookie", "widget resource_nothing_cpu"])
        self.assertFalse((self.item / "qml/desktop/roster.json").exists())
        with self.assertRaises(DeriveError):
            derive(self.item, integration, self.upstream)

    def test_serpantinum_registry_with_translations_and_overrides(self):
        write(self.upstream, "src/quickshell/widgets/WidgetRegistry.qml", SERPANTINUM_REGISTRY)
        write(self.upstream, "src/assets/languages/en.json", json.dumps(
            {"widgets": {"types": {"visualizer": "Visualizer"}}, "quickactions": {"systemusage": {"cpu": "CPU"}}}))
        for face in ("visualizer/VisualizerFace.qml", "visualizer/VisualizerFaceContinuous.qml", "usage/CpuFace.qml", "github/GithubFace.qml"):
            write(self.upstream, f"src/quickshell/widgets/faces/{face}")
        write(self.upstream, "src/quickshell/widgets/faces/snake/SnakeFace.qml")
        self.overrides({"desktopWidgets": {"cpu": {"label": "Python CPU", "icon": "developer_board", "gloss": "演算"},
                                           "text": {"label": "Python Text"}}})
        write(self.item, "qml/desktop/roster.json", '[{"id":"cpu","prefix":"pythonCpu","label":"Python CPU","kind":"face","sizes":[]}]')
        integration = {"derive": [{"extractor": "serpantinum-widget-registry", "from": "src/quickshell/widgets/WidgetRegistry.qml",
                                   "translations": "src/assets/languages/en.json", "prefix": "python"}]}
        result = derive(self.item, integration, self.upstream, write=False)
        roster = {r["id"]: r for r in result["roster"]}
        self.assertEqual(list(roster), ["visualizer", "cpu", "github"])
        self.assertEqual(roster["visualizer"]["label"], "Visualizer")
        self.assertEqual(roster["visualizer"]["sizes"], ["bars", "continuous"])
        self.assertEqual(roster["cpu"], {"id": "cpu", "prefix": "pythonCpu", "label": "Python CPU", "icon": "developer_board",
                                         "gloss": "演算", "kind": "face", "sizes": ["default"]})
        self.assertEqual(roster["github"]["label"], "GitHub")
        self.assertEqual(roster["github"]["icon"], "widgets")
        warnings = "\n".join(result["warnings"])
        self.assertIn("'circle'", warnings)
        self.assertIn("faces/snake: face folder has no registry entry", warnings)
        self.assertIn("desktopWidgets.text matches no derived widget", warnings)
        self.assertEqual(result["new"], ["widget visualizer", "widget github"])

    def test_serpantinum_registry_reads_the_builtin_literal_behind_plugin_merging(self):
        merged = SERPANTINUM_REGISTRY.replace("property var types:", "property var builtinTypes:", 1).replace(
            "property var builtinTypes:", "property var types: Object.assign({}, builtinTypes, pluginTypes)\n    readonly property var builtinTypes:", 1)
        write(self.upstream, "w/WidgetRegistry.qml", merged)
        write(self.upstream, "en.json", json.dumps(
            {"widgets": {"types": {"visualizer": "Visualizer"}}, "quickactions": {"systemusage": {"cpu": "CPU"}}}))
        write(self.upstream, "w/faces/visualizer/VisualizerFace.qml")
        integration = {"derive": [{"extractor": "serpantinum-widget-registry", "from": "w/WidgetRegistry.qml", "translations": "en.json"}]}
        result = derive(self.item, integration, self.upstream, write=False)
        self.assertEqual([r["id"] for r in result["roster"]], ["visualizer"])

    def test_untranslated_key_without_default_fails(self):
        write(self.upstream, "w/WidgetRegistry.qml", SERPANTINUM_REGISTRY)
        write(self.upstream, "w/faces/visualizer/VisualizerFace.qml")
        write(self.upstream, "en.json", "{}")
        integration = {"derive": [{"extractor": "serpantinum-widget-registry", "from": "w/WidgetRegistry.qml", "translations": "en.json"}]}
        with self.assertRaisesRegex(DeriveError, "widgets.types.visualizer"):
            derive(self.item, integration, self.upstream, write=False)

    def test_override_style_lands_after_sizes_and_is_checked(self):
        write(self.upstream, "w/WidgetRegistry.qml", SERPANTINUM_REGISTRY)
        write(self.upstream, "en.json", json.dumps(
            {"widgets": {"types": {"visualizer": "Visualizer"}}, "quickactions": {"systemusage": {"cpu": "CPU"}}}))
        for face in ("visualizer/VisualizerFace.qml", "usage/CpuFace.qml"):
            write(self.upstream, f"w/faces/{face}")
        integration = {"derive": [{"extractor": "serpantinum-widget-registry", "from": "w/WidgetRegistry.qml",
                                   "translations": "en.json", "prefix": "python"}]}
        self.overrides({"desktopWidgets": {"cpu": {"style": "original"}}})
        result = derive(self.item, integration, self.upstream, write=False)
        cpu = next(r for r in result["roster"] if r["id"] == "cpu")
        self.assertEqual(cpu["style"], "original")
        self.assertEqual(list(cpu)[-1], "style")
        self.overrides({"desktopWidgets": {"cpu": {"style": "fancy"}}})
        with self.assertRaisesRegex(DeriveError, "cpu.style: expected ryoku or original"):
            derive(self.item, integration, self.upstream, write=False)

    def test_inir_list_offline_writes_and_is_idempotent(self):
        write(self.item, "qml/widgets/widgets.list", INIR_LIST)
        for folder in ("weather", "clock", "worldClock", "mascot", "instrument"):
            write(self.item, f"qml/widgets/{folder}/Widget.qml")
        write(self.item, "qml/widgets/weather/widget.json", '{"name": "Sky", "icon": "cloud", "sizes": ["medium", "small"]}')
        write(self.item, "qml/desktop/roster.json", '[{"id":"clock","prefix":"irisClock","label":"Clock","kind":"face","sizes":["small"]}]')
        self.overrides({"desktopWidgets": {"clock": {"prefix": "irisClock", "icon": "schedule", "sizes": ["small", "medium"]}}})
        integration = dict(INTEGRATION, identityExclusions={"mascot": "Kira is not licensed"},
                           derive=[{"extractor": "inir-widgets-list", "from": "src/widgets/widgets.list", "prefix": "iris"}])
        result = derive(self.item, integration, None)
        ids = [r["id"] for r in result["roster"]]
        self.assertEqual(ids, ["weather", "clock", "worldClock"])
        self.assertEqual(result["roster"][2]["label"], "World clock")
        self.assertEqual([result["roster"][0][key] for key in ("label", "icon", "sizes")], ["Sky", "cloud", ["medium", "small"]])
        self.assertEqual(result["roster"][1]["sizes"], ["small", "medium"])
        self.assertEqual(result["changed"], ["data/upstream/contributions.json", "qml/desktop/roster.json"])
        warnings = "\n".join(result["warnings"])
        self.assertIn("controls has no folder", warnings)
        self.assertIn("instrument: widget folder is not in", warnings)
        self.assertIn("mascot: left out by identityExclusions", warnings)
        written = json.loads((self.item / "qml/desktop/roster.json").read_text())
        self.assertEqual([r["id"] for r in written], ids)
        self.assertEqual(json.loads((self.item / "data/upstream/contributions.json").read_text())["roster"]["widgets"], ids)
        again = derive(self.item, integration, None, write=False)
        self.assertEqual(again["changed"], [])
        self.assertEqual(again["new"], [])

    def test_unmaterialised_source_leaves_outputs_alone(self):
        write(self.item, "qml/desktop/roster.json", "[]\n")
        integration = dict(INTEGRATION, derive=[{"extractor": "inir-widgets-list", "from": "src/widgets/widgets.list"}])
        result = derive(self.item, integration, None, write=False)
        self.assertIsNone(result["roster"])
        self.assertEqual(result["changed"], [])
        self.assertIn("not materialised", result["warnings"][0])
        self.assertFalse((self.item / "data/upstream/contributions.json").exists())

    def test_macshell_widgets(self):
        write(self.upstream, "MacShell/MacWidgets.qml", MACSHELL)
        for face in ("Weather", "Calendar", "Clock", "Player"):
            write(self.upstream, f"MacShell/{face}Widget.qml")
        result = derive(self.item, {"derive": [{"extractor": "macshell-widgets", "from": "MacShell/MacWidgets.qml", "prefix": "gokko"}]},
                        self.upstream, write=False)
        self.assertEqual([r["id"] for r in result["roster"]], ["weather", "calendar", "clock", "player"])
        self.assertEqual(result["roster"][3]["sizes"], ["small", "medium", "large"])
        self.assertTrue(any("ImageWidget.qml" in w for w in result["warnings"]))

    def test_palettes_become_colorschemes(self):
        write(self.item, "qml/themes/Ayu Dark.json", json.dumps(SERPANTINUM_THEME))
        write(self.item, "qml/themes/Matugen.json", '{"name": "Matugen", "isMatugen": true}')
        write(self.item, "qml/themes/Nightfox.json", "")
        write(self.item, "data/themes/catppuccin-latte/colors.toml", OMARCHY_THEME)
        integration = dict(INTEGRATION, derive=[
            {"extractor": "json-palettes", "from": "src/themes/*.json"},
            {"extractor": "json-palettes", "from": "themes/*/colors.toml", "local": "data/themes/*/colors.toml"},
        ])
        self.overrides({"colorscheme": {"demo-ayu-dark": {"name": "Ayu (dark)"}}})
        result = derive(self.item, integration, None)
        self.assertEqual(result["colorschemes"], [
            {"id": "demo-ayu-dark", "name": "Ayu (dark)", "file": "data/colorschemes/demo-ayu-dark.json"},
            {"id": "demo-catppuccin-latte", "name": "Catppuccin Latte", "file": "data/colorschemes/demo-catppuccin-latte.json"},
        ])
        ayu = json.loads((self.item / "data/colorschemes/demo-ayu-dark.json").read_text())
        self.assertEqual(list(ayu), ["dark"])
        self.assertEqual(ayu["dark"]["mPrimary"], "#d2a6ff")
        self.assertEqual(ayu["dark"]["mSurface"], "#0f1419")
        self.assertEqual(len(ayu["dark"]), 14)
        latte = json.loads((self.item / "data/colorschemes/demo-catppuccin-latte.json").read_text())
        self.assertEqual(latte["light"]["mOnSurfaceVariant"], "#9ca0b0")
        self.assertEqual(len(result["warnings"]), 2)
        (self.item / "qml/themes/Ayu Dark.json").unlink()
        result = derive(self.item, integration, None)
        self.assertIn("data/colorschemes/demo-ayu-dark.json", result["changed"])
        self.assertFalse((self.item / "data/colorschemes/demo-ayu-dark.json").exists())

    def test_renamed_scheme_keeps_its_old_id(self):
        # upstream renamed a theme: the saved ids stay, and its preset still finds the scheme
        border = 'hl.config({ general = { col = { active_border = "rgb(ffffff)", inactive_border = "rgb(000000)" } } })\n'
        write(self.upstream, "themes/afterglow/colors.toml", OMARCHY_THEME)
        write(self.upstream, "themes/afterglow/hyprland.lua", border)
        write(self.upstream, "looknfeel.lua", border)
        write(self.upstream, "hyprland.lua.tpl",
              "local a = {{ hypr_gradient x accent }}\nlocal b = {{ hypr_gradient y accent }}\n"
              "hl.config({ general = { col = { active_border = a, inactive_border = b } } })\n")
        rename = {"from": "themes/*/colors.toml", "rename": {"afterglow": "retro-82"}}
        result = derive(self.item, {**INTEGRATION, "derive": [
            {"extractor": "json-palettes", **rename},
            {"extractor": "omarchy-themes", "looknfeel": "looknfeel.lua", "template": "hyprland.lua.tpl", **rename},
        ]}, self.upstream, write=False)
        self.assertEqual([row["id"] for row in result["colorschemes"]], ["demo-retro-82"])
        self.assertEqual([row["id"] for row in result["presets"]], ["demo-retro-82"])

    def test_palette_strictness(self):
        bad = dict(SERPANTINUM_THEME, colors=dict(SERPANTINUM_THEME["colors"], lavender="#ffffff"))
        write(self.item, "qml/themes/Bad.json", json.dumps(bad))
        integration = dict(INTEGRATION, derive=[{"extractor": "json-palettes", "from": "src/themes/*.json"}])
        with self.assertRaises(DeriveError):
            derive(self.item, integration, None, write=False)
        write(self.item, "qml/themes/Bad.json", json.dumps(SERPANTINUM_THEME))
        write(self.item, "data/colorschemes/demo-ayu-dark.json", "{}\n")
        with self.assertRaisesRegex(DeriveError, "not derived"):
            derive(self.item, integration, None, write=False)

    def test_presets_drop_palette_and_map_settings(self):
        write(self.upstream, "presets/calm.json", json.dumps({
            "name": "Calm", "palette": {"accent": "#fff"}, "wallpaper": "calm.png",
            "bar": {"position": "top", "floating": True}, "sound": {"volume": 40}}))
        entry = {"extractor": "json-presets", "from": "presets/*.json",
                 "settings": {"bar.position": "position", "bar.floating": "floating"},
                 "drop": {"wallpaper": "Ryogami owns wallpapers", "sound": "no sound settings in Ryoku"}}
        result = derive(self.item, {"derive": [entry]}, self.upstream, write=False)
        self.assertEqual(result["presets"], [{"id": "demo-calm", "name": "Calm", "file": "data/presets/demo-calm.json"}])
        del entry["drop"]["sound"]
        with self.assertRaisesRegex(DeriveError, "sound.volume"):
            derive(self.item, {"derive": [entry]}, self.upstream, write=False)
        entry["drop"]["sound"] = "x"
        entry["settings"]["bar.position"] = "theme.mode"
        with self.assertRaisesRegex(DeriveError, "theme.mode"):
            derive(self.item, {"derive": [entry]}, self.upstream, write=False)

    def test_component_folders(self):
        write(self.upstream, "shell/plugins/clipboard/manifest.json", json.dumps({"name": "Clipboard", "description": "History"}))
        write(self.upstream, "shell/plugins/lock/Service.qml")
        write(self.upstream, "shell/plugins/emojis/Emojis.qml")
        write(self.upstream, "shell/plugins/services/Bus.qml")
        write(self.item, "qml/components/clipboard/demo-clipboard/Main.qml")
        entry = {"extractor": "component-folders", "from": "shell/plugins", "manifest": "manifest.json",
                 "folders": {"clipboard": "clipboard", "lock": "lockscreen"}, "ignore": {"services": "shared services"}}
        result = derive(self.item, {"derive": [entry]}, self.upstream, write=False)
        self.assertEqual(result["components"], [
            {"kind": "clipboard", "id": "demo-clipboard", "name": "Clipboard", "description": "History",
             "folder": "shell/plugins/clipboard", "entry": "qml/components/clipboard/demo-clipboard/Main.qml"},
            {"kind": "lockscreen", "id": "demo-lock", "name": "Lock", "description": "",
             "folder": "shell/plugins/lock", "entry": None},
        ])
        self.assertTrue(any("shell/plugins/emojis" in w for w in result["warnings"]))
        entry["folders"]["lock"] = "preset"
        with self.assertRaisesRegex(DeriveError, "not a component kind"):
            derive(self.item, {"derive": [entry]}, self.upstream, write=False)

    def test_missing_mapped_folder_warns_only_upstream(self):
        write(self.upstream, "shell/plugins/clipboard/Clipboard.qml")
        write(self.item, "qml/plugins/clipboard/Clipboard.qml")
        entry = {"extractor": "component-folders", "from": "shell/plugins",
                 "folders": {"clipboard": "clipboard", "osd": "osd", "lock": "lockscreen"}}
        upstream = derive(self.item, {"derive": [entry]}, self.upstream, write=False)
        self.assertEqual([w for w in upstream["warnings"] if "missing" in w], [
            "shell/plugins/lock: mapped component folder is missing upstream",
            "shell/plugins/osd: mapped component folder is missing upstream",
        ])
        local = dict(entry, local="qml/plugins")
        first = derive(self.item, {"derive": [local]}, None, write=False)
        self.assertEqual(first["warnings"], [])
        self.assertEqual([c["id"] for c in first["components"]], ["demo-clipboard"])
        self.assertEqual(derive(self.item, {"derive": [local]}, None, write=False), first)

    def test_rejects_unknown_extractors_and_keys(self):
        for entry in ({"extractor": "guess", "from": "x"}, {"extractor": "json-palettes", "from": "x", "prefix": "demo"},
                      {"extractor": "inir-widgets-list"}):
            with self.subTest(entry=entry), self.assertRaises(DeriveError):
                derive(self.item, {"derive": [entry]}, self.upstream, write=False)
        self.overrides({"desktopWidgets": {"clock": {"colour": "#fff"}}})
        write(self.upstream, "w/widgets.list", "clock\n")
        write(self.upstream, "w/clock/Clock.qml")
        with self.assertRaisesRegex(DeriveError, "colour"):
            derive(self.item, {"derive": [{"extractor": "inir-widgets-list", "from": "w/widgets.list"}]}, self.upstream, write=False)


if __name__ == "__main__":
    unittest.main()
