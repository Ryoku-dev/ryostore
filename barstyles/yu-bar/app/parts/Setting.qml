import QtQuick

// One option of the chosen item: its name and a line about it on the left, the
// control on the right.
Item {
    id: root

    property var look
    property string title
    property string note
    default property alias control: slot.data

    width: parent ? parent.width : 0
    implicitHeight: 54

    Column {
        anchors.verticalCenter: parent.verticalCenter
        width: slot.x - 16
        spacing: 2
        Label { look: root.look; text: root.title; width: parent.width; elide: Text.ElideRight }
        Label {
            visible: text !== ""
            width: parent.width
            elide: Text.ElideRight
            look: root.look
            text: root.note
            color: root.look.muted
            font.pixelSize: 11
        }
    }
    Item {
        id: slot
        x: Math.min(330, Math.round(parent.width * 0.4))
        width: parent.width - x
        height: childrenRect.height
        anchors.verticalCenter: parent.verticalCenter
    }
}
