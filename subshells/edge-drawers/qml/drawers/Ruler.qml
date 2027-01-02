import QtQuick
import "kit"

// A line with ticks on it, the longer ones every fifth, as under the title of
// Ryoku's quick settings.
Item {
    id: ruler
    objectName: "ruler"
    readonly property real step: 8
    height: 7
    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Theme.hair }
    Repeater {
        model: Math.max(0, Math.floor((ruler.width - 1) / ruler.step) + 1)
        Rectangle {
            required property int index
            readonly property bool fifth: index % 5 === 0
            x: index * ruler.step
            anchors.bottom: parent.bottom
            width: 1
            height: fifth ? 7 : 4
            color: Theme.faint
            opacity: fifth ? 1 : 0.55
        }
    }
}
