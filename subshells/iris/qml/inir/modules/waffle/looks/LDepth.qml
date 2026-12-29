import QtQuick

// Depth inside an accent fill: it sinks away from the light, always toward the tone its words read better on.
Rectangle {
    id: root
    property color fill: Lattice.accent
    readonly property bool darkens: Lattice.on(root.fill).hslLightness > 0.5
    function ink(alpha: real): color { return root.darkens ? Qt.rgba(0, 0, 0, alpha) : Qt.rgba(1, 1, 1, alpha) }
    anchors.fill: parent
    radius: parent?.radius ?? 0
    topLeftRadius: parent?.topLeftRadius ?? radius
    topRightRadius: parent?.topRightRadius ?? radius
    bottomLeftRadius: parent?.bottomLeftRadius ?? radius
    bottomRightRadius: parent?.bottomRightRadius ?? radius
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: root.ink(0.24) }
        GradientStop { position: 0.55; color: root.ink(0.08) }
        GradientStop { position: 1; color: root.ink(0) }
    }
}
