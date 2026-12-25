from __future__ import annotations

import json
import os
from pathlib import Path
import re
import unittest

from test_build import REPO_ROOT, TreeTest, edit_toml, write
from ryostore_tools.catalogue import generate_category
from ryostore_tools.collisions import ipc_targets
from ryostore_tools.datakinds import SYSTEM_MODES, WINDOW_ROLES, system_problems
from ryostore_tools.platform import KIND_FAMILIES, OWNED_SURFACES, PLATFORM_FILE, RYOKU_IPC_TARGETS, RYOKU_WIDGET_PREFIXES, SHIPPED_FILE


RYOKU_ROOT = Path(os.environ.get("RYOKU_ROOT", REPO_ROOT.parent.parent / "desktop/ryoku/unstable-dev"))
COMPONENTS_JSON = RYOKU_ROOT / "ryoku/shell/quickshell/shell/components.json"
PRESET = {"components": {"clipboard": "kit-clip"}, "settings": {"kit.general.compact": True}}
SYSTEM = {
    "windows": {"gapsIn": 2, "gapsOut": 4, "rounding": 16, "borderSize": 2, "activeBorder": "primary", "inactiveBorder": "#0d75bc",
                "shadow": {"enabled": True, "range": 8, "opacity": 0.5, "color": "shadow"},
                "blur": {"enabled": True, "size": 4, "passes": 2}},
    "fonts": {"ui": "Roboto Condensed", "uiSize": 14, "mono": "Roboto Mono", "monoSize": 14},
    "mode": "oled",
    "colorscheme": "kit-night",
    "wallpaper": "data/wallpapers/dunes.png",
}
SCHEME = {"dark": {"mPrimary": "#3584e4", "mSurface": "#242424", "mOnSurface": "#ffffff"}}
DESCRIPTOR = {
    "schema": 1,
    "store": "shell",
    "prefix": "kit",
    "pages": [{
        "id": "general",
        "title": "General",
        "icon": "tune",
        "sections": [{"id": "look", "title": "Look"}],
        "rows": [
            {"id": "compact", "section": "look", "label": "Compact", "control": "toggle", "key": "general.compact", "default": False},
            {"id": "size", "label": "Size", "control": "slider", "key": "general.size", "min": 0, "max": 10, "default": 4},
            {"id": "edge", "label": "Edge", "control": "segmented", "key": "general.edge", "options": [{"value": "top", "label": "Top"}, "bottom"], "default": "top"},
        ],
    }],
}


