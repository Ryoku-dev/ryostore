import QtQuick
import inir.modules.ansi.style

// One thing to press inside a part of a status line, as tall as the line, up to the edge of the screen.
MouseArea {
    id: root
    property int up: 0              // what the line has over its letters
    default property alias face: face.data
    height: AnsiBars.space
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    Accessible.role: Accessible.Button
    Item { id: face; y: root.up; width: root.width; height: Tui.ch }
}
