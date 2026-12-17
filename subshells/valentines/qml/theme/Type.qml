/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: type

    FontLoader {
        id: bricolageLoader
        source: Qt.resolvedUrl("../assets/fonts/bricolage_semibold.ttf")
    }
    FontLoader {
        id: interSemiLoader
        source: Qt.resolvedUrl("../assets/fonts/inter_semibold.ttf")
    }
    FontLoader {
        id: interMedLoader
        source: Qt.resolvedUrl("../assets/fonts/inter_medium.ttf")
    }

    readonly property bool ready: bricolageLoader.status === FontLoader.Ready

    readonly property string displayFamily: bricolageLoader.status === FontLoader.Ready
        ? bricolageLoader.name : "Bricolage Grotesque"
    readonly property string uiFamily: interSemiLoader.status === FontLoader.Ready
        ? interSemiLoader.name : "Inter"
    readonly property string uiMediumFamily: interMedLoader.status === FontLoader.Ready
        ? interMedLoader.name : uiFamily
    readonly property string iconFamily: "Material Symbols Rounded"

    readonly property int displayLargeSize: 60
    readonly property int displayMediumSize: 44
    readonly property int displaySmallSize: 34
    readonly property int headlineLargeSize: 28
    readonly property int headlineMediumSize: 22
    readonly property int headlineSmallSize: 19
    readonly property int clockHeroSize: 88

    readonly property int titleLargeSize: 18
    readonly property int titleMediumSize: 15
    readonly property int titleSmallSize: 13
    readonly property int bodyLargeSize: 16
    readonly property int bodyMediumSize: 14
    readonly property int bodySmallSize: 13
    readonly property int labelLargeSize: 14
    readonly property int labelMediumSize: 13
    readonly property int labelSmallSize: 11

    function tracking(pxSize, emFactor) {
        return pxSize * emFactor;
    }

    readonly property var tabularFeatures: ({ "tnum": 1 })
}