class KindsMirrorTests(unittest.TestCase):
    def test_platform_mirrors_ryoku_components(self) -> None:
        if not COMPONENTS_JSON.is_file():
            self.skipTest(f"Ryoku checkout not found at {RYOKU_ROOT}; set RYOKU_ROOT")
        ryoku = {row["id"]: row["family"] for row in json.loads(COMPONENTS_JSON.read_text())}
        self.assertEqual(ryoku, KIND_FAMILIES)

    def test_ryoku_still_depends_on_what_the_import_gate_accepts(self) -> None:
        if not COMPONENTS_JSON.is_file():
            self.skipTest(f"Ryoku checkout not found at {RYOKU_ROOT}; set RYOKU_ROOT")
        packages = set(json.loads(SHIPPED_FILE.read_text())["qmlModules"])
        depends = "".join((RYOKU_ROOT / f"release/packages/{name}/PKGBUILD").read_text() for name in ("ryoku-desktop", "ryoku-shell"))
        # Easy Effects brings kirigami on every distro; nothing in Ryoku names it
        named = {"easyeffects" if package == "kirigami" else package for package in packages}
        self.assertEqual({package for package in named if f"'{package}" not in depends}, set(), "run tools/shipped.py")

    def test_schema_follows_platform_kinds_and_surfaces(self) -> None:
        schema = json.loads((REPO_ROOT / "schema/item.schema.json").read_text())
        provides = set(schema["properties"]["provides"]["properties"])
        self.assertEqual(provides, {kind for kind, family in KIND_FAMILIES.items() if family != "bar"})
        shell = schema["properties"]["shell"]["properties"]
        for field in ("owns", "subshellOwns"):
            self.assertEqual(set(shell[field]["items"]["enum"]), OWNED_SURFACES, field)
        self.assertEqual(set(shell["ownsSetting"]["propertyNames"]["enum"]), OWNED_SURFACES)

    def test_preset_schema_follows_the_system_checks(self) -> None:
        schema = json.loads((REPO_ROOT / "schema/preset.schema.json").read_text())
        system = schema["properties"]["system"]["properties"]
        self.assertEqual(set(system), set(SYSTEM))
        self.assertEqual(tuple(system["mode"]["enum"]), SYSTEM_MODES)
        self.assertEqual(set(schema["$defs"]["windowColour"]["anyOf"][0]["enum"]), WINDOW_ROLES)
        windows = system["windows"]["properties"]
        self.assertEqual(set(windows), set(SYSTEM["windows"]))
        for part in ("shadow", "blur"):
            self.assertEqual(set(windows[part]["properties"]), set(SYSTEM["windows"][part]), part)
        self.assertEqual(set(system["fonts"]["properties"]), set(SYSTEM["fonts"]))
        self.assertEqual(system_problems(SYSTEM), [])

    def test_platform_file_lists_the_ii_widget_imports(self) -> None:
        modules = json.loads(PLATFORM_FILE.read_text())["modules"]
        for module in ("stage.modules.common.functions", "stage.modules.common.models",
                       "stage.modules.common.widgets.widgetCanvas"):
            self.assertIn(module, modules)

    def test_ryoku_widget_prefixes_are_reserved(self) -> None:
        config = RYOKU_ROOT / "ryoku/shell/quickshell/shell/modules/desktop/Singletons/Config.qml"
        if not config.is_file():
            self.skipTest(f"Ryoku checkout not found at {RYOKU_ROOT}; set RYOKU_ROOT")
        builtin = set(re.findall(r"property bool ([a-z][A-Za-z0-9]*)Enabled\b", config.read_text()))
        self.assertTrue(builtin)
        self.assertLessEqual(builtin, RYOKU_WIDGET_PREFIXES)

    def test_ryoku_ipc_targets_are_reserved(self) -> None:
        quickshell = RYOKU_ROOT / "ryoku/shell/quickshell"
        if not quickshell.is_dir():
            self.skipTest(f"Ryoku checkout not found at {RYOKU_ROOT}; set RYOKU_ROOT")
        files = [(path.relative_to(quickshell).as_posix(), path) for path in sorted(quickshell.rglob("*.qml"))]
        found = ipc_targets(files)
        self.assertTrue(found)
        missing = sorted({f"{target} ({relative}:{line})" for relative, line, target in found
                          # Nomarchy still answers to `media`; reserve it with the version that renames it
                          if target not in RYOKU_IPC_TARGETS | {"media"}})
        self.assertEqual(missing, [], "add these Ryoku IPC targets to ipcTargets in tools/platform.json")


class WidgetPrefixTests(TreeTest):
    def widgets(self, item_id: str, prefixes: list[str], set_id: str = "", extra: dict | None = None) -> Path:
        item = self.tree.add("subshells", item_id)
        write(item / "qml/Widget.qml", "import QtQuick\nItem {}\n")
        roster = [{"id": f"w{index}", "prefix": prefix, "label": prefix, "kind": "card", "sizes": ["m"], **(extra or {})} for index, prefix in enumerate(prefixes)]
        write(item / "data/roster.json", json.dumps(roster))
        edit_toml(item, tail=f'\n[[provides.desktopWidgets]]\nid = "{set_id or item_id}"\nroster = "data/roster.json"\nwidget = "qml/Widget.qml"\n')
        return item

    def test_item_prefixes_pass(self) -> None:
        self.widgets("paper", ["paperClock", "paperNotes"])
        self.widgets("ii-p3drovfx", ["iiClock"])
        self.assertEqual(len(self.registry("subshells")["subshells"]), 2)

    def test_ryoku_widget_prefixes_are_refused(self) -> None:
        self.widgets("paper", ["paperClock", "clock"])
        self.assertFails("subshells", r"data/roster.json:\[1\].prefix: 'clock' is one of Ryoku's own widgets")

    def test_ii_prefixes_belong_to_ii_p3drovfx(self) -> None:
        self.widgets("paper", ["iiClock"])
        self.assertFails("subshells", r"data/roster.json:\[0\].prefix: ii\* prefixes belong to ii-p3drovfx")

    def test_prefixes_are_unique_across_the_store(self) -> None:
        self.widgets("first", ["sharedClock"])
        self.widgets("second", ["sharedClock"], "second-set")
        self.assertFails("subshells", r"subshells/second second-set: widget prefix 'sharedClock' is also used by subshells/first first")

    def test_prefixes_are_unique_within_an_item(self) -> None:
        self.widgets("paper", ["paperClock", "paperClock"])
        self.assertFails("subshells", r"subshells/paper paper: widget prefix 'paperClock' is also used by subshells/paper paper")

    def test_roster_style_reaches_the_manifest(self) -> None:
        item = self.widgets("paper", ["paperClock"], extra={"style": "original"})
        manifest = json.loads(generate_category(self.root, "subshells")[item / "manifest.json"])
        record = manifest["shell"]["provides"]["desktopWidgets"][0]["rosterRecords"][0]
        self.assertEqual(record["style"], "original")

    def test_roster_style_is_ryoku_or_original(self) -> None:
        self.widgets("paper", ["paperClock"], extra={"style": "fancy"})
        self.assertFails("subshells", r'data/roster.json:\[0\].style: expected "ryoku" or "original"')


