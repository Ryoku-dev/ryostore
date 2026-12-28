import QtQuick
import inir.modules.waffle.looks

// What a face says while it has nothing to show: what is missing and, when there is room, what brings it.
Column {
    id: root

    required property var face
    property string glyph: "info"
    property string title: ""
    property string detail: ""

    anchors.centerIn: parent
    width: parent.width
    spacing: root.face.dp(root.face.small ? 5 : 8)

    FaceIcon {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.glyph
        size: root.face.dp(root.face.small ? 26 : root.face.medium ? 30 : 36)
        color: root.face.foregroundSecondary
    }
    FaceText {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: root.title
        color: root.face.foreground
        wrapMode: Text.Wrap
        maximumLineCount: 2
        elide: Text.ElideRight
        font.pixelSize: root.face.dp(root.face.large ? 16 : 14)
        font.weight: Font.Medium
    }
    FaceText {
        width: parent.width
        visible: root.detail.length > 0 && (!root.face.small || root.face.contentHeight >= root.face.dp(130))
        horizontalAlignment: Text.AlignHCenter
        text: root.detail
        wrapMode: Text.Wrap
        maximumLineCount: 2
        elide: Text.ElideRight
        font.pixelSize: root.face.dp(11)
        color: root.face.foregroundSecondary
    }
}
