from __future__ import annotations

from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from ryostore_tools.upstream.extractors import macshell_accents, omarchy_themes, scheme_presets
from ryostore_tools.upstream.extractors.model import DeriveError

LOOKNFEEL = '''-- Refer to the wiki
local active_border_color = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 }
local inactive_border_color = "rgba(595959aa)"

hl.config({
  general = {
    gaps_in = 5,
    border_size = 2,
    col = {
      active_border = active_border_color,
      inactive_border = inactive_border_color,
    },
  },
  decoration = {
    rounding = 0,
    shadow = {
      enabled = false,
    },
  },
})

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
'''
TEMPLATE = '''local active_border_color = {{ hypr_gradient hyprland_active_border accent }}
local inactive_border_color = {{ hypr_gradient hyprland_inactive_border rgba(595959aa) }}

hl.config({
  general = {
    col = {
      active_border = active_border_color,
      inactive_border = inactive_border_color,
    },
  },
})
'''
COLORS = '''mode = "{mode}"
accent = "{accent}"
background = "#1a1b26"
foreground = "#a9b1d6"
red = "#f7768e"
magenta = "#ad8ee6"
cyan = "#449dab"
muted = "#414868"
selection = "#292e42"
lighter_background = "#24283b"
darker_background = "#0e0e14"
{extra}'''
LUMON = '''local active_border_color = "rgb(f2fcff)"
local active_shadow_color = "rgba(6fb8e380)"
local inactive_border_color = "rgba(30486099)"

hl.config({
  general = { col = { active_border = active_border_color, inactive_border = inactive_border_color } },
  decoration = {
    shadow = { enabled = true, range = 6, render_power = 4, color = active_shadow_color },
    rounding = 6,
  },
})
o.transparent_window({ tag = "terminal" }, "0.99 0.985")
'''
DOCK = '''Item {
    readonly property var accentChoices: [
        { name: "Blue",     c: "#0a84ff" }, { name: "Red",    c: "#ff453a" },
        { name: "Yellow",   c: "#ffd60a" }
    ]
    QtObject {
        readonly property color contentSolid: dark ? "#1E1E1E" : "#F5F5F7"
        readonly property color card: dark ? "#2B2B2D" : "#FFFFFF"
        readonly property color text: dark ? "#F5F5F7" : "#1D1D1F"
    }
}
'''


class Files:
    def __init__(self, root: Path):
        self.root = root

    def files(self, pattern, local=None):
        found = sorted(p for p in self.root.glob(local or pattern) if p.is_file())
        if not found:
            raise DeriveError(f"{pattern}: matches no file")
        return found

    def file(self, path, local=None):
        target = self.root / (local or path)
        if not target.is_file():
            raise DeriveError(f"{path}: file not found")
        return target


class Base(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)

    def tearDown(self):
        self.tmp.cleanup()

    def write(self, relative, text):
        path = self.root / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)


