/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick

QtObject {
    id: dimens

    readonly property int step1: 4
    readonly property int step2: 8
    readonly property int step3: 12
    readonly property int step4: 16
    readonly property int step5: 20
    readonly property int step6: 24
    readonly property int step8: 32
    readonly property int step10: 40
    readonly property int step12: 48
    readonly property int step16: 64
    readonly property int step24: 96

    readonly property int radiusCover: 12
    readonly property int radiusRow: 18
    readonly property int radiusCard: 28
    readonly property int radiusArtwork: 40
    readonly property int radiusPill: 999

    readonly property int chromeInset: 12
    readonly property int barHeight: 44
    readonly property int dockHeight: 68
    readonly property int dockMaxWidth: 1120
    readonly property int controlCenterWidth: 388
    readonly property int launcherWidth: 640
    readonly property int notificationWidth: 344
    readonly property int polkitWidth: 368
    readonly property int rowHeight: 64
    readonly property int hitTarget: 44
    readonly property int settingsMaxWidth: 1040
    readonly property int settingsIndexWidth: 264
    readonly property int settingsIndexRow: 60

    readonly property real glassBlur: 30.0
    readonly property real glassRimDepth: 22.0
    readonly property real glassRefraction: 14.0
    readonly property real glassGlintReach: 220.0
    readonly property real glassDispersion: 0.14
    readonly property real glassVibrancy: 1.55
    readonly property real squircleCubicHandle: 0.988
}
