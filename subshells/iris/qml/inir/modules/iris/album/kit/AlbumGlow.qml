import QtQuick
import inir.modules.iris.style

// The light a page of Album stands in: the picture's hue as a lamp out of sight over its head, its second hue fainter to one
// side. The black under it stays black, which is what makes the colour read as light. `from` is the side it comes from.
Item {
    id: root

    property color lead: IrisTone.glow
    property color second: IrisTone.glow2
    property real strength: 0.6
    property string from: "top" // top | bottom | left | right | centre
    property real reach: 1

    ShaderEffect {
        anchors.fill: parent
        // By opacity alone, never `visible`: see AlbumMesh.
        opacity: root.strength > 0.005 ? 1 : 0
        blending: true
        fragmentShader: Qt.resolvedUrl("AlbumGlow.frag.qsb")
        readonly property real strength: root.strength
        readonly property color lead: root.lead
        readonly property color second: root.second
        readonly property real aspect: width / Math.max(1, height)
        readonly property vector4d box: Qt.vector4d(width, height, 0, 0)
        // iris-literal: where the lamps hang, in shares of the box; the page's composition
        readonly property vector4d lamp: root.from === "centre" ? Qt.vector4d(aspect * 0.5, 0.5, 0.62 * root.reach, 0.62 * root.reach)
            : root.from === "bottom" ? Qt.vector4d(aspect * 0.36, 1.12, aspect * 0.62 * root.reach, 0.95 * root.reach)
            : root.from === "left" ? Qt.vector4d(-aspect * 0.1, 0.35, aspect * 0.9 * root.reach, 0.9 * root.reach)
            : root.from === "right" ? Qt.vector4d(aspect * 1.1, 0.35, aspect * 0.9 * root.reach, 0.9 * root.reach)
            : Qt.vector4d(aspect * 0.36, -0.06, Math.max(0.7, aspect * 0.66) * root.reach, 0.95 * root.reach)
        readonly property vector4d lamp2: root.from === "centre" ? Qt.vector4d(aspect * 0.78, 0.2, 0.5 * root.reach, 0.5 * root.reach)
            : root.from === "bottom" ? Qt.vector4d(aspect * 0.86, 1.05, aspect * 0.46 * root.reach, 0.7 * root.reach)
            : Qt.vector4d(aspect * 0.92, 0, Math.max(0.5, aspect * 0.46) * root.reach, 0.7 * root.reach)
    }
}
