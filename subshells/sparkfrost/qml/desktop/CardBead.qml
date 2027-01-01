import QtQuick
import "../common"

// What runs on a card's threads: Frost's star, Ryoku's sun.
Item {
    id: root

    property bool lit: false
    width: 18
    height: 18

    Star {
        visible: !Theme.ryoku
        anchors.centerIn: parent
        size: root.lit ? 18 : 13
        color: Theme.select
        glow: root.lit ? 0.9 : 0.4
        Behavior on size {
            NumberAnimation {
                duration: Theme.t200
                easing.type: Easing.OutCubic
            }
        }
    }
    Rectangle {
        visible: Theme.ryoku
        anchors.centerIn: parent
        width: 18
        height: 18
        radius: 9
        color: Theme.alpha(Theme.accent, 0.25)
        scale: root.lit ? 1 : 0.6
        Behavior on scale {
            NumberAnimation {
                duration: Theme.t200
                easing.type: Easing.OutCubic
            }
        }
    }
    Rectangle {
        visible: Theme.ryoku
        anchors.centerIn: parent
        width: 10
        height: 10
        radius: 5
        color: Theme.accent
    }
}
