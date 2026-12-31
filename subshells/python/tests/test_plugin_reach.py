#!/usr/bin/env python3
"""Nothing a plugin adds may be dropped without a word: a widget once installed and did nothing."""
import re
import subprocess
import sys
import unittest
from pathlib import Path

QML = Path(__file__).resolve().parents[1] / "qml"


# Two pages from a plugin, then an empty one: the worker yields each picture once and stops.
PAGES = """
import search_worker as w
answers = [[{"image": "https://a/1.png"}], [{"image": "https://a/1.png"}, {"image": "https://a/2.png"}], []]
w.emit_event = lambda event: w.PAGES.put(answers.pop(0))
w.is_stopped = lambda control: False
for item in w.iter_plugin_results(1, "", {}):
    print(item["image"])
"""


def read(name):
    return (QML / name).read_text()


class PluginReach(unittest.TestCase):
    def test_every_addition_place_is_drawn_or_named_as_not_shown(self):
        places = set(re.findall(r'^\s*"([a-z]+\.[a-z]+)": \{', read("plugins/PluginAdditions.js"), re.M))
        listed = read("plugins/PluginUtil.js").split("unshownPlaces = [", 1)[1].split("]", 1)[0]
        unshown = set(re.findall(r'"([a-z]+\.[a-z]+)"', listed))
        code = "\n".join(p.read_text() for p in QML.rglob("*.qml"))
        drawn = set(re.findall(r'additionsFor\("([a-z]+\.[a-z]+)"', code))
        drawn |= set(re.findall(r'\bplace: "([a-z]+\.[a-z]+)"', code))
        self.assertTrue(places)
        self.assertEqual(places - drawn - unshown, set(), "draw the place or add it to unshownPlaces")
        self.assertEqual(unshown & drawn, set(), "drawn now: take it out of unshownPlaces")

    def test_every_script_the_qml_runs_ships(self):
        code = "\n".join(p.read_text() for p in QML.rglob("*.qml"))
        run = set(re.findall(r'serpantinumDir \+ "/(scripts/[^"]+\.py)"', code))
        self.assertTrue(run)
        self.assertEqual({s for s in run if not (QML / s).is_file()}, set())

    def test_a_plugin_widget_has_a_host(self):
        sync = read("singletons/widgetcontrols/WidgetSync.qml")
        self.assertIn("WidgetRegistry.isPluginType(type)", sync)
        self.assertIn("PluginDesktop.add(", sync)
        self.assertIn("Plugins.PluginDesktopLayer {}", read("singletons/system/Runtime.qml"))
        self.assertIn("PluginDesktop.drop(id)", read("plugins/PluginManager.qml"))

    def test_lyric_sources_are_asked_before_and_after_the_online_search(self):
        lyrics = read("singletons/audio/Lyrics.qml")
        self.assertIn("askSources(true, requestKey", lyrics)
        self.assertIn("askSources(false, session.key", lyrics)
        self.assertIn("if (root.afterSources) root.afterSources();", lyrics)

    def test_a_plugin_wallpaper_source_answers_the_search_script(self):
        picker = read("wallpaper/WallpaperPicker.qml")
        self.assertIn('window.sendSearchCommand("page " + JSON.stringify(results));', picker)
        self.assertIn("window.askSource(msg.page", picker)
        out = subprocess.run([sys.executable, "-B", "-c", PAGES], capture_output=True, text=True, timeout=60,
                             cwd=QML / "scripts/wallpaper")
        self.assertEqual(out.stdout.split(), ["https://a/1.png", "https://a/2.png"], out.stderr)


if __name__ == "__main__":
    unittest.main()
