pragma Singleton

import inir
import inir.modules.common
import QtQuick
import Quickshell
import inir.services

// Key injection for the on-screen keyboard (iNiR services/deferred/Ydotool.qml).
// Ryoku: Hyperion has no key-injection seam (its dictation types text through its own virtual-keyboard client, with
// no key-press verb), so the keys go through the `ydotool` client to the user's own running ydotoold, found by its
// socket (YDOTOOL_SOCKET or ydotool's default). Nothing here starts a daemon, loads uinput or asks for root: without a
// running ydotoold the keys simply don't reach anything.
Singleton {
    id: root
    property int shiftMode: 0 // 0: off, 1: on, 2: lock
    property list<int> shiftKeys: [42, 54] // Keycodes for Shift keys (left and right)
    property list<int> altKeys: [56, 100] // Keycodes for Alt keys (left and right)
    property list<int> ctrlKeys: [29, 97] // Keycodes for Ctrl keys (left and right)

    // Whichever family drew the keyboard, closing it must not leave Shift, Ctrl or Alt held system-wide.
    Connections {
        target: GlobalStates
        function onOskOpenChanged(): void {
            if (!GlobalStates.oskOpen)
                root.releaseAllKeys();
        }
    }

    function _send(events: var): void {
        Quickshell.execDetached(["ydotool", "key", "--key-delay", "0", ...events]);
    }

    function releaseAllKeys() {
        const keycodes = Array.from(Array(249).keys());
        root._send(keycodes.map(keycode => `${keycode}:0`));
        root.shiftMode = 0; // Reset shift mode
    }

    function releaseShiftKeys() {
        root._send(root.shiftKeys.map(keycode => `${keycode}:0`));
        root.shiftMode = 0; // Reset shift mode
    }

    function press(keycode) {
        root._send([`${keycode}:1`]);
    }

    function release(keycode) {
        root._send([`${keycode}:0`]);
    }
}
