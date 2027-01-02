import QtQuick
import "kit"

// A symbol to click, as in a drawer's header.
Text {
    id: button

    required property real fs       // the drawer's text size
    property bool on: false
    property bool dark: false       // on a row that is solid
    readonly property alias hovered: area.containsMouse
    signal clicked()

    font.family: Theme.icons
    font.pixelSize: button.fs + 5
    color: button.dark ? Qt.rgba(Theme.accentInk.r, Theme.accentInk.g, Theme.accentInk.b, button.hovered ? 1 : 0.7)
        : button.hovered || button.on ? Theme.accent : Theme.dim
    // Ryoku's own buttons show the plate they are on
    Loader {
        z: -1
        anchors.centerIn: parent
        width: button.fs * 2
        height: width
        active: Theme.follows && (button.on || button.hovered)
        sourceComponent: Component { Plate { style: "ryoku"; part: "tool"; chosen: button.on; hovered: button.hovered } }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        anchors.margins: -4
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
