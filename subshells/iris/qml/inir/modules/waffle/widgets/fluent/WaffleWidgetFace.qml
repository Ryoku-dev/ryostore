pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import inir.services
import inir.modules.shared.background.widgets
import inir.modules.waffle.looks

// The shared geometry stays intact. Waffle draws a matte Fluent tile instead of blur over the wallpaper.
Item {
    id: root
    required property var widget
    default property alias content: body.data
    property Item cut: null
    property bool plateless: false
    readonly property string size: widget.sizeClass
    readonly property bool small: size === "small"
    readonly property bool medium: size === "medium"
    readonly property bool large: size === "large"
    readonly property var footprint: DesktopWidgetRegistry.footprint(size)
    readonly property real contentScale: Math.max(0.1, Math.min(width / footprint.width, height / footprint.height))
    function dp(value: real): real { return Math.round(value * contentScale) }
    function figureSize(value: var, available: real, maximum: real): real {
        return Math.max(1, Math.floor(Math.min(maximum, available / Math.max(1, String(value).length * 0.57))))
    }
    property real padding: dp(small ? 14 : 17)
    readonly property real contentWidth: Math.max(0, width - padding * 2)
    readonly property real contentHeight: Math.max(0, height - padding * 2)
    readonly property real radius: Math.min(width / 2, height / 2, widget.cornerRadiusOverride >= 0 ? widget.cornerRadiusOverride : dp(Lattice.radiusPanel / Lattice.scale))
    readonly property bool moving: widget.powerActive && widget.visible && widget.motionActive
    // A plate at no opacity, the clock's default, is no plate: the ink answers the wallpaper then.
    readonly property bool clear: plateless || widget.showBackground === false || strength <= 0
    readonly property bool darkText: widget.colorMode === "dark" ? true
        : widget.colorMode === "light" ? false : clear ? widget.inkOnLight : !Lattice.dark
    readonly property real strength: Lattice.clamp(Number(widget.backgroundOpacity) || 0, 0, 1)
    readonly property real plateOpacity: strength <= 0 ? 0 : 0.86 + 0.14 * strength
    readonly property color plateFill: Lattice.neutral(darkText ? 0.94 : 0.15, plateOpacity)
    readonly property color foreground: darkText ? "#151820" : "#FAFAFF"
    readonly property color foregroundSecondary: Qt.alpha(foreground, 0.76)
    readonly property color foregroundTertiary: Qt.alpha(foreground, 0.62)
    readonly property color accent: clear ? foreground : Lattice.tone(Lattice.seed, darkText ? 0.36 : 0.74)
    readonly property color accentForeground: Lattice.on(accent)
    readonly property color danger: darkText ? "#a4262c" : "#ff99a4"
    readonly property color fill: Qt.alpha(foreground, 0.07)
    readonly property color fillHover: Qt.alpha(foreground, 0.13)
    readonly property bool stacked: widget.stacked
    readonly property real slide: widget.stackPos
    readonly property bool plated: !stacked || widget.stackShown
    readonly property bool outlined: widget.showBorder && widget.borderWidth > 0 && widget.borderOpacity > 0
    opacity: widget.widgetOpacity * widget.dimOpacity

    Rectangle {
        anchors.fill: parent
        visible: root.plated && !root.clear
        radius: root.radius
        color: root.plateFill
        border.width: root.outlined ? Math.min(root.widget.borderWidth, root.radius) : 0
        border.color: root.widget.stackDropHint ? root.accent : Qt.alpha(root.foreground, root.widget.borderOpacity * 0.28)
        layer.enabled: root.cut !== null
        layer.effect: MultiEffect { autoPaddingEnabled: false; maskEnabled: true; maskSource: root.cut }
    }
    Item {
        width: root.width
        height: root.height
        y: Math.round(root.slide * height * 0.5)
        opacity: Math.max(0, 1 - Math.abs(root.slide))
        clip: root.stacked && root.slide !== 0
        Item {
            id: body
            anchors.fill: parent
            anchors.margins: root.padding
        }
    }
    WheelHandler {
        enabled: root.stacked && root.widget.stackShown
        property real travelled: 0
        onWheel: event => {
            travelled += event.angleDelta.y
            if (Math.abs(travelled) < 120) return
            DesktopWidgetStacks.step(root.widget.outputName, root.widget.stack.id, travelled < 0 ? 1 : -1)
            travelled = 0
        }
    }
}
