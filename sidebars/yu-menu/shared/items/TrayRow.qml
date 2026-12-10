import QtQuick
import "../lib/tray.js" as Tray

// The system tray: a chosen number of apps and an arrow to the rest, or the
// arrow alone.
Row {
    id: root

    property var look
    property var backend
    property var desk

    readonly property var parts: Tray.split(root.backend.trayItems, root.desk.options.trayMax)
    readonly property bool empty: root.parts.inline.length + root.parts.hidden.length === 0

    Repeater {
        // by position, so a new icon from one app does not rebuild the row
        model: root.parts.inline.length
        delegate: TrayItem {
            required property int index
            height: root.height
            look: root.look
            backend: root.backend
            desk: root.desk
            entry: root.parts.inline[index] || null
            visible: entry !== null
        }
    }
    TrayArrow {
        height: root.height
        look: root.look
        backend: root.backend
        desk: root.desk
        visible: root.parts.hidden.length > 0
        count: root.parts.hidden.length
        more: root.parts.inline.length > 0
        alert: root.parts.alert && root.desk.options.trayAlert
    }
}
