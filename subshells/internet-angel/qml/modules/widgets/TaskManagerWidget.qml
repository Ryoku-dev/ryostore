/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../primitives"
import "../../services"

// Authentic Windose 20 Task Manager (Ref Images 1-4: Screen Time + CPU/RAM/Disk pixel graphs)
WindoseWindow {
    id: tm

    property bool closable: false
    signal closeWindowRequested()

    title: "Task Manager"
    showMinimize: false
    showMaximize: false
    showClose: closable
    statusText: Settings.gameFlavorLabels ? "NSO Monitor" : "System Monitor"

    implicitWidth: 332
    implicitHeight: 282
    onCloseClicked: tm.closeWindowRequested()

    Component.onCompleted: SystemStats.activeClients += 1
    Component.onDestruction: SystemStats.activeClients = Math.max(0, SystemStats.activeClients - 1)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 10

        // Row 1: Screen Time / Session Uptime (exact Followers row layout!)
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Image {
                Layout.preferredWidth: 44
                Layout.preferredHeight: 38
                source: Qt.resolvedUrl("../../assets/icons/icon_status_follower.png")
                smooth: false
                fillMode: Image.PreserveAspectFit
            }

            Column {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    text: Settings.gameFlavorLabels ? "Screen Time (Followers)" : "Screen Time"
                    color: WindosePalette.inkMuted
                    font.family: Typography.pixel
                    font.pixelSize: Typography.xs
                    renderType: Text.NativeRendering
                }
                Text {
                    text: SystemStats.uptimeStr
                    color: WindosePalette.ink
                    font.family: Typography.display
                    font.pixelSize: 20
                    renderType: Text.NativeRendering
                }
            }
        }

        // Row 2: CPU / Stress
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Image {
                Layout.preferredWidth: 42
                Layout.preferredHeight: 36
                source: Qt.resolvedUrl("../../assets/icons/icon_status_stress.png")
                smooth: false
                fillMode: Image.PreserveAspectFit
            }

            Column {
                Layout.preferredWidth: 112
                spacing: 1
                Text {
                    text: Settings.gameFlavorLabels ? "Stress (CPU)" : "CPU"
                    color: WindosePalette.inkMuted
                    font.family: Typography.pixel
                    font.pixelSize: Typography.xs
                    renderType: Text.NativeRendering
                }
                Row {
                    spacing: 2
                    Text {
                        text: String(SystemStats.cpuPercent)
                        color: WindosePalette.ink
                        font.family: Typography.display
                        font.pixelSize: 16
                        renderType: Text.NativeRendering
                    }
                    Text {
                        text: "/100"
                        color: WindosePalette.inkMuted
                        font.family: Typography.pixel
                        font.pixelSize: Typography.sm
                        anchors.baseline: parent.children[0].baseline
                        renderType: Text.NativeRendering
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 36

                WindoseRollingGraph {
                    anchors.fill: parent
                    samples: SystemStats.cpuHistory
                    currentValue: SystemStats.cpuPercent / 100
                }

                // Authentic pink +N delta banner on CPU spike!
                Rectangle {
                    visible: SystemStats.cpuDelta >= 8
                    anchors.fill: parent
                    color: WindosePalette.statusPill
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: "+" + SystemStats.cpuDelta
                        color: WindosePalette.ink
                        font.family: Typography.pixelBold
                        font.pixelSize: Typography.lg
                        font.bold: true
                        renderType: Text.NativeRendering
                    }
                }
            }
        }

        // Row 3: Memory / Affection
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Image {
                Layout.preferredWidth: 42
                Layout.preferredHeight: 36
                source: Qt.resolvedUrl("../../assets/icons/icon_status_love.png")
                smooth: false
                fillMode: Image.PreserveAspectFit
            }

            Column {
                Layout.preferredWidth: 112
                spacing: 1
                Text {
                    text: Settings.gameFlavorLabels ? "Affection (RAM)" : "Memory"
                    color: WindosePalette.inkMuted
                    font.family: Typography.pixel
                    font.pixelSize: Typography.xs
                    renderType: Text.NativeRendering
                }
                Row {
                    spacing: 2
                    Text {
                        text: String(SystemStats.memPercent)
                        color: WindosePalette.ink
                        font.family: Typography.display
                        font.pixelSize: 16
                        renderType: Text.NativeRendering
                    }
                    Text {
                        text: "/100"
                        color: WindosePalette.inkMuted
                        font.family: Typography.pixel
                        font.pixelSize: Typography.sm
                        anchors.baseline: parent.children[0].baseline
                        renderType: Text.NativeRendering
                    }
                }
            }

            WindoseRollingGraph {
                Layout.fillWidth: true
                Layout.preferredHeight: 36
                samples: SystemStats.memHistory
                currentValue: SystemStats.memPercent / 100
            }
        }

        // Row 4: Used Space (Disk) / Mental Darkness
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Image {
                Layout.preferredWidth: 42
                Layout.preferredHeight: 36
                source: Qt.resolvedUrl("../../assets/icons/icon_status_yami.png")
                smooth: false
                fillMode: Image.PreserveAspectFit
            }

            Column {
                Layout.preferredWidth: 112
                spacing: 1
                Text {
                    text: Settings.gameFlavorLabels ? "Darkness (Disk)" : "Used Space (/)"
                    color: WindosePalette.inkMuted
                    font.family: Typography.pixel
                    font.pixelSize: Typography.xs
                    renderType: Text.NativeRendering
                }
                Row {
                    spacing: 2
                    Text {
                        text: String(SystemStats.diskPercent)
                        color: WindosePalette.ink
                        font.family: Typography.display
                        font.pixelSize: 16
                        renderType: Text.NativeRendering
                    }
                    Text {
                        text: "/100"
                        color: WindosePalette.inkMuted
                        font.family: Typography.pixel
                        font.pixelSize: Typography.sm
                        anchors.baseline: parent.children[0].baseline
                        renderType: Text.NativeRendering
                    }
                }
            }

            WindoseRollingGraph {
                Layout.fillWidth: true
                Layout.preferredHeight: 36
                samples: SystemStats.diskHistory
                currentValue: SystemStats.diskPercent / 100
            }
        }
    }
}
