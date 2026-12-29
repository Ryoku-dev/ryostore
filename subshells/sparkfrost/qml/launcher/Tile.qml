import QtQuick
import "../common"
import "../services"

// A program or game on the first page: its icon in a medallion (or on a
// marked box, or bare: Settings → Launcher), its name under it.
Item {
    id: root

    property var item: null
    property bool picked: false
    readonly property int running: root.item ? Apps.windowsOf(root.item).length : 0
    readonly property string look: Settings.o.launcherIcons

    onPickedChanged: if (root.picked)
        sheen.play()

    Item {
        id: seat
        anchors.horizontalCenter: parent.horizontalCenter
        y: 10
        width: 56
        height: 56
        scale: root.picked ? 1.08 : 1

        Behavior on scale {
            NumberAnimation {
                duration: Theme.t200
                easing.type: Easing.OutBack
            }
        }

        Loader {
            anchors.centerIn: parent
            active: root.look === "medal"
            sourceComponent: Sigil {
                radius: 28
                swift: true
                bare: true
                lit: root.picked
                icon: String(root.item?.id ?? "")
                iconSize: 1
            }
        }
        Loader {
            anchors.fill: parent
            active: root.look === "box"
            sourceComponent: MarkedBox {
                lit: root.picked
            }
        }
        AppIcon {
            anchors.centerIn: parent
            item: root.item
            size: root.look === "plain" ? 48 : 34
            lit: root.picked
        }
        Star {
            visible: root.item?.fav === true
            anchors.right: parent.right
            anchors.rightMargin: -5
            y: -3
            size: 13
            color: Theme.ryoku ? Theme.accent : Theme.gold
        }
    }
    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 72
        width: Math.min(implicitWidth, root.width - 10)
        text: root.item?.title ?? ""
        font.pixelSize: 12
        color: root.picked ? Theme.select : Theme.text2
    }
    // One light for each open window.
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 90
        spacing: 3
        Repeater {
            model: Math.min(4, root.running)
            delegate: Rectangle {
                width: 4
                height: 4
                rotation: 45
                antialiasing: true
                color: Theme.accent
            }
        }
    }
    Sheen {
        id: sheen
    }
}
