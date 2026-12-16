"""Contracts shared by ports whose panels and launchers run inside the shell."""
import json
from pathlib import Path
import unittest


ITEMS = Path(__file__).resolve().parents[1] / "subshells"


def qml(item, path):
    return (ITEMS / item / "qml" / path).read_text()


class ShellServiceContracts(unittest.TestCase):
    def test_end4pc_settings_ship_with_the_dock_alone(self):
        manifest = json.loads((ITEMS / "end-4-pc/manifest.json").read_text())
        dock = manifest["shell"]["provides"]["dock"][0]
        files = manifest["parts"]["dock/" + dock["id"]]["files"]
        self.assertIn(dock["options"], files)
        self.assertIn("qml/end4pc/modules/common/Config.qml", files)
        self.assertNotIn("qml/end4pc/modules/ii/settings/pages/InterfaceConfig.qml", files)
        options = (ITEMS / "end-4-pc" / dock["options"]).read_text()
        self.assertIn("ownsPlacement: true", options)
        self.assertIn("Common.Config.options.dock", options)

    def test_end4pc_editor_and_dock_share_pins_on_all_outputs(self):
        source = qml("end-4-pc", "end4pc/modules/ii/dock/Dock.qml")
        panel = source.split("Variants {", 1)[0]
        self.assertIn('designId: "end-4-pc-dock"', panel)
        self.assertIn("pinnedApps: Config.options?.dock.pinnedApps", panel)
        self.assertIn("function setPinnedApps(ids)", panel)
        self.assertIn("Config.options.dock.pinnedApps = ids", panel)
        self.assertIn("ShellServices.Dock.designActions = root", panel)
        self.assertIn("ShellServices.Dock.designActions === root", panel)

    def test_end4pc_dock_follows_the_edited_output(self):
        # The shared panel creates its own windows. The per-output entry
        # cannot position them through the host's surface property.
        dock = qml("end-4-pc", "end4pc/modules/ii/dock/Dock.qml")
        self.assertIn("StageFramedLayer {", dock)
        self.assertIn("screenName: dockRoot.screen?.name", dock)
        self.assertIn("edge: dockRoot.position", dock)
        self.assertIn("frameLayer.framed ? WlrLayer.Overlay", dock)
        self.assertIn("frameLayer.framed || dockContextMenu.isOpen", dock)
        self.assertIn("inputRect: frameLayer.maskRect(", dock)
        for area in ("dockMouseArea", "riseArea"):
            self.assertRegex(dock, rf"id: {area}\s+parent: frameLayer\.rest")
        self.assertIn("popupOrigin: frameLayer.maskRect(", dock)
        for name in ("DockTooltip", "DragApps"):
            popup = qml("end-4-pc", f"end4pc/modules/common/widgets/{name}.qml")
            self.assertIn("popupOrigin.x", popup)
            self.assertIn("popupOrigin.y", popup)

    def test_qsbar_uses_the_same_inhibitor_as_controls(self):
        widget = qml("qsbar", "modules/IdleInhibitorWidget.qml")
        self.assertIn("Toggles.keepAwake", widget)
        self.assertIn("Toggles.toggleCaffeine()", widget)
        self.assertNotIn("idleInhibited", qml("qsbar", "Theme.qml"))
        for slot in (ITEMS / "qsbar/qml").glob("*BarSlot.qml"):
            self.assertNotRegex(slot.read_text(), r"\bIdleInhibitor\s*\{", slot.name)

    def test_launcher_and_dock_entries_use_the_application_scope(self):
        for path in ("services/AppSource.qml", "modules/tansu/dock/Dock.qml"):
            source = qml("tansu", path)
            self.assertIn("AppLaunch.run(", source, path)
            self.assertNotIn(".execute(", source, path)
        for path in ("macshell/MacBar.qml", "macshell/MacDock.qml"):
            source = qml("gokko", path)
            self.assertIn("MacHost.launchEntry(", source, path)
            self.assertNotIn(".execute(", source, path)
        host = qml("gokko", "macshell/ryoku/MacHost.qml")
        self.assertIn("AppLaunch.run(entry)", host)
        self.assertIn("Spawn.runApp(", host)

    def test_wallpaper_defaults_follow_the_pictures_directory(self):
        for item, path in (
            ("qsbar", "Theme.qml"),
            ("qsbar", "panels/PickerRoot.qml"),
            ("gokko", "macshell/ryoku/MacHost.qml"),
            ("arcane", "shared/WallpaperPanel.qml"),
            ("ricelin", "Singletons/Walls.qml"),
            ("minflair", "Core/Services/WallpaperManager.qml"),
        ):
            source = qml(item, path)
            self.assertIn('Paths.picturesDir + "/Wallpapers"', source, item)
            if item == "qsbar":
                self.assertIn('Paths.picturesDir + "/livewalls"', source, path)
        for item, path in (("imi", "shared/common/Config.qml"), ("ii-p3drovfx", "modules/common/Config.qml")):
            source = qml(item, path)
            self.assertIn("${Directories.pictures}/Wallpapers/NSFW", source, item)
            self.assertNotIn("${Directories.home}/Pictures/Wallpapers", source, item)

    def test_tray_holds_only_its_own_bar_across_the_gap(self):
        bar = qml("python", "bar/Bar.qml")
        self.assertIn("TrayMenuController.isVisible", bar)
        self.assertIn("TrayMenuController.screen === barWindowRoot.screen", bar)
        self.assertNotIn("TrayMenuController.menuHovered", bar)
        self.assertIn("keepOpen: frameLayer.framed || barWindowRoot.trayMenuOpen", bar)
        face = qml("python", "bar/faces/tray/TrayFace.qml")
        self.assertIn("TrayMenuController.screen === barWindow.screen", face)


if __name__ == "__main__":
    unittest.main()
