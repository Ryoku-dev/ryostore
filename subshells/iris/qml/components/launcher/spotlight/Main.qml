//@ pragma UseQApplication

import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import inir
import inir.services.deferred
import inir.modules.common as Iris
import inir.modules.iris.state
import "." as SpotlightVariant

Scope {
    id: root
    property string screenName: ""

    // Launcher contribution contract
    // Under the complete subshell the launcher is the one the family that is on draws, reached by the verb upstream's
    // own `overview` command uses; chosen on its own, this is Spotlight.
    readonly property bool family: RyokuRuntime.fullActive
    // Ryoku closes its launcher when `shown` goes, so a family with a launcher beside its overview says when that is up.
    readonly property bool shown: GlobalStates.searchOpen || (root.family && (GlobalStates.overviewOpen
        || GlobalStates.pillSurface === "launcher" || (GlobalStates.familyVerb("overview", "shown")?.() ?? false)))

    function show(mon) {
        root.screenName = String(mon ?? "")
        if (!root.family) {
            GlobalStates.searchOpen = true
            return
        }
        const open = GlobalStates.familyVerb("overview", "open")
        if (open) open()
        else GlobalStates.openOverview("")
    }
    function hide() {
        const close = root.family ? GlobalStates.familyVerb("overview", "close") : null
        if (close) close()
        else {
            GlobalStates.searchOpen = false
            if (root.family) GlobalStates.overviewOpen = false
        }
    }
    function toggle(mon) {
        const toggle = root.family ? GlobalStates.familyVerb("overview", "toggle") : null
        if (toggle) toggle()
        else if (root.shown) root.hide()
        else root.show(mon)
    }
    function stateDump() {
        return {
            open: GlobalStates.searchOpen,
            query: LauncherSearch.query ?? "",
            resultCount: (LauncherSearch.results ?? []).length
        }
    }

    Component.onCompleted: RyokuRuntime.acquire("launcher")
    // While Shima's bar runs, its chassis hosts Spotlight (growing out of the Island) on the same searchOpen.
    Loader {
        active: !RyokuRuntime.barActive && !root.family && Iris.Config.ready && Iris.Directories.ready
        sourceComponent: SpotlightVariant.StandaloneSurface {
            open: GlobalStates.searchOpen
            screenName: root.screenName
        }
    }
    // The complete subshell registers upstream's `clipboard` command itself.
    IpcHandler {
        enabled: !root.family
        target: "clipboard"
        function open(): void {
            LauncherSearch.ensurePrefix(Iris.Config.options?.search?.prefix?.clipboard ?? ";")
            IrisState.spotlightQuery = LauncherSearch.query
            root.show("")
        }
        function close(): void { root.hide() }
        function toggle(): void { root.shown ? root.hide() : open() }
    }
    // Ryoku drops a part 15 s after its route closes: only what this part draws itself goes with it. The family or the
    // bar may have opened its own search since (Super+V, the Start button).
    Component.onDestruction: {
        if (!root.family && !RyokuRuntime.barActive) GlobalStates.searchOpen = false
        RyokuRuntime.release("launcher")
    }
}
