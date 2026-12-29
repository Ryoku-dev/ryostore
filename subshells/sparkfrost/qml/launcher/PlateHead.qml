import QtQuick
import "../common"

// A heading in the middle of its line, a rule running out to either side.
Item {
    id: root

    property string text: ""

    Txt {
        id: word
        anchors.centerIn: parent
        text: root.text.toUpperCase()
        font.pixelSize: 11
        font.letterSpacing: 2.4
        weight: Font.DemiBold
        color: Theme.gold
    }
    Repeater {
        model: 2
        Item {
            required property int index
            readonly property real reach: (root.width - word.width) / 2 - 22
            x: index === 0 ? 8 : root.width - 8 - reach
            width: Math.max(0, reach)
            height: root.height
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop {
                        position: parent.parent.index === 0 ? 0 : 1
                        color: "transparent"
                    }
                    GradientStop {
                        position: parent.parent.index === 0 ? 1 : 0
                        color: Theme.alpha(Theme.khaki, 0.6)
                    }
                }
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                x: parent.index === 0 ? parent.width - 2 : -3
                width: 5
                height: 5
                rotation: 45
                antialiasing: true
                color: Theme.accent
            }
        }
    }
}
