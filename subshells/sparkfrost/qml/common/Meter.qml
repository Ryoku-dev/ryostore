import QtQuick

// A ratio against a limit, as an energy gauge (gauge.frag): a pointed frame
// with a chevron at each end, a scale of teeth, a fill that flows to a
// flare at its head, and sparks. The fill carries severity (accent,
// warning, critical); a hot one flows faster. It fills up from empty when
// it first shows.
Item {
    id: root

    property real ratio: 0
    property int level: 0
    readonly property color fillColor: Theme.severityColor(root.level)

    implicitWidth: 120
    implicitHeight: 26
    Accessible.role: Accessible.ProgressBar

    property bool born: false
    property real shown: root.born ? Math.max(0, Math.min(1, root.ratio)) : 0
    Component.onCompleted: root.born = true
    Behavior on shown {
        NumberAnimation {
            duration: Math.max(1, Math.round(900 * Theme.k))
            easing.type: Easing.OutCubic
        }
    }

    ShaderEffect {
        anchors.fill: parent
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property real ratio: root.shown
        readonly property real t: pulse.t
        readonly property real heat: root.level * 0.5
        readonly property real seed: Math.abs(Math.sin(root.y * 0.37 + root.width)) % 1
        property color tone: root.fillColor
        readonly property color line: Theme.text2
        readonly property real day: Theme.light ? 1 : 0
        fragmentShader: Qt.resolvedUrl("../shaders/gauge.frag.qsb")
        Behavior on tone {
            ColorAnimation {
                duration: Theme.t500
            }
        }
    }
    Pulse {
        id: pulse
        anchors.fill: parent
    }
}
