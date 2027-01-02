import QtQuick
import "kit"

// The tray strip's face (Strip.qml): the apps' icons, only to look at. They
// stand upright on every edge.
Grid {
    id: face

    required property var apps
    property string style: "cyber"
    property color ink: Theme.accent
    property bool outlined: false
    property bool vertical: false

    columns: face.vertical ? 1 : Math.max(1, face.apps.length)
    spacing: 8
    Repeater {
        model: face.apps
        TrayIcon {
            required property var modelData
            sources: modelData.icon
            ink: face.ink
        }
    }
}
