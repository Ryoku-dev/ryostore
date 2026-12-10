import QtQuick

// A button: filled when it is the main or the chosen action, outlined otherwise.
Pressable {
    id: root

    property string text
    property bool primary: false

    implicitWidth: label.implicitWidth + 36
    implicitHeight: 36
    ringRadius: look.controlRadius(height)
    ringCut: 8
    opacity: root.armed ? 1 : 0.45

    // Brutalismo's block is shoved two pixels when pressed, Shizuka's ink
    // thins; Galdr's edge lights under the pointer
    Plate {
        id: face
        anchors.fill: parent
        anchors.leftMargin: root.look.brutal && root.down ? 2 : 0
        anchors.topMargin: root.look.brutal && root.down ? 2 : 0
        anchors.rightMargin: root.look.brutal && root.down ? -2 : 0
        anchors.bottomMargin: root.look.brutal && root.down ? -2 : 0
        look: root.look
        corner: root.look.controlRadius(height)
        facet: 8
        property color tint: root.primary ? root.look.controlFill
            : root.look.alpha(root.look.text, root.down ? 0.13 : root.hovered ? 0.07 : 0)
        Behavior on tint {
            enabled: !root.look.brutal
            ColorAnimation { duration: root.look.hoverMs }
        }
        property color edge: root.look.galdr && root.hovered && !root.primary ? root.look.accent : root.look.lineStrong
        Behavior on edge {
            enabled: !root.look.brutal
            ColorAnimation { duration: root.look.hoverMs }
        }
        fill: face.tint
        stroke: face.edge
        line: root.primary ? 0 : 1
        opacity: root.look.ink && root.down ? 0.72 : root.primary && root.hovered ? 0.9 : 1
        Behavior on opacity { NumberAnimation { duration: root.look.hoverMs } }
    }
    Text {
        id: label
        anchors.centerIn: face
        width: Math.min(implicitWidth, root.width - 12)
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        text: root.look.buttonText(root.text)
        textFormat: Text.PlainText
        color: root.primary ? root.look.controlInk : root.look.text
        renderType: root.look.headRender
        font.family: root.look.buttonFamily
        font.weight: root.look.buttonWeight
        font.pixelSize: root.look.buttonSize
        font.letterSpacing: root.look.galdr ? 0.8 : 0
    }
}
