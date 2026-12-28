import QtQuick

Rectangle {
    id: root

    property int count: 0
    property string text: root.count > 99 ? "99+" : String(root.count)
    property color tone: Lattice.accent
    property bool dot: false

    implicitHeight: root.dot ? Lattice.s(8) : Lattice.s(16)
    implicitWidth: root.dot ? implicitHeight : Math.max(implicitHeight, words.implicitWidth + Lattice.space3)
    radius: height / 2
    color: root.tone
    border.width: root.dot ? 1 : 0
    border.color: Lattice.canvas

    LText {
        id: words
        anchors.centerIn: parent
        visible: !root.dot
        text: root.text
        kind: "caption"
        strong: true
        tabular: true
        font.pixelSize: Lattice.s(10)
        color: Lattice.on(root.tone)
    }
}
