pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"

// The Ryoku shell, when SparkFrost runs inside it. `ryoku` is the bridge to
// the shell's audio feed, notifications and quick toggles; it is null when
// SparkFrost runs on its own, and callers then use their own sources.
Singleton {
    id: root

    readonly property var ryoku: loader.item
    readonly property bool inRyoku: root.ryoku !== null
    // Set when the bridge did not load inside Ryoku (an older or newer shell
    // without the same services). Audio then falls back to its own cava.
    property bool failed: false
    // The user went to another desktop (and did not just update this one).
    readonly property bool dropped: root.inRyoku && root.ryoku.ours === false
    readonly property bool trying: !ShellState.standalone && !root.failed

    LazyLoader {
        id: loader
        active: root.trying
        source: Qt.resolvedUrl("RyokuBridge.qml")
    }

    Timer {
        running: root.trying && !root.inRyoku
        interval: 3000
        onTriggered: {
            if (!root.inRyoku) {
                root.failed = true;
                console.warn("SparkFrost: the Ryoku bridge did not load; using its own sources");
            }
        }
    }
}
