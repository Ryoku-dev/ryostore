import QtQuick
import "../common"

// Tells a service that somebody looks, only while the panel is open. A panel
// is built a moment before it opens and kept a while after it closes, and
// must not measure anything meanwhile.
Item {
    id: root

    property string panel: ""
    readonly property bool on: ShellState.openPanel === root.panel
    property bool held: false

    signal looking(bool on)

    function tell() {
        if (root.held === root.on)
            return;
        root.held = root.on;
        root.looking(root.held);
    }

    visible: false
    onOnChanged: root.tell()
    Component.onCompleted: root.tell()
    Component.onDestruction: {
        if (root.held)
            root.looking(false);
    }
}