class KindTests(TreeTest):
    def kit(self, tail: str = "", item_id: str = "kit") -> Path:
        item = self.tree.add("subshells", item_id)
        write(item / "qml/Clip.qml", "import QtQuick\nItem {}\n")
        edit_toml(item, tail=tail)
        return item

    def shell(self, item: Path) -> dict:
        return json.loads(generate_category(self.root, "subshells")[item / "manifest.json"])["shell"]

    def test_any_component_kind_can_be_declared(self) -> None:
        rows = "".join(f'\n[[provides.{kind}]]\nid = "kit-{kind.lower()}"\nname = "Kit"\nentry = "qml/Clip.qml"\nrequiresRuntime = true\n'
                       for kind, family in KIND_FAMILIES.items() if family in {"surface", "controller", "lock"})
        item = self.kit(rows)
        shell = self.shell(item)
        self.assertEqual(shell["provides"]["clipboard"], [{"id": "kit-clipboard", "name": "Kit", "entry": "qml/Clip.qml", "requiresRuntime": True}])
        registry = self.registry("subshells")["subshells"][0]
        self.assertEqual(registry["provides"]["lockscreen"], ["kit-lockscreen"])
        self.assertNotIn("desktopWidgets", shell["provides"])

    def test_unknown_kind_and_bar_rows_are_rejected(self) -> None:
        item = self.kit('\n[[provides.toaster]]\nid = "kit-toast"\nname = "Toast"\nentry = "qml/Clip.qml"\n')
        self.assertFails("subshells", r"provides.toaster: unknown kind")
        edit_toml(item, tail="")
        (item / "item.toml").write_text((item / "item.toml").read_text().replace("provides.toaster", "provides.bar"))
        self.assertFails("subshells", r"provides.bar: a bar is \[shell\] entry")

    def test_component_rows_need_an_entry(self) -> None:
        self.kit('\n[[provides.osd]]\nid = "kit-osd"\nname = "Kit"\n')
        self.assertFails("subshells", r"provides.osd\[0\].entry: missing required field")

    def test_component_options_must_be_qml(self) -> None:
        item = self.kit('\n[[provides.sidebar]]\nid = "kit-side"\nname = "Kit"\nentry = "qml/Clip.qml"\noptions = "qml/side.txt"\n')
        write(item / "qml/side.txt", "x")
        self.assertFails("subshells", r"provides.sidebar\[0\].options: expected a QML file")

    def test_contribution_ids_are_unique_per_kind_across_the_store(self) -> None:
        row = '\n[[provides.clipboard]]\nid = "shared-clip"\nname = "Clip"\nentry = "qml/Clip.qml"\n'
        self.kit(row, "first")
        second = self.kit(row, "second")
        self.assertFails("subshells", r"subshells/second: provides.clipboard id 'shared-clip' is already provided by subshells/first")
        (second / "item.toml").write_text((second / "item.toml").read_text().replace("provides.clipboard", "provides.overview"))
        self.assertEqual(len(self.registry("subshells")["subshells"]), 2)

    def test_recording_is_an_owned_surface(self) -> None:
        item = self.kit()
        (item / "item.toml").write_text((item / "item.toml").read_text().replace("owns = []", 'owns = ["recording"]'))
        self.assertEqual(self.shell(item)["owns"], ["recording"])


