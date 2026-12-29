import QtQuick
import "../common"

// A word over a swatch while the pointer rests on it.
Rectangle {
    id: tip
    property bool shown: false
    property string text: ""
    visible: tip.shown
    z: 10
    y: -height - 4
    anchors.horizontalCenter: parent.horizontalCenter
    width: tipText.implicitWidth + 12
    height: tipText.implicitHeight + 6
    radius: 4
    color: Theme.alpha(Theme.deepest, 0.92)
    border.width: 1
    border.color: Theme.hairline
    Txt {
        id: tipText
        anchors.centerIn: parent
        text: tip.text
        font.pixelSize: 11
    }
}
