pragma Singleton

import QtQuick
import Quickshell

// Ryoku: upstream downloads or builds an mpv plugin the first time a video is shown.
// Nothing is fetched here, so the player always takes its QtMultimedia engine.
Singleton {
    readonly property string state: "unavailable"
    readonly property string error: ""
    readonly property bool pluginLoaded: false
    readonly property bool needsRestart: false
    readonly property bool mpvAvailable: false
    readonly property string mpvInstallCommand: ""

    function ensure(): void {}
    function retry(): void {}
    function markPluginLoaded(): void {}
    function markPluginReplaced(): void {}
}
