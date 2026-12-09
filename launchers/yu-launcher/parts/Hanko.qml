import QtQuick

// The red seal: two glyphs alternating in a tilted square.
Rectangle {
    id: root

    property var look
    property real size: 64

    width: root.size
    height: root.size
    rotation: -3
    color: root.look.alpha(root.look.accent, 0.12)
    border.width: Math.max(2, root.size * 0.045)
    border.color: root.look.accent

    Text {
        anchors.centerIn: parent
        readonly property string a: root.look.glyphs.charAt(0)
        readonly property string b: root.look.glyphs.charAt(1)
        text: a + b + "\n" + b + a
        horizontalAlignment: Text.AlignHCenter
        lineHeight: 0.95
        color: root.look.accentText
        font.family: root.look.sans
        font.weight: Font.Bold
        font.pixelSize: root.size * 0.31
    }
}
