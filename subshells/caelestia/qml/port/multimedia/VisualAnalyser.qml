import QtQuick
import "../images"

// Upstream's VisualAnalyser: the dominant colour of a picture, from a file or from an image provider
// (which the quantizer cannot read, so it is drawn unseen and grabbed).
Item {
    id: root

    property url source
    readonly property color dominantColour: analyser.dominantColour
    readonly property real luminance: analyser.luminance
    readonly property bool provided: source.toString().startsWith("image://")

    width: 64
    height: 64

    Image {
        id: picture

        anchors.fill: parent
        source: root.provided ? root.source : ""
        asynchronous: true
        opacity: 0
        onStatusChanged: {
            if (status === Image.Ready)
                analyser.requestUpdate();
        }
    }

    ImageAnalyser {
        id: analyser

        source: root.provided ? "" : root.source.toString()
        sourceItem: root.provided ? picture : null
    }
}
