pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"

// SparkFrost's settings as Ryoku's "settings of the desktop in use": SUPER + .
// opens them in the place of Ryoku's own page. Ryoku drives it: show(output),
// hide(), toggle(output) and `shown`. The window itself belongs to the bar
// (Scene.qml); with another shell's bar on, this brings its own.
Scope {
    id: root

    readonly property bool shown: ShellState.settingsOpen
    readonly property bool alone: ShellState.barWindows.length === 0

    Component.onCompleted: ShellState.host(root, true)
    Component.onDestruction: {
        // Ours to close only if ours to draw.
        if (root.alone)
            ShellState.settingsOpen = false;
        ShellState.host(root, false);
    }

    function show(mon) {
        ShellState.openSettings("");
        const screen = Array.from(Quickshell.screens).find(s => s.name === String(mon ?? ""));
        if (screen)
            ShellState.settingsScreen = screen;
    }
    function hide() {
        ShellState.settingsOpen = false;
    }
    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }

    LazyLoader {
        active: root.alone

        SettingsWindow {}
    }
}
