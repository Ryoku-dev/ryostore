#!/usr/bin/env python3
"""A plugin's dock button installed fine and showed nowhere: Python's dock drew no plugin places."""
import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

QML = Path(__file__).resolve().parents[1] / "qml"
RUNNER = shutil.which("qml6") or shutil.which("qml", path="/usr/lib/qt6/bin:/usr/lib/x86_64-linux-gnu/qt6/bin")

# The dock is built by an asynchronous Loader, so its parts finish loading after they are added.
BACKGROUND = """import QtQuick
import QtQuick.Window
import "plugins"

Window {
    visible: true
    Loader {
        id: host
        asynchronous: true
        sourceComponent: PluginParts { place: "dock.item" }
    }
    Timer {
        interval: 1500
        running: true
        onTriggered: { console.log("PARTS " + (host.item ? host.item.ready.length : -1)); Qt.quit(); }
    }
}
"""


class DockPlaces(unittest.TestCase):
    def test_the_dock_draws_plugin_items_and_menu_entries(self):
        dock = (QML / "dock/PythonDock.qml").read_text()
        self.assertIn('place: "dock.item"', dock)
        self.assertIn("delegate: DockPartButton", dock)
        menu = (QML / "dock/AppMenu.qml").read_text()
        for target in ("app", "window"):
            self.assertIn('additionsFor("dock.menu", "%s")' % target, menu)
        unshown = (QML / "plugins/PluginUtil.js").read_text().split("unshownPlaces = [")[1].split("]")[0]
        self.assertNotIn("dock.", unshown)

    @unittest.skipUnless(RUNNER, "no qml runtime")
    def test_parts_built_in_the_background_are_counted(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "plugins").mkdir()
            for name in ("PluginParts.qml", "PluginPart.qml"):
                shutil.copy(QML / "plugins" / name, root / "plugins" / name)
            (root / "qmldir").write_text("singleton PluginManager 1.0 PluginManager.qml\n")
            (root / "PluginManager.qml").write_text(
                'pragma Singleton\nimport QtQuick\nQtObject { function additionsFor(place) {'
                ' return [{ "id": "a", "url": Qt.resolvedUrl("Part.qml"), "context": null }]; } }\n')
            (root / "Part.qml").write_text(
                "import QtQuick\nItem { property var plugin; property string additionId; property bool active }\n")
            (root / "main.qml").write_text(BACKGROUND)
            out = subprocess.run([RUNNER, str(root / "main.qml")], capture_output=True, text=True, timeout=60,
                                 env={**os.environ, "QT_QPA_PLATFORM": "offscreen", "QML_DISABLE_DISK_CACHE": "1",
                                      "QT_FORCE_STDERR_LOGGING": "1"})
            self.assertIn("PARTS 1", out.stderr, out.stderr)


if __name__ == "__main__":
    unittest.main()
