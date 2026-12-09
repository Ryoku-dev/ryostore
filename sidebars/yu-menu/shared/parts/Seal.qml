import QtQuick

// The style's mark, on the button at the left end of the bar. `open` fills it
// while its menu is up.
Item {
    id: root

    property var look
    property bool open: false

    width: root.look.px(32)
    height: root.look.px(32)

    Rectangle {
        anchors.centerIn: parent
        visible: root.look.ink && opacity > 0
        width: root.look.px(34)
        height: width
        radius: width / 2
        color: root.look.alpha(root.look.text, 0.12)
        opacity: root.open ? 1 : 0
        scale: root.open ? 1 : 0.6
        Behavior on opacity { NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease } }
        Behavior on scale {
            enabled: root.look.lively
            NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
        }
    }
    Plate {
        anchors.fill: parent
        anchors.margins: root.look.galdr ? 1 : 0
        visible: !root.look.ink
        radius: root.look.radius
        chamfer: root.look.galdr ? root.look.px(8) : 0
        fill: root.look.galdr ? root.look.accent : root.look.alpha(root.look.accent, root.open ? 0.9 : 0)
        stroke: root.look.accent
        line: root.look.brutal ? 2 : 0
    }
    Text {
        anchors.centerIn: parent
        text: root.look.glyphs.charAt(0)
        color: root.look.galdr ? root.look.surface
            : root.look.brutal && root.open ? root.look.accentInk : root.look.accentText
        font.family: root.look.galdr ? root.look.runes : root.look.serif
        font.pixelSize: root.look.type(root.look.ink ? 26 : 17)
        renderType: root.look.barRender
        font.weight: Font.Bold
    }
}
