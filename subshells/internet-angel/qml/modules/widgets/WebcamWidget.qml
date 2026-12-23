/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../../theme"
import "../../primitives"
import "../../services"

// Authentic Windose 20 Webcam Window featuring live animated Ame-chan / KAngel
WindoseWindow {
    id: cam

    property bool closable: false
    signal closeWindowRequested()

    title: AmeStateService.isKAngel ? "KAngel LIVE" : "webcam"
    showMinimize: false
    showMaximize: false
    showClose: closable
    statusText: (AmeStateService.isKAngel ? "†BLESS† " : "") + "♥ " + AmeStateService.affection + " · " + AmeStateService.friendlyMood
    contentColor: WindosePalette.paper

    implicitWidth: 368
    implicitHeight: 292
    onCloseClicked: cam.closeWindowRequested()

    titleExtras: [
        // Toggle Ame <-> KAngel mode
        Rectangle {
            width: 24
            height: 20
            color: modeMouse.containsMouse ? WindosePalette.statusPill : WindosePalette.taskbarFace
            border.width: 2
            border.color: WindosePalette.ink
            Text {
                anchors.centerIn: parent
                text: AmeStateService.isKAngel ? "AM" : "KA"
                color: WindosePalette.ink
                font.family: Typography.pixelBold
                font.pixelSize: 10
                font.bold: true
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: modeMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: AmeStateService.toggleCharacterMode()
            }
        },
        // Cycle Room Background
        Rectangle {
            width: 24
            height: 20
            color: roomMouse.containsMouse ? WindosePalette.taskbarHover : WindosePalette.taskbarFace
            border.width: 2
            border.color: WindosePalette.ink
            Text {
                anchors.centerIn: parent
                text: "BG"
                color: WindosePalette.ink
                font.family: Typography.pixelBold
                font.pixelSize: 10
                font.bold: true
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: roomMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: AmeStateService.cycleRoom()
            }
        }
    ]

    Item {
        anchors.fill: parent
        clip: true

        // Authentic NSO bedroom / stream background (bg_stream.png, bg_stream_angel_lv*.png)
        Image {
            anchors.fill: parent
            source: AmeStateService.roomUrl
            smooth: false
            mipmap: false
            fillMode: Image.PreserveAspectCrop
        }

        // Animated Ame-chan / KAngel sprite (gated on visible & reducedMotion)
        PixelSprite {
            anchors.fill: parent
            folderUrl: AmeStateService.activeFolderUrl
            frameCount: AmeStateService.activeFrameCount
            frameIntervalMs: AmeStateService.isKAngel ? 220 : 170
            running: cam.visible
            fillMode: Image.PreserveAspectFit
        }

        // Floating heart sparkle particles on headpat!
        Item {
            visible: AmeStateService.heartBurstVisible
            anchors.fill: parent

            Image {
                x: parent.width * 0.24
                y: parent.height * 0.16
                width: 26
                height: 26
                source: Qt.resolvedUrl("../../assets/icons/icon_pinkheart.png")
                smooth: false
            }
            Image {
                x: parent.width * 0.68
                y: parent.height * 0.12
                width: 30
                height: 30
                source: Qt.resolvedUrl("../../assets/icons/HappyParticle.png")
                smooth: false
            }
            Image {
                x: parent.width * 0.72
                y: parent.height * 0.42
                width: 22
                height: 22
                source: Qt.resolvedUrl("../../assets/icons/icon_pinkheart.png")
                smooth: false
            }
        }

        // LIVE badge when in KAngel mode
        Rectangle {
            visible: AmeStateService.isKAngel
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.margins: 8
            width: 58
            height: 20
            color: WindosePalette.liveRed
            border.width: 2
            border.color: "#FFFFFF"
            Text {
                anchors.centerIn: parent
                text: "● LIVE"
                color: "#FFFFFF"
                font.family: Typography.pixelBold
                font.pixelSize: 10
                font.bold: true
                renderType: Text.NativeRendering
            }
        }

        // Interactive click / headpat area
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: function(ev) {
                if (ev.button === Qt.RightButton) AmeStateService.cycleRoom();
                else AmeStateService.patAme();
            }
        }
    }
}
