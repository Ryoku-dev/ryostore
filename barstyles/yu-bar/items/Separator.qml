import QtQuick

// Between two groups of the bar: a short line, or a drop of ink.
Item {
    id: root

    property var look

    implicitWidth: root.look.px(root.look.ink ? 18 : 15)
    implicitHeight: parent ? parent.height : look.px(48)

    Rectangle {
        anchors.centerIn: parent
        width: root.look.ink ? root.look.px(4) : 1
        height: root.look.px(root.look.ink ? 4 : 22)
        radius: root.look.ink ? width / 2 : 0
        color: root.look.ink ? root.look.alpha(root.look.text, 0.35) : root.look.line
    }
}