class DataKindTests(TreeTest):
    def item(self, kind: str, value: object, row: str = "") -> Path:
        item = self.tree.add("subshells", "kit")
        write(item / "qml/Clip.qml", "import QtQuick\nItem {}\n")
        folder = {"preset": "presets", "colorscheme": "colorschemes", "settings": "settings"}[kind]
        write(item / f"data/{folder}/kit-{kind}.json", json.dumps(value))
        edit_toml(item, tail=f'\n[[provides.{kind}]]\nid = "kit-{kind}"\nname = "Kit"\nfile = "data/{folder}/kit-{kind}.json"\n' + row)
        return item

    def shell(self, item: Path) -> dict:
        return json.loads(generate_category(self.root, "subshells")[item / "manifest.json"])["shell"]

    def clip(self) -> str:
        return '\n[[provides.clipboard]]\nid = "kit-clip"\nname = "Clip"\nentry = "qml/Clip.qml"\n'

    def test_preset_is_inlined(self) -> None:
        item = self.item("preset", PRESET, self.clip())
        row, = self.shell(item)["provides"]["preset"]
        self.assertEqual(row["data"], PRESET)
        self.assertEqual(row["file"], "data/presets/kit-preset.json")

    def test_preset_rejects_appearance_and_selection_keys(self) -> None:
        for key in ("theme.design", "theme.theme", "themePalette", "designs.clipboard", "barStyle", "dock.design"):
            with self.subTest(key=key):
                self.item("preset", {"settings": {key: "x"}})
                self.assertFails("subshells", rf"data/presets/kit-preset.json:settings.{key}: palette, light/dark and design belong to Settings")
                self.tearDown()
                self.setUp()

    def test_preset_rejects_unknown_fields_and_kinds(self) -> None:
        self.item("preset", {"palette": {}, "components": {"toaster": "x", "colorscheme": "y"}})
        with self.assertRaises(Exception) as caught:
            generate_category(self.root, "subshells")
        message = str(caught.exception)
        self.assertIn("palette: unknown field", message)
        self.assertIn("components.toaster: unknown kind", message)
        self.assertIn("components.colorscheme: data kinds are not selected", message)

    def test_preset_selects_only_this_items_parts(self) -> None:
        self.item("preset", {"components": {"clipboard": "foreign-clip"}}, self.clip())
        self.assertFails("subshells", r"kit-preset.json:components.clipboard: selection is not provided by this item")

    def test_preset_bar_selection_needs_a_standalone_bar(self) -> None:
        item = self.item("preset", {"components": {"bar": "kit"}})
        self.assertFails("subshells", r"components.bar: selects this item's own bar")
        path = item / "item.toml"
        path.write_text(path.read_text().replace("frameHost =", "standaloneBar = true\nframeHost =", 1))
        self.assertEqual(self.shell(item)["provides"]["preset"][0]["data"]["components"], {"bar": "kit"})

    def test_default_preset_belongs_to_its_item(self) -> None:
        item = self.item("preset", PRESET, self.clip())
        path = item / "item.toml"
        path.write_text(path.read_text().replace('id = "kit-preset"', 'id = "other-default"'))
        self.assertFails("subshells", r"kit-preset.json:id: only kit-default names this item's default preset")
        path.write_text(path.read_text().replace('id = "other-default"', 'id = "kit-default"'))
        self.assertEqual(self.shell(item)["provides"]["preset"][0]["id"], "kit-default")

    def test_component_only_items_have_no_default_preset(self) -> None:
        item = self.item("preset", {"components": {}})
        path = item / "item.toml"
        text = path.read_text().replace('id = "kit-preset"', 'id = "kit-default"')
        path.write_text(text.replace("frameHost =", "standaloneBar = true\ncomponentsOnly = true\nframeHost =", 1))
        self.assertFails("subshells", r"shell.preset: component-only packages do not declare a full preset")

    def system_item(self, system: dict) -> Path:
        scheme = '\n[[provides.colorscheme]]\nid = "kit-night"\nname = "Night"\nfile = "data/colorschemes/kit-night.json"\n'
        item = self.item("preset", dict(PRESET, system=system), self.clip() + scheme)
        write(item / "data/colorschemes/kit-night.json", json.dumps(SCHEME))
        return item

    def test_preset_system_block_is_inlined(self) -> None:
        item = self.system_item(SYSTEM)
        write(item / "data/wallpapers/dunes.png", "png")
        self.assertEqual(self.shell(item)["provides"]["preset"][0]["data"]["system"], SYSTEM)

    def test_preset_system_shape(self) -> None:
        item = self.system_item(SYSTEM)
        write(item / "data/wallpapers/dunes.png", "png")
        windows = SYSTEM["windows"]
        for system, pattern in (
            (dict(SYSTEM, cursor="x"), r"kit-preset.json:system.cursor: unknown field"),
            (dict(SYSTEM, mode="dim"), r"system.mode: expected \"dark\" or \"light\" or \"oled\""),
            (dict(SYSTEM, windows=dict(windows, activeBorder="primaryFixed")), r"system.windows.activeBorder: expected a palette role"),
            (dict(SYSTEM, windows=dict(windows, inactiveBorder="#abc")), r"system.windows.inactiveBorder: expected a palette role"),
            (dict(SYSTEM, windows=dict(windows, gapsIn=-1)), r"system.windows.gapsIn: expected a whole number"),
            (dict(SYSTEM, windows=dict(windows, layout="dwindle")), r"system.windows.layout: unknown field"),
            (dict(SYSTEM, windows=dict(windows, shadow={"opacity": 2})), r"system.windows.shadow.opacity: expected a number from 0 to 1"),
            (dict(SYSTEM, windows=dict(windows, blur={"enabled": 1})), r"system.windows.blur.enabled: expected true or false"),
            (dict(SYSTEM, fonts={"ui": ""}), r"system.fonts.ui: expected a font family name"),
            (dict(SYSTEM, fonts={"uiSize": 0}), r"system.fonts.uiSize: expected a size > 0"),
            ("dark", r"kit-preset.json:system: expected an object"),
        ):
            with self.subTest(pattern=pattern):
                write(item / "data/presets/kit-preset.json", json.dumps(dict(PRESET, system=system)))
                self.assertFails("subshells", pattern)

    def test_preset_system_names_this_items_scheme_and_files(self) -> None:
        item = self.system_item(dict(SYSTEM, colorscheme="other-night"))
        write(item / "data/wallpapers/dunes.png", "png")
        self.assertFails("subshells", r"kit-preset.json:system.colorscheme: names no colorscheme this item provides")
        write(item / "data/presets/kit-preset.json", json.dumps(dict(PRESET, system=dict(SYSTEM, wallpaper="data/wallpapers/gone.png"))))
        self.assertFails("subshells", r"kit-preset.json:system.wallpaper: file does not exist")
        write(item / "data/other/dunes.png", "png")
        write(item / "data/presets/kit-preset.json", json.dumps(dict(PRESET, system=dict(SYSTEM, wallpaper="data/other/dunes.png"))))
        self.assertFails("subshells", r"kit-preset.json:system.wallpaper: must be inside data/wallpapers/")

    def test_colorscheme_shape(self) -> None:
        item = self.item("colorscheme", SCHEME)
        self.assertEqual(self.shell(item)["provides"]["colorscheme"][0]["data"], SCHEME)
        for value, pattern in (
            ({"dark": {"mPrimary": "#3584e4", "mSurface": "#242424"}}, r"dark.mOnSurface: missing required role"),
            ({"light": {**SCHEME["dark"], "mOutline": "red"}}, r"light.mOutline: expected #rrggbb"),
            ({"dark": {**SCHEME["dark"], "mAccent": "#000000"}}, r"dark.mAccent: unknown role"),
            ({"name": "x"}, r"name: unknown field"),
        ):
            with self.subTest(pattern=pattern):
                write(item / "data/colorschemes/kit-colorscheme.json", json.dumps(value))
                self.assertFails("subshells", pattern)

    def test_settings_descriptor_shape(self) -> None:
        item = self.item("settings", DESCRIPTOR)
        self.assertEqual(self.shell(item)["provides"]["settings"][0]["data"], DESCRIPTOR)
        page = DESCRIPTOR["pages"][0]
        broken = [
            ({**DESCRIPTOR, "prefix": "theme"}, r"prefix: palette, light/dark and design"),
            ({**DESCRIPTOR, "store": "item"}, r"prefix: only used with store \"shell\""),
            ({k: v for k, v in DESCRIPTOR.items() if k != "prefix"}, r"prefix: store \"shell\" needs"),
            ({**DESCRIPTOR, "pages": [{**page, "rows": [{**page["rows"][0], "control": "color"}]}]}, r"rows\[0\].control: colour controls are not allowed"),
            ({**DESCRIPTOR, "pages": [{**page, "rows": [{**page["rows"][0], "control": "dial"}]}]}, r"rows\[0\].control: expected one of"),
            ({**DESCRIPTOR, "pages": [{**page, "rows": [{**page["rows"][2], "options": []}]}]}, r"rows\[0\].options: expected a non-empty array"),
            ({**DESCRIPTOR, "pages": [{**page, "rows": [{**page["rows"][1], "default": 40}]}]}, r"rows\[0\].default: expected a number between min and max"),
            ({**DESCRIPTOR, "pages": [{**page, "rows": [{**page["rows"][0], "section": "nowhere"}]}]}, r"rows\[0\].section: not one of"),
            ({**DESCRIPTOR, "schema": 2}, r"schema: expected 1"),
        ]
        for value, pattern in broken:
            with self.subTest(pattern=pattern):
                write(item / "data/settings/kit-settings.json", json.dumps(value))
                self.assertFails("subshells", pattern)

    def test_settings_can_embed_a_page_instead(self) -> None:
        item = self.item("settings", DESCRIPTOR)
        path = item / "item.toml"
        path.write_text(path.read_text().replace('file = "data/settings/kit-settings.json"', 'entry = "qml/Clip.qml"'))
        row, = self.shell(item)["provides"]["settings"]
        self.assertEqual(row["entry"], "qml/Clip.qml")
        self.assertNotIn("data", row)
        path.write_text(path.read_text().replace('entry = "qml/Clip.qml"', 'entry = "qml/Clip.qml"\nfile = "data/settings/kit-settings.json"'))
        self.assertFails("subshells", r"provides.settings\[0\].file: set file .* or entry")

    def test_data_kinds_use_json_files_under_data(self) -> None:
        item = self.item("colorscheme", SCHEME)
        path = item / "item.toml"
        path.write_text(path.read_text().replace('file = "data/colorschemes/kit-colorscheme.json"', 'entry = "qml/Clip.qml"'))
        self.assertFails("subshells", r"provides.colorscheme\[0\].entry: data kinds use file")
        path.write_text(path.read_text().replace('entry = "qml/Clip.qml"', 'file = "qml/Clip.qml"'))
        self.assertFails("subshells", r"provides.colorscheme\[0\].file: must be inside data/")


