import QtQuick
import "kit"

// The top line of every drawer: its title, whatever it adds, and the buttons
// they all have.
Item {
    id: header

    required property var ctl
    required property string title
    property string icon: ""             // for the styles that show one
    // goes before the buttons; centre it on the line
    default property alias extra: extras.data
    readonly property real fs: header.ctl.cfg.fontSize

    width: parent ? parent.width : 0
    height: header.fs * 2
    HeaderTitle { cfg: header.ctl.cfg; text: header.title; icon: header.icon; end: buttons.width + 8 }
    Row {
        id: buttons
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12
        Row {
            id: extras
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12
        }
        IconButton { objectName: "help"; fs: header.fs; text: "help"; onClicked: header.ctl.page = "help" }
        IconButton { objectName: "settings"; fs: header.fs; text: "settings"; onClicked: header.ctl.page = "settings" }
        IconButton {
            objectName: "pin"
            fs: header.fs
            text: "push_pin"
            on: header.ctl.mode === "pinned"
            onClicked: header.ctl.mode = on ? "used" : "pinned"
        }
        IconButton { objectName: "close"; fs: header.fs; text: "close"; onClicked: header.ctl.close() }
    }
}
