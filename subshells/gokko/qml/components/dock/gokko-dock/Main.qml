import QtQuick
import gokko

// MacShell's Dock as a Ryoku dock design. MacDock draws one window per output
// (and follows its own "show on" setting); every per-screen entry counts in,
// and the dock shows while at least one of them is visible.
Item {
    id: entry

    property var screen
    property bool surfaceVisible: true
    property bool stageEditing: false
    readonly property var surface: entry.screen ? Runtime.dockSurfaceFor(entry.screen.name) : null
    property bool counted: false

    function count(visible) {
        if (visible === entry.counted)
            return;
        entry.counted = visible;
        Runtime.dockShown += visible ? 1 : -1;
    }

    width: 0
    height: 0
    onSurfaceVisibleChanged: entry.count(entry.surfaceVisible)
    Component.onCompleted: {
        Runtime.dockUsers++;
        entry.count(entry.surfaceVisible);
    }
    Component.onDestruction: {
        const shown = entry.counted;
        Qt.callLater(function() {
            Runtime.dockUsers--;
            if (shown)
                Runtime.dockShown--;
        });
    }
}
