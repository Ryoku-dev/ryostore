pragma Singleton

import QtQuick
import Quickshell

// Ryoku adapter: qml/ryoku/RyokuHost.qml for the standalone apps. The shell's one
// forwards to shell.services, which an app process must not boot (it would
// start Ryoku's palette, notification and session services a second time), so
// here every service is absent and the shared code takes its fallback: Ryoku's
// own routes through the ryoku-shell CLI, and the palette file the theme daemon
// writes. launch.sh names this file as qml/ryoku's RyokuHost in the app runtime.
Singleton {
    readonly property var theme: null
    readonly property var notifs: null
    readonly property var polkit: null
    readonly property var clipboard: null
    readonly property var wallpaper: null
    readonly property var session: null
    readonly property var recorder: null
    readonly property var shellState: null
    readonly property var sidebar: null
    readonly property var btLink: null

    readonly property string paletteFile: (Quickshell.env("XDG_CACHE_HOME") || (Quickshell.env("HOME") + "/.cache"))
        + "/ryoku/colors.json"

    function route(argv) {
        Quickshell.execDetached(["ryoku-shell"].concat(argv));
    }
}