class DiscoveryTests(TreeTest):
    def setUp(self) -> None:
        super().setUp()
        self.item = self.tree.add("subshells", "kit")

    def shell(self) -> dict:
        return json.loads(generate_category(self.root, "subshells")[self.item / "manifest.json"])["shell"]

    def test_component_folders_become_contributions(self) -> None:
        write(self.item / "qml/components/osd/kit-osd/Main.qml", "import QtQuick\nItem {}\n")
        write(self.item / "qml/components/clipboard/kit-clip/Main.qml", "import QtQuick\nItem {}\n")
        write(self.item / "qml/components/clipboard/kit-clip/Options.qml", "import QtQuick\nItem {}\n")
        write(self.item / "qml/components/clipboard/kit-clip/component.toml",
              'name = "Kit Clipboard"\ndescription = "History."\noptions = "qml/components/clipboard/kit-clip/Options.qml"\n')
        # Folders that are not kinds, or have no Main.qml, are ordinary item code.
        write(self.item / "qml/components/controls/Button.qml", "import QtQuick\nItem {}\n")
        write(self.item / "qml/components/osd/helpers/Bits.qml", "import QtQuick\nItem {}\n")
        provides = self.shell()["provides"]
        self.assertEqual(provides["osd"], [{"id": "kit-osd", "name": "Kit Osd", "entry": "qml/components/osd/kit-osd/Main.qml"}])
        self.assertEqual(provides["clipboard"], [{
            "id": "kit-clip", "name": "Kit Clipboard", "description": "History.",
            "entry": "qml/components/clipboard/kit-clip/Main.qml",
            "options": "qml/components/clipboard/kit-clip/Options.qml",
        }])
        self.assertEqual(self.registry("subshells")["subshells"][0]["provides"], {"clipboard": ["kit-clip"], "osd": ["kit-osd"]})

    def test_hand_written_rows_win(self) -> None:
        write(self.item / "qml/components/overview/kit-over/Main.qml", "import QtQuick\nItem {}\n")
        edit_toml(self.item, tail='\n[[provides.overview]]\nid = "kit-over"\nname = "Hand"\nentry = "qml/Scene.qml"\n')
        self.assertEqual(self.shell()["provides"]["overview"], [{"id": "kit-over", "name": "Hand", "entry": "qml/Scene.qml"}])

    def test_component_metadata_is_validated(self) -> None:
        write(self.item / "qml/components/polkit/kit-auth/Main.qml", "import QtQuick\nItem {}\n")
        write(self.item / "qml/components/polkit/kit-auth/component.toml", 'id = "other"\n')
        self.assertFails("subshells", r"kit-auth/component.toml:id: unknown field")
        write(self.item / "qml/components/polkit/kit-auth/component.toml", 'screenshots = ["screenshots/missing.webp"]\n')
        self.assertFails("subshells", r"kit-auth/component.toml:screenshots: file does not exist")

    def test_folder_names_are_contribution_ids(self) -> None:
        write(self.item / "qml/components/powerMenu/Bad_Name/Main.qml", "import QtQuick\nItem {}\n")
        self.assertFails("subshells", r"Bad_Name/component.toml:id: invalid id")

    def test_widget_and_data_kinds_are_not_discovered_from_folders(self) -> None:
        write(self.item / "qml/components/desktopWidgets/kit-set/Main.qml", "import QtQuick\nItem {}\n")
        write(self.item / "qml/components/preset/kit-set/Main.qml", "import QtQuick\nItem {}\n")
        self.assertEqual(self.shell()["provides"], {})

    def test_derived_data_rows_merge_under_hand_written_rows(self) -> None:
        write(self.item / "data/colorschemes/kit-dawn.json", json.dumps(SCHEME))
        write(self.item / "data/colorschemes/kit-dusk.json", json.dumps(SCHEME))
        write(self.item / "data/upstream/contributions.json", json.dumps({
            "schema": 1,
            "colorscheme": [
                {"id": "kit-dawn", "name": "Dawn", "file": "data/colorschemes/kit-dawn.json", "source": "themes/dawn.json"},
                {"id": "kit-dusk", "name": "Dusk", "file": "data/colorschemes/kit-dusk.json", "source": "themes/dusk.json"},
            ],
            "roster": {},
        }))
        edit_toml(self.item, tail='\n[[provides.colorscheme]]\nid = "kit-dusk"\nname = "Dusk (tuned)"\nfile = "data/colorschemes/kit-dusk.json"\n')
        rows = self.shell()["provides"]["colorscheme"]
        self.assertEqual([(row["id"], row["name"]) for row in rows], [("kit-dawn", "Dawn"), ("kit-dusk", "Dusk (tuned)")])
        self.assertNotIn("source", rows[0])


