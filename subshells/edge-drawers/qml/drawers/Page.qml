import QtQuick

// A page of a drawer that is not its own: settings or help. A line with the way back and
// the title, and under it what is put in it, from top to bottom, on a card that scrolls.
FocusScope {
    id: page
    required property var ctl
    required property string title
    readonly property real fs: page.ctl.cfg.fontSize
    property alias extra: head.extra     // at the right end of the title
    property alias spacing: body.spacing
    readonly property alias flick: flick
    default property alias content: body.data
    implicitHeight: head.height + 8 + flick.contentHeight

    PageHeader { id: head; ctl: page.ctl; title: page.title }
    Card {
        sheet: true
        pad: 4
        anchors.top: head.bottom
        anchors.topMargin: 8
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        Scroller {
            id: flick
            anchors.fill: parent
            contentHeight: body.implicitHeight
            Column {
                id: body
                width: flick.width - 6
                bottomPadding: 8
            }
        }
    }
}
