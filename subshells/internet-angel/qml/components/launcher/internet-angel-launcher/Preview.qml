/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../../../theme"
import "../../../primitives"

// Visual-only launcher preview card for Ryoku Hub (zero processes, zero app launches)
Item {
    id: prev
    implicitWidth: 720
    implicitHeight: 250

    Rectangle {
        anchors.fill: parent
        color: WindosePalette.wallpaperBase

        // Scaled-down Windose 20 Start Menu showcase
        Rectangle {
            anchors.centerIn: parent
            width: 310
            height: 214
            color: WindosePalette.taskbarFace
            border.width: 2
            border.color: WindosePalette.ink

            Rectangle {
                id: banner
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.margins: 4
                width: 22
                border.width: 2
                border.color: WindosePalette.ink
                gradient: Gradient {
                    GradientStop { position: 0.0; color: WindosePalette.sidebarTop }
                    GradientStop { position: 0.5; color: WindosePalette.sidebarMid }
                    GradientStop { position: 1.0; color: WindosePalette.sidebarBot }
                }
            }

            Column {
                anchors.left: banner.right
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.margins: 8
                spacing: 6

                Rectangle {
                    width: parent.width
                    height: 26
                    color: WindosePalette.inputBg
                    border.width: 2
                    border.color: WindosePalette.ink
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 6
                        text: "Search Windose 20..."
                        color: WindosePalette.inkMuted
                        font.family: Typography.pixel
                        font.pixelSize: 12
                        renderType: Text.NativeRendering
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 28
                    color: WindosePalette.menuSelected
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        text: "■  Ame Webcam · JINE · Task Manager"
                        color: WindosePalette.textOnSelected
                        font.family: Typography.pixelBold
                        font.pixelSize: 12
                        renderType: Text.NativeRendering
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 26
                    color: WindosePalette.paper
                    border.width: 2
                    border.color: WindosePalette.ink
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        text: "Internet Browser"
                        color: WindosePalette.ink
                        font.family: Typography.pixel
                        font.pixelSize: 12
                        renderType: Text.NativeRendering
                    }
                }
            }
        }
    }
}
