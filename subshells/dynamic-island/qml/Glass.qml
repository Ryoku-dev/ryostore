import QtQuick
import shell.barkit as Style

Item {
    id: root
    property real radius: 20
    property color tint: Theme.glassTint
    property bool rim: Config.s.glassRim && Theme.glass
    property bool sheen: Theme.glass
    property bool shadow: true
    property real shadowBlur: 30
    property real shadowY: 10
    property color glowColor: Theme.accent
    property real glowStrength: 0
    readonly property real r: Math.max(0, Math.min(radius, height / 2, width / 2))

    Style.StyleRect {
        anchors.fill: parent
        y: root.shadowY
        radius: root.radius
        color: Theme.shadow
        visible: root.shadow
    }
    Style.StyleRect {
        anchors.fill: parent
        anchors.margins: -2
        radius: root.radius
        color: Theme.alpha(root.glowColor, root.glowStrength)
        visible: root.glowStrength > 0
    }
    Style.StyleRect {
        anchors.fill: parent
        radius: root.radius
        color: root.tint
        border.width: root.rim ? 1 : 0
        border.color: Theme.sep
        gradient: root.sheen ? wash : null
        Gradient {
            id: wash
            GradientStop { position: 0; color: Theme.glassTop }
            GradientStop { position: 1; color: root.tint }
        }
    }
}
