import QtQuick
import "../parts"

// The arrow to the apps that are not on the bar: how many they are, and the
// style's mark when one of them asks for attention.
BarItem {
    id: root

    property int count: 0
    // "+3" beside icons, "8" alone
    property bool more: false
    property bool alert: false
    readonly property bool opened: root.desk.controller.open === "tray"

    objectName: "trayArrow"
    panel: "tray"

    Row {
        spacing: root.look.px(5)
        height: root.look.px(20)
        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: root.look.px(14)
            height: root.look.px(14)
            Mark {
                width: 14
                height: 14
                scale: parent.width / 14
                transformOrigin: Item.TopLeft
                d: "M2 5L7 10L12 5"
                stroke: root.look.text
                line: 1.8
                // it turns over while the drawer is open
                transform: Rotation {
                    origin.x: 7
                    origin.y: 7
                    angle: root.opened ? 180 : 0
                    Behavior on angle {
                        enabled: root.look.lively
                        NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
                    }
                }
            }
        }
        Text {
            objectName: "trayCount"
            anchors.verticalCenter: parent.verticalCenter
            text: (root.more ? "+" : "") + root.count
            textFormat: Text.PlainText
            color: root.look.text
            font.family: root.look.mono
            font.pixelSize: root.look.type(11)
            renderType: root.look.barRender
        }
    }
    Rectangle {
        parent: root
        visible: root.alert
        x: root.width - width - root.look.px(1)
        y: root.look.px(8)
        width: root.look.px(7)
        height: width
        radius: root.look.ink ? width / 2 : 0
        rotation: root.look.galdr ? 45 : 0
        color: root.look.accent
    }
}
