import QtQuick

// The moulded capsule: black hairline, thick rim, gap, fill. Everything pressable or readable sits in one.
Item {
    id: root
    property real radius: height / 2
    property real rim: Look.px(4)
    property color rimColor: Look.rim
    property color fill: Look.void_
    property bool dotted: false
    default property alias content: inner.data
    readonly property alias inner: inner
    implicitHeight: Look.px(40)

    Rectangle { anchors.fill: parent; radius: root.radius; color: Look.hair }
    Rectangle {
        anchors.fill: parent; anchors.margins: 1
        radius: root.radius - 1
        color: root.rimColor
        Behavior on color { enabled: Look.pulse === 0; ColorAnimation { duration: Look.snap } }
    }
    Rectangle {
        anchors.fill: parent; anchors.margins: root.rim
        radius: Math.max(0, root.radius - root.rim)
        color: Look.hair
    }
    Rectangle {
        id: inner
        anchors.fill: parent; anchors.margins: root.rim + 1
        radius: Math.max(0, root.radius - root.rim - 1)
        color: root.fill
        Behavior on color { enabled: Look.pulse === 0; ColorAnimation { duration: Look.snap } }
        Pattern { visible: root.dotted; anchors.fill: parent; anchors.margins: parent.radius * 0.3 }
    }
}
