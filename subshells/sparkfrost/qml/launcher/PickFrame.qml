import QtQuick
import "../common"

// The mark of the picked thing: a pane that glides to it, with corners that
// close in on arrival and a star riding its edge.
Item {
    id: root

    property bool tight: false
    // Bumped by every new pick.
    property int epoch: 0
    property real away: 0

    onEpochChanged: {
        if (Theme.k > 0)
            land.restart();
    }
    NumberAnimation {
        id: land
        target: root
        property: "away"
        from: 7
        to: 0
        duration: Theme.t200
        easing.type: Easing.OutBack
    }

    Rectangle {
        anchors.fill: parent
        visible: !root.tight
        color: Theme.alpha(Theme.lift, 0.75)
        border.width: 1
        border.color: Theme.alpha(Theme.khaki, 0.55)
    }
    // Light pooled at the lower edge, breathing.
    Rectangle {
        visible: !root.tight
        anchors.bottom: parent.bottom
        width: parent.width
        height: Math.min(30, parent.height * 0.5)
        opacity: 0.16 + 0.06 * Math.sin(pulse.t * 1.8)
        gradient: Gradient {
            GradientStop {
                position: 0
                color: "transparent"
            }
            GradientStop {
                position: 1
                color: Theme.accent
            }
        }
    }
    Repeater {
        model: 4
        delegate: Item {
            id: corner
            required property int index
            readonly property bool atRight: corner.index % 2 === 1
            readonly property bool atBottom: corner.index > 1
            readonly property color ink: Theme.ryoku ? Theme.accent : Theme.select
            x: corner.atRight ? root.width + 2 + root.away : -2 - root.away
            y: corner.atBottom ? root.height + 2 + root.away : -2 - root.away
            Rectangle {
                x: corner.atRight ? -12 : 0
                y: corner.atBottom ? -2 : 0
                width: 12
                height: 2
                color: corner.ink
            }
            Rectangle {
                x: corner.atRight ? -2 : 0
                y: corner.atBottom ? -12 : 0
                width: 2
                height: 12
                color: corner.ink
            }
        }
    }
    Star {
        x: root.width * (0.5 + 0.40 * Math.sin(pulse.t * 0.9)) - width / 2
        y: root.height + 1 - height / 2
        size: 14
        stretchY: 0.7
        color: Theme.select
        glow: 0.6
    }
    Pulse {
        id: pulse
        anchors.fill: parent
    }
}
