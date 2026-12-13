from __future__ import annotations

import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from ryostore_tools.datakinds import colorscheme_problems, preset_problems, settings_problems
from ryostore_tools.upstream.derive import derive
from ryostore_tools.upstream.extractors.jsliteral import LiteralError, read_var
from ryostore_tools.upstream.extractors.model import DeriveError

# Excerpts of Axenide/Ambxst 730f0f7b: assets/colors/Nord/dark.json (the roles
# derive reads plus a few it does not), config/defaults/*.js and
# assets/presets/<Name>/*.json.
ROLES = {
    "background": "#2d333e", "primary": "#8eaac7", "overPrimary": "#27303a", "secondary": "#bf9fb9",
    "overSecondary": "#362b34", "tertiary": "#96c8d6", "overTertiary": "#223034", "error": "#c57179",
    "overError": "#351b1e", "surface": "#343a46", "overSurface": "#D8DEE9", "surfaceVariant": "#4d525d",
    "overSurfaceVariant": "#d5dbe7", "outline": "#6a707b", "shadow": "#000000", "redSource": "#BF616A",
}
LIGHT = dict(ROLES, surface="#eceff4", overSurface="#2e3440", primary="#5e81ac")

BAR_JS = """.pragma library

var data = {
    "position": "top",
    "launcherIconSize": 24,
    "screenList": [],
    "barColor": [["surface", 0.0]],
    "frameEnabled": false
}
"""
THEME_JS = """.pragma library

var data = {
    "lightMode": false,
    "roundness": 16,
    "shadowOpacity": 0.5,
    "shadowXOffset": 0,
    "srBg": {
        "label": "Background",
        "gradient": [["background", 0.0]],
        "opacity": 1.0
    }
}
"""
SYSTEM_JS = """.pragma library

var data = {
    "disks": ["/"],
    "pomodoro": {
        "workTime": 1500,
        "autoStart": false
    }
}
"""
AI_JS = """.pragma library

var data = {
    "extraModels": []
}
"""
NOTCH_JS = """.pragma library

var data = {
    "theme": "default",
    "customText": "Ambxst"
}
"""

INTEGRATION = {
    "schema": 2, "enabled": True, "reason": "", "origin": "upstream",
    "upstreams": [{"repo": "Axenide/Ambxst", "branch": "main", "revision": "a" * 40}],
    "rules": [
        {"from": "assets/colors/**", "to": "data/source/colors/**"},
        {"from": "assets/presets/**", "to": "data/source/presets/**"},
        {"from": "config/**", "to": "qml/config/**"},
    ],
    "exceptions": {}, "excluded": {}, "adapters": [], "identityExclusions": {}, "bindingSources": [],
}
SCHEMES = {"extractor": "ambxst-colour-schemes", "from": "assets/colors/*/*.json"}
COMPONENTS = {"bar": "oxta", "dock": "oxta-dock", "launcher": "oxta-launcher"}
PRESETS = {
    "extractor": "ambxst-preset-dirs", "from": "assets/presets/*/*.json", "prefix": "oxta",
    "rename": {"Ambxst Default": "default"},
    "drop": {"compositor": "Ryoku's provider owns it.", "theme.lightMode": "Light or dark belongs to Settings."},
    "components": COMPONENTS,
}
WALLPAPER_PAGE = {"id": "wallpaper", "title": "Wallpaper", "rows": [
    {"id": "wallpaper-tintEnabled", "label": "Tint wallpaper", "key": "wallpaper.tintEnabled", "control": "toggle", "default": False}]}
