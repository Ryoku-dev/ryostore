import QtQuick
import Quickshell.Widgets

// A round picture, or a letter when there is none.
ClippingRectangle {
    id: root
    property url source
    property string letter: ""
    radius: width / 2
    color: "transparent"
    Image { id: img; anchors.fill: parent; source: root.source; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(root.width * 2, root.height * 2); asynchronous: true }
    Say { visible: img.status !== Image.Ready; anchors.centerIn: parent; voice: "act"; size: 17; text: root.letter; color: "#ffffff" }
}
