import QtQuick
import QtQuick.Shapes

// An AI's mark inside its two limits: the inner ring is the short window, the
// outer one the week. They fill from the top, and a full one turns red.
Item {
    id: root

    property var ai: null
    // 0..100, or -1 where there is no such limit.
    property real near: -1
    property real week: -1
    property real size: 72
    property color tone: Theme.gold
    property bool dim: false

    implicitWidth: root.size
    implicitHeight: root.size

    component Arc: Shape {
        id: arc
        property real part: -1
        property real r: 20
        property real thick: 3
        property color tone: root.tone
        readonly property real goal: Math.max(0, Math.min(1, arc.part / 100))
        property real shown: arc.goal
        Behavior on shown {
            NumberAnimation {
                duration: Theme.t500
                easing.type: Easing.OutCubic
            }
        }
        visible: arc.part >= 0
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: Theme.alpha(Theme.text1, 0.14)
            strokeWidth: arc.thick
            fillColor: "transparent"
            PathAngleArc {
                centerX: root.size / 2
                centerY: root.size / 2
                radiusX: arc.r
                radiusY: arc.r
                startAngle: 0
                sweepAngle: 360
            }
        }
        ShapePath {
            strokeColor: arc.goal > 0 ? arc.part >= 95 ? Theme.critical : arc.part >= 80 ? Theme.severityColor(1) : arc.tone : "transparent"
            strokeWidth: arc.thick
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.size / 2
                centerY: root.size / 2
                radiusX: arc.r
                radiusY: arc.r
                startAngle: -90
                sweepAngle: Math.max(0.5, 359.9 * arc.shown)
            }
        }
    }

    readonly property real thick: Math.max(1.6, root.size / 20)
    Arc {
        part: root.week
        r: root.size / 2 - root.thick / 2 - 0.5
        thick: root.thick
        tone: Theme.alpha(root.tone, 0.62)
        opacity: root.dim ? 0.5 : 1
    }
    Arc {
        part: root.near
        r: root.size / 2 - root.thick * (root.week >= 0 ? 2.1 : 0.5) - 0.5
        thick: root.thick
        opacity: root.dim ? 0.5 : 1
    }
    AiMark {
        anchors.centerIn: parent
        size: root.size * (root.week >= 0 ? 0.4 : 0.5)
        mark: root.ai?.mark ?? ""
        icon: root.ai?.icon ?? ""
        name: root.ai?.name ?? ""
        color: root.dim ? Theme.text2 : Theme.text1
    }
}
