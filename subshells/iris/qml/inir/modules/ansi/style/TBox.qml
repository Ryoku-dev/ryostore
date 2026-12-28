import QtQuick
import QtQuick.Window
import Quickshell
import Quickshell.Wayland

// A ground and its drawn line. `tight` brings the line near the edge, for a surface one row tall.
ShaderEffect {
    id: root
    property string part: Tui.surfaces[String(root.QsWindow.window?.WlrLayershell?.namespace ?? "").replace("quickshell:", "")] ?? ""
    readonly property var wear: Tui.dress(root.part)
    property string frame: root.wear.frame
    property color tone: root.wear.line
    property color paint: root.wear.ground
    property bool tight: false
    property real fill: -1
    property color fillTone: Tui.accent
    property vector4d openTop: Qt.vector4d(-1, -1, -1, -1)
    property vector4d openBottom: Qt.vector4d(-1, -1, -1, -1)
    property bool uprights: false
    readonly property real dpr: root.Screen.devicePixelRatio > 0 ? root.Screen.devicePixelRatio : 1
    readonly property int stroke: Tui.stroke

    blending: true
    readonly property real kind: Tui.frameIndex(root.frame)
    readonly property real weight: root.stroke * root.dpr
    readonly property real radius: Tui.frameRadius(root.frame) * root.dpr
    readonly property vector2d box: Qt.vector2d(Math.round(root.width * root.dpr), Math.round(root.height * root.dpr))
    readonly property vector2d cell: Qt.vector2d(Tui.cw * root.dpr, (root.tight ? Tui.cw : Tui.ch) * root.dpr)
    readonly property vector4d gapTop: root.openTop
    readonly property vector4d gapBottom: root.openBottom
    property color lineColor: root.tone
    readonly property color ground: root.paint
    readonly property color levelColor: root.fillTone
    readonly property real level: root.fill
    readonly property real ticks: root.uprights ? 1 : 0
    fragmentShader: Qt.resolvedUrl("frame.frag.qsb")
    Behavior on lineColor { enabled: Tui.motion > 0; ColorAnimation { duration: Tui.ms(120) } }
}
