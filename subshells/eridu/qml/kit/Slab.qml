import QtQuick

// A leaning tile. lean is the shift of the top edge, as a share of the height.
Item {
    id: root
    property real lean: 0.36
    property color color: Look.shell
    property color rimColor: "transparent"
    property real rim: 0
    property real radius: Look.px(8)
    default property alias content: body.data
    readonly property matrix4x4 shear: Qt.matrix4x4(1, -root.lean, 0, root.lean * root.height / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        antialiasing: true
        color: root.color
        border.width: root.rim
        border.color: root.rimColor
        transform: Matrix4x4 { matrix: root.shear }
        Behavior on color { enabled: Look.pulse === 0; ColorAnimation { duration: Look.snap } }
    }
    Item { id: body; anchors.fill: parent }
}
