pragma Singleton

import QtQuick
import Quickshell
import "../modules/common"

// Live wallpapers are Ryogami's. Nothing here talks to a player, so the
// control reports no live wallpaper and the bar button falls through to the
// wallpaper picker.
Singleton {
    id: root

    readonly property string socketPrefix: ""

    property bool available: false
    property bool paused: false

    readonly property bool pauseOnBattery: Config.options?.background?.liveWallpaper?.pauseOnBattery ?? false
    readonly property real pauseBelowPercent: Config.options?.background?.liveWallpaper?.pauseBelowPercent ?? 0
    readonly property bool shouldPauseForPower: false

    function sendCommand(json) {
    }

    function setPaused(value) {
    }

    function toggle() {
    }

    function pause() {
    }

    function resume() {
    }
}
