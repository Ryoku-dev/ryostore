import QtQuick

// ‹ value › for longer lists of choices: [{ label, value }].
Item {
    id: root

    property var options: []
    property var current
    property string label: ""
    readonly property int index: {
        for (let i = 0; i < root.options.length; i++) {
            if (root.options[i].value === root.current)
                return i;
        }
        // A value from a file made by hand.
        return -1;
    }

    signal picked(var value)

    implicitWidth: 240
    implicitHeight: 32
    Accessible.role: Accessible.ComboBox
    Accessible.name: root.label

    IconBtn {
        id: prev
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: 28
        implicitHeight: 28
        radius: Theme.rCtrl
        icon: "chevronLeft"
        iconSize: 14
        label: root.label
        opacity: root.index > 0 ? 1 : 0.4
        border.width: activeFocus ? 2 : 1
        border.color: activeFocus ? Theme.accent : Theme.hairline
        onClicked: if (root.index > 0)
            root.picked(root.options[root.index - 1].value)
    }

    Txt {
        anchors.left: prev.right
        anchors.right: next.left
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignHCenter
        text: root.index >= 0 ? root.options[root.index].label : String(root.current ?? "") || (root.options[0]?.label ?? "")
    }

    IconBtn {
        id: next
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: 28
        implicitHeight: 28
        radius: Theme.rCtrl
        icon: "chevronRight"
        iconSize: 14
        label: root.label
        opacity: root.index < root.options.length - 1 ? 1 : 0.4
        border.width: activeFocus ? 2 : 1
        border.color: activeFocus ? Theme.accent : Theme.hairline
        onClicked: if (root.index < root.options.length - 1)
            root.picked(root.options[root.index + 1].value)
    }
}
