import QtQuick
import "../../../kit"

// One section of the drawer arriving: a short slide and fade, later for each step.
Item {
    id: root
    property bool on: false
    property int step: 0
    default property alias content: body.data
    property real k: 0
    implicitHeight: body.childrenRect.height
    onOnChanged: play()
    Component.onCompleted: play()
    function play() { run.stop(); run.start() }
    SequentialAnimation {
        id: run
        PauseAnimation { duration: root.on ? Look.ms(30 + root.step * 22) : 0 }
        NumberAnimation { target: root; property: "k"; to: root.on ? 1 : 0; duration: root.on ? Look.ms(210) : Look.ms(130); easing.type: Easing.BezierSpline; easing.bezierCurve: root.on ? Look.enter : Look.leave }
    }
    Item {
        id: body
        width: root.width; height: childrenRect.height
        opacity: root.k
        x: (1 - root.k) * Look.px(46)
    }
}
