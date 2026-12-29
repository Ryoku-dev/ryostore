import QtQuick
import inir.modules.iris.widgets

// The two lines every widget of Album signs with: what it is, or what it says, and the detail under it.
Column {
    id: root
    required property var leaf
    property string title: ""
    property string detail: ""
    property real size: 14.5
    property int lines: 1
    property bool trailing: false
    spacing: root.leaf.face.dp(1)
    FaceText {
        face: root.leaf.face
        width: root.width
        visible: text.length > 0
        horizontalAlignment: root.trailing ? Text.AlignRight : Text.AlignLeft
        text: root.title
        size: root.size
        weight: Font.DemiBold
        wrapMode: root.lines > 1 ? Text.Wrap : Text.NoWrap
        maximumLineCount: root.lines
        color: root.leaf.ink
    }
    FaceText {
        face: root.leaf.face
        width: root.width
        visible: text.length > 0
        horizontalAlignment: root.trailing ? Text.AlignRight : Text.AlignLeft
        text: root.detail
        size: 12
        wrapMode: root.lines > 1 ? Text.Wrap : Text.NoWrap
        maximumLineCount: root.lines
        color: root.leaf.ink2
    }
}
