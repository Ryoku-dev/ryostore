// Shima is based on iNiR by snowarch and iNiR contributors, GPL-3.0-only.
// Ryoku adapter: iNiR's iRiS authentication prompt (modules/iris/polkit) as
// Ryoku's polkit component. It only presents the Polkit service's prompt. The
// complete subshell's panel set carries the same prompt, so this one stands
// down whenever that panel set would show it.
import QtQuick
import Quickshell
import inir
import inir.modules.common
import inir.modules.iris.polkit

Scope {
    id: root

    readonly property bool panelSetShows: RyokuRuntime.fullActive || (RyokuRuntime.barActive && Config.ready
        && Directories.ready && GlobalStates.deferredPanelsReady
        && (Config.options?.enabledPanels ?? []).includes("irisPolkit")
        && (Config.options?.iris?.modules?.polkit ?? true))

    Component.onCompleted: RyokuRuntime.acquire("polkit")
    Component.onDestruction: RyokuRuntime.release("polkit")

    LazyLoader {
        activeAsync: !root.panelSetShows && Config.ready && GlobalStates.deferredPanelsReady
        component: IrisPolkit {}
    }
}