class OmarchyThemesTest(Base):
    ENTRY = {"extractor": "omarchy-themes", "from": "themes/*/colors.toml",
             "looknfeel": "default/hypr/looknfeel.lua", "template": "default/themed/hyprland.lua.tpl"}

    def setUp(self):
        super().setUp()
        self.write("default/hypr/looknfeel.lua", LOOKNFEEL)
        self.write("default/themed/hyprland.lua.tpl", TEMPLATE)

    def theme(self, name, mode="dark", accent="#7aa2f7", extra="", lua=None):
        self.write(f"themes/{name}/colors.toml", COLORS.format(mode=mode, accent=accent, extra=extra))
        if lua is not None:
            self.write(f"themes/{name}/hyprland.lua", lua)

    def presets(self):
        result = omarchy_themes.extract(Files(self.root), self.ENTRY)
        return {p.stem: p for p in result.presets}, result.warnings

    def test_template_borders_and_varied_keys(self):
        self.theme("tokyo-night")
        self.theme("hackerman", extra='hyprland_active_border = "rgba(26a269ee) rgba(2ec27eee) 45deg"\n')
        self.theme("flexoki-light", mode="light", extra='hyprland_inactive_border = "rgba(cecdc3ff)"\n')
        self.theme("lumon", lua=LUMON)
        presets, warnings = self.presets()
        tokyo = presets["tokyo-night"].system
        self.assertEqual(tokyo["mode"], "dark")
        self.assertEqual(tokyo["colorscheme"], "tokyo-night")
        # the accent is the scheme's primary; rounding and shadow are varied by Lumon, so every theme sets them
        self.assertEqual(tokyo["windows"], {"activeBorder": "primary", "inactiveBorder": "#595959",
                                            "rounding": 0, "shadow": {"enabled": False}})
        self.assertEqual(presets["hackerman"].system["windows"]["activeBorder"], "#26a269")
        self.assertEqual(presets["flexoki-light"].system["mode"], "light")
        self.assertEqual(presets["flexoki-light"].system["windows"]["inactiveBorder"], "#cecdc3")
        lumon = presets["lumon"].system["windows"]
        self.assertEqual(lumon["activeBorder"], "#f2fcff")
        self.assertEqual(lumon["inactiveBorder"], "#304860")
        self.assertEqual(lumon["rounding"], 6)
        self.assertEqual(lumon["shadow"], {"enabled": True, "range": 6, "color": "#6fb8e3", "opacity": 0.5})
        self.assertEqual(presets["lumon"].name, "Lumon")
        self.assertEqual(warnings, ["themes/lumon/hyprland.lua: o.transparent_window(...) has no Ryoku window setting; left out"])

    def test_own_file_falls_back_to_looknfeel(self):
        self.theme("kanagawa", lua='local active_border_color = "rgb(dcd7ba)"\nhl.config({ general = { col = { active_border = active_border_color } } })\n')
        presets, _ = self.presets()
        self.assertEqual(presets["kanagawa"].system["windows"], {"activeBorder": "#dcd7ba", "inactiveBorder": "#595959"})

    def test_malformed(self):
        self.theme("bad", lua="if true then end\n")
        with self.assertRaisesRegex(DeriveError, "unrecognised statement"):
            self.presets()
        self.theme("bad", lua='hl.config({ general = { col = { active_border = missing } } })\n')
        with self.assertRaisesRegex(DeriveError, "not a local"):
            self.presets()
        self.theme("bad", mode="dim", lua="")
        with self.assertRaisesRegex(DeriveError, "needs mode"):
            self.presets()


class MacShellAccentsTest(Base):
    def extract(self):
        return macshell_accents.extract(Files(self.root), {"extractor": "macshell-accents", "from": "MacShell/MacDock.qml"})

    def test_accents_in_both_modes(self):
        self.write("MacShell/MacDock.qml", DOCK)
        found = [(p.stem, p.mode, p.colors) for p in self.extract().palettes]
        self.assertEqual([(s, m) for s, m, _ in found],
                         [("blue", "dark"), ("blue", "light"), ("red", "dark"), ("red", "light"), ("yellow", "dark"), ("yellow", "light")])
        blue_dark, blue_light = found[0][2], found[1][2]
        self.assertEqual(blue_dark["mSurface"], "#1e1e1e")
        self.assertEqual(blue_light["mSurface"], "#f5f5f7")
        self.assertEqual(blue_light["mSurfaceVariant"], "#ffffff")
        self.assertEqual(blue_dark["mPrimary"], "#0a84ff")
        self.assertEqual(blue_dark["mError"], "#ff453a")
        self.assertEqual(found[4][2]["mOnPrimary"], "#000000")  # yellow takes black ink

    def test_missing_tone_or_red(self):
        self.write("MacShell/MacDock.qml", DOCK.replace("readonly property color card", "readonly property color cardX"))
        with self.assertRaisesRegex(DeriveError, "no `card"):
            self.extract()
        self.write("MacShell/MacDock.qml", DOCK.replace('"Red"', '"Rouge"'))
        with self.assertRaisesRegex(DeriveError, "no Red"):
            self.extract()


class SchemePresetsOptionsTest(Base):
    def test_windows_block_and_scheme_options(self):
        self.write("MacShell/MacDock.qml", DOCK)
        entry = {"extractor": "scheme-presets", "schemes": "macshell-accents", "from": "MacShell/MacDock.qml",
                 "windows": {"activeBorder": "primary"}}
        presets = {p.stem: p.system for p in scheme_presets.extract(Files(self.root), entry).presets}
        self.assertEqual(presets["blue"], {"mode": "dark", "colorscheme": "Blue", "windows": {"activeBorder": "primary"}})
        self.assertEqual(presets["blue-light"]["mode"], "light")
        with self.assertRaisesRegex(DeriveError, "derive.windows"):
            scheme_presets.extract(Files(self.root), dict(entry, windows={"activeBorder": "teal"}))
        with self.assertRaisesRegex(DeriveError, "schemeOptions"):
            scheme_presets.extract(Files(self.root), dict(entry, schemeOptions={"design": "x"}))


if __name__ == "__main__":
    unittest.main()
