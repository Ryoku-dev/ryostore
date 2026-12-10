import QtQuick
import "../parts"
import "../lib/tray.js" as Tray

// The apps behind the arrow: a click opens one, a right click its menu.
PanelBody {
    id: root

    objectName: "panel-tray"
    title: root.look.tr("Tray")
    meta: String(root.parts.hidden.length)
    width: 268
    spacing: 8

    readonly property var parts: Tray.split(root.backend.trayItems, root.desk.options.trayMax)
    property real entrance: root.look.lively ? 0 : 1
    NumberAnimation on entrance {
        running: root.look.lively
        from: 0; to: 1
        duration: root.look.enterMs + 200
    }

    Grid {
        columns: 3
        spacing: 8
        Repeater {
            model: root.parts.hidden.length
            delegate: Item {
                id: tile
                required property int index
                readonly property var entry: root.parts.hidden[tile.index] || null
                objectName: "drawer-" + (tile.entry ? tile.entry.id : "")
                width: (root.width - 16) / 3
                height: 62
                // one after another, in the style's way
                opacity: Math.max(0, Math.min(1, root.entrance * 2.4 - tile.index * 0.18))
                scale: area.pressed ? 0.95 : 1
                Behavior on scale { NumberAnimation { duration: root.look.hoverMs } }
                Plate {
                    anchors.fill: parent
                    radius: root.look.ink ? 14 : root.look.radius
                    chamfer: root.look.chamfer
                    fill: area.containsMouse ? root.look.hoverFill : root.look.alpha(root.look.raised, 0.7)
                    stroke: root.look.ink ? root.look.text : root.look.accent
                    line: area.containsMouse ? 1.4 : 0
                }
                TrayIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: area.containsMouse && root.look.lively ? 10 : 13
                    Behavior on y { NumberAnimation { duration: root.look.hoverMs } }
                    look: root.look
                    item: tile.entry
                    size: 20
                    tinted: root.desk.options.trayColor === "style"
                }
                T {
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 7 }
                    width: Math.min(implicitWidth, tile.width - 8)
                    look: root.look
                    text: Tray.name(tile.entry)
                    color: root.look.muted
                    font.pixelSize: 10
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => {
                        const service = tile.entry.service;
                        if (mouse.button === Qt.RightButton || tile.entry.itemIsMenu) {
                            root.desk.openTrayMenu(service, root.desk.controller.target);
                        } else {
                            const backend = root.backend;
                            root.desk.controller.close();
                            backend.trayActivate(service);
                        }
                    }
                    onWheel: wheel => root.backend.trayScroll(tile.entry.service, wheel.angleDelta.y > 0 ? 1 : -1)
                }
            }
        }
    }
}
