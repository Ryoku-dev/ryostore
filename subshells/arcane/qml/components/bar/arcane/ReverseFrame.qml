pragma ComponentBehavior: Bound
import QtQuick

Rectangle {
    id: root
    required property var colors
    required property var card
    color: colors.paper
    radius: 4
    border.color: colors.rule
    border.width: 2
    Rectangle {
        anchors.fill: parent
        anchors.margins: 6
        radius: 2
        color: "transparent"
        border.color: root.colors.rule
        opacity: 0.7
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: 10
        color: "transparent"
        border.color: root.colors.rule
        opacity: 0.25
    }
    Image {
        anchors.fill: parent
        anchors.margins: 10
        source: "art/paper.svg"
        fillMode: Image.Tile
        opacity: root.colors.night ? 0.16 : 0.24
    }
    Repeater {
        model: 4
        delegate: Image {
            required property int index
            x: index%2 ? root.width-width-11 : 11
            y: index>1 ? root.height-height-11 : 11
            width: Math.min(30,root.width*0.12)
            height: width
            rotation: [0,90,270,180][index]
            source: "art/corner.svg"
        }
    }
    Image {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 15
        width: Math.min(112,root.width*0.48)
        height: Math.min(82,root.height*0.19)
        source: "art/sigil-"+root.card.id+".svg"
        fillMode: Image.PreserveAspectFit
    }
    Rectangle {
        x: root.width*0.15
        y: Math.min(106,root.height*0.24)
        width: root.width*0.70
        height: 1
        color: root.colors.rule
    }
    Row {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 17
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 12
        Text { text: "◇"; color: root.colors.rule; font.pixelSize: 12 }
        Text { text: root.card.number; color: root.colors.muted; font.family: root.colors.serif; font.pixelSize: 12 }
        Text { text: "◇"; color: root.colors.rule; font.pixelSize: 12 }
    }
}
