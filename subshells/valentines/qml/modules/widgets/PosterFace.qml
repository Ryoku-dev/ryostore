/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../primitives"
import "../../services"

GlassSurface {
    id: root
    implicitWidth: 320
    implicitHeight: 156
    radius: Dimens.radiusCard
    blurEnabled: Settings.glassBlur
    mediaTinted: MediaService.hasPlayer
    sweepKey: MediaService.trackKey

    RowLayout {
        anchors.fill: parent
        anchors.margins: Dimens.step4
        spacing: Dimens.step4

        PastedPoster {
            Layout.preferredWidth: 112
            Layout.preferredHeight: 112
            source: MediaService.artUrl
            seedKey: MediaService.trackKey
            reach: Dimens.radiusRow
            taped: true
            paused: !MediaService.playing
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 4

            Text {
                Layout.fillWidth: true
                text: MediaService.hasPlayer ? (MediaService.title || MediaService.playerName) : "Nothing playing"
                color: ValenPalette.text
                font.family: Type.uiFamily
                font.weight: Font.DemiBold
                font.pixelSize: Type.titleMediumSize
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                text: MediaService.hasPlayer ? MediaService.artist : "Start Valen to listen"
                color: ValenPalette.text2
                font.family: Type.uiMediumFamily
                font.pixelSize: Type.bodySmallSize
                elide: Text.ElideRight
            }

            Row {
                Layout.topMargin: 6
                spacing: 4
                SkipTap { forward: false; implicitWidth: 34; implicitHeight: 34; iconSize: 18; onClicked: MediaService.previous() }
                PlayToggle { playing: MediaService.playing; filledCircle: true; implicitWidth: 38; implicitHeight: 38; iconSize: 20; onClicked: MediaService.togglePlaying() }
                SkipTap { forward: true; implicitWidth: 34; implicitHeight: 34; iconSize: 18; onClicked: MediaService.next() }
            }
        }
    }
}
