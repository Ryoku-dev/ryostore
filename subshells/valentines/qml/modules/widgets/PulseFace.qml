/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../primitives"
import "../../services"

GlassSurface {
    id: root
    implicitWidth: 268
    implicitHeight: 164
    radius: Dimens.radiusCard
    blurEnabled: Settings.glassBlur

    Component.onCompleted: if (visible) SystemStatsService.activeListeners++
    Component.onDestruction: SystemStatsService.activeListeners = Math.max(0, SystemStatsService.activeListeners - 1)
    onVisibleChanged: {
        if (visible) SystemStatsService.activeListeners++;
        else SystemStatsService.activeListeners = Math.max(0, SystemStatsService.activeListeners - 1);
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Dimens.step4
        spacing: Dimens.step3

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "System pulse"
                color: ValenPalette.text
                font.family: Type.displayFamily
                font.weight: Font.DemiBold
                font.pixelSize: Type.headlineSmallSize
            }
            Item { Layout.fillWidth: true }
            Text {
                visible: SystemStatsService.cpuTempC > 0
                text: SystemStatsService.cpuTempC + "°C"
                color: ValenPalette.primary
                font.family: Type.uiFamily
                font.weight: Font.DemiBold
                font.pixelSize: Type.labelMediumSize
                font.features: Type.tabularFeatures
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4
            RowLayout {
                Layout.fillWidth: true
                Text { text: "Processor"; color: ValenPalette.text2; font.family: Type.uiMediumFamily; font.pixelSize: Type.labelSmallSize }
                Item { Layout.fillWidth: true }
                Text { text: Math.round(SystemStatsService.cpuUsage * 100) + "%"; color: ValenPalette.text; font.family: Type.uiFamily; font.weight: Font.DemiBold; font.pixelSize: Type.labelSmallSize; font.features: Type.tabularFeatures }
            }
            PaintRail { Layout.fillWidth: true; interactive: false; value: SystemStatsService.cpuUsage; restThickness: 6; activeThickness: 6 }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4
            RowLayout {
                Layout.fillWidth: true
                Text { text: "Memory"; color: ValenPalette.text2; font.family: Type.uiMediumFamily; font.pixelSize: Type.labelSmallSize }
                Item { Layout.fillWidth: true }
                Text { text: Math.round(SystemStatsService.memUsage * 100) + "%"; color: ValenPalette.text; font.family: Type.uiFamily; font.weight: Font.DemiBold; font.pixelSize: Type.labelSmallSize; font.features: Type.tabularFeatures }
            }
            PaintRail { Layout.fillWidth: true; interactive: false; value: SystemStatsService.memUsage; restThickness: 6; activeThickness: 6 }
        }
    }
}
