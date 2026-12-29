import QtQuick
import "../common"

// "Label ........ value" with the value in mono, right-aligned.
Item {
    id: root

    property string label: ""
    property string value: ""
    property color valueColor: Theme.text1

    implicitHeight: 28
    implicitWidth: 300

    // Every other row on a faint band, as on the game's stat sheets.
    Rectangle {
        visible: Math.round(root.y / Math.max(1, root.height)) % 2 === 0
        anchors.fill: parent
        anchors.leftMargin: -8
        anchors.rightMargin: -8
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: Theme.alpha(Theme.text2, over.hovered ? 0.20 : 0.10)
            }
            GradientStop {
                position: 1
                color: Theme.alpha(Theme.text2, over.hovered ? 0.06 : 0.02)
            }
        }
    }
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 4
        height: 4
        rotation: over.hovered ? 225 : 45
        antialiasing: true
        color: Theme.gold
        opacity: over.hovered ? 1 : 0.6
        Behavior on rotation {
            NumberAnimation {
                duration: Theme.t500
                easing.type: Easing.OutCubic
            }
        }
    }
    HoverHandler {
        id: over
    }
    Txt {
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width * 0.42
        text: root.label
        color: Theme.text2
    }
    Txt {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width * 0.55
        horizontalAlignment: Text.AlignRight
        text: root.value
        mono: true
        color: root.valueColor
    }
}
