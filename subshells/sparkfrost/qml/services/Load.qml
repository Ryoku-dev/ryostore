pragma Singleton

import QtQuick
import Quickshell
import "../common"

// Whether the computer has better things to do than to draw a bar: a render,
// a build, a game in a window. Busy for some 9 s, or a laptop on its battery,
// and the ornaments move at 30 frames a second (AmbientClock); calm for 12 s
// and they are back at your rate. The two marks are apart, so it does not
// flicker between them. Settings → Animations.
Singleton {
    id: root

    readonly property bool on: Settings.o.easeOff
    property bool heavy: false
    property int run: 0
    readonly property real most: Math.max(Sys.cpu, Gpu.active ? Gpu.util : 0)

    function look() {
        const turn = root.heavy ? root.most < 0.7 : root.most >= 0.9;
        root.run = turn ? root.run + 1 : 0;
        if (root.run >= (root.heavy ? 4 : 3)) {
            root.run = 0;
            root.heavy = !root.heavy;
        }
    }
    onOnChanged: {
        root.run = 0;
        root.heavy = false;
    }
    Timer {
        interval: 3000
        repeat: true
        // Nothing to spare at 30 or less, or while nothing moves.
        running: root.on && Theme.live && Settings.o.ambientFps > 30
        onTriggered: root.look()
    }
    Binding {
        target: ShellState
        property: "easing"
        value: root.on && (root.heavy || Battery.draining)
    }
}
