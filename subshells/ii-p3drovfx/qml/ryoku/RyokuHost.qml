pragma Singleton

import QtQuick
import Quickshell
import shell.services as R

// The one place ii reaches Ryoku: the shell.services singletons the seams
// forward to (palette, notification server, polkit agent, clipboard,
// wallpaper, session, recorder, Bluetooth links). Ryoku's lock process puts shell.services on
// its import path while a store lock screen is selected, so the lock entry
// gets the same palette.
Singleton {
    id: root

    readonly property var theme: R.Theme
    readonly property var notifs: R.Notifs
    readonly property var polkit: R.Polkit
    readonly property var clipboard: R.Clipboard
    readonly property var wallpaper: R.WallpaperApply
    readonly property var session: R.SessionActions
    readonly property var recorder: R.Recorder
    readonly property var shellState: R.ShellState
    readonly property var sidebar: R.SidebarState
    readonly property var btLink: R.BtLink

    // The palette file Ryoku's theme daemon writes (camelCase Material roles).
    readonly property string paletteFile: (Quickshell.env("XDG_CACHE_HOME") || (Quickshell.env("HOME") + "/.cache"))
        + "/ryoku/colors.json"

    // Ryoku's own routes, for upstream buttons that open a surface Ryoku owns.
    function route(argv) {
        Quickshell.execDetached(["ryoku-shell"].concat(argv));
    }
}
