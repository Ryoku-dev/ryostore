import QtQuick

// The light a surface holds, in the accent and the scheme's second hue: every canvas and flyout wears it through
// LSurface and WPane; Solid is the material without it.
Item {
    id: root
    /// Where it enters, 0..1 of the surface, and how far it reaches in px.
    property point from: Qt.point(0.92, -0.06)
    property real reach: Math.min(Lattice.s(420), Math.max(Lattice.s(150), Math.min(root.width, root.height) * 0.72))
    property real across: 1.5
    property real strength: Lattice.bloom
    property real seed: 0.3
    /// Its points; only a head with nothing written under the light wears them.
    property real points: 0
    property real radius: 0
    property vector4d radii: Qt.vector4d(root.radius, root.radius, root.radius, root.radius)
    property color tint: Lattice.bloomNear
    property color second: Lattice.bloomFar

    anchors.fill: parent
    Loader {
        anchors.fill: parent
        active: root.strength > 0 && root.visible && root.width > 8 && root.height > 8
        sourceComponent: ShaderEffect {
            readonly property vector4d box: Qt.vector4d(width, height, root.strength, root.seed)
            readonly property vector4d radii: root.radii
            readonly property vector4d from: Qt.vector4d(root.from.x, root.from.y, root.reach, Lattice.s(6))
            readonly property vector4d near_: Qt.vector4d(root.tint.r, root.tint.g, root.tint.b, root.points)
            readonly property vector4d far_: Qt.vector4d(root.second.r, root.second.g, root.second.b, root.across)
            fragmentShader: Qt.resolvedUrl("LBloom.frag.qsb")
        }
    }
}
