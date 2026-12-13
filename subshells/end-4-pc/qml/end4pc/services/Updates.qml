pragma Singleton

// Ryoku adapter: the daemon `updates` topic (Ryoku.Updates) runs the checks and
// streams the result, so there is no checkupdates call or timer here.

import "../modules/common"
import QtQuick
import Quickshell
import shell.services as Ryoku

Singleton {
    id: root

    readonly property bool available: Ryoku.Updates.available
    readonly property int count: Ryoku.Updates.pending
    // true from a refresh() until the daemon's next frame lands
    property bool checking: false

    readonly property bool updateAdvised: available && count > Config.options.updates.adviseUpdateThreshold
    readonly property bool updateStronglyAdvised: available && count > Config.options.updates.stronglyAdviseUpdateThreshold

    function load() {}
    function refresh() {
        root.checking = true;
        checkGiveUp.restart();
        Ryoku.Updates.check();
    }

    Connections {
        target: Ryoku.Updates
        function onFrameChanged() {
            root.checking = false;
            checkGiveUp.stop();
        }
    }

    // A check that changes nothing may not publish a new frame.
    Timer {
        id: checkGiveUp
        interval: 60 * 1000
        onTriggered: root.checking = false
    }
}
