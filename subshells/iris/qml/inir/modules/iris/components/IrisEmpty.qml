pragma ComponentBehavior: Bound
import QtQuick
import inir.modules.iris.style

// A single subject in an empty pane. The drawing exists only while the message is on screen.
Column {
    id: root
    property string glyph: "search_off"
    required property string text
    property string detail: ""
    property real extent: Math.round(88 * IrisStyle.density)
    spacing: IrisStyle.spaceSmall

    Loader {
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(root.width, root.extent * 1.6)
        height: root.extent
        active: root.visible
        sourceComponent: IrisLight { glyph: root.glyph }
    }
    IrisText {
        width: root.width
        text: root.text
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        font.weight: IrisStyle.weight(root.detail ? Font.DemiBold : Font.Medium)
    }
    IrisText {
        width: root.width
        visible: root.detail.length > 0
        text: root.detail
        role: IrisText.Meta
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
    }
}
