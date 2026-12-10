import QtQuick
import "../parts"

// The active window of this monitor: app name and what it is showing.
BarItem {
    id: root

    property real maxWidth: look.px(360)
    readonly property var win: root.backend.activeWindow

    objectName: "window"
    panel: "window"
    pad: look.px(10)

    Row {
        spacing: root.look.px(root.look.ink ? 22 : 12)
        height: root.look.px(24)

        Rectangle {
            visible: root.look.brutal
            anchors.verticalCenter: parent.verticalCenter
            width: root.look.px(3)
            height: root.look.px(14)
            color: root.look.accent
        }
        Text {
            id: appName
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, Math.max(0, root.maxWidth - root.look.px(60)))
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: root.win ? (root.look.galdr ? root.look.caps(root.win.name) : root.win.name) : ""
            color: root.look.text
            font.family: root.look.galdr ? root.look.display : root.look.family
            font.weight: root.look.galdr ? Font.DemiBold : root.look.strongWeight
            font.pixelSize: root.look.type(root.look.galdr ? 17 : 13)
            renderType: root.look.barRender
            font.letterSpacing: root.look.galdr ? 1.6 : 0
        }
        Meta {
            anchors.verticalCenter: parent.verticalCenter
            visible: label !== "" && width > 30
            width: Math.min(implicitWidth, Math.max(0, root.maxWidth - appName.width - root.look.px(60)))
            look: root.look
            label: root.win && root.win.detail ? (root.look.brutal ? "// " : "") + root.win.detail : ""
            font.pixelSize: root.look.type(10)
            renderType: root.look.barRender
        }
    }
}
