pragma Singleton
import QtQuick
import Quickshell

// Ryoku adapter: Ryoku owns the first-run welcome. This shell's own welcome screen is
// not part of the item, so nothing here ever opens a window or writes a "seen" flag.
// `active` and `closing` stay false; open() hands off to Ryoku Settings (About).
Singleton {
    id: root

    readonly property bool active: false
    readonly property bool closing: false
    readonly property bool automatic: false

    function open() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "about"])
    }

    function beginClose() {
    }

    function finish() {
    }
}
