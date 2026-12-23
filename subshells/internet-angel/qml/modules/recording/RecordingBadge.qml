/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

// Iconic NSO "LIVE / ON AIR" blinking recording indicator
PanelWindow {
    id: pill

    visible: RecorderService.recording
    screen: Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    anchors { top: true; right: true }
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    margins {
        top: 8
        right: 12
    }
    implicitWidth: 164
    implicitHeight: 36
    color: "transparent"

    WlrLayershell.namespace: "internet-angel-recording"
    WlrLayershell.layer: WlrLayer.Overlay

    property bool blinkOn: true
    Timer {
        interval: 600
        repeat: true
        running: pill.visible && !Motion.reducedMotion
        onTriggered: pill.blinkOn = !pill.blinkOn
    }

    Rectangle {
        anchors.fill: parent
        color: WindosePalette.liveRed
        border.width: 2
        border.color: WindosePalette.ink

        Row {
            anchors.centerIn: parent
            spacing: 8

            Rectangle {
                width: 10
                height: 10
                color: pill.blinkOn ? "#FFFFFF" : WindosePalette.badgeAlert
                border.width: 1
                border.color: WindosePalette.ink
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: "LIVE " + RecorderService.elapsed
                color: "#FFFFFF"
                font.family: Typography.pixelBold
                font.pixelSize: Typography.md
                font.bold: true
                renderType: Text.NativeRendering
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: RecorderService.stop()
        }
    }
}
