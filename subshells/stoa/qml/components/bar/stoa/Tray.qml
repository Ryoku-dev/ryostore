import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../../kit"

Row {
    id: root
    signal menuAsked(var item, var from)
    spacing: Look.px(8)
    visible: rep.count > 0
    Repeater {
        id: rep
        model: Ryoku.Tray.items.filter(i => i.status !== "Passive").slice(0, 6)
        Item {
            id: cell
            required property var modelData
            width: Look.px(20); height: root.height
            Etching {
                width: Look.px(18); height: width; anchors.centerIn: parent
                source: cell.modelData.iconPath ? "file://" + cell.modelData.iconPath : Quickshell.iconPath(cell.modelData.iconName || "application-x-executable", "application-x-executable")
                wide: 64; light: Look.iconLight; dark: Look.dark ? Look.dim : Look.paper; colour: Prefs.prints === "colour" || hov.containsMouse ? 1 : 0
            }
            MouseArea {
                id: hov
                anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton; cursorShape: Qt.PointingHandCursor
                onClicked: m => { const it = cell.modelData; if (m.button === Qt.RightButton || it.itemIsMenu) root.menuAsked(it, cell); else Ryoku.Tray.activate(it.service, 0, 0) }
                onWheel: w => Ryoku.Tray.scroll(cell.modelData.service, w.angleDelta.y, "vertical")
            }
        }
    }
}
