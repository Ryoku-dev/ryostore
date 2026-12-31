import QtQuick
import QtQuick.Shapes

// A sight with a needle that points somewhere, or simply sits there. at: 0 to 1 of a full turn, -1 for none.
Item {
    id: root
    property color ink: Look.paper
    property real at: -1
    implicitWidth: Look.px(40); implicitHeight: width
    readonly property real r: width / 2
    Rectangle { anchors.centerIn: parent; width: parent.width * 0.78; height: width; radius: width / 2; color: "transparent"; border.width: 1; border.color: root.ink; antialiasing: true }
    Rectangle { anchors.centerIn: parent; width: parent.width * 0.40; height: width; radius: width / 2; color: "transparent"; border.width: 1; border.color: root.ink; antialiasing: true }
    Rectangle { anchors.centerIn: parent; width: parent.width; height: 1; color: root.ink }
    Rectangle { anchors.centerIn: parent; height: parent.height; width: 1; color: root.ink }
    Item {
        visible: root.at >= 0; anchors.fill: parent; rotation: root.at * 360
        Behavior on rotation { RotationAnimation { duration: Look.swift; direction: RotationAnimation.Shortest; easing.type: Easing.OutBack } }
        Rectangle { x: root.r - width / 2; y: root.r - height; width: Look.px(2.4); height: root.r * 0.78; color: Look.red; antialiasing: true }
    }
}
