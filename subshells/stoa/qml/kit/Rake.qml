import QtQuick

// A level: a row of hairlines that stand up as far as the value goes, tallest at the hand.
Item {
    id: root
    property real value: 0
    property real from: 0
    property real to: 1
    property real step: 0.01
    property color ink: Look.paper
    property string label: ""
    property int count: Math.max(8, Math.floor(width / Look.px(5)))
    readonly property real part: Math.max(0, Math.min(1, (value - from) / Math.max(0.0001, to - from)))
    property real shown: part
    Behavior on shown { enabled: !grip.pressed; NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
    signal moved(real v)
    signal done(real v)
    implicitHeight: Look.px(30)
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider; Accessible.name: label
    function send(v) { const s = root.step > 0 ? Math.round(v / root.step) * root.step : v; const q = Math.max(from, Math.min(to, s)); root.moved(q); return q }
    Keys.onLeftPressed: root.done(send(value - (step || 0.05) * 2))
    Keys.onRightPressed: root.done(send(value + (step || 0.05) * 2))
    Repeater {
        model: root.count
        Rectangle {
            required property int index
            readonly property real at: index / Math.max(1, root.count - 1)
            readonly property real off: Math.abs(at - root.shown) * root.width / Look.px(26)
            readonly property bool on: at <= root.shown + 0.0001 && root.shown > 0
            width: Math.max(1, Look.px(index % 10 === 0 ? 2 : 1.4)); x: at * (root.width - width)
            height: root.height * Math.min(1, (on ? 0.42 : 0.18) + (on || off < 1 ? 0.58 : 0) * Math.exp(-off * off * 1.2))
            anchors.verticalCenter: parent.verticalCenter
            color: on ? root.ink : Look.line
        }
    }
    Rectangle { visible: root.activeFocus; anchors.fill: parent; anchors.margins: -Look.px(5); color: "transparent"; border.width: 1; border.color: Look.paper }
    MouseArea {
        id: grip
        anchors.fill: parent; anchors.margins: -Look.px(4); hoverEnabled: true; cursorShape: Qt.PointingHandCursor; preventStealing: true
        function at(m) { return root.from + Math.max(0, Math.min(1, (m.x - Look.px(4)) / root.width)) * (root.to - root.from) }
        onPressed: m => root.send(at(m))
        onPositionChanged: m => { if (pressed) root.send(at(m)) }
        onReleased: m => root.done(root.send(at(m)))
        onWheel: w => root.done(root.send(root.value + (w.angleDelta.y > 0 ? 1 : -1) * (root.step || 0.05) * 5))
    }
}
