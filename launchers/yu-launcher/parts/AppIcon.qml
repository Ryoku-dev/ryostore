import QtQuick
import Quickshell.Widgets
import shell.services

// The style's icon plate holding an app icon, or a short badge for files and
// the web row.
Item {
    id: root

    property var look
    property var app: null
    property string badge: ""
    property bool selected: false
    property real size: 40
    // Shizuka tiles invert the selected plate
    property bool invert: false

    width: root.size
    height: root.size

    Surface {
        anchors.fill: parent
        radius: root.look.ink ? root.size / 2 : root.look.style.radiusSmall
        chamfer: root.look.galdr ? Math.round(root.size * 0.19) : 0
        fill: root.look.galdr ? root.look.surface
            : root.look.ink ? (root.invert && root.selected ? root.look.text : root.look.raised)
            : root.selected ? root.look.surface : root.look.raised
        line: root.look.galdr || (root.look.ink && !(root.invert && root.selected)) ? 1 : 0
        stroke: root.look.galdr && root.selected ? root.look.accent : root.look.line
    }

    IconImage {
        anchors.centerIn: parent
        visible: root.app !== null
        implicitSize: Math.round(root.size * 0.62)
        source: root.app ? Icons.path(root.app.icon, "application-x-executable") : ""
        asynchronous: true
    }

    Text {
        anchors.centerIn: parent
        visible: root.app === null
        text: root.badge
        color: root.look.text
        font.family: root.look.ink ? root.look.serif : root.look.display
        font.weight: root.look.ink ? Font.Normal : root.look.displayWeight
        font.pixelSize: Math.round(root.size * 0.34)
    }
}
