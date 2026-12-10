import QtQuick

// One on/off option: its name, one line saying what it does, and the switch.
Item {
    id: root

    property var look
    property string title
    property string hint
    property bool checked: false
    property bool divided: false
    property int margin: 20
    property alias control: toggle

    signal toggled(bool value)

    implicitHeight: 58

    Column {
        anchors.left: parent.left
        anchors.leftMargin: root.margin
        anchors.right: toggle.left
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2
        Label { look: root.look; text: root.title; width: parent.width; elide: Text.ElideRight }
        Label {
            look: root.look
            text: root.hint
            visible: text !== ""
            width: parent.width
            elide: Text.ElideRight
            color: root.look.muted
            font.pixelSize: 11
        }
    }
    Toggle {
        id: toggle
        anchors.right: parent.right
        anchors.rightMargin: root.margin
        anchors.verticalCenter: parent.verticalCenter
        look: root.look
        checked: root.checked
        onToggled: value => root.toggled(value)
    }
    Divider {
        visible: root.divided
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: root.margin + 12
        anchors.rightMargin: root.margin + 12
        look: root.look
    }
}
