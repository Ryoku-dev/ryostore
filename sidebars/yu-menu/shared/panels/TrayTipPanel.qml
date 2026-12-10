import QtQuick
import "../parts"
import "../lib/tray.js" as Tray

// What an app on the bar says about itself.
PanelBody {
    id: root

    objectName: "panel-traytip"
    bare: true
    width: 212
    spacing: 0

    readonly property var entry: Tray.find(root.backend.trayItems, root.desk.trayService)
    readonly property var words: Tray.tip(root.entry)

    Row {
        width: parent.width
        spacing: 10
        TrayIcon {
            anchors.verticalCenter: parent.verticalCenter
            look: root.look
            item: root.entry
            size: 22
            tinted: false
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: root.width - 32
            spacing: 2
            T {
                objectName: "trayTipName"
                width: parent.width
                look: root.look
                text: root.words.title
                font.weight: root.look.strongWeight
            }
            T {
                width: parent.width
                visible: text !== ""
                look: root.look
                text: root.words.detail
                color: root.look.muted
                font.pixelSize: 11
            }
        }
    }
}
