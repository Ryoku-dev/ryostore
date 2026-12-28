pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.common.widgets
import inir.modules.shared.background.widgets
import inir.modules.waffle.looks

// A shape cut out of NiHiL's glass: the plate takes the silhouette and its rim catches the light. Inset and duotone set
// the accent inside it; outline draws the rim alone. Bare on the wallpaper the shape is the accent itself.
WaffleWidgetFace {
    id: root

    readonly property bool outline: Boolean(root.widget.outline)
    readonly property string treatment: String(root.widget.treatment ?? "flat")
    readonly property real angle: Number(root.widget.angle ?? 0)
    readonly property int shape: DesktopWidgetShapes.shapeForName(String(root.widget.shapeName ?? "Flower"))
    readonly property real stroke: Math.max(1, root.outline ? root.widget.lineWidth : root.dp(1))
    readonly property real turn: Math.abs(Math.cos(root.angle * Math.PI / 180)) + Math.abs(Math.sin(root.angle * Math.PI / 180))
    readonly property real span: Math.max(1, (Math.min(root.width, root.height) - root.stroke * 2) / root.turn)
    readonly property color inner: root.clear ? Qt.alpha(root.accentForeground, root.treatment === "inset" ? 0.3 : 0.9) : root.accent

    padding: 0
    cut: silhouette
    plateless: root.outline

    Item {
        id: silhouette
        width: root.width
        height: root.height
        visible: false
        layer.enabled: !root.clear

        MaterialShape {
            anchors.centerIn: parent
            implicitSize: root.span
            shape: root.shape
            color: Qt.alpha(root.foreground, 1)
            rotation: root.angle
        }
    }

    MaterialShape {
        anchors.centerIn: parent
        implicitSize: root.span
        shape: root.shape
        rotation: root.angle
        color: root.clear && !root.outline ? root.accent : "transparent"
        strokeColor: root.outline ? root.accent
            : root.clear ? "transparent"
            : Qt.alpha(root.foreground, root.rimmed ? Math.min(1, root.widget.borderOpacity * 0.65) : root.darkText ? 0.1 : 0.16)
        strokeWidth: root.outline || !root.clear ? root.stroke : 0
    }

    MaterialShape {
        anchors.centerIn: parent
        visible: !root.outline && root.treatment !== "flat"
        implicitSize: root.span * (root.treatment === "inset" ? 0.7 : 0.52)
        shape: root.treatment === "inset" ? root.shape : MaterialShape.Shape.Circle
        rotation: root.angle
        color: root.inner
    }
}
