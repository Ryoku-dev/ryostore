import QtQuick
import inir.modules.common.widgets
import inir.modules.shared.background.widgets
import inir.modules.ansi.style

// A shape written in cells: whole, hollow or in two tones.
AnsiFace {
    id: root
    readonly property bool hollow: Boolean(root.widget.outline)
    readonly property string treatment: String(root.widget.treatment ?? "flat")
    readonly property real angle: Number(root.widget.angle ?? 0)
    readonly property int shape: DesktopWidgetShapes.shapeForName(String(root.widget.shapeName ?? "Flower"))
    readonly property real turn: Math.abs(Math.cos(root.angle * Math.PI / 180)) + Math.abs(Math.sin(root.angle * Math.PI / 180))
    readonly property real span: Math.max(1, Math.min(root.cols * Tui.cw, root.rows * Tui.ch) / root.turn)

    Item {
        id: figure
        anchors.fill: parent
        MaterialShape {
            anchors.centerIn: parent
            implicitSize: figure.width > 0 ? root.span : 1
            shape: root.shape
            rotation: root.angle
            color: root.hollow ? "transparent" : Tui.accent
            strokeColor: root.hollow ? Tui.accent : "transparent"
            strokeWidth: root.hollow ? Math.max(Tui.cw, root.widget.lineWidth) : 0
        }
        MaterialShape {
            anchors.centerIn: parent
            visible: !root.hollow && root.treatment !== "flat"
            implicitSize: root.span * (root.treatment === "inset" ? 0.7 : 0.52)
            shape: root.treatment === "inset" ? root.shape : MaterialShape.Shape.Circle
            rotation: root.angle
            color: root.treatment === "inset" ? Tui.line : Tui.fg
        }
    }
    TPicture { anchors.fill: parent; grain: 0.5; from: figure; see: true; answers: false; colours: "own"; kind: Tui.pictures === "picture" ? "halves" : Tui.pictures }
}
