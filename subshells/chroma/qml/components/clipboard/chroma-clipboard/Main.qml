import QtQuick
import Quickshell
import "../../../chroma" as C

// CHROMA's clipboard manager on Ryoku's clipboard route (Super+V).
// Upstream's shell.qml toggled `clipboardOpen` and ClipboardPanel drew itself;
// here the controller owns its own ChromaShell, flips the same flag, and
// loads ClipboardPanel only while it is open, on the output Ryoku asks for.
// The history is Ryoku's clipboard (see ClipboardPanel.qml).
Scope {
    id: root

    readonly property bool shown: chroma.clipboardOpen

    function show(mon) {
        const target = mon || "";
        // Opened elsewhere: rebuild on the new output so it takes focus there.
        if (chroma.clipboardOpen && chroma.monitor !== target)
            chroma.clipboardOpen = false;
        chroma.monitor = target;
        chroma.clipboardOpen = true;
    }

    function hide() {
        chroma.clipboardOpen = false;
    }

    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }

    function stateDump() {
        return JSON.stringify({
            "shown": root.shown,
            "monitor": chroma.monitor,
            "loaded": panel.active,
            "private": chroma.settingsStore.clipboardPrivate,
            "limit": chroma.settingsStore.clipboardLimit
        });
    }

    C.ChromaShell {
        id: chroma
        local: ["clipboardOpen"]
    }

    LazyLoader {
        id: panel
        active: chroma.clipboardOpen

        C.ClipboardPanel {
            shell: chroma
            settings: chroma.settingsStore
        }
    }

    Component.onDestruction: chroma.clipboardOpen = false
}
