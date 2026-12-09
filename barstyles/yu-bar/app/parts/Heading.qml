import QtQuick

// The title of one group on a page.
Item {
    id: root

    property var look
    property string text

    implicitWidth: label.implicitWidth + label.x
    implicitHeight: 20

    Rectangle {
        visible: root.look.brutal
        anchors.verticalCenter: parent.verticalCenter
        width: 3; height: 14
        color: root.look.accent
    }
    Text {
        id: label
        x: root.look.brutal ? 12 : 0
        anchors.verticalCenter: parent.verticalCenter
        text: root.look.brutal ? root.text : root.look.caps(root.text)
        textFormat: Text.PlainText
        color: root.look.ink ? root.look.mix(root.look.text, root.look.surface, 0.15) : root.look.text
        renderType: root.look.headRender
        font.family: root.look.galdr ? root.look.display : root.look.family
        font.weight: root.look.galdr ? Font.Bold : root.look.ink ? Font.Normal : Font.Medium
        font.pixelSize: root.look.galdr ? 18 : root.look.ink ? 11 : 15
        font.letterSpacing: root.look.galdr ? 1 : root.look.ink ? 2.4 : 0
    }
}
