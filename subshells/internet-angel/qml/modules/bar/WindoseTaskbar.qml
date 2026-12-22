/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import "../../theme"
import "../../primitives"
import "../../services"

PanelWindow {
    id: bar

    property var targetScreen: null

    screen: targetScreen || (Quickshell.screens.length > 0 ? Quickshell.screens[0] : null)
    visible: Settings.barVisible

    readonly property bool onTop: Settings.barEdge === "top"

    anchors {
        left: true
        right: true
        top: onTop
        bottom: !onTop
    }

    implicitHeight: Dimens.taskbarH
    exclusiveZone: Settings.barVisible ? Dimens.taskbarH : 0
    color: "transparent"

    WlrLayershell.namespace: "internet-angel-bar"
    WlrLayershell.layer: WlrLayer.Top

    // Authentic Footer.png #F7E1FB taskbar surface
    Rectangle {
        id: barBg
        anchors.fill: parent
        color: WindosePalette.taskbarFace

        // 2px #FFFFFF top highlight bevel (or bottom if barEdge === "top")
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: bar.onTop ? undefined : parent.top
            anchors.bottom: bar.onTop ? parent.bottom : undefined
            height: 2
            color: WindosePalette.bevelLight
        }

        // Subtle crisp indigo outer seam line
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: bar.onTop ? undefined : parent.top
            anchors.bottom: bar.onTop ? parent.bottom : undefined
            anchors.topMargin: bar.onTop ? 0 : 0
            height: 1
            color: WindosePalette.bevelDark
            opacity: 0.35
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            anchors.topMargin: bar.onTop ? 4 : 6
            anchors.bottomMargin: bar.onTop ? 6 : 4
            spacing: 6

            // === START BUTTON (136x32 raised bevel + 4-pane Windose logo) ===
            Item {
                id: startBtn
                Layout.preferredWidth: Dimens.startBtnW
                Layout.preferredHeight: Dimens.startBtnH
                Layout.alignment: Qt.AlignVCenter

                readonly property bool pressed: startMouse.pressed || Runtime.launcherOpen
                readonly property bool hovered: startMouse.containsMouse

                Rectangle {
                    anchors.fill: parent
                    color: startBtn.pressed ? WindosePalette.taskbarActiveTab
                        : (startBtn.hovered ? WindosePalette.taskbarHover : WindosePalette.taskbarFace)

                    Rectangle {
                        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                        height: 2; color: startBtn.pressed ? WindosePalette.bevelDark : WindosePalette.bevelLight
                    }
                    Rectangle {
                        anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom
                        width: 2; color: startBtn.pressed ? WindosePalette.bevelDark : WindosePalette.bevelLight
                    }
                    Rectangle {
                        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                        height: 2; color: startBtn.pressed ? WindosePalette.bevelLight : WindosePalette.bevelDark
                    }
                    Rectangle {
                        anchors.right: parent.right; anchors.top: parent.top; anchors.bottom: parent.bottom
                        width: 2; color: startBtn.pressed ? WindosePalette.bevelLight : WindosePalette.bevelDark
                    }
                    Rectangle {
                        visible: startBtn.hovered || Runtime.launcherOpen
                        anchors.fill: parent
                        color: "transparent"
                        border.width: 2
                        border.color: WindosePalette.ink
                    }
                }

                Row {
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: startBtn.pressed ? 1 : 0
                    anchors.verticalCenterOffset: startBtn.pressed ? 1 : 0
                    spacing: 10

                    WindoseStartLogo {
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "START"
                        color: WindosePalette.ink
                        font.family: Typography.pixelBold
                        font.pixelSize: Typography.lg
                        font.bold: true
                        renderType: Text.NativeRendering
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: startMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Runtime.toggleLauncher(bar.screen)
                }
            }

            PixelDivider {
                vertical: true
                Layout.preferredHeight: 30
                Layout.alignment: Qt.AlignVCenter
            }

            // === AUTHENTIC FLAT DECORATIVE NSO TASKBAR ICONS (exact Footer.png style, non-clickable) ===
            Row {
                visible: Settings.showTaskbarWidgets
                spacing: 8
                Layout.alignment: Qt.AlignVCenter
                Layout.leftMargin: 2
                Layout.rightMargin: 2

                Image {
                    source: Qt.resolvedUrl("../../assets/icons/icon_taskbar_poketter.png")
                    width: 24
                    height: 24
                    smooth: false
                    mipmap: false
                    fillMode: Image.PreserveAspectFit
                    anchors.verticalCenter: parent.verticalCenter
                }

                Item {
                    width: 24
                    height: 24
                    anchors.verticalCenter: parent.verticalCenter

                    Image {
                        anchors.fill: parent
                        source: Qt.resolvedUrl("../../assets/icons/icon_taskbar_jine.png")
                        smooth: false
                        mipmap: false
                        fillMode: Image.PreserveAspectFit
                    }

                    Rectangle {
                        visible: NotificationService.unreadCount > 0
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.rightMargin: -5
                        anchors.topMargin: -4
                        width: Math.max(15, jineBadgeTxt.implicitWidth + 5)
                        height: 15
                        color: WindosePalette.badgeAlert
                        border.width: 2
                        border.color: WindosePalette.badgeInk

                        Text {
                            id: jineBadgeTxt
                            anchors.centerIn: parent
                            text: NotificationService.unreadCount > 99 ? "99" : String(NotificationService.unreadCount)
                            color: WindosePalette.badgeInk
                            font.family: Typography.pixelBold
                            font.pixelSize: 10
                            renderType: Text.NativeRendering
                        }
                    }
                }

                Image {
                    source: Qt.resolvedUrl("../../assets/icons/icon_taskbar_taskmanager.png")
                    width: 24
                    height: 24
                    smooth: false
                    mipmap: false
                    fillMode: Image.PreserveAspectFit
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            PixelDivider {
                visible: Settings.showTaskbarWidgets
                vertical: true
                Layout.preferredHeight: 30
                Layout.alignment: Qt.AlignVCenter
            }

            // === WORKSPACES ===
            Row {
                spacing: 3
                Layout.alignment: Qt.AlignVCenter

                Repeater {
                    model: WmBridge.workspaces.length > 0 ? WmBridge.workspaces.slice(0, 8) : [
                        { id: 1, index: 1, name: "1", active: true, occupied: true }
                    ]
                    delegate: WindoseButton {
                        required property var modelData
                        compact: true
                        implicitWidth: 28
                        implicitHeight: 30
                        horizontalPadding: 4
                        text: String(modelData.index || modelData.name || "1")
                        bold: !!modelData.active
                        active: !!modelData.active
                        onClicked: WmBridge.focusWorkspace(modelData.id)
                    }
                }
            }

            PixelDivider {
                vertical: true
                Layout.preferredHeight: 30
                Layout.alignment: Qt.AlignVCenter
            }

            // === OPEN WINDOW TABS (Exact Windose 20: ■ JINE | ■ webcam | ■ Task Manager | real windows) ===
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 32
                Layout.alignment: Qt.AlignVCenter
                clip: true

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    // Active Windose desktop app tabs
                    WindoseButton {
                        visible: Runtime.jineOpen
                        compact: true
                        implicitWidth: 132
                        implicitHeight: 30
                        showBullet: true
                        text: "JINE"
                        active: true
                        onClicked: Runtime.toggleJine(bar.screen)
                    }

                    WindoseButton {
                        visible: Runtime.webcamOpen
                        compact: true
                        implicitWidth: 132
                        implicitHeight: 30
                        showBullet: true
                        text: AmeStateService.isKAngel ? "KAngel LIVE" : "webcam"
                        active: true
                        onClicked: Runtime.toggleWebcam(bar.screen)
                    }

                    WindoseButton {
                        visible: Runtime.taskManagerOpen
                        compact: true
                        implicitWidth: 148
                        implicitHeight: 30
                        showBullet: true
                        text: "Task Manager"
                        active: true
                        onClicked: Runtime.toggleTaskManager(bar.screen)
                    }

                    // Live Wayland compositor windows (up to 6 visible tabs)
                    Repeater {
                        model: WmBridge.windows.slice(0, 6)
                        delegate: WindoseButton {
                            required property var modelData
                            compact: true
                            implicitWidth: Math.min(180, Math.max(110, tabLabelMetric.advanceWidth + 34))
                            implicitHeight: 30
                            showBullet: true
                            text: String(modelData.title || modelData.appId || "Window")
                            active: !!modelData.focused
                            bold: !!modelData.focused
                            onClicked: WmBridge.focusWindow(modelData.id)
                            onRightClicked: WmBridge.closeWindow(modelData.id)

                            TextMetrics {
                                id: tabLabelMetric
                                font.family: Typography.pixel
                                font.pixelSize: Typography.md
                                text: String(modelData.title || modelData.appId || "Window")
                            }
                        }
                    }
                }
            }

            // === MINI MEDIA STRIP (when MPRIS active) ===
            WindoseButton {
                visible: MediaService.hasPlayer
                compact: true
                implicitHeight: 30
                implicitWidth: Math.min(190, Math.max(100, mediaTextMetrics.advanceWidth + 34))
                text: (MediaService.isPlaying ? "♪ " : "❚❚ ") + MediaService.title
                onClicked: MediaService.togglePlay()
                onRightClicked: MediaService.next()

                TextMetrics {
                    id: mediaTextMetrics
                    font.family: Typography.pixel
                    font.pixelSize: Typography.md
                    text: (MediaService.isPlaying ? "♪ " : "❚❚ ") + MediaService.title
                }
            }

            // === SYSTEM TRAY ===
            Row {
                spacing: 4
                Layout.alignment: Qt.AlignVCenter
                visible: SystemTray.items && SystemTray.items.values && SystemTray.items.values.length > 0

                Repeater {
                    model: SystemTray.items ? SystemTray.items.values : []
                    delegate: Item {
                        required property var modelData
                        width: 24
                        height: 24
                        anchors.verticalCenter: parent.verticalCenter

                        Image {
                            anchors.centerIn: parent
                            width: 18
                            height: 18
                            source: modelData && modelData.icon ? modelData.icon : ""
                            smooth: false
                            fillMode: Image.PreserveAspectFit
                        }

                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: function(ev) {
                                if (!modelData) return;
                                if (ev.button === Qt.RightButton && modelData.hasMenu) {
                                    var pt = mapToItem(barBg, width / 2, 0);
                                    Runtime.trayMenuItem = modelData;
                                    Runtime.trayMenuAnchorX = pt.x;
                                    Runtime.targetScreen = bar.screen;
                                    Runtime.trayMenuOpen = !Runtime.trayMenuOpen;
                                } else if (typeof modelData.activate === "function") {
                                    modelData.activate();
                                }
                            }
                        }
                    }
                }
            }

            // === QUICK SETTINGS BUTTON ===
            WindoseButton {
                compact: true
                implicitHeight: 30
                horizontalPadding: 8
                showBullet: true
                text: "Settings"
                fontSize: Typography.xs
                bold: true
                active: Runtime.settingsOpen
                onClicked: Runtime.openSettings(bar.screen)
            }

            // === QUICK AUDIO / BATTERY / CONTROL CENTER ===
            WindoseButton {
                compact: true
                implicitHeight: 30
                horizontalPadding: 8
                text: (AudioService.muted ? "MUTE" : ("VOL " + Math.round(AudioService.volume * 100) + "%"))
                    + (SystemStats.hasBattery ? (" | " + SystemStats.batteryPercent + "%") : "")
                fontSize: Typography.sm
                active: Runtime.controlCenterOpen
                onClicked: Runtime.toggleControlCenter(bar.screen)
                onRightClicked: AudioService.toggleMute()
            }

            PixelDivider {
                vertical: true
                Layout.preferredHeight: 30
                Layout.alignment: Qt.AlignVCenter
            }

            // === SUNKEN DAY X / CLOCK / TIME-OF-DAY PILL (Exact button_day.png style!) ===
            Item {
                id: dayPill
                Layout.preferredWidth: Dimens.dayBtnW
                Layout.preferredHeight: Dimens.dayBtnH
                Layout.alignment: Qt.AlignVCenter

                Rectangle {
                    anchors.fill: parent
                    color: dayMouse.containsMouse || Runtime.calendarOpen
                        ? WindosePalette.taskbarHover : WindosePalette.taskbarFace

                    // Sunken bevel (#815CDD top/left, #FFFFFF bottom/right)
                    Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; height: 2; color: WindosePalette.bevelDark }
                    Rectangle { anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom; width: 2; color: WindosePalette.bevelDark }
                    Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; height: 2; color: WindosePalette.bevelLight }
                    Rectangle { anchors.right: parent.right; anchors.top: parent.top; anchors.bottom: parent.bottom; width: 2; color: WindosePalette.bevelLight }
                }

                Row {
                    anchors.centerIn: parent
                    spacing: 8

                    Image {
                        source: AmeStateService.watchIconUrl
                        width: 20
                        height: 20
                        smooth: false
                        mipmap: false
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 0

                        Text {
                            text: "DAY " + Settings.dayCounter + " " + AmeStateService.clockTime
                            color: WindosePalette.ink
                            font.family: Typography.pixelBold
                            font.pixelSize: Typography.md
                            font.bold: true
                            renderType: Text.NativeRendering
                        }
                    }
                }

                MouseArea {
                    id: dayMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Runtime.toggleCalendar(bar.screen)
                }
            }
        }
    }
}
