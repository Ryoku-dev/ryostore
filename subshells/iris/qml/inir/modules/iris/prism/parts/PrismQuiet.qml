import QtQuick
import inir.modules.iris.prism.core
import inir.modules.iris.prism.controls

Item {
    id: root
    property string glyph: "check_circle"
    property string text: ""
    implicitHeight: Math.max(mark.height, say.implicitHeight) + PrismTheme.dp(8)

    PrismGlyph {
        id: mark
        anchors.verticalCenter: parent.verticalCenter
        text: root.glyph
        iconSize: PrismTheme.dp(17)
        color: PrismTheme.ink3
    }
    PrismText {
        id: say
        x: mark.width + PrismTheme.dp(10)
        width: root.width - x
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        color: PrismTheme.ink2
        font.pixelSize: PrismTheme.small
        wrapMode: Text.WordWrap
        maximumLineCount: 3
    }
}
