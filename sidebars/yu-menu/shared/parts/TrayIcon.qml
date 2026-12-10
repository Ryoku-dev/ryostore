import QtQuick
import QtQuick.Effects
import Quickshell
import "../lib/tray.js" as Tray
import "../lib/draw.js" as Draw

// An app's tray icon: in the style's one colour or its own, the first letter
// when it sends none, and the style's mark while it asks for attention.
Item {
    id: root

    property var look
    property var item
    property real size: 18
    property bool tinted: true
    // no pulse and no mark
    property bool quiet: false
    readonly property bool wants: !root.quiet && Tray.wants(root.item)
    readonly property string path: !root.item ? ""
        : root.item.iconPath ? "file://" + root.item.iconPath
        : root.item.iconName ? Quickshell.iconPath(String(root.item.iconName), true) : ""

    implicitWidth: root.size
    implicitHeight: root.size

    Image {
        id: picture
        anchors.fill: parent
        source: root.path
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        asynchronous: true
        fillMode: Image.PreserveAspectFit
        // the app redraws its icon under the same name
        cache: false
        layer.enabled: root.tinted && picture.status === Image.Ready
        layer.effect: MultiEffect {
            saturation: -1
            brightness: root.look.light ? -0.1 : 0.2
            colorization: 0.75
            colorizationColor: root.look.text
        }
    }
    Plate {
        anchors.fill: parent
        visible: picture.status !== Image.Ready
        radius: root.look.ink ? root.size / 2 : root.look.radius
        chamfer: root.look.galdr ? root.size * 0.28 : 0
        fill: root.look.faint
        Text {
            anchors.centerIn: parent
            text: Tray.name(root.item).charAt(0)
            textFormat: Text.PlainText
            color: root.look.text
            font.family: root.look.family
            font.weight: Font.Bold
            font.pixelSize: Math.max(8, Math.round(root.size * 0.62))
        }
    }

    // it pulses three times when it starts asking, then stays
    Item {
        id: mark
        visible: root.wants
        x: root.size - 3
        y: -3
        width: 8
        height: 8
        SequentialAnimation on scale {
            running: root.wants && root.look.lively
            loops: 3
            NumberAnimation { from: 1; to: 1.6; duration: 220; easing.type: Easing.OutQuad }
            NumberAnimation { from: 1.6; to: 1; duration: 260; easing.type: Easing.InQuad }
        }
        Rectangle { visible: root.look.brutal; width: 7; height: 7; color: root.look.accent }
        Mark { visible: root.look.galdr; d: "M4 0L8 4L4 8L0 4Z"; fill: root.look.accent }
        Mark { visible: root.look.ink; d: Draw.blob(4, 4, 4, 4, 0.4); fill: root.look.accent }
    }
}
