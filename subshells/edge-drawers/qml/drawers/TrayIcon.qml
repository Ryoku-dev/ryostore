import QtQuick
import "kit"

// A tray app's icon: the first of `sources` that loads, or a symbol.
Item {
    id: icon

    property var sources: []
    property real size: 16
    property color ink: Theme.dim
    property string symbol: "apps"
    property int at: 0
    // a list made anew with the same in it is not a new icon
    readonly property string all: JSON.stringify(icon.sources)
    onAllChanged: icon.at = 0

    implicitWidth: icon.size
    implicitHeight: icon.size
    Image {
        id: image
        anchors.fill: parent
        source: icon.sources[icon.at] || ""
        sourceSize: Qt.size(icon.size * 2, icon.size * 2)
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        onStatusChanged: if (image.status === Image.Error) Qt.callLater(icon.next)
    }
    function next() { if (image.status === Image.Error && icon.at < icon.sources.length) icon.at++; }
    Text {
        anchors.centerIn: parent
        visible: icon.at >= icon.sources.length
        text: icon.symbol
        color: icon.ink
        font.family: Theme.icons
        font.pixelSize: icon.size
    }
}
