import QtQuick
import QtQuick.Window
import inir.modules.common.functions

// A level read in cells. `TSlider` is the one a hand moves.
Item {
    id: root

    property real value: 0
    property real mark: -1
    property string kind: Tui.gauge
    property color tone: Tui.gaugeTone
    property color end: root.hot && Tui.heat ? Tui.hot : root.tone
    // Its cells warm up along the way: calm, warm, hot.
    property bool hot: false
    property color track: Tui.track
    property color quiet: Tui.dim      // what its brackets and dots are written in
    readonly property real shown: Tui.clamp(isNaN(root.value) ? 0 : root.value, 0, 1)
    readonly property real dpr: root.Screen.devicePixelRatio > 0 ? root.Screen.devicePixelRatio : 1

    implicitHeight: Tui.ch
    height: Tui.ch

    ShaderEffect {
        anchors.fill: parent
        visible: root.kind !== "ascii"
        property real kind: Tui.gauges.indexOf(root.kind) + 1
        property real value: root.shown
        property real mark: root.mark
        property vector2d box: Qt.vector2d(Math.round(width * root.dpr), Math.round(height * root.dpr))
        property vector2d cell: Qt.vector2d(Tui.cw * root.dpr, Tui.ch * root.dpr)
        property color on: root.hot && Tui.heat ? Tui.calm : root.tone
        property color warm: root.hot && Tui.heat ? Tui.warm : ColorUtils.mix(root.tone, root.end, 0.5)
        property color end: root.end
        property color off: root.track
        fragmentShader: Qt.resolvedUrl("gauge.frag.qsb")
    }
    Row {
        visible: root.kind === "ascii"
        readonly property int room: Math.max(0, Tui.cols(root.width) - 2)
        readonly property int full: Math.round(root.shown * room)
        TText { say: "["; color: root.quiet }
        TText { say: "#".repeat(parent.full); color: root.hot ? Tui.heatOf(root.shown) : root.tone; elide: Text.ElideNone }
        TText { say: ".".repeat(Math.max(0, parent.room - parent.full)); color: root.quiet; elide: Text.ElideNone }
        TText { say: "]"; color: root.quiet }
    }
}
