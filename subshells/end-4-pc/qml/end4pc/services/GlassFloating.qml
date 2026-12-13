pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// Floating-window glass needs per-window positions from the compositor. Ryoku
// gives no such feed to items, so the map stays empty and glass falls back to
// its anchored placement. The claim count is kept for callers that balance it.
Singleton {
    id: root

    property int consumers: 0
    property var positions: ({})

    function claim() {
        root.consumers++
    }

    function release() {
        root.consumers = Math.max(0, root.consumers - 1)
    }
}
