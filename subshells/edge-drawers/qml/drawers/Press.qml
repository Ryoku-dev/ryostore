import QtQuick
import "kit"

// A word to click, in the line under a list or beside a title.
PlainLabel {
    id: press
    property bool on: false
    readonly property alias hovered: area.containsMouse
    signal clicked()
    color: press.on || press.hovered ? Theme.accent : Theme.dim
    MouseArea { id: area; anchors.fill: parent; anchors.margins: -4; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: press.clicked() }
}
