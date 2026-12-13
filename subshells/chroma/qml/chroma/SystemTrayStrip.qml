import QtQuick
import Quickshell
import shell.services as Ryoku
import shell.barkit as BarKit

// CHROMA's tray strip (upstream SystemTrayStrip.qml, aethctl/chroma-shell
// ac23177b; upstream ships it without placing it). Ryoku changes: the
// StatusNotifier host is Ryoku's daemon, so items come from Ryoku's Tray
// service (plain frames: service, status, iconPath/iconName, itemIsMenu, menu)
// instead of Quickshell.Services.SystemTray, clicks ride back as Tray calls, and
// the item's menu is drawn in-shell by Ryoku's TrayMenu (a Wayland client
// cannot place the app's own menu at a screen point), so upstream's
// `hostWindow` (the native menu's parent) is gone. Text uses shell.fontFamily.
Item {
    id: component

    required property var shell

    readonly property var trayItems: Ryoku.Tray.items
    readonly property int shownCount: Math.min(5, trayItems.length)
    readonly property int hiddenCount: Math.max(0, trayItems.length - shownCount)

    implicitWidth: trayItems.length > 0
        ? 12 + shownCount * 36 + (hiddenCount > 0 ? 34 : 0)
        : 0
    implicitHeight: 73
    visible: trayItems.length > 0

    // Ryoku resolves the icon server-side: a file path or a theme name.
    function iconSource(item) {
        if (item.iconPath) {
            return item.iconPath.indexOf("/") === 0
                ? "file://" + item.iconPath
                : item.iconPath
        }

        return Quickshell.iconPath(
            item.iconName || "application-x-executable-symbolic",
            true
        )
    }

    Rectangle {
        anchors.fill: parent
        color: shell.backgroundAlt
        radius: shell.moduleRadius
        border.width: shell.borderWidth
        border.color: shell.border
    }

    Row {
        anchors.centerIn: parent
        spacing: 2

        Repeater {
            model: component.trayItems.slice(0, 5)

            Rectangle {
                id: trayButton

                required property var modelData

                width: 34
                height: 48
                radius: shell.controlRadius

                color: trayMouse.containsMouse
                    ? shell.uiPalette[4]
                    : modelData.status === "NeedsAttention"
                        ? shell.uiPalette[0]
                        : "transparent"

                Behavior on color {
                    ColorAnimation {
                        duration: 120
                    }
                }

                Image {
                    anchors.centerIn: parent
                    width: 22
                    height: 22
                    sourceSize.width: 44
                    sourceSize.height: 44
                    source: component.iconSource(trayButton.modelData)
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    mipmap: true
                    opacity: trayButton.modelData.status === "Passive"
                        ? 0.58
                        : 1
                }

                MouseArea {
                    id: trayMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons:
                        Qt.LeftButton
                        | Qt.RightButton
                        | Qt.MiddleButton

                    function openMenu() {
                        var item = trayButton.modelData

                        if (item.menu) {
                            trayMenu.openFor(item, trayButton)
                            return
                        }

                        var point = trayButton.mapToGlobal(
                            trayButton.width / 2,
                            0
                        )

                        Ryoku.Tray.contextMenu(
                            item.service,
                            Math.round(point.x),
                            Math.round(point.y)
                        )
                    }

                    onClicked: function(mouse) {
                        var point = trayButton.mapToGlobal(
                            trayButton.width / 2,
                            0
                        )

                        if (mouse.button === Qt.MiddleButton) {
                            Ryoku.Tray.send("tray.secondaryActivate", {
                                service: trayButton.modelData.service,
                                x: Math.round(point.x),
                                y: Math.round(point.y)
                            })
                            return
                        }

                        if (
                            mouse.button === Qt.RightButton
                            || trayButton.modelData.itemIsMenu
                        ) {
                            openMenu()
                            return
                        }

                        Ryoku.Tray.activate(
                            trayButton.modelData.service,
                            Math.round(point.x),
                            Math.round(point.y)
                        )
                    }

                    onWheel: function(wheel) {
                        var horizontal = wheel.angleDelta.y === 0
                        var delta = horizontal
                            ? wheel.angleDelta.x
                            : wheel.angleDelta.y

                        Ryoku.Tray.scroll(
                            trayButton.modelData.service,
                            delta,
                            horizontal ? "horizontal" : "vertical"
                        )
                    }
                }
            }
        }

        Rectangle {
            visible: component.hiddenCount > 0
            width: visible ? 32 : 0
            height: 48
            radius: shell.controlRadius
            color: shell.surface

            Text {
                anchors.centerIn: parent
                text: "+" + component.hiddenCount
                color: shell.uiPalette[2]
                font.family: shell.fontFamily
                font.pixelSize: Math.round(9 * shell.fontScale)
                font.weight: Font.Black
            }
        }
    }

    // Ryoku's in-shell dbusmenu card, growing away from the bar's edge.
    BarKit.TrayMenu {
        id: trayMenu
        edge: shell.barPosition === "TOP" ? "top" : "bottom"
    }
}
