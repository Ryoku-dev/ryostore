import QtQuick

// A small square seal: one character, or two alternating in four places.
Rectangle {
    id: root

    property var look
    property string glyphs: "間禅"
    property bool solid: false

    width: 40
    height: width
    radius: 2
    color: root.look.alpha(root.look.accent, root.solid ? 0.92 : 0.14)
    border.width: 2
    border.color: root.look.alpha(root.look.accent, root.solid ? 0.92 : 0.65)

    Grid {
        anchors.centerIn: parent
        columns: root.glyphs.length > 1 ? 2 : 1
        Repeater {
            model: root.glyphs.length > 1 ? 4 : 1
            delegate: Text {
                required property int index
                width: root.width * (root.glyphs.length > 1 ? 0.4 : 0.9)
                height: width
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                textFormat: Text.PlainText
                text: root.glyphs.charAt(((index % 2) + Math.floor(index / 2)) % 2 % Math.max(1, root.glyphs.length))
                color: root.solid ? root.look.accentInk : root.look.accentText
                font.family: root.look.serif
                font.weight: Font.Bold
                font.pixelSize: root.width * (root.glyphs.length > 1 ? 0.34 : 0.62)
            }
        }
    }
}
