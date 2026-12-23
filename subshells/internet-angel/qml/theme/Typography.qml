/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick

QtObject {
    id: typo

    readonly property FontLoader _pixelRegular: FontLoader {
        source: Qt.resolvedUrl("../assets/fonts/PixelMplus10-Regular.ttf")
    }
    readonly property FontLoader _pixelBold: FontLoader {
        source: Qt.resolvedUrl("../assets/fonts/PixelMplus10-Bold.ttf")
    }
    readonly property FontLoader _pressStart: FontLoader {
        source: Qt.resolvedUrl("../assets/fonts/PressStart2P-Regular.ttf")
    }

    readonly property string pixel: _pixelRegular.status === FontLoader.Ready
        ? _pixelRegular.name : "PixelMplus10"
    readonly property string pixelBold: _pixelBold.status === FontLoader.Ready
        ? _pixelBold.name : pixel
    readonly property string display: _pressStart.status === FontLoader.Ready
        ? _pressStart.name : pixel

    // Crisp integer pixel sizes aligned to PixelMplus10's 10px bitmap grid
    readonly property int xs: 10
    readonly property int sm: 12
    readonly property int md: 14
    readonly property int lg: 16
    readonly property int xl: 20
    readonly property int xxl: 24
    readonly property int hero: 32
}
