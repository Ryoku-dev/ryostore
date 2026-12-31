pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

/**
 * Slim DictationService IPC bridge for standalone apps.
 * Forwards voice dictation toggles to the main shell (`qs -c ii`).
 */
Singleton {
    id: root

    property bool recording: false
    property bool available: true

    function toggle(): void {
        root.recording = !root.recording;
        Quickshell.execDetached(["ryoku-shell", "ipc", "call", "notes", "toggleDictation"]);
    }
}
