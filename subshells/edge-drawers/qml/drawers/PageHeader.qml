import QtQuick
import "kit"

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
    PlainLabel {
        anchors.left: back.right
        anchors.leftMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        cfg: header.ctl.cfg
        text: header.title
        fs: header.fs + (Theme.trim.ruled ? 1 : 4)
        strong: true
        heading: true
        engraved: true
    }
    Loader {
        anchors.top: parent.bottom
        anchors.topMargin: -3
        width: parent.width
        active: Theme.trim.ruled
        sourceComponent: Component { Ruler {} }
    }
    Row {
        id: extras
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
    }
}