class OriginTests(TreeTest):
    def test_ryoku_original_items_name_no_upstream(self) -> None:
        item = self.tree.add("subshells", "home-made")
        edit_toml(item, top='origin = "ryoku-original"')
        self.assertEqual(self.registry("subshells")["subshells"][0]["origin"], "ryoku-original")
        edit_toml(item, top='upstream = "https://example.org/x"')
        self.assertFails("subshells", r"item.toml:upstream: a ryoku-original item has no upstream")

    def test_origin_values(self) -> None:
        item = self.tree.add("subshells", "ported")
        edit_toml(item, top='origin = "upstream"')
        self.assertFails("subshells", r"item.toml:upstream: required with origin = 'upstream'")
        (item / "item.toml").write_text((item / "item.toml").read_text().replace('"upstream"', '"elsewhere"'))
        self.assertFails("subshells", r"item.toml:origin: expected")

    def test_store_owned_items_are_ryoku_original(self) -> None:
        import tomllib
        ricelin = tomllib.loads((REPO_ROOT / "subshells/ricelin/item.toml").read_text())
        self.assertEqual(ricelin.get("origin"), "upstream")
        self.assertEqual(ricelin.get("upstream"), "https://github.com/Gakuseei/Ricelin")
        for item_id in ("karuma", "orbit", "sukunabikona"):
            metadata = tomllib.loads((REPO_ROOT / "subshells" / item_id / "item.toml").read_text())
            self.assertEqual(metadata.get("origin"), "ryoku-original", item_id)
            self.assertNotIn("upstream", metadata, item_id)


