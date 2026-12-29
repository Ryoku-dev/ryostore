// Shima is based on iNiR by snowarch and iNiR contributors, GPL-3.0-only.
// Ryoku adapter: iNiR's iRiS Control Center (modules/iris/control: tiles, sliders, devices, media and its editable
// grid) as Ryoku's control menu (Super+Escape, route `sidebar-left`). It follows `active` and reports back when the
// panel is closed from inside. While Shima's bar runs, its Island owns the Control Center (it opens from the Island);
// otherwise this part shows it on its own layer of the screen Ryoku hands it.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.modules.common
import inir.modules.iris.control
import inir.modules.iris.state

Item {
    id: root

    property var screen
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    readonly property string placement: "right"
    readonly property bool barHosts: RyokuRuntime.fullActive || (RyokuRuntime.barActive && Config.ready)

    signal closeRequested()
    property bool toggled: false

    width: 0
    height: 0

    function sync() {
        // Where a family or the bar draws the panel, each press is a toggle and Ryoku keeps no open state: its
        // click-away surface would lie over the panel and close it at the first click.
        const family = RyokuRuntime.fullActive ? GlobalStates.familyVerb("controlPanel", "toggle") : null
        const toggle = family ?? (root.barHosts ? () => GlobalStates.controlPanelOpen = !GlobalStates.controlPanelOpen : null)
        if (toggle) {
            if (root.active) {
                // Once an opening: a part loaded for this press can be asked twice, and two toggles close it again.
                if (!root.toggled) toggle()
                // Later: closing inside the change that set `active` leaves Ryoku thinking the route still open.
                Qt.callLater(root.closeRequested)
            }
            root.toggled = root.active
            return
        }
        if (root.active && !GlobalStates.controlPanelOpen) {
            // With no Island the panel opens as it does from upstream's Stage: apart from the Island, on its own.
            IrisState.morphOwner = "stage"
            GlobalStates.controlPanelOpen = true
        }
        else if (!root.active && GlobalStates.controlPanelOpen) GlobalStates.controlPanelOpen = false
    }
    // One run for the first load, where the change and the completion both ask: two toggles closed it again.
    onActiveChanged: Qt.callLater(root.sync)
    Connections {
        target: GlobalStates
        function onControlPanelOpenChanged(): void {
            if (root.active && !GlobalStates.controlPanelOpen) Qt.callLater(root.closeRequested)
        }
    }
    Component.onCompleted: {
        RyokuRuntime.acquire("sidebar")
        Qt.callLater(root.sync)
    }
    Component.onDestruction: {
        // Ryoku drops this part some seconds after its route closes: only its own window's panel goes with it.
        if (!root.barHosts && GlobalStates.controlPanelOpen) GlobalStates.controlPanelOpen = false
        RyokuRuntime.release("sidebar")
    }

    LazyLoader {
        activeAsync: !root.barHosts && Config.ready && Directories.ready && GlobalStates.deferredPanelsReady
            && (GlobalStates.controlPanelOpen || root.active)
        component: PanelWindow {
            id: win
            screen: root.screen ?? GlobalStates.focusedScreen
            visible: GlobalStates.controlPanelOpen || (center.present ?? false)
            color: "transparent"
            surfaceFormat.opaque: false
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "sidebar"
            WlrLayershell.keyboardFocus: GlobalStates.controlPanelOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            IrisControlCenter {
                id: center
                anchors.fill: parent
                screenData: win.screen
            }
        }
    }
}
