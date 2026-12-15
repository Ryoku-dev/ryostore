import QtQuick

// The plugin's mask with upstream's own shader; `source` is a texture provider.
ShaderEffect {
    property Item source
    property real topLeftRadius
    property real topRightRadius
    property real bottomRightRadius
    property real bottomLeftRadius
    property color color: "transparent"

    readonly property size size: Qt.size(width, height)
    readonly property vector4d radii: {
        const limit = radius => Math.max(0, Math.min(radius, width / 2, height / 2));
        return Qt.vector4d(limit(topLeftRadius), limit(topRightRadius), limit(bottomRightRadius), limit(bottomLeftRadius));
    }

    fragmentShader: Qt.resolvedUrl("../shaders/roundedmask.frag.qsb")
}