class PlatformNameTests(TreeTest):
    def qml(self, body: str) -> None:
        item = self.tree.add("subshells", "names")
        write(item / "qml/Ipc.qml", "import QtQuick\nimport Quickshell\nimport Quickshell.Io\nItem {\n" + body + "\n}\n")

    def test_ryoku_ipc_targets_are_reserved(self) -> None:
        for target in ("shell", "desktop", "kit", "phone", "stage-settings", "osd", "kairos", "battery-alerts-native"):
            with self.subTest(target=target):
                self.qml(f'    IpcHandler {{\n        target: "{target}"\n        function open(): void {{}}\n    }}')
                self.assertFails("subshells", rf"qml/Ipc.qml:5: IPC target '{target}' belongs to Ryoku")
                self.tearDown()
                self.setUp()

    def test_conditional_and_bus_targets_are_checked(self) -> None:
        self.qml('    BusIpcHandler { target: root.primary ? "hub" : "names-hub" }')
        self.assertFails("subshells", r"IPC target 'hub' belongs to Ryoku")

    def test_item_targets_and_strings_pass(self) -> None:
        self.qml('    IpcHandler {\n        target: "names-phone"\n        function call(): string { return "shell"; }\n    }\n    property string label: "kit"')
        self.assertEqual(len(self.registry("subshells")["subshells"]), 1)

    def test_wrapped_handlers_are_checked(self) -> None:
        item = self.tree.add("subshells", "names")
        write(item / "qml/Ipc.qml", "import QtQuick\nimport Quickshell.Io\n\n// The item's own handler type.\nIpcHandler {\n    property bool wanted: true\n}\n")
        write(item / "qml/LoudIpc.qml", "import QtQuick\n\nIpc {\n    property int volume: 1\n}\n")
        write(item / "qml/Osd.qml", 'import QtQuick\n\nItem {\n    LoudIpc {\n        target: "osd"\n    }\n    Ipc { target: "names-osd" }\n}\n')
        self.assertFails("subshells", r"qml/Osd.qml:4: IPC target 'osd' belongs to Ryoku")

    def test_components_that_are_not_handlers_pass(self) -> None:
        item = self.tree.add("subshells", "names")
        write(item / "qml/Panel.qml", 'import QtQuick\n\nItem {\n    IpcHandler { target: "names-panel" }\n}\n')
        write(item / "qml/Bar.qml", 'import QtQuick\n\nItem {\n    Panel { property string target: "osd" }\n}\n')
        self.assertEqual(len(self.registry("subshells")["subshells"]), 1)

    def test_shortcuts_stay_out_of_ryokus_appid(self) -> None:
        self.qml('    GlobalShortcut { name: "barToggle"; description: "Own bar" }')
        self.assertEqual(len(self.registry("subshells")["subshells"]), 1)
        self.tearDown()
        self.setUp()
        self.qml('    GlobalShortcut {\n        appid: "ryoku"\n        name: "launcher"\n    }')
        self.assertFails("subshells", r"GlobalShortcut appid 'ryoku' is reserved for Ryoku's 'launcher' shortcut")


