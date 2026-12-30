import QtQuick

// The health-style bar: leaning segments that fill from the left.
Item {
    id: root
    property real part: 0
    property int count: 20
    property color tone: Look.volt
    property color rest: Look.shell
    property real gap: Look.px(3)
    implicitHeight: Look.px(16); implicitWidth: Look.px(240)
    property real shown: part
    Behavior on shown { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
    Row {
        anchors.fill: parent; spacing: root.gap
        Repeater {
            model: root.count
            Slab {
                required property int index
                width: (root.width - root.gap * (root.count - 1)) / root.count; height: root.height
                lean: 0.4; radius: Look.px(1.5)
                color: root.shown * root.count >= index + 0.5 ? root.tone : root.rest
            }
        }
    }
}
