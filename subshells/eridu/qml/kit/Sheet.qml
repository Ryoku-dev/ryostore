import QtQuick

// A leaning black sheet that slides in from the right, a volt edge first. closed() comes when it has left.
// Beside the stage its edge rests along the stage's own leaning edge, so bar and film are not cut off straight.
Item {
    id: root
    property bool open: true
    property string word: ""
    default property alias content: body.data
    property real k: 0
    signal closed()
    property real stage: 0
    onOpenChanged: go()
    Component.onCompleted: go()
    function go() { anim.stop(); anim.to = open ? 1 : 0; anim.duration = open ? Look.ms(260) : Look.ms(170); anim.start() }
    NumberAnimation { id: anim; target: root; property: "k"; easing.type: Easing.BezierSpline; easing.bezierCurve: root.open ? Look.enter : Look.leave; onFinished: if (!root.open) root.closed() }
    Item {
        id: sheet
        readonly property real turn: 11 * Math.PI / 180
        readonly property real edge: root.stage > 0 ? -root.stage * 0.105 + Look.px(3) : -root.height * 0.25
        width: root.width * 1.2 + root.height * 0.5; height: root.height * 1.1 + width * 0.25
        x: edge + width / 2 / Math.cos(turn) - width / 2 + root.width * 1.15 * (1 - root.k); y: (root.height - height) / 2
        rotation: 11; antialiasing: true; clip: true
        Rectangle { anchors.fill: parent; color: Look.void_ }
        Backdrop { anchors.fill: parent; visible: root.k > 0.6; word: root.word; rows: 4; size: 300; tilt: -24; running: root.open }
        Rectangle { width: Look.px(16); height: parent.height; color: Look.voltA; visible: root.k < 1 }
    }
    Item {
        id: body
        anchors.fill: parent
        opacity: Math.max(0, root.k * 3 - 2)
    }
}
