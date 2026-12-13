import QtQuick
import Quickshell
import Quickshell.Io
import gokko

// The complete Gokko desktop's extras: MacShell's icon theme while the whole
// subshell is selected (bin/gokko-icons.py activates an installed WhiteSur and
// restores only what it changed). The parts themselves are separate entries.
Item {
    id: scene

    property var modelData: null
    readonly property string iconHook: decodeURIComponent(String(Qt.resolvedUrl("../bin/gokko-icons.py")).replace(/^file:\/\//, ""))

    width: 0
    height: 0
    Component.onCompleted: {
        Runtime.fullUsers++;
        icons.running = true;
    }
    Component.onDestruction: {
        Qt.callLater(function() {
            Runtime.fullUsers--;
        });
        Quickshell.execDetached(["python3", scene.iconHook, "restore"]);
    }

    Process {
        id: icons

        command: ["python3", scene.iconHook, "activate"]
        onExited: (code, status) => {
            if (code === 0 && Runtime.dock)
                Runtime.dock.rebuild();
        }
    }
}
