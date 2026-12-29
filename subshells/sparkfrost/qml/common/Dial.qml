import QtQuick
import QtQuick.Shapes

// A small ring gauge round an icon, for the bar's figures: an open scale
// with a gap at the foot, the lit part, a bright bead at its end that
// breathes, and outside it two arcs that turn, faster the fuller it is.
Item {
    id: root

    property string icon: ""
    property real ratio: 0
    property color color: Theme.gold
    property real size: 26

    implicitWidth: root.size
    implicitHeight: root.size

    readonly property real c: root.size / 2
    readonly property real r: root.size / 2 - 3.5
    // How far the arcs have turned; kept as a sum, so a new reading changes
    // their pace and never makes them jump.
    property real turned: 0
    property real lastT: -1
    // A new reading glides there, in whole steps, so noise redraws nothing.
    // It moves on the ambient clock: a NumberAnimation here kept the whole
    // bar drawing at the screen's own rate (240 times a second on a 240 Hz
    // screen) for half of every two seconds, for these few pixels.
    readonly property real goal: Math.max(0, Math.min(1, root.ratio))
    property real level: 0
    onGoalChanged: if (!pulse.on)
        root.level = root.goal
    Component.onCompleted: root.level = root.goal
    readonly property real sweep: 280 * Math.round(root.level * 50) / 50

    // The face changes only with the reading: it is drawn once and kept as
    // a picture, so a frame that turns the arcs costs one quad for it.
    Item {
        anchors.fill: parent
        layer.enabled: true

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: Theme.alpha(Theme.text1, 0.22)
                strokeWidth: 1.2
                fillColor: Theme.alpha(Theme.deepest, 0.45)
                capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: root.c
                    centerY: root.c
                    radiusX: root.r
                    radiusY: root.r
                    startAngle: 130
                    sweepAngle: 280
                }
            }
            ShapePath {
                strokeColor: root.color
                strokeWidth: 1.8
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: root.c
                    centerY: root.c
                    radiusX: root.r
                    radiusY: root.r
                    startAngle: 130
                    sweepAngle: Math.max(1, root.sweep)
                }
            }
        }
        Icon {
            anchors.centerIn: parent
            name: root.icon
            size: root.size * 0.46
            color: root.color
        }
    }
    Rectangle {
        readonly property real a: (130 + root.sweep) * Math.PI / 180
        x: root.c + root.r * Math.cos(a) - 2
        y: root.c + root.r * Math.sin(a) - 2
        width: 4
        height: 4
        radius: 2
        color: Qt.lighter(root.color, 1.35)
        scale: 1.1 + 0.25 * Math.sin(pulse.t * (2 + 4 * root.ratio))
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        rotation: root.turned
        ShapePath {
            strokeColor: Theme.alpha(root.color, 0.5)
            strokeWidth: 1
            fillColor: "transparent"
            PathAngleArc {
                centerX: root.c
                centerY: root.c
                radiusX: root.c - 0.8
                radiusY: root.c - 0.8
                startAngle: 0
                sweepAngle: 62
            }
            PathAngleArc {
                moveToStart: true
                centerX: root.c
                centerY: root.c
                radiusX: root.c - 0.8
                radiusY: root.c - 0.8
                startAngle: 180
                sweepAngle: 34
            }
        }
    }
    Pulse {
        id: pulse
        anchors.fill: parent
        onOnChanged: if (!pulse.on)
            root.level = root.goal
        onTChanged: {
            const dt = pulse.t - root.lastT;
            root.lastT = pulse.t;
            if (root.level !== root.goal) {
                const left = root.goal - root.level;
                root.level = Math.abs(left) < 0.004 || dt <= 0 ? root.goal : root.level + left * (1 - Math.exp(-Math.min(dt, 0.5) * 7));
            }
            if (dt > 0 && dt < 0.5)
                root.turned = (root.turned + dt * (14 + 150 * Math.max(0, Math.min(1, root.ratio)))) % 360;
        }
    }
}
