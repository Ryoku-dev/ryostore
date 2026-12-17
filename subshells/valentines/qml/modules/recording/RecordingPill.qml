/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

PanelWindow {
    id: recWin

    property var targetScreen: Runtime.targetScreen
    screen: targetScreen

    visible: RecorderService.active
    anchors { top: true; right: true }
    margins {
        top: Dimens.barHeight + Dimens.chromeInset * 2
        right: Dimens.chromeInset
    }
    implicitWidth: pillRow.implicitWidth + Dimens.step6
    implicitHeight: 40
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "valentines:recording"
    WlrLayershell.layer: WlrLayer.Overlay

    ValenBackdrop {
        id: recBackdrop
        targetScreen: recWin.screen
        needed: recWin.visible && Settings.glassBlur && !Motion.reducedMotion
    }

    GlassSurface {
        anchors.fill: parent
        radius: Dimens.radiusPill
        backdrop: recBackdrop
        screenX: Math.max(0, recBackdrop.screenW - recWin.implicitWidth - Dimens.chromeInset)
        screenY: recWin.margins.top
        blurRadius: Math.max(8, Settings.glassBlurRadius)
        tintStrength: Math.min(0.44, Settings.glassTint + 0.08)
        rimStrength: Settings.glassRim

        ValenTap {
            anchors.fill: parent
            radius: Dimens.radiusPill
            onClicked: RecorderService.stop()

            Row {
                id: pillRow
                anchors.centerIn: parent
                spacing: Dimens.step2

                Rectangle {
                    id: dot
                    width: 8
                    height: 8
                    radius: 4
                    color: ValenPalette.danger
                    anchors.verticalCenter: parent.verticalCenter

                    SequentialAnimation on opacity {
                        running: recWin.visible && !Motion.reducedMotion
                        loops: Animation.Infinite
                        NumberAnimation { to: 0.25; duration: 700; easing.type: Easing.InOutSine }
                        NumberAnimation { to: 1.0; duration: 700; easing.type: Easing.InOutSine }
                    }
                }

                Text {
                    text: "REC · " + RecorderService.formattedElapsed()
                    color: ValenPalette.text
                    font.family: Type.uiFamily
                    font.weight: Font.DemiBold
                    font.pixelSize: 12
                    font.features: Type.tabularFeatures
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }
}
