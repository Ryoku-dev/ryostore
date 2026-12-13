pragma Singleton

// Ryoku adapter: idle inhibit is Ryoku's Keep-Awake flag. It lives in the
// shared flags file the shell's Flags service watches; flipping it there makes
// the shell start or stop its inhibitors, so none is created here. The file is
// read directly because the lock process cannot import shell.services.

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property bool inhibit: adapter.keepAwake

    function toggleInhibit(active = null) {
        const next = active !== null ? active : !adapter.keepAwake;
        if (next === adapter.keepAwake)
            return;
        adapter.keepAwake = next;
        adapter.keepAwakeSince = next ? Date.now() : 0;
    }

    FileView {
        id: file
        path: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/ryoku/flags.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        atomicWrites: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()

        // Every key the shell keeps here, so a write never drops one.
        JsonAdapter {
            id: adapter
            property bool dnd: false
            property bool keepAwake: false
            property real keepAwakeSince: 0
            property bool gameMode: false
            property bool gameDndPrev: false
        }
    }
}
