import QtQuick
import "../common"

// What stands for an item: its picture; one of the shell's own drawings; or,
// for a program without an icon, its initial in a diamond.
Item {
    id: root

    property var item: null
    property real size: 36
    property bool lit: false
    readonly property bool cover: root.item?.kind === "game" || (root.item?.tall ?? "") !== ""
    readonly property bool own: ["action", "sum", "web", "alarm", "alarmOn"].includes(root.item?.kind) || (root.item?.kind === "copy" && !root.item.icon)

    implicitWidth: root.size
    implicitHeight: root.size

    Image {
        id: picture
        anchors.fill: parent
        visible: status === Image.Ready
        source: root.own ? "" : (root.item?.icon ?? "")
        sourceSize.width: Math.round(root.size * 2)
        sourceSize.height: root.cover ? 0 : Math.round(root.size * 2)
        clip: root.cover
        fillMode: root.cover ? Image.PreserveAspectCrop : Image.PreserveAspectFit
        asynchronous: true
        smooth: true
        mipmap: true
    }
    Icon {
        anchors.centerIn: parent
        visible: root.own
        name: root.item?.glyph ?? "app"
        size: root.size * 0.62
        color: root.lit ? Theme.select : Theme.gold
    }
    Item {
        anchors.fill: parent
        visible: !root.own && !picture.visible && picture.status !== Image.Loading

        Rectangle {
            anchors.centerIn: parent
            width: root.size * 0.68
            height: width
            rotation: 45
            antialiasing: true
            color: Theme.alpha(Theme.lift, 0.9)
            border.width: 1
            border.color: root.lit ? Theme.select : Theme.khaki
        }
        Txt {
            anchors.centerIn: parent
            text: String(root.item?.title ?? "").slice(0, 1).toUpperCase()
            font.pixelSize: Math.round(root.size * 0.38)
            weight: Font.DemiBold
            color: Theme.select
        }
    }
}
