import QtQuick

// The top line of a drawer's settings and help: back, and the page's title.
Item {
    id: header

    required property var ctl
    required property string title
    default property alias extra: extras.data    // at the right end
    readonly property real fs: header.ctl.cfg.fontSize

    width: parent ? parent.width : 0
    height: header.fs * 2
    IconButton {
        id: back
        objectName: "back"
        anchors.verticalCenter: parent.verticalCenter
        fs: header.fs
        text: "arrow_back"
        onClicked: header.ctl.page = "main"
    }
    HeaderTitle { fs: header.fs; text: header.title; start: back.width + 8; end: extras.width + 8 }
    Row {
        id: extras
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
    }
}
