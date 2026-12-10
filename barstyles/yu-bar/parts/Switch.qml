import QtQuick
import QtQuick.Shapes

// The style's on/off control. Brutalismo snaps across, Galdr slides and a
// light crosses the track when it turns on, Shizuka's knob stretches like a
// drop of ink pulled along.
Item {
    id: root

    property var look
    property bool on: false
    signal toggled(bool on)

    implicitWidth: 44
    implicitHeight: 24

    // 0 off, 1 on
    property real t: root.on ? 1 : 0
    Behavior on t {
        enabled: root.visible
        NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
    }
    property color base: root.on ? root.look.controlFill : root.look.faint
    Behavior on base {
        enabled: root.visible && root.look.fadeMs > 0
        ColorAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
    }
    property real glint: 1
    onOnChanged: if (root.on && root.look.galdr && root.visible && root.look.lively) crossing.restart()
    NumberAnimation {
        id: crossing
        target: root; property: "glint"; from: 0; to: 1
        duration: 460; easing.type: Easing.InOutCubic
    }

    Plate {
        anchors.fill: parent
        radius: root.look.ink ? 12 : root.look.radius
        chamfer: root.look.galdr ? 7 : 0
        fill: root.base
        stroke: root.look.lineStrong
        line: area.containsMouse && !root.on ? 1 : 0
    }
    Shape {
        anchors.fill: parent
        visible: root.on && root.glint < 1
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            strokeWidth: -1
            fillGradient: LinearGradient {
                x1: -24 + 92 * root.glint; y1: 0
                x2: x1 + 12; y2: 12
                GradientStop { position: 0; color: root.look.alpha(root.look.surface, 0) }
                GradientStop { position: 0.5; color: root.look.alpha(root.look.surface, 0.6) }
                GradientStop { position: 1; color: root.look.alpha(root.look.surface, 0) }
            }
            PathSvg { path: "M0 0H37L44 7V24H7L0 17Z" }
        }
    }
    Plate {
        id: knob
        // ink pulls the drop long in the middle of its way
        readonly property real stretch: root.look.ink ? 8 * Math.sin(Math.PI * root.t) : 0
        readonly property real size: 18 + (area.pressed && !root.look.ink ? -2 : 0)
        width: knob.size + knob.stretch
        height: knob.size
        y: (root.height - height) / 2
        x: 3 + (18 - knob.size) / 2 + root.t * (root.width - 24) - knob.stretch / 2
        radius: root.look.ink ? height / 2 : root.look.brutal ? 3 : 0
        chamfer: root.look.galdr ? 5 : 0
        fill: !root.on ? root.look.mix(root.look.surface, root.look.text, area.containsMouse ? 0.8 : 0.65)
            : root.look.brutal ? root.look.text : root.look.surface
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.on)
    }
}
