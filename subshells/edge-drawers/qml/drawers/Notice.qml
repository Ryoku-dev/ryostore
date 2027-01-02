import QtQuick

// A problem to tell about, above a drawer's list, until it is dismissed.
Item {
    id: notice

    required property var cfg
    required property string text
    signal dismissed()

    readonly property real fs: notice.cfg.fontSize
    width: parent ? parent.width : 0
    height: words.implicitHeight + 16
    visible: notice.text !== ""
    Plate { anchors.fill: parent; style: notice.cfg.stripStyle; part: "field"; chosen: true }
    PlainLabel {
        id: words
        cfg: notice.cfg
        fs: notice.fs - 1
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.right: cross.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        text: notice.text
        wrapMode: Text.Wrap
    }
    IconButton {
        id: cross
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        fs: notice.fs
        text: "close"
        onClicked: notice.dismissed()
    }
}
