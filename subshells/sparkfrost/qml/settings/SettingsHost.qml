import QtQuick
import Quickshell
import "../common"

// The settings window, once for the shell: made when first opened, or a
// little at a time as the pointer rests on the gear, and let go a while after
// it closes.
Scope {
    id: root

    property bool primary: true

    LazyLoader {
        id: host

        SettingsWindow {}
    }
    onPrimaryChanged: root.tend()
    Component.onCompleted: root.tend()
    function tend() {
        if (root.primary && ShellState.settingsOpen)
            host.active = true;
        else if (!root.primary || !keep.running) {
            host.active = false;
            // Who would have brought them back left with them.
            if (root.primary)
                ShellState.settingsAside = false;
        }
    }

    Timer {
        id: keep
        interval: 90000
        onTriggered: root.tend()
    }
    Connections {
        target: ShellState
        function onSettingsOpenChanged() {
            if (!ShellState.settingsOpen)
                keep.restart();
            root.tend();
        }
        function onExpected(name, screen) {
            if (name !== "settings" || !root.primary || host.item)
                return;
            keep.restart();
            host.loading = true;
        }
    }
}
