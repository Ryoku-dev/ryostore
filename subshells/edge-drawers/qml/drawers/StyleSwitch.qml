import QtQuick
import "kit"

// A switch in the style in force. It only shows `on`: a click is the caller's to act on.
Item {
    id: sw
    required property real fs
    required property real room          // the height of the row it is in
    property bool on: false
    signal clicked()

    // Ryoku's is as large as its style says, unless the row is too low for it
    readonly property real fit: Math.min(1, (sw.room - 2) / picture.height)
    width: picture.width * sw.fit
    height: picture.height * sw.fit

    Loader {
        id: picture
        scale: sw.fit
        transformOrigin: Item.TopLeft
        sourceComponent: Theme.follows ? ryoku : cyber
    }
    Component { id: ryoku; RyokuSwitch { checked: sw.on; hot: area.containsMouse } }
    Component { id: cyber; CyberSwitch { width: sw.fs * 3.2; height: sw.fs * 1.7; on: sw.on; hot: area.containsMouse } }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: sw.clicked()
    }
}