SETTINGS = {
    "extractor": "ambxst-config-settings", "from": "config/defaults/*.js", "prefix": "oxta", "name": "0xta",
    "skip": {"ai": "Ryoku Ask replaces the assistant."},
    "hide": {"bar.screenList": "Per-output list.", "bar.barColor": "Colour roles come from Ryoku's palette.",
             "theme.lightMode": "Light or dark belongs to Settings.", "theme.sr*": "Style variants.",
             "system.disks": "Ryoku Sysinfo reads the disks."},
    "options": {"bar.position": ["top", "bottom", "left", "right"], "notch.theme": ["default", "island"]},
    "defaults": {"notch.customText": "0xta"},
    "ranges": {"theme.roundness": [0, 40]},
    "extra": [WALLPAPER_PAGE],
}
# Excerpts of assets/presets/Retro/{compositor,theme}.json with the colours and
# sync toggles varied so every derivation branch is visible.
SYNCED_COMPOSITOR = {
    "activeBorderColor": ["primaryFixed", "greenContainer"], "inactiveBorderColor": ["surfaceContainerHigh"],
    "borderAngle": 45, "borderSize": 2, "rounding": 16, "gapsIn": 2, "gapsOut": 4, "layout": "dwindle",
    "syncRoundness": True, "syncBorderWidth": True, "syncBorderColor": False, "syncShadowOpacity": True, "syncShadowColor": True,
    "shadowEnabled": True, "shadowRange": 0, "shadowOpacity": 0.5, "shadowColor": "shadow", "shadowOffset": "4 4",
    "blurEnabled": True, "blurSize": 4, "blurPasses": 2, "blurXray": False,
}
RETRO_THEME = {
    "lightMode": True, "oledMode": True, "roundness": 0, "font": "Terminus", "fontSize": 8, "monoFont": "Terminus",
    "monoFontSize": 8, "shadowOpacity": 0, "shadowColor": "#0D75BC", "srBg": {"border": ["outline", 1], "opacity": 1},
}
SYSTEM_PRESETS = dict(PRESETS, rename={}, system=["windows", "fonts", "mode", "colorscheme"], drop={
    "compositor": "Window settings go to the system block.", "theme.lightMode": "System mode.", "theme.oledMode": "System mode."})


def write(root: Path, relative: str, content: str) -> Path:
    path = root / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")
    return path


def entry(base: dict, **changes) -> dict:
    return json.loads(json.dumps(dict(base, **changes)))


class ReadVarTests(unittest.TestCase):
    def test_reads_pragma_library_data(self):
        self.assertEqual(read_var(SYSTEM_JS, "data"), {"disks": ["/"], "pomodoro": {"workTime": 1500, "autoStart": False}})
        self.assertIsInstance(read_var(THEME_JS, "data")["shadowOpacity"], float)

    def test_needs_exactly_one_declaration(self):
        with self.assertRaises(LiteralError):
            read_var(".pragma library\n", "data")
        with self.assertRaises(LiteralError):
            read_var(BAR_JS + BAR_JS, "data")


class AmbxstDeriveTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        root = Path(self.temp.name)
        self.upstream = root / "upstream"
        self.item = root / "oxta"
        write(self.item, "item.toml", 'id = "oxta"\n')

    def tearDown(self):
        self.temp.cleanup()

    def upstream_file(self, relative: str, content) -> None:
        write(self.upstream, relative, content if isinstance(content, str) else json.dumps(content))

    def run_upstream(self, *entries: dict) -> dict:
        return derive(self.item, {"derive": list(entries)}, self.upstream, write=False)

    # colour schemes

    def test_dark_and_light_merge_into_one_scheme(self):
        write(self.item, "data/source/colors/Rose Pine/dark.json", json.dumps(ROLES))
        write(self.item, "data/source/colors/Rose Pine/light.json", json.dumps(LIGHT))
        write(self.item, "data/source/colors/Rose Pine/dark", "#2E3440\n")
        write(self.item, "data/source/colors/Nord/dark.json", json.dumps(ROLES))
        result = derive(self.item, dict(INTEGRATION, derive=[SCHEMES]), None)
        self.assertEqual(result["colorschemes"], [
            {"id": "oxta-nord", "name": "Nord", "file": "data/colorschemes/oxta-nord.json"},
            {"id": "oxta-rose-pine", "name": "Rose Pine", "file": "data/colorschemes/oxta-rose-pine.json"},
        ])
        scheme = json.loads((self.item / "data/colorschemes/oxta-rose-pine.json").read_text())
        self.assertEqual(list(scheme), ["dark", "light"])
        self.assertEqual(colorscheme_problems(scheme), [])
        self.assertEqual(scheme["dark"], {
            "mPrimary": "#8eaac7", "mOnPrimary": "#27303a", "mSecondary": "#bf9fb9", "mOnSecondary": "#362b34",
            "mTertiary": "#96c8d6", "mOnTertiary": "#223034", "mError": "#c57179", "mOnError": "#351b1e",
            "mSurface": "#343a46", "mOnSurface": "#d8dee9", "mSurfaceVariant": "#4d525d",
            "mOnSurfaceVariant": "#d5dbe7", "mOutline": "#6a707b", "mShadow": "#000000"})
        self.assertEqual(scheme["light"]["mSurface"], "#eceff4")
        nord = json.loads((self.item / "data/colorschemes/oxta-nord.json").read_text())
        self.assertEqual(list(nord), ["dark"])
        again = derive(self.item, dict(INTEGRATION, derive=[SCHEMES]), None, write=False)
        self.assertEqual(again["changed"], [])

    def test_scheme_strictness(self):
        self.upstream_file("assets/colors/Nord/dark.json", dict(ROLES, overPrimary="blue"))
        with self.assertRaisesRegex(DeriveError, "overPrimary"):
            self.run_upstream(SCHEMES)
        self.upstream_file("assets/colors/Nord/dark.json", {k: v for k, v in ROLES.items() if k != "outline"})
        with self.assertRaisesRegex(DeriveError, "outline"):
            self.run_upstream(SCHEMES)
        self.upstream_file("assets/colors/Nord/dark.json", ROLES)
        self.upstream_file("assets/colors/Nord/dim.json", ROLES)
        with self.assertRaisesRegex(DeriveError, "dark.json or light.json"):
            self.run_upstream(SCHEMES)

    def test_two_palettes_of_one_mode_and_stem_fail(self):
        self.upstream_file("assets/colors/Rose Pine/dark.json", ROLES)
        self.upstream_file("assets/colors/Rose-Pine/dark.json", ROLES)
        with self.assertRaisesRegex(DeriveError, "duplicate derived dark"):
            self.run_upstream(SCHEMES)

    # presets

    def write_presets(self) -> None:
        self.upstream_file("assets/presets/Ambxst Default/info.json", {"author": "Axenide", "authorUrl": "https://axeni.de"})
        self.upstream_file("assets/presets/Ambxst Default/bar.json", {"position": "top", "screenList": []})
        self.upstream_file("assets/presets/Ambxst Default/theme.json",
                           {"lightMode": False, "roundness": 16, "srBg": {"gradient": [["background", 0]], "opacity": 1}})
        self.upstream_file("assets/presets/Ambxst Default/compositor.json", {"gapsIn": 2})
        self.upstream_file("assets/presets/Caelestiax/bar.json", {"position": "left"})

    def test_presets_rename_select_components_and_prefix_settings(self):
        self.write_presets()
        result = self.run_upstream(PRESETS)
        self.assertEqual(result["presets"], [
            {"id": "oxta-default", "name": "Ambxst Default", "file": "data/presets/oxta-default.json", "description": "By Axenide."},
            {"id": "oxta-caelestiax", "name": "Caelestiax", "file": "data/presets/oxta-caelestiax.json"},
        ])
        self.assertEqual(result["warnings"], [])

    def test_preset_file_content(self):
        for relative in ("info.json", "bar.json", "theme.json", "compositor.json"):
            source = {"info.json": {"author": "Axenide"}, "bar.json": {"position": "top", "screenList": []},
                      "theme.json": {"lightMode": False, "roundness": 16, "srBg": {"opacity": 1}},
                      "compositor.json": {"gapsIn": 2}}[relative]
            write(self.item, f"data/source/presets/Ambxst Default/{relative}", json.dumps(source))
        derive(self.item, dict(INTEGRATION, derive=[PRESETS]), None)
        preset = json.loads((self.item / "data/presets/oxta-default.json").read_text())
        self.assertEqual(preset, {"components": COMPONENTS, "settings": {
            "oxta.bar.position": "top", "oxta.bar.screenList": [],
            "oxta.theme.roundness": 16, "oxta.theme.srBg.opacity": 1}})
        self.assertEqual(preset_problems(preset), [])

    def test_preset_stem_loses_the_item_prefix(self):
        self.upstream_file("assets/presets/Oxta Retro/bar.json", {"position": "top"})
        result = self.run_upstream(entry(PRESETS, rename={}))
        self.assertEqual([row["id"] for row in result["presets"]], ["oxta-retro"])
        without = self.run_upstream(entry(PRESETS, rename={}, components={}))
        self.assertEqual(without["presets"][0]["id"], "oxta-retro")

    def test_preset_strictness(self):
        self.write_presets()
        with self.assertRaisesRegex(DeriveError, "theme"):
            self.run_upstream(entry(PRESETS, prefix=""))  # a bare `theme.*` key is Ryoku's palette
        with self.assertRaisesRegex(DeriveError, "components.osdd"):
            self.run_upstream(entry(PRESETS, components={"osdd": "oxta-osd"}))
        with self.assertRaisesRegex(DeriveError, "components.colorscheme"):
            self.run_upstream(entry(PRESETS, components={"colorscheme": "oxta-nord"}))
        with self.assertRaisesRegex(DeriveError, "unrecognised key 'components'"):
            self.run_upstream(dict(SCHEMES, components={}))
        self.upstream_file("assets/presets/Caelestiax/info.json", {"author": "Axenide", "license": "MIT"})
        with self.assertRaisesRegex(DeriveError, "license"):
            self.run_upstream(PRESETS)

    def test_unmatched_drop_and_rename_warn(self):
        self.write_presets()
        result = self.run_upstream(entry(PRESETS, rename={"Ambxst Default": "default", "Gone": "gone"},
                                         drop=dict(PRESETS["drop"], ai="Ryoku Ask.")))
        self.assertEqual(sorted(result["warnings"]), [
            "derive.drop.ai: matches no preset key", "derive[0].rename.Gone: matches no derived name or stem"])

    # the preset's system block

    def write_system_preset(self, root: Path, base: str, compositor: dict, theme: dict, **domains: dict) -> None:
        write(root, f"{base}/Retro/bar.json", json.dumps({"position": "top"}))
        write(root, f"{base}/Retro/compositor.json", json.dumps(compositor))
        write(root, f"{base}/Retro/theme.json", json.dumps(theme))
        for domain, value in domains.items():
            write(root, f"{base}/Retro/{domain}.json", json.dumps(value))

    def test_system_block_reads_presets_the_way_ambxst_applies_them(self):
        self.write_system_preset(self.item, "data/source/presets", SYNCED_COMPOSITOR, RETRO_THEME)
        result = derive(self.item, dict(INTEGRATION, derive=[SYSTEM_PRESETS]), None)
        self.assertEqual(result["warnings"], [])
        preset = json.loads((self.item / "data/presets/oxta-retro.json").read_text())
        self.assertEqual(list(preset), ["components", "settings", "system"])
        self.assertEqual(preset["system"], {
            "windows": {
                "gapsIn": 2, "gapsOut": 4,
                "rounding": 0,  # syncRoundness: theme.roundness
                "borderSize": 1,  # syncBorderWidth: theme.srBg.border[1]
                "activeBorder": "primary",  # first stop of [primaryFixed, greenContainer]
                "inactiveBorder": "surfaceVariant",  # surfaceContainerHigh
                # syncShadowColor: theme.shadowColor; opacity stays the compositor's
                "shadow": {"enabled": True, "range": 0, "opacity": 0.5, "color": "#0d75bc"},
                "blur": {"enabled": True, "size": 4, "passes": 2},
            },
            "fonts": {"ui": "Terminus", "uiSize": 8, "mono": "Terminus", "monoSize": 8},
            "mode": "light",  # lightMode wins over oledMode
        })
        self.assertEqual(preset_problems(preset), [])
        # Settings still carry 0xta's own theme keys; light/dark and the compositor do not reach them.
        self.assertEqual(preset["settings"]["oxta.theme.roundness"], 0)
        self.assertEqual(preset["settings"]["oxta.theme.font"], "Terminus")
        self.assertNotIn("oxta.theme.lightMode", preset["settings"])
        self.assertFalse(any(key.startswith("oxta.compositor.") for key in preset["settings"]))

    def test_system_block_without_sync_reads_the_compositor(self):
        compositor = dict(SYNCED_COMPOSITOR, syncRoundness=False, syncBorderWidth=False, syncBorderColor=True, syncShadowColor=False)
        theme = dict(RETRO_THEME, lightMode=False)
        self.write_system_preset(self.item, "data/source/presets", compositor, theme)
        derive(self.item, dict(INTEGRATION, derive=[SYSTEM_PRESETS]), None)
        system = json.loads((self.item / "data/presets/oxta-retro.json").read_text())["system"]
        self.assertEqual(system["windows"]["rounding"], 16)
        self.assertEqual(system["windows"]["borderSize"], 2)
        self.assertEqual(system["windows"]["activeBorder"], "outline")  # syncBorderColor: theme.srBg.border[0]
        self.assertEqual(system["windows"]["shadow"]["color"], "shadow")
        self.assertEqual(system["mode"], "oled")
        self.write_system_preset(self.item, "data/source/presets", compositor, dict(theme, oledMode=False))
        derive(self.item, dict(INTEGRATION, derive=[SYSTEM_PRESETS]), None)
        self.assertEqual(json.loads((self.item / "data/presets/oxta-retro.json").read_text())["system"]["mode"], "dark")

    def test_system_colorscheme_resolves_to_the_derived_scheme(self):
        write(self.item, "data/source/colors/Rose Pine/dark.json", json.dumps(ROLES))
        self.write_system_preset(self.item, "data/source/presets", SYNCED_COMPOSITOR, RETRO_THEME,
                                 wallpaper={"activeColorPreset": "Rose Pine"})
        derive(self.item, dict(INTEGRATION, derive=[SCHEMES, SYSTEM_PRESETS]), None)
        preset = json.loads((self.item / "data/presets/oxta-retro.json").read_text())
        self.assertEqual(preset["system"]["colorscheme"], "oxta-rose-pine")
        self.write_system_preset(self.item, "data/source/presets", SYNCED_COMPOSITOR, RETRO_THEME,
                                 wallpaper={"activeColorPreset": "Dracula"})
        with self.assertRaisesRegex(DeriveError, "system.colorscheme names 'Dracula', which no colorscheme entry derives"):
            derive(self.item, dict(INTEGRATION, derive=[SCHEMES, SYSTEM_PRESETS]), None, write=False)

    def test_font_families_map_to_the_shipped_family(self):
        self.write_system_preset(self.item, "data/source/presets", SYNCED_COMPOSITOR, RETRO_THEME)
        families = entry(SYSTEM_PRESETS, fontFamilies={"Terminus": "Terminus (TTF)"})
        result = derive(self.item, dict(INTEGRATION, derive=[families]), None)
        self.assertEqual(result["warnings"], [])
        preset = json.loads((self.item / "data/presets/oxta-retro.json").read_text())
        self.assertEqual(preset["system"]["fonts"], {"ui": "Terminus (TTF)", "uiSize": 8, "mono": "Terminus (TTF)", "monoSize": 8})
        self.assertEqual((preset["settings"]["oxta.theme.font"], preset["settings"]["oxta.theme.monoFont"]),
                         ("Terminus (TTF)", "Terminus (TTF)"))
        unused = derive(self.item, dict(INTEGRATION, derive=[entry(families, fontFamilies={"Gone": "Gone Sans"})]), None, write=False)
        self.assertEqual(unused["warnings"], ["derive.fontFamilies.Gone: matches no preset font"])

    def test_system_strictness(self):
        self.write_system_preset(self.upstream, "assets/presets", dict(SYNCED_COMPOSITOR, activeBorderColor=["overPrimary"]), RETRO_THEME)
        with self.assertRaisesRegex(DeriveError, r"\[Retro\]/compositor.json.activeBorderColor\[0\]: 'overPrimary'"):
            self.run_upstream(SYSTEM_PRESETS)
        self.write_system_preset(self.upstream, "assets/presets", dict(SYNCED_COMPOSITOR, gapsIn=2.5), RETRO_THEME)
        with self.assertRaisesRegex(DeriveError, "compositor.json.gapsIn: expected a whole number"):
            self.run_upstream(SYSTEM_PRESETS)
        self.write_system_preset(self.upstream, "assets/presets", SYNCED_COMPOSITOR, dict(RETRO_THEME, font=""))
        with self.assertRaisesRegex(DeriveError, "theme.json.font: expected a font family name"):
            self.run_upstream(SYSTEM_PRESETS)
        with self.assertRaisesRegex(DeriveError, "derive.system"):
            self.run_upstream(entry(SYSTEM_PRESETS, system=["windows", "wallpaper"]))

    # settings

    def write_defaults(self, root: Path, base: str) -> None:
        for name, text in (("ai", AI_JS), ("bar", BAR_JS), ("notch", NOTCH_JS), ("system", SYSTEM_JS), ("theme", THEME_JS)):
            write(root, f"{base}/{name}.js", text)

    def test_settings_descriptor(self):
        self.write_defaults(self.item, "qml/config/defaults")
        result = derive(self.item, dict(INTEGRATION, derive=[SETTINGS]), None)
        self.assertEqual(result["settings"], [{"id": "oxta-settings", "name": "0xta", "file": "data/settings/oxta-settings.json"}])
        self.assertEqual(result["warnings"], [])
        descriptor = json.loads((self.item / "data/settings/oxta-settings.json").read_text())
        self.assertEqual(settings_problems(descriptor), [])
        self.assertEqual({k: descriptor[k] for k in ("schema", "store", "prefix")}, {"schema": 1, "store": "shell", "prefix": "oxta"})
        self.assertEqual([page["id"] for page in descriptor["pages"]], ["bar", "notch", "system", "theme", "wallpaper"])
        bar, notch, system, theme, wallpaper = descriptor["pages"]
        self.assertEqual(bar["rows"], [
            {"id": "bar-position", "label": "Position", "key": "bar.position", "default": "top",
             "control": "segmented", "options": ["top", "bottom", "left", "right"]},
            {"id": "bar-launcherIconSize", "label": "Launcher icon size", "key": "bar.launcherIconSize",
             "default": 24, "control": "stepper", "min": 0, "max": 96},
            {"id": "bar-frameEnabled", "label": "Frame enabled", "key": "bar.frameEnabled", "default": False, "control": "toggle"},
        ])
        self.assertEqual(notch["rows"][1], {"id": "notch-customText", "label": "Custom text", "key": "notch.customText",
                                            "default": "0xta", "control": "text"})
        self.assertEqual(system["sections"], [{"id": "pomodoro", "title": "Pomodoro"}])
        self.assertEqual(system["rows"][0], {"id": "system-pomodoro-workTime", "label": "Work time", "key": "system.pomodoro.workTime",
                                             "default": 1500, "control": "stepper", "min": 0, "max": 6000, "section": "pomodoro"})
        self.assertEqual([(r["key"], r["control"], r.get("min"), r.get("max"), r["label"]) for r in theme["rows"]], [
            ("theme.roundness", "stepper", 0, 40, "Roundness"),
            ("theme.shadowOpacity", "slider", 0, 1.0, "Shadow opacity"),
            ("theme.shadowXOffset", "stepper", 0, 10, "Shadow x offset"),
        ])
        self.assertEqual(wallpaper, WALLPAPER_PAGE)
        again = derive(self.item, dict(INTEGRATION, derive=[SETTINGS]), None, write=False)
        self.assertEqual(again["changed"], [])

    def test_extra_rows_join_a_derived_page(self):
        self.write_defaults(self.upstream, "config/defaults")
        extra = {"id": "bar", "rows": [{"id": "bar-ryoku", "label": "Ryoku", "key": "bar.ryoku", "control": "toggle"}]}
        self.run_upstream(entry(SETTINGS, extra=[extra]))  # valid; the row lands last on the bar page
        with self.assertRaisesRegex(DeriveError, "icon"):
            self.run_upstream(entry(SETTINGS, extra=[dict(extra, icon="x")]))

    def test_settings_strictness(self):
        self.write_defaults(self.upstream, "config/defaults")
        hide = dict(SETTINGS["hide"])
        del hide["bar.barColor"]
        with self.assertRaisesRegex(DeriveError, "bar.barColor"):
            self.run_upstream(entry(SETTINGS, hide=hide))
        with self.assertRaisesRegex(DeriveError, "extraModels"):
            self.run_upstream(entry(SETTINGS, skip={}))
        with self.assertRaisesRegex(DeriveError, "default"):
            self.run_upstream(entry(SETTINGS, options=dict(SETTINGS["options"], **{"notch.theme": ["island"]})))
        with self.assertRaisesRegex(DeriveError, "derive.defaults.notch.customText"):
            self.run_upstream(entry(SETTINGS, defaults={"notch.customText": 3}))
        write(self.upstream, "config/defaults/bar.js", BAR_JS.replace('"top"', "Qt.platform"))
        with self.assertRaisesRegex(DeriveError, "bar.position"):
            self.run_upstream(SETTINGS)

    def test_unmatched_tables_warn(self):
        self.write_defaults(self.upstream, "config/defaults")
        result = self.run_upstream(entry(SETTINGS, ranges={"bar.gone": [0, 1]}, hide=dict(SETTINGS["hide"], **{"dock.x": "y"})))
        self.assertEqual(result["warnings"], ["derive.hide.dock.x: matches no config default",
                                              "derive.ranges.bar.gone: matches no config default"])

    def test_hand_written_descriptor_is_not_overwritten(self):
        self.write_defaults(self.item, "qml/config/defaults")
        write(self.item, "data/settings/oxta-settings.json", "{}\n")
        with self.assertRaisesRegex(DeriveError, "not derived"):
            derive(self.item, dict(INTEGRATION, derive=[SETTINGS]), None, write=False)


if __name__ == "__main__":
    unittest.main()
