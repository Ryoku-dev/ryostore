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
import inir.services
import shell.services as Ryoku

Scope {
    id: root

    // Shima's bar holds a resident Orbit on its chassis while Orbit is on in its settings.
    readonly property bool barHosts: !root.family && (RyokuRuntime.fullActive || RyokuRuntime.barActive) && Config.ready
        && (Config.options?.iris?.orbit?.enable ?? false)
    // Under the complete subshell another family shows its own task view, or its overview where it has none.
    // iRiS's own is Orbit, which is what this part draws.
    readonly property bool family: RyokuRuntime.fullActive && Plugins.active !== "iris"
    // NiHiL and ANSi show the windows in the compositor's own overview. Hyprland has none, so Orbit's sheet stands in.
    readonly property bool standsIn: root.family && (Plugins.active === "nihil" || Plugins.active === "ansi")
        && !CompositorService.niriNative && !CompositorService.isUmbriel
    property bool handing: false
    readonly property bool shown: IrisState.orbitOpen || root.handing

    function familyToggle() {
        const verb = GlobalStates.familyVerb("taskview", "toggle") ?? GlobalStates.familyVerb("overview", "toggle")
        if (verb) verb()
        else GlobalStates.toggleOverview("")
    }
    // The family closes its own view (Escape, a click), which Ryoku's open flag never hears of, so the next press
    // would only close. Showing and leaving at once lowers the flag, so every press reaches show().
    function handBack() {
        root.handing = true
        root.handing = false
    }

    function show(mon) {
        if (root.family) {
            root.familyToggle()
            Qt.callLater(root.handBack)
            return
        }
        const name = String(mon ?? "")
        if (name.length > 0) IrisState.openOrbit(name)
        else IrisState.orbitOpen = true
    }
    // With the flag lowered, Ryoku only hides a family before the first show, where a toggle would open it.
    function hide() { if (!root.family || root.standsIn) IrisState.orbitOpen = false }
    function toggle(mon) {
        if (root.family) root.familyToggle()
        else if (root.shown) root.hide()
        else root.show(mon)
    }
    function stateDump() {
        return JSON.stringify({ shown: root.shown, output: IrisState.orbitOutput, query: IrisState.orbitQuery, hosted: !root.barHosts })
    }

    Connections {
        target: GlobalStates
        enabled: root.standsIn
        function onOverviewOpenChanged(): void {
            if (GlobalStates.overviewOpen) IrisState.openOrbit(GlobalStates.overviewPresentationOutput)
            else IrisState.orbitOpen = false
        }
    }
    Connections {
        target: IrisState
        enabled: root.standsIn
        function onOrbitOpenChanged(): void { if (!IrisState.orbitOpen) GlobalStates.closeOverview() }
    }

    Component.onCompleted: RyokuRuntime.acquire("overview")
    Component.onDestruction: {
        if (!root.barHosts) IrisState.orbitOpen = false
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

                Connections {
                    target: orbit.item
                    ignoreUnknownSignals: true
                    function onPresentChanged(): void { orbit.held = orbit.item?.present ?? false }
                }

                // Escape is the chassis's to hear, and this sheet stands without one.
                Shortcut {
                    sequence: "Escape"
                    enabled: win.here && IrisState.orbitOpen
                    onActivated: orbit.item?.escapeKey()
                }
                // Built on the screen it opens on, released when it has left.
                Loader {
                    id: orbit
                    anchors.fill: parent
                    anchors.margins: IrisFrame.band
                    // Held past the close until it has left; a binding on its own item would loop.
                    property bool held: false
                    active: win.here && (IrisState.orbitOpen || orbit.held)
                    onLoaded: orbit.held = orbit.item?.present ?? false
                    sourceComponent: IrisOrbit { screen: win.modelData }
                }
            }
        }
    }
}
