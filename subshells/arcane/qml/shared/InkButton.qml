import QtQuick
import QtQuick.Controls
import QtQuick.Shapes

Button {
    id: root
    required property var colors
    property bool marked: false
    property bool ornamental: false
    property bool pill: false
    property bool animate: true
    implicitHeight: 34
    implicitWidth: Math.max(40, label.implicitWidth + 24)
    padding: 8
    hoverEnabled: true
    contentItem: Text {
        id: label
        text: root.text
        font.family: root.colors.serif
        font.pixelSize: 12
        font.weight: root.marked ? Font.DemiBold : Font.Normal
        color: root.marked || root.down ? root.colors.onAccent : root.colors.ink
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        opacity: root.enabled ? 1 : 0.4
    }
    background: Item {
        id: frame
        Shape {
            anchors.fill: parent
            visible: root.ornamental
            ShapePath {
                strokeColor: root.hovered ? root.colors.red : root.colors.rule
                strokeWidth: 1.2
                fillColor: root.marked || root.down ? root.colors.red : root.hovered ? root.colors.shadow : root.colors.paper
                startX: 8; startY: 1
                PathLine { x: frame.width-8; y: 1 }
                PathLine { x: frame.width-1; y: 8 }
                PathLine { x: frame.width-1; y: frame.height-8 }
                PathLine { x: frame.width-8; y: frame.height-1 }
                PathLine { x: 8; y: frame.height-1 }
                PathLine { x: 1; y: frame.height-8 }
                PathLine { x: 1; y: 8 }
                PathLine { x: 8; y: 1 }
            }
        }
        Rectangle {
            anchors.fill: parent
        color: root.marked || root.down ? root.colors.red : root.hovered ? root.colors.shadow : root.pill ? root.colors.paper : "transparent"
        border.color: root.activeFocus ? root.colors.red : root.colors.rule
        border.width: root.ornamental ? 0 : root.activeFocus ? 2 : 1
        visible: !root.ornamental
        radius: root.pill ? height/2 : 0
        Behavior on color { enabled: root.animate; ColorAnimation { duration: 150 } }
    }
    }
}
