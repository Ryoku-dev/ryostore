// Shima is based on iNiR by snowarch and iNiR contributors, GPL-3.0-only.
// Ryoku adapter: iNiR's iRiS Orbit (modules/iris/orbit) as Ryoku's overview (Super+Tab, `ryoku-shell overview`).
// Orbit is every workspace with its windows, where they are, and a search that lights the matching ones; it reads
// windows and workspaces through the item's NiriService seam over Ryoku's window-manager seam (Wm), so it runs on every
// compositor Ryoku supports. While Shima's bar runs with Orbit on, the Island grows into it; otherwise this part shows
// it as a sheet on its own layer of the chosen screen.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.modules.common
import inir.modules.iris.frame
import inir.modules.iris.orbit
import inir.modules.iris.state
import shell.services as Ryoku

Scope {
    id: root

    readonly property bool shown: IrisState.orbitOpen
    // Shima's bar holds a resident Orbit on its chassis while Orbit is on in its settings.
    readonly property bool barHosts: RyokuRuntime.barActive && Config.ready
        && (Config.options?.iris?.orbit?.enable ?? false)

    function show(mon) {
        const name = String(mon ?? "")
        if (name.length > 0) IrisState.openOrbit(name)
        else IrisState.orbitOpen = true
    }
    function hide() { IrisState.orbitOpen = false }
    function toggle(mon) {
        if (root.shown) root.hide()
        else root.show(mon)
    }
    function stateDump() {
        return JSON.stringify({ shown: root.shown, output: IrisState.orbitOutput, query: IrisState.orbitQuery, hosted: !root.barHosts })
    }

    Component.onCompleted: RyokuRuntime.acquire("overview")
    Component.onDestruction: {
        root.hide()
        RyokuRuntime.release("overview")
    }

    LazyLoader {
        activeAsync: !root.barHosts && Config.ready && Directories.ready && GlobalStates.deferredPanelsReady
        component: Variants {
            model: Ryoku.Screens.uniqueByName(Quickshell.screens)

            PanelWindow {
                id: win

                required property var modelData
                readonly property string outputName: String(modelData?.name ?? "")
                readonly property bool here: win.outputName === (IrisState.orbitOutput.length > 0
                    ? IrisState.orbitOutput : String(GlobalStates.focusedScreen?.name ?? ""))

                screen: modelData
                visible: win.here && (IrisState.orbitOpen || (orbit.item?.present ?? false))
                color: "transparent"
                surfaceFormat.opaque: false
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.namespace: "overview"
                WlrLayershell.keyboardFocus: IrisState.orbitOpen && win.here
                    ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }

                // Built on the screen it opens on, released when it has left.
                Loader {
                    id: orbit
                    anchors.fill: parent
                    anchors.margins: IrisFrame.band
                    active: win.here && (IrisState.orbitOpen || (orbit.item?.present ?? false))
                    sourceComponent: IrisOrbit { screen: win.modelData }
                }
            }
        }
    }
}
