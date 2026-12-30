import QtQuick

// A slider in a well. moved() while dragging, done() when released.
Item {
    id: root
    property real value: 0
    property real from: 0
    property real to: 1
    property real step: 0
    property string icon: ""
    property string label: ""
    property color tone: Look.steel
    property bool showValue: true
    property var format: v => String(Math.round((v - root.from) / (root.to - root.from) * 100))
    signal moved(real v)
    signal done(real v)
    signal iconClicked()
    implicitHeight: Look.px(46); implicitWidth: Look.px(320)
    activeFocusOnTab: true
    readonly property real part: Math.max(0, Math.min(1, (value - from) / (to - from || 1)))
    Accessible.role: Accessible.Slider
    Accessible.name: label
    function put(x) {
        let v = root.from + Math.max(0, Math.min(1, (x - track.x) / track.width)) * (root.to - root.from);
        if (root.step > 0) v = Math.round(v / root.step) * root.step;
        root.moved(v);
        return v;
    }
    function nudge(d) { const v = Math.max(from, Math.min(to, value + d * (step || (to - from) / 20))); moved(v); done(v) }
    Keys.onLeftPressed: nudge(-1)
    Keys.onRightPressed: nudge(1)
    Capsule { anchors.fill: parent; rim: Look.px(4); rimColor: root.activeFocus || area.pressed ? Look.volt : area.containsMouse ? Look.rimHi : Look.rim; fill: Look.void_ }
    Icon {
        id: glyph
        visible: root.icon !== ""
        x: Look.px(15); anchors.verticalCenter: parent.verticalCenter
        width: Look.px(22); name: root.icon; size: 21
    }
    Say {
        id: num
        visible: root.showValue
        voice: "digits"; size: 18
        x: glyph.visible ? glyph.x + glyph.width + Look.px(8) : Look.px(16)
        width: Look.px(34); horizontalAlignment: Text.AlignRight
        anchors.verticalCenter: parent.verticalCenter
        text: root.format(root.value)
    }
    Rectangle {
        id: track
        x: (num.visible ? num.x + num.width : glyph.visible ? glyph.x + glyph.width : 0) + Look.px(14)
        width: root.width - x - Look.px(18); height: Look.px(14)
        anchors.verticalCenter: parent.verticalCenter
        radius: height / 2; color: Look.shell
        Rectangle {
            width: Math.max(height, parent.width * root.part); height: parent.height; radius: height / 2
            color: area.pressed ? Look.volt : root.tone
            Behavior on width { enabled: !area.pressed; NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
            Rectangle {
                width: Look.px(area.pressed ? 28 : 25); height: width; radius: width / 2
                x: parent.width - width / 2 - Look.px(4); anchors.verticalCenter: parent.verticalCenter
                color: Look.dark ? "#d8d8d8" : "#ffffff"; border.width: Look.px(4); border.color: Look.dark ? "#2a2a2a" : Look.rimHi
                Rectangle { anchors.centerIn: parent; width: Look.px(3); height: Look.px(8); radius: width / 2; color: Look.dark ? "#2a2a2a" : Look.rimHi }
                Behavior on width { NumberAnimation { duration: Look.snap } }
            }
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent; anchors.leftMargin: glyph.visible ? glyph.x + glyph.width : 0
        hoverEnabled: true; preventStealing: true
        cursorShape: Qt.PointingHandCursor
        onPressed: m => root.put(m.x + anchors.leftMargin)
        onPositionChanged: m => { if (pressed) root.put(m.x + anchors.leftMargin) }
        onReleased: m => root.done(root.put(m.x + anchors.leftMargin))
        onWheel: w => root.nudge(w.angleDelta.y > 0 ? 1 : -1)
    }
    MouseArea { visible: glyph.visible; width: glyph.x + glyph.width; height: parent.height; cursorShape: Qt.PointingHandCursor; onClicked: root.iconClicked() }
}
