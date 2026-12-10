import QtQuick

// The top of a page: where you are, the title, one line about it and, on the
// pages with options, the reset button.
Item {
    id: root

    property var look
    property string title
    property string subtitle
    property bool resettable: false

    signal reset()

    implicitHeight: 141

    Meta {
        y: 33
        look: root.look
        text: root.look.style.name + " / " + root.title
        color: root.look.accentText
        font.pixelSize: 11
    }
    Text {
        y: 52
        height: 50
        verticalAlignment: Text.AlignVCenter
        text: root.look.caps(root.title)
        textFormat: Text.PlainText
        color: root.look.text
        renderType: root.look.headRender
        font.family: root.look.display
        font.weight: root.look.headWeight
        font.pixelSize: root.look.titleSize
        font.letterSpacing: root.look.titleTrack
    }
    Label {
        y: 105
        width: parent.width
        elide: Text.ElideRight
        look: root.look
        text: root.subtitle
        color: root.look.muted
        font.pixelSize: 13
    }
    PushButton {
        objectName: "reset"
        visible: root.resettable
        anchors.right: parent.right
        y: 62
        width: 201
        look: root.look
        text: root.look.t("Restore default")
        onAct: root.reset()
    }
    Divider {
        anchors.bottom: parent.bottom
        x: 12
        width: parent.width - 24
        look: root.look
    }
}
