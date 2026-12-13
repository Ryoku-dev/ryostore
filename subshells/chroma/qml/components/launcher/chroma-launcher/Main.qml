import QtQuick
import Quickshell
import "../../../chroma" as C

// CHROMA's application launcher on Ryoku's launcher route (Super+Space).
// Upstream's shell.qml toggled `launcherOpen` and ChromaLauncher drew itself;
// here the controller owns its own ChromaShell, flips the same flag, and
// loads ChromaLauncher only while it is open, on the output Ryoku asks for.
Scope {
    id: root

    readonly property bool shown: chroma.launcherOpen

    function show(mon) {
        const target = mon || "";
        // Opened elsewhere: rebuild on the new output so it takes focus there.
        if (chroma.launcherOpen && chroma.monitor !== target)
            chroma.launcherOpen = false;
        chroma.monitor = target;
        chroma.launcherOpen = true;
    }

    function hide() {
        chroma.launcherOpen = false;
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
            "loaded": launcher.active,
            "results": chroma.launcherResults,
            "favourites": chroma.favoriteApplications.length,
            "hidden": chroma.hiddenApplications.length
        });
    }

    // The launcher's accent strip reads tick / 18: step straight to the next
    // colour, and only while the launcher is on screen.
    C.ChromaShell {
        id: chroma
        local: ["launcherOpen"]
        tickStep: 18
        tickWanted: chroma.launcherOpen
    }

    LazyLoader {
        id: launcher
        active: chroma.launcherOpen

        C.ChromaLauncher {
            shell: chroma
        }
    }

    Component.onDestruction: chroma.launcherOpen = false
}
