import QtQuick
import "../parts"

// The battery that matters most: the laptop's, or the wireless device that runs
// out first. Resting on it lists them all.
BarItem {
    id: root

    readonly property var first: root.backend.batteries.length > 0 ? root.backend.batteries[0] : null
    readonly property int percent: root.first ? root.first.percent : 0
    readonly property color tone: root.first && root.first.low ? root.look.hot : root.look.mark

    property bool percentShown: true

    objectName: "battery"
    panel: "battery"

    Row {
        spacing: root.look.px(5)
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: root.first ? root.first.icon : "battery"
            size: root.look.px(18)
            tone: root.look.text
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.look.px(2)
            Text {
                objectName: "batteryReadout"
                visible: root.percentShown
                textFormat: Text.PlainText
                text: root.percent + "%"
                color: root.first && root.first.low ? root.look.hot : root.look.text
                font.family: root.look.mono
                font.pixelSize: root.look.type(10)
                renderType: root.look.barRender
            }
            Rectangle {
                width: root.look.px(26)
                height: Math.max(2, root.look.px(3))
                radius: root.look.ink ? height / 2 : 0
                color: root.look.alpha(root.look.text, 0.18)
                Rectangle {
                    width: Math.round(parent.width * root.percent / 100)
                    height: parent.height
                    radius: parent.radius
                    color: root.tone
                    Behavior on width {
                        enabled: root.look.lively
                        NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
                    }
                }
            }
        }
    }
}
