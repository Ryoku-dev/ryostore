import QtQuick
import "../common"

// One of the launcher's two cards: a darker pane with marked corners.
Item {
    id: root

    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.deepest, 0.55)
        border.width: 1
        border.color: Theme.alpha(Theme.khaki, 0.28)
    }
    Repeater {
        model: 8
        Rectangle {
            required property int index
            readonly property bool across: index < 4
            width: across ? 14 : 2
            height: across ? 2 : 14
            x: index % 2 === 0 ? 0 : root.width - width
            y: index % 4 < 2 ? 0 : root.height - height
            color: Theme.alpha(Theme.khaki, 0.8)
        }
    }
}
