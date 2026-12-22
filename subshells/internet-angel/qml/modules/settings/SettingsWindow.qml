/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

PanelWindow {
    id: win

    property var targetScreen: null

    screen: targetScreen || (Quickshell.screens.length > 0 ? Quickshell.screens[0] : null)
    anchors { left: true; right: true; top: true; bottom: true }
    color: "#55160A3C"

    WlrLayershell.namespace: "internet-angel-settings"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    MouseArea {
        anchors.fill: parent
        onClicked: Runtime.settingsOpen = false
    }

    FocusScope {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Runtime.settingsOpen = false

        WindoseWindow {
            title: "Windose 20 — Internet Angel Settings"
            showMinimize: false
            showMaximize: false
            statusText: "Saved automatically"
            width: 560
            height: 400
            anchors.centerIn: parent
            onCloseClicked: Runtime.settingsOpen = false

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                // Tab bar
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Repeater {
                        model: ["Appearance", "Taskbar", "Ame & Widgets", "About"]
                        delegate: WindoseButton {
                            required property string modelData
                            required property int index
                            Layout.fillWidth: true
                            compact: true
                            text: modelData
                            fontSize: Typography.xs
                            active: Runtime.settingsPage === index
                            bold: Runtime.settingsPage === index
                            onClicked: Runtime.settingsPage = index
                        }
                    }
                }

                PixelDivider { vertical: false; Layout.fillWidth: true }

                // Page 0: Appearance
                ColumnLayout {
                    visible: Runtime.settingsPage === 0
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 10

                    Text { text: "Windose Atmosphere Mode"; color: WindosePalette.ink; font.family: Typography.pixelBold; font.pixelSize: Typography.sm; renderType: Text.NativeRendering }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Repeater {
                            model: [
                                { id: "classic", label: "Pastel" },
                                { id: "evening", label: "Evening" },
                                { id: "night", label: "Night" },
                                { id: "darkness", label: "Dark" }
                            ]
                            delegate: WindoseButton {
                                required property var modelData
                                Layout.fillWidth: true
                                text: modelData.label
                                fontSize: Typography.xs
                                active: !Settings.followWallpaper && Settings.colorMode === modelData.id
                                onClicked: {
                                    Settings.followWallpaper = false;
                                    Settings.colorMode = modelData.id;
                                }
                            }
                        }
                    }

                    Text { text: "Wallpaper Theming (Matugen / Ryoku)"; color: WindosePalette.ink; font.family: Typography.pixelBold; font.pixelSize: Typography.sm; renderType: Text.NativeRendering }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        WindoseButton {
                            Layout.fillWidth: true
                            text: Settings.followWallpaper ? "Match Wallpaper: ON" : "Match Wallpaper: OFF"
                            fontSize: Typography.xs
                            active: Settings.followWallpaper
                            onClicked: Settings.followWallpaper = !Settings.followWallpaper
                        }
                        WindoseButton {
                            compact: true
                            text: "Light"
                            fontSize: Typography.xs
                            enabled: Settings.followWallpaper
                            active: Settings.followWallpaper && Settings.wallpaperThemeTone === "light"
                            onClicked: Settings.wallpaperThemeTone = "light"
                        }
                        WindoseButton {
                            compact: true
                            text: "Dark"
                            fontSize: Typography.xs
                            enabled: Settings.followWallpaper
                            active: Settings.followWallpaper && Settings.wallpaperThemeTone === "dark"
                            onClicked: Settings.wallpaperThemeTone = "dark"
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Text { text: "Wallpaper Folder"; color: WindosePalette.ink; font.family: Typography.pixelBold; font.pixelSize: Typography.xs; renderType: Text.NativeRendering }
                        WindoseInput {
                            id: wallDirInput
                            Layout.fillWidth: true
                            implicitHeight: 28
                            fontSize: Typography.xs
                            placeholderText: "Auto-detect (leave blank) or custom path..."
                            text: Settings.wallpaperDir
                            onAccepted: {
                                Settings.wallpaperDir = wallDirInput.text.trim();
                                WallpaperService.refreshUserWallpapers();
                            }
                        }
                        WindoseButton {
                            compact: true
                            implicitHeight: 28
                            text: "Apply"
                            fontSize: Typography.xs
                            onClicked: {
                                Settings.wallpaperDir = wallDirInput.text.trim();
                                WallpaperService.refreshUserWallpapers();
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        WindoseButton {
                            Layout.fillWidth: true
                            text: Settings.crtScanlines ? "CRT Scanlines: ON" : "CRT Scanlines: OFF"
                            active: Settings.crtScanlines
                            onClicked: Settings.crtScanlines = !Settings.crtScanlines
                        }
                        WindoseButton {
                            Layout.fillWidth: true
                            text: Settings.reducedMotion ? "Reduced Motion: ON" : "Reduced Motion: OFF"
                            active: Settings.reducedMotion
                            onClicked: Settings.reducedMotion = !Settings.reducedMotion
                        }
                    }

                    Item { Layout.fillHeight: true }
                }

                // Page 1: Taskbar & Dock
                ColumnLayout {
                    visible: Runtime.settingsPage === 1
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 10

                    Text { text: "Taskbar Edge"; color: WindosePalette.ink; font.family: Typography.pixelBold; font.pixelSize: Typography.sm; renderType: Text.NativeRendering }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        WindoseButton {
                            Layout.fillWidth: true
                            text: "Bottom (Authentic Windose 20)"
                            active: Settings.barEdge === "bottom"
                            onClicked: Settings.barEdge = "bottom"
                        }
                        WindoseButton {
                            Layout.fillWidth: true
                            text: "Top"
                            active: Settings.barEdge === "top"
                            onClicked: Settings.barEdge = "top"
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        WindoseButton {
                            Layout.fillWidth: true
                            text: Settings.showTaskbarWidgets ? "Quick-Launch Icons: ON" : "Quick-Launch Icons: OFF"
                            active: Settings.showTaskbarWidgets
                            onClicked: Settings.showTaskbarWidgets = !Settings.showTaskbarWidgets
                        }
                        WindoseButton {
                            Layout.fillWidth: true
                            text: Settings.dockEnabled ? "Side Shortcut Dock: ON" : "Side Shortcut Dock: OFF"
                            active: Settings.dockEnabled
                            onClicked: Settings.dockEnabled = !Settings.dockEnabled
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Text { text: "DAY Counter: " + Settings.dayCounter; color: WindosePalette.ink; font.family: Typography.pixelBold; font.pixelSize: Typography.sm; renderType: Text.NativeRendering }
                        WindoseButton { compact: true; text: "-1"; onClicked: Settings.dayCounter = Math.max(1, Settings.dayCounter - 1) }
                        WindoseButton { compact: true; text: "+1"; onClicked: Settings.dayCounter = Settings.dayCounter + 1 }
                    }

                    Item { Layout.fillHeight: true }
                }

                // Page 2: Ame & Widgets
                ColumnLayout {
                    visible: Runtime.settingsPage === 2
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 10

                    Text { text: "Webcam Companion Persona"; color: WindosePalette.ink; font.family: Typography.pixelBold; font.pixelSize: Typography.sm; renderType: Text.NativeRendering }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        WindoseButton {
                            Layout.fillWidth: true
                            text: "Ame-chan"
                            iconSource: Qt.resolvedUrl("../../assets/icons/icon_ame.png")
                            active: Settings.ameMode === "ame"
                            onClicked: Settings.ameMode = "ame"
                        }
                        WindoseButton {
                            Layout.fillWidth: true
                            text: "KAngel (OMGkawaiiAngel)"
                            iconSource: Qt.resolvedUrl("../../assets/icons/icon_cho.png")
                            active: Settings.ameMode === "kangel"
                            onClicked: Settings.ameMode = "kangel"
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        WindoseButton {
                            Layout.fillWidth: true
                            text: Settings.gameFlavorLabels ? "Task Manager: NSO Flavor" : "Task Manager: Clean Labels"
                            active: Settings.gameFlavorLabels
                            onClicked: Settings.gameFlavorLabels = !Settings.gameFlavorLabels
                        }
                        WindoseButton {
                            Layout.fillWidth: true
                            text: "Cycle Webcam Room"
                            onClicked: AmeStateService.cycleRoom()
                        }
                    }

                    Item { Layout.fillHeight: true }
                }

                // Page 3: About
                ColumnLayout {
                    visible: Runtime.settingsPage === 3
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12
                        Image {
                            Layout.preferredWidth: 52
                            Layout.preferredHeight: 52
                            source: Qt.resolvedUrl("../../assets/icons/icon_cho.png")
                            smooth: false
                            fillMode: Image.PreserveAspectFit
                        }
                        Column {
                            Layout.fillWidth: true
                            spacing: 3
                            Text { text: "Internet Angel (Windose 20)"; color: WindosePalette.ink; font.family: Typography.pixelBold; font.pixelSize: Typography.lg; font.bold: true; renderType: Text.NativeRendering }
                            Text { text: "NEEDY STREAMER OVERDOSE Subshell for Ryoku v2"; color: WindosePalette.inkMuted; font.family: Typography.pixel; font.pixelSize: Typography.sm; renderType: Text.NativeRendering }
                            Text { text: "†BLESS† PixelMplus10 + Exact Windose 20 Chrome"; color: WindosePalette.ink; font.family: Typography.pixel; font.pixelSize: Typography.xs; renderType: Text.NativeRendering }
                        }
                    }

                    // Creator Card Box
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 64
                        color: WindosePalette.paperAlt
                        border.width: 2
                        border.color: WindosePalette.ink

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 10

                            Rectangle {
                                Layout.preferredWidth: 44
                                Layout.preferredHeight: 44
                                color: WindosePalette.titleActive
                                border.width: 2
                                border.color: WindosePalette.ink
                                Image {
                                    anchors.fill: parent
                                    anchors.margins: 2
                                    source: Qt.resolvedUrl("../../assets/icons/icon_ame.png")
                                    smooth: false
                                    fillMode: Image.PreserveAspectFit
                                }
                            }

                            Column {
                                Layout.fillWidth: true
                                spacing: 2
                                Text {
                                    text: "dodo986"
                                    color: WindosePalette.ink
                                    font.family: Typography.pixelBold
                                    font.pixelSize: Typography.md
                                    font.bold: true
                                    renderType: Text.NativeRendering
                                }
                                Text {
                                    text: "Creator & Maintainer"
                                    color: WindosePalette.inkMuted
                                    font.family: Typography.pixel
                                    font.pixelSize: Typography.xs
                                    renderType: Text.NativeRendering
                                }
                            }

                            WindoseButton {
                                compact: true
                                implicitWidth: 112
                                implicitHeight: 32
                                text: "GitHub"
                                iconSource: Qt.resolvedUrl("../../assets/icons/icon_desktop_internet.png")
                                iconSize: 16
                                bold: true
                                onClicked: Quickshell.execDetached(["xdg-open", "https://github.com/dodo986"])
                            }
                        }
                    }

                    // NOTICE Disclaimer Box
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: WindosePalette.paperAlt
                        border.width: 2
                        border.color: WindosePalette.ink

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 4

                            Text {
                                text: "NOTICE"
                                color: WindosePalette.ink
                                font.family: Typography.pixelBold
                                font.pixelSize: Typography.sm
                                font.bold: true
                                renderType: Text.NativeRendering
                            }

                            Text {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                text: "Unofficial fan-made Wayland desktop subshell inspired by NEEDY STREAMER OVERDOSE / NEEDY GIRL OVERDOSE. This project is unrelated to, and not affiliated with or endorsed by, WSS playground or Xemono. Original artwork & game sprites belong to their respective owners. Subshell code is licensed under GPL-3.0-only."
                                color: WindosePalette.inkMuted
                                font.family: Typography.pixel
                                font.pixelSize: Typography.xs
                                wrapMode: Text.WordWrap
                                renderType: Text.NativeRendering
                            }
                        }
                    }
                }
            }
        }
    }
}
