import QtQuick

// A bare black box with a hairline and four marked corners, as on Ryoku's
// own pages.
Item {
    id: root

    property bool lit: false
    property real arm: 7

    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.deepest, 0.92)
        border.width: 1
        border.color: Theme.alpha(Theme.khaki, root.lit ? 0.7 : 0.35)
    }
    Repeater {
        model: 8
        Rectangle {
            required property int index
            readonly property bool across: index < 4
            width: across ? root.arm : 2
            height: across ? 2 : root.arm
            x: index % 2 === 0 ? 0 : root.width - width
            y: index % 4 < 2 ? 0 : root.height - height
            color: root.lit ? Theme.accent : Theme.khaki
        }
    }
}
