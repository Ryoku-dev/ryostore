/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

PanelWindow {
    id: overlay

    property var targetScreen: null
    signal closeRequested()

    screen: targetScreen || (Quickshell.screens.length > 0 ? Quickshell.screens[0] : null)
    anchors { left: true; right: true; top: true; bottom: true }
    color: "#66160A3C"

    WlrLayershell.namespace: "internet-angel-power"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    MouseArea {
        anchors.fill: parent
        onClicked: overlay.closeRequested()
    }

    FocusScope {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: overlay.closeRequested()

        WindoseWindow {
            title: "Shut Down Windose 20"
            iconSource: Qt.resolvedUrl("../../assets/icons/icon_desktop_neru_night.png")
            showMinimize: false
            showMaximize: false
            statusText: "Select an action"
            width: 456
            height: 236
            anchors.centerIn: parent
            onCloseClicked: overlay.closeRequested()

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 14

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Rectangle {
                        Layout.preferredWidth: 52
                        Layout.preferredHeight: 52
                        color: WindosePalette.titleActive
                        border.width: 2
                        border.color: WindosePalette.ink
                        Image {
                            anchors.fill: parent
                            anchors.margins: 3
                            source: Qt.resolvedUrl("../../assets/icons/icon_desktop_neru.png")
                            smooth: false
                            fillMode: Image.PreserveAspectFit
                        }
                    }

                    Column {
                        Layout.fillWidth: true
                        spacing: 3
                        Text {
                            text: "What do you want Windose 20 to do?"
                            color: WindosePalette.ink
                            font.family: Typography.pixelBold
                            font.pixelSize: Typography.md
                            font.bold: true
                            renderType: Text.NativeRendering
                        }
                        Text {
                            text: "don't leave me alone in the dark too long, p-chan..."
                            color: WindosePalette.inkMuted
                            font.family: Typography.pixel
                            font.pixelSize: Typography.xs
                            renderType: Text.NativeRendering
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    WindoseButton {
                        Layout.fillWidth: true
                        text: "Lock"
                        iconSource: Qt.resolvedUrl("../../assets/icons/icon_ame.png")
                        iconSize: 16
                        fontSize: Typography.xs
                        onClicked: { overlay.closeRequested(); PowerService.run("lock"); }
                    }
                    WindoseButton {
                        Layout.fillWidth: true
                        text: "Sleep"
                        iconSource: Qt.resolvedUrl("../../assets/icons/icon_watch_night.png")
                        iconSize: 16
                        fontSize: Typography.xs
                        onClicked: { overlay.closeRequested(); PowerService.run("suspend"); }
                    }
                    WindoseButton {
                        Layout.fillWidth: true
                        text: "Log Off"
                        iconSource: Qt.resolvedUrl("../../assets/icons/icon_desktop_odekake.png")
                        iconSize: 16
                        fontSize: Typography.xs
                        onClicked: { overlay.closeRequested(); PowerService.run("logout"); }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    WindoseButton {
                        Layout.fillWidth: true
                        text: "Restart"
                        iconSource: Qt.resolvedUrl("../../assets/icons/icon_watch_noon.png")
                        iconSize: 16
                        fontSize: Typography.sm
                        onClicked: { overlay.closeRequested(); PowerService.run("reboot"); }
                    }
                    WindoseButton {
                        Layout.fillWidth: true
                        text: "Shut Down"
                        iconSource: Qt.resolvedUrl("../../assets/icons/icon_desktop_darkness.png")
                        iconSize: 16
                        fontSize: Typography.sm
                        bold: true
                        onClicked: { overlay.closeRequested(); PowerService.run("poweroff"); }
                    }
                    WindoseButton {
                        text: "Cancel"
                        implicitWidth: 86
                        fontSize: Typography.sm
                        onClicked: overlay.closeRequested()
                    }
                }
            }
        }
    }
}
