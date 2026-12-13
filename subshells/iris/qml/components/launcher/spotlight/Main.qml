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
    readonly property bool shown: GlobalStates.searchOpen

    function show(mon) {
        root.screenName = String(mon ?? "")
        GlobalStates.searchOpen = true
    }
    function hide() {
        GlobalStates.searchOpen = false
    }
    function toggle(mon) {
        root.shown ? root.hide() : root.show(mon)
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
        active: !RyokuRuntime.barActive && Iris.Config.ready && Iris.Directories.ready
        sourceComponent: SpotlightVariant.StandaloneSurface {
            open: GlobalStates.searchOpen
            screenName: root.screenName
        }
    }
    IpcHandler {
        target: "clipboard"
        function open(): void {
            LauncherSearch.ensurePrefix(Iris.Config.options?.search?.prefix?.clipboard ?? ";")
            IrisState.spotlightQuery = LauncherSearch.query
            root.show("")
        }
        function close(): void { root.hide() }
        function toggle(): void { root.shown ? root.hide() : open() }
    }
    Component.onDestruction: {
        GlobalStates.searchOpen = false
        RyokuRuntime.release("launcher")
    }
}
