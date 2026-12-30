import QtQuick

// A screen lighting up: a bright line opens into the content, and closes back into it.
Item {
    id: root
    property bool on: false
    property real from: 0.5          // where the line sits, 0 top to 1 bottom
    default property alias content: body.data
    readonly property bool gone: !on && k <= 0.001
    property real k: 0
    signal closed()
    onOnChanged: { anim.stop(); anim.to = on ? 1 : 0; anim.duration = on ? Look.ms(210) : Look.ms(150); anim.start() }
    Component.onCompleted: if (on) { anim.to = 1; anim.duration = Look.ms(210); anim.start() }
    NumberAnimation { id: anim; target: root; property: "k"; easing.type: Easing.BezierSpline; easing.bezierCurve: root.on ? Look.enter : Look.leave; onFinished: if (!root.on) root.closed() }
    visible: k > 0.001
    Item {
        id: body
        anchors.fill: parent
        transform: Scale { origin.x: root.width / 2; origin.y: root.height * root.from; yScale: Math.max(0.006, root.k); xScale: 0.7 + 0.3 * Math.min(1, root.k * 3) }
    }
    Rectangle {
        color: "#ffffff"; opacity: Math.pow(1 - root.k, 1.6)
        width: parent.width * (0.7 + 0.3 * Math.min(1, root.k * 3)); height: Math.max(2, parent.height * root.k)
        x: (parent.width - width) / 2; y: (parent.height - height) * root.from
        visible: opacity > 0.01
    }
}
