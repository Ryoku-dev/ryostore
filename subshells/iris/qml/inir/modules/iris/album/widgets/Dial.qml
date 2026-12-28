import QtQuick
import inir.modules.iris.style

// A clock face: a fine ring of minutes, its hours a little longer, and three hands.
Item {
    id: root
    required property var leaf
    property var time: new Date()
    property bool seconds: true
    readonly property real r: Math.min(root.width, root.height) / 2
    readonly property real minute: root.time.getMinutes() + (root.seconds ? root.time.getSeconds() / 60 : 0)
    readonly property int marks: root.r > 90 ? 60 : 12

    Repeater {
        model: root.marks
        Item {
            id: tick
            required property int index
            readonly property int at: root.marks === 60 ? tick.index : tick.index * 5
            readonly property bool hour: tick.at % 5 === 0
            x: root.width / 2
            y: root.height / 2
            rotation: tick.at * 6
            Rectangle {
                width: Math.max(1.4, root.r * (tick.at % 15 === 0 ? 0.026 : tick.hour ? 0.02 : 0.01))
                height: root.r * (tick.at % 15 === 0 ? 0.15 : tick.hour ? 0.1 : 0.05)
                x: -width / 2
                y: -root.r * 0.98
                radius: width / 2
                antialiasing: true
                color: tick.at % 15 === 0 ? root.leaf.ink : Qt.alpha(root.leaf.ink, tick.hour ? 0.55 : 0.32)
            }
        }
    }
    component Hand: Item {
        id: hand
        property real reach: 0.5
        property real weight: 0.05
        x: root.width / 2
        y: root.height / 2
        Rectangle { width: root.r * hand.weight; height: root.r * (hand.reach + 0.1); x: -width / 2; y: -root.r * hand.reach; radius: width / 2; antialiasing: true; color: root.leaf.ink }
    }
    Hand { reach: 0.5; weight: 0.062; rotation: ((root.time.getHours() % 12) + root.time.getMinutes() / 60) * 30 }
    Hand { reach: 0.8; weight: 0.046; rotation: root.minute * 6 }
    Item {
        visible: root.seconds
        x: root.width / 2
        y: root.height / 2
        rotation: root.time.getSeconds() * 6
        Rectangle { width: Math.max(1.5, root.r * 0.018); height: root.r * 1.08; x: -width / 2; y: -root.r * 0.9; radius: width / 2; antialiasing: true; color: root.leaf.spark }
    }
    Rectangle { anchors.centerIn: parent; width: Math.max(5, Math.round(root.r * 0.085)); height: width; radius: width / 2; color: root.seconds ? root.leaf.spark : root.leaf.ink }
}
