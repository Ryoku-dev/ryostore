import QtQuick
import "shared"

// Yu Menu: the top bar's quick menu as the panel Super+Escape opens. It is the
// same panel, drawn by the same parts (shared/ is the bar's copy), in the active
// yu-panda style. The shell's host creates it, places it and closes it.
Item {
    id: root

    // ── what the host sets ──────────────────────────────────────────────
    required property var screen
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0

    // ── what the host reads ─────────────────────────────────────────────
    property string placement: "top-left"
    signal closeRequested()
    // room for the shadow and Galdr's brackets around the card
    readonly property int room: 12
    // a short screen draws it smaller rather than cutting it
    readonly property real fit: root.availableHeight > 0 && root.tall > 0
        ? Math.min(1, root.availableHeight / ((root.tall + 2 * root.room) * root.us)) : 1
    property int tall: 0
    implicitWidth: (436 + 2 * root.room) * root.us * root.fit
    implicitHeight: (root.tall + 2 * root.room) * root.us * root.fit

    Backend {
        id: facts
        screen: root.screen
        alwaysLive: true
    }
    Look { id: look }
    readonly property alias style: look
    readonly property alias backend: facts

    // what the panel and its frame ask of the bar they usually hang from
    QtObject {
        id: desk
        readonly property bool shown: true
        readonly property bool detached: true
        readonly property QtObject controller: QtObject {
            function close() { root.closeRequested(); }
            function pin() {}
            function enterPanel() {}
            function leavePanel() {}
        }
    }

    PanelFrame {
        id: frame
        objectName: "panelFrame"
        x: root.room * root.us * root.fit
        y: x
        scale: root.us * root.fit
        transformOrigin: Item.TopLeft
        look: look
        backend: facts
        desk: desk
        panel: root.active ? "menu" : ""
        onHeightChanged: if (height > 0) root.tall = height
    }
}
