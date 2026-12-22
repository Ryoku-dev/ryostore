/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"

PanelWindow {
    id: overlay

    property var targetScreen: null
    signal closeRequested()

    screen: targetScreen || (Quickshell.screens.length > 0 ? Quickshell.screens[0] : null)
    anchors { left: true; right: true; top: true; bottom: true }
    color: "#55160A3C"

    WlrLayershell.namespace: "internet-angel-cheatsheet"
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
            title: "README.txt — Windose 20 Shortcuts"
            iconSource: Qt.resolvedUrl("../../assets/icons/icon_desktop_text.png")
            showMinimize: false
            showMaximize: false
            statusText: "Press ESC to close"
            width: 520
            height: 430
            anchors.centerIn: parent
            onCloseClicked: overlay.closeRequested()

            ListView {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 6
                clip: true
                model: [
                    { key: "START / Launcher", desc: "Open Windose 20 Start Menu & fuzzy search" },
                    { key: "Super + .", desc: "Open Internet Angel Settings window" },
                    { key: "Super + W", desc: "Open Display Properties (Wallpaper Picker)" },
                    { key: "Super + Esc", desc: "Open Windose 20 Control Panel" },
                    { key: "Taskbar Ame Icon", desc: "Toggle live Ame-chan / KAngel Webcam (Right-click flips mode!)" },
                    { key: "Click Ame (Webcam)", desc: "Headpat Ame-chan to raise Affection & trigger reactions" },
                    { key: "Taskbar JINE Icon", desc: "Toggle JINE chat, notifications & sticker reply drawer" },
                    { key: "Taskbar Monitor Icon", desc: "Toggle Windose Task Manager (CPU / RAM / Disk graphs)" },
                    { key: "Taskbar DAY / Clock", desc: "Toggle Calendar & Time-of-Day clock popup" },
                    { key: "Right-click Window Tab", desc: "Close window directly from taskbar" }
                ]

                delegate: Rectangle {
                    required property var modelData
                    width: ListView.view.width
                    height: 32
                    color: WindosePalette.paperAlt
                    border.width: 2
                    border.color: WindosePalette.ink

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        spacing: 10

                        Rectangle {
                            Layout.preferredWidth: 164
                            Layout.preferredHeight: 20
                            color: WindosePalette.titleActive
                            border.width: 1
                            border.color: WindosePalette.ink
                            Text {
                                anchors.centerIn: parent
                                text: modelData.key
                                color: WindosePalette.ink
                                font.family: Typography.pixelBold
                                font.pixelSize: Typography.xs
                                font.bold: true
                                renderType: Text.NativeRendering
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: modelData.desc
                            color: WindosePalette.ink
                            font.family: Typography.pixel
                            font.pixelSize: Typography.xs
                            elide: Text.ElideRight
                            renderType: Text.NativeRendering
                        }
                    }
                }
            }
        }
    }
}
