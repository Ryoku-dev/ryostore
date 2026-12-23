/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../primitives"
import "../../services"

// Authentic Windose 20 Media Player Window (Ref Image 2 design!)
WindoseWindow {
    id: mp

    title: "Media Player"
    showMinimize: false
    showMaximize: false
    showClose: false
    statusText: MediaService.isPlaying ? "Playing" : "Paused"

    implicitWidth: 312
    implicitHeight: 158

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 8

        Text {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: MediaService.title.toUpperCase()
            color: WindosePalette.ink
            font.family: Typography.pixelBold
            font.pixelSize: Typography.lg
            font.bold: true
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Text {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: MediaService.artist.toUpperCase()
            color: WindosePalette.inkMuted
            font.family: Typography.pixel
            font.pixelSize: Typography.xs
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Row {
            Layout.alignment: Qt.AlignHCenter
            spacing: 10

            WindoseButton {
                compact: true
                implicitWidth: 38
                implicitHeight: 28
                text: "|<<"
                fontSize: Typography.xs
                bold: true
                onClicked: MediaService.previous()
            }
            WindoseButton {
                compact: true
                implicitWidth: 44
                implicitHeight: 28
                text: MediaService.isPlaying ? "||" : ">"
                fontSize: Typography.md
                bold: true
                onClicked: MediaService.togglePlay()
            }
            WindoseButton {
                compact: true
                implicitWidth: 38
                implicitHeight: 28
                text: ">>|"
                fontSize: Typography.xs
                bold: true
                onClicked: MediaService.next()
            }
        }

        WindoseProgressBar {
            Layout.fillWidth: true
            implicitHeight: 12
            value: MediaService.progress
            fillColor: WindosePalette.statusPill
        }
    }
}
