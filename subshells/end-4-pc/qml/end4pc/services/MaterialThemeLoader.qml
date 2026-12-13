pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import "../modules/common"
import "."

// Ryoku owns the palette. The item's Appearance follows Ryoku's colours, so
// there is no generated theme file to load here; the calls stay for the lock
// screen and startup code that make them. Like upstream, a palette change
// re-applies custom window border colours (Hyprland page > Custom border
// colors), which pin Ryoku's border pair to the chosen palette roles; with
// them off nothing runs.
Singleton {
    id: root

    property string filePath: Directories.generatedMaterialThemePath

    readonly property string borderColors: {
        const opts = Config.ready ? Config.options.hyprland?.general?.borderColor : null;
        if (Wm.provider !== "hyprland" || !opts?.enable)
            return "";
        return `${Appearance.getColorFromName(opts.activeRole)} ${Appearance.getColorFromName(opts.inactiveRole)}`;
    }

    onBorderColorsChanged: {
        if (root.borderColors !== "")
            borderTimer.restart();
    }

    Timer {
        id: borderTimer
        interval: 400
        onTriggered: HyprlandConfig.applyBorderColors()
    }

    function reapplyTheme() {
    }

    function applyColors(fileContent) {
    }

    function resetFilePathNextTime() {
    }

    function useLockTheme() {
    }

    function useLiveTheme() {
    }
}
