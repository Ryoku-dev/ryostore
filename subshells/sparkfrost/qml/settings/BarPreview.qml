import QtQuick
import "../bar"
import "../common"

// The bar itself, live, scaled into the settings page: every change shows
// here before you close the window.
Item {
    id: root

    readonly property real s: Math.min(1, root.width / 1180)

    implicitHeight: Math.round(Theme.barHeight * root.s) + 2
    clip: true

    // A picture of it: no click or wheel here opens a panel or moves the sound.
    BarContent {
        enabled: false
        width: root.width / root.s
        height: Theme.barHeight
        scale: root.s
        transformOrigin: Item.TopLeft
        screen: null
    }
}
