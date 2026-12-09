import QtQuick

// A wide button: outlined, or filled with the control colour.
// Galdr's edge lights under the pointer. Pressed, Brutalismo's block is shoved
// two pixels and Shizuka's ink thins a little.
Item {
    id: root

    property var look
    property string label: ""
    property bool filled: false
    property bool lit: false
    signal clicked()

    implicitHeight: 34
    implicitWidth: caption.implicitWidth + 32

    readonly property bool over: area.containsMouse
    readonly property bool down: area.pressed && area.containsMouse

    Item {
        id: face
        width: root.width
        height: root.height
        // whole pixels, so the caption stays sharp
        x: root.look.brutal && root.down ? 2 : 0
        y: root.look.brutal && root.down ? 2 : 0
        opacity: root.look.ink && root.down ? 0.72 : 1
        Behavior on opacity { NumberAnimation { duration: root.look.hoverMs; easing.type: Easing.OutSine } }

        Plate {
            id: plate
            anchors.fill: parent
            radius: root.look.ink ? 17 : root.look.radius
            chamfer: root.look.chamfer
            property color tint: root.filled ? root.look.controlFill
                : root.down ? root.look.pressFill
                : root.over || root.lit ? root.look.hoverFill : root.look.alpha(root.look.hoverFill, 0)
            Behavior on tint {
                enabled: root.look.fadeMs > 0
                ColorAnimation { duration: root.look.fadeMs; easing.type: root.look.ease }
            }
            property color edge: root.lit || (root.look.galdr && root.over) ? root.look.accent : root.look.lineStrong
            Behavior on edge {
                enabled: root.look.fadeMs > 0
                ColorAnimation { duration: root.look.fadeMs; easing.type: root.look.ease }
            }
            fill: plate.tint
            stroke: plate.edge
            line: root.filled ? 0 : 1
            opacity: root.filled && root.over && !root.down ? 0.88 : 1
            Behavior on opacity {
                enabled: root.look.fadeMs > 0
                NumberAnimation { duration: root.look.fadeMs }
            }
        }
        Text {
            id: caption
            anchors.centerIn: parent
            width: Math.min(implicitWidth, root.width - 12)
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: root.look.galdr ? root.look.caps(root.label) : root.label
            color: root.filled ? root.look.controlInk : root.look.text
            font.family: root.look.galdr ? root.look.display : root.look.family
            font.weight: root.look.galdr ? Font.DemiBold : root.look.strongWeight
            font.pixelSize: root.look.galdr ? 14 : 13
            font.letterSpacing: root.look.galdr ? 1.6 : 0
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
