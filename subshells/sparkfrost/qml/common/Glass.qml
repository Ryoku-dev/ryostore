import QtQuick
import QtQuick.Effects

// Frosted glass: a tinted surface Hyprland blurs behind, a hairline edge,
// a soft top highlight and an optional grain that reads as frost.
Rectangle {
    id: root

    property bool frosted: true
    property bool topHighlight: true
    property color tint: Theme.glass

    color: root.tint
    radius: Theme.rPanel
    border.width: 1
    border.color: Theme.hairline

    Item {
        id: grainBox
        anchors.fill: parent
        visible: root.frosted && Theme.grain > 0.005
        opacity: Theme.grain
        layer.enabled: visible
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: grainMask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0
        }

        Image {
            anchors.fill: parent
            source: Qt.resolvedUrl("../assets/grain.png")
            fillMode: Image.Tile
            smooth: false
            asynchronous: true
        }
    }

    Rectangle {
        id: grainMask
        anchors.fill: parent
        radius: root.radius
        visible: false
        layer.enabled: true
    }

    Rectangle {
        visible: root.topHighlight
        x: root.radius
        y: 1
        width: Math.max(0, parent.width - 2 * root.radius)
        height: 1
        color: Theme.highlight
    }
}
