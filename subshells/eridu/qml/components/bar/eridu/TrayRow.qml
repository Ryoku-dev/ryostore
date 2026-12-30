import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../../kit"

Row {
    id: root
    signal menuAsked(var item, var from)
    spacing: Look.px(6)
    visible: rep.count > 0
    Repeater {
        id: rep
        model: Ryoku.Tray.items.filter(i => i.status !== "Passive").slice(0, 6)
        Item {
            id: cell
            required property var modelData
            width: Look.px(26); height: Look.px(26)
            scale: hov.containsMouse ? 1.12 : 1
            Behavior on scale { NumberAnimation { duration: Look.snap } }
            Image {
                anchors.fill: parent; anchors.margins: Look.px(3); sourceSize: Qt.size(48, 48); asynchronous: true
                source: cell.modelData.iconPath ? "file://" + cell.modelData.iconPath : Quickshell.iconPath(cell.modelData.iconName || "application-x-executable", "application-x-executable")
            }
            MouseArea {
                id: hov
                anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton; cursorShape: Qt.PointingHandCursor
                onClicked: m => {
                    const it = cell.modelData;
                    if (m.button === Qt.RightButton || it.itemIsMenu) root.menuAsked(it, cell);
                    else Ryoku.Tray.activate(it.service, 0, 0);
                }
                onWheel: w => Ryoku.Tray.scroll(cell.modelData.service, w.angleDelta.y, "vertical")
            }
        }
    }
}