FONT_ROW = '''
[[fonts]]
family = "Kit Sans"
files = ["data/fonts/KitSans-wght.ttf"]
license = "OFL-1.1"
licenseFile = "data/fonts/OFL.txt"
'''


class FontTests(TreeTest):
    def item(self, row: str = FONT_ROW, notice: str = "Kit Sans: data/fonts/OFL.txt\n") -> Path:
        item = self.tree.add("subshells", "kit")
        (item / "data/fonts").mkdir(parents=True)
        (item / "data/fonts/KitSans-wght.ttf").write_bytes(b"\x00\x01\x00\x00" + b"\x00" * 60)
        write(item / "data/fonts/OFL.txt", "SIL Open Font License 1.1\n")
        if notice:
            write(item / "NOTICE", notice)
        edit_toml(item, tail=row)
        return item

    def manifest(self, item: Path) -> dict:
        return json.loads(generate_category(self.root, "subshells")[item / "manifest.json"])

    def test_fonts_reach_the_manifest_shell(self) -> None:
        manifest = self.manifest(self.item())
        self.assertEqual(manifest["shell"]["fonts"], [{"family": "Kit Sans", "files": ["data/fonts/KitSans-wght.ttf"],
                                                       "license": "OFL-1.1", "licenseFile": "data/fonts/OFL.txt"}])
        self.assertNotIn("fonts", manifest)
        self.assertNotIn("data/fonts/KitSans-wght.ttf", manifest["parts"]["core"]["files"])
        self.assertIn("data/fonts/KitSans-wght.ttf", manifest["parts"]["desktop"]["files"])

    def test_items_without_fonts_carry_none(self) -> None:
        item = self.tree.add("subshells", "plain")
        self.assertNotIn("fonts", self.manifest(item)["shell"])

    def test_font_rows_are_validated(self) -> None:
        for row, pattern in (
            (FONT_ROW.replace('"OFL-1.1"', '"GPL-3.0"'), r"fonts\[0\].license: expected one of OFL-1.1, Apache-2.0, MIT"),
            (FONT_ROW.replace("KitSans-wght.ttf", "KitSans.woff2"), r"fonts\[0\].files\[0\]: expected a .ttf or .otf file"),
            (FONT_ROW.replace("KitSans-wght.ttf", "Gone.ttf"), r"fonts\[0\].files\[0\]: file does not exist"),
            (FONT_ROW.replace("data/fonts/OFL.txt", "data/fonts/LICENSE.txt"), r"fonts\[0\].licenseFile: file does not exist"),
            (FONT_ROW.replace('family = "Kit Sans"\n', ""), r"fonts\[0\].family: expected a non-empty string"),
            (FONT_ROW.replace('license = "OFL-1.1"', 'license = "OFL-1.1"\nweight = 400'), r"fonts\[0\].weight: unknown field"),
            (FONT_ROW + FONT_ROW, r"fonts\[1\].family: 'Kit Sans' is already declared"),
        ):
            with self.subTest(pattern=pattern):
                self.item(row)
                self.assertFails("subshells", pattern)
                self.tearDown()
                self.setUp()

    def test_font_files_must_be_fonts(self) -> None:
        item = self.item()
        (item / "data/fonts/KitSans-wght.ttf").write_bytes(b"<html>")
        self.assertFails("subshells", r"fonts\[0\].files\[0\]: is not a TTF font")

    def test_fonts_need_a_credit(self) -> None:
        self.item(notice="")
        self.assertFails("subshells", r"fonts\[0\]: NOTICE or PROVENANCE.txt must credit 'Kit Sans' and name data/fonts/OFL.txt")
        self.tearDown()
        self.setUp()
        item = self.item(notice="")
        write(item / "PROVENANCE.txt", "Kit Sans from example.org, licence data/fonts/OFL.txt\n")
        self.assertEqual(self.manifest(item)["shell"]["fonts"][0]["family"], "Kit Sans")


if __name__ == "__main__":
    unittest.main()
