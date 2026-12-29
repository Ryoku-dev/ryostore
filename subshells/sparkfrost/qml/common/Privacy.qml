pragma Singleton

import QtQuick
import Quickshell

// Streaming mode: what a stranger must not read off the screen. While it is
// on, the shell shows no address, network, machine, account, place, folder,
// window title, song, notification text or program output. Every view asks
// here, so a new one has one thing to remember.
//
// It covers SparkFrost only: a terminal or a browser shows what it shows.
Singleton {
    id: root

    // By hand, or while the screen is shared (services/ShareWatch.qml).
    readonly property bool on: Settings.o.streaming || (Settings.o.streamAuto && ShellState.sharing)
    readonly property bool titles: root.on || Settings.o.launcherHideTitles
    readonly property bool media: root.on || Settings.o.mediaHideTitles
    readonly property string dots: "• • •"

    readonly property string home: Quickshell.env("HOME") ?? ""

    function set(on) {
        Settings.o.streaming = on;
    }
    function toggle() {
        // Hidden because of a share: the button cannot uncover it by mistake.
        root.set(!Settings.o.streaming);
    }
    function mask(text) {
        return root.on && String(text ?? "") !== "" ? root.dots : text;
    }
}
