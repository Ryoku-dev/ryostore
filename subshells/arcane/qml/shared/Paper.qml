import QtQuick

Rectangle {
    id: root
    required property var colors
    property bool ornament: true
    color: colors.paper
    border.color: colors.rule
    border.width: 1
    Rectangle {
        anchors.fill: parent
        anchors.margins: 4
        color: "transparent"
        border.color: root.colors.rule
        border.width: 1
        opacity: 0.62
    }
    Image {
        anchors.fill: parent
        source: "art/paper.svg"
        fillMode: Image.Tile
        opacity: root.colors.night ? 0.10 : 0.24
    }
    Repeater {
        model: root.ornament ? 4 : 0
        delegate: Image {
            required property int index
            x: index % 2 ? root.width - width - 7 : 7
            y: index > 1 ? root.height - height - 7 : 7
            width: 22
            height: 22
            rotation: [0,90,270,180][index]
            source: "art/corner.svg"
            opacity: root.colors.night ? 0.85 : 0.8
        }
    }
}
