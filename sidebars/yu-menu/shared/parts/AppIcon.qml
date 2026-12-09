import QtQuick
import Quickshell

// A themed icon by name or path, or the style's empty tile.
Item {
    id: root

    property var look
    property string name: ""
    property real size: 24
    readonly property string path: root.name === "" ? ""
        : root.name.indexOf("://") >= 0 || root.name.indexOf("image:") === 0 ? root.name
        : root.name.charAt(0) === "/" ? "file://" + root.name
        : Quickshell.iconPath(root.name, true)

    implicitWidth: root.size
    implicitHeight: root.size

    Plate {
        anchors.fill: parent
        visible: picture.status !== Image.Ready
        radius: root.look.ink ? root.size / 2 : root.look.radius
        chamfer: root.look.galdr ? root.size * 0.28 : 0
        fill: root.look.faint
    }
    Image {
        id: picture
        anchors.fill: parent
        source: root.path
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        asynchronous: true
        fillMode: Image.PreserveAspectFit
    }
}
