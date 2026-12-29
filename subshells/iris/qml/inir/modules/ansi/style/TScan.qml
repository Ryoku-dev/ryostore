import QtQuick

ShaderEffect {
    property real strength: Tui.scanlines
    property vector2d box: Qt.vector2d(width, height)
    visible: strength > 0
    fragmentShader: Qt.resolvedUrl("scan.frag.qsb")
}
