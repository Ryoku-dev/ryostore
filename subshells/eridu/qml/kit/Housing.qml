import QtQuick

// A fat rounded panel with the layered rim. Children go inside the rim.
Item {
    id: root
    property real radius: Look.px(30)
    property real rim: Look.px(6)
    property color rimColor: Look.rim
    property color fill: Look.ink
    property string pattern: "dots"
    default property alias content: body.data
    readonly property alias body: body

    Rectangle { anchors.fill: parent; radius: root.radius; color: Look.hair }
    Rectangle { anchors.fill: parent; anchors.margins: 1.5; radius: root.radius - 1.5; color: root.rimColor }
    Rectangle { anchors.fill: parent; anchors.margins: root.rim; radius: root.radius - root.rim; color: Look.hair }
    Rectangle {
        anchors.fill: parent; anchors.margins: root.rim + 2
        radius: root.radius - root.rim - 2
        color: root.fill
        Pattern { visible: root.pattern !== ""; kind: root.pattern || "dots"; anchors.fill: parent; anchors.margins: parent.radius * 0.35; strength: Look.dark ? 0.035 : 0.05 }
    }
    Item { id: body; anchors.fill: parent; anchors.margins: root.rim + 2 }
}
