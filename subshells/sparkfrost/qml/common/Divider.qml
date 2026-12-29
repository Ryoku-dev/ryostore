import QtQuick

// A rule between two parts of a panel: a hairline that fades in from the
// left and ends in three small diamonds, lit one after another.
Item {
    id: root

    property color color: Theme.text2

    implicitWidth: 100
    implicitHeight: 7

    Rectangle {
        y: 3
        width: parent.width - 26
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: Theme.alpha(root.color, 0.05)
            }
            GradientStop {
                position: 1
                color: Theme.alpha(root.color, 0.5)
            }
        }
    }
    Repeater {
        model: 3
        delegate: Rectangle {
            id: gem
            required property int index
            x: root.width - 20 + gem.index * 7
            y: 1.5
            width: 4
            height: 4
            rotation: 45
            antialiasing: true
            color: Theme.gold
            opacity: 0.35 + 0.65 * Math.pow(0.5 + 0.5 * Math.sin(pulse.t * 1.6 - gem.index * 0.9), 6)
        }
    }
    Pulse {
        id: pulse
        anchors.fill: parent
    }
}
