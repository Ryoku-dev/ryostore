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

Item {
    id: root

    property var screen
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    readonly property string placement: "right"
    readonly property bool barHosts: RyokuRuntime.barActive && Config.ready

    signal closeRequested()

    width: 0
    height: 0

    function sync() {
        if (root.active && !GlobalStates.controlPanelOpen) GlobalStates.controlPanelOpen = true
        else if (!root.active && GlobalStates.controlPanelOpen) GlobalStates.controlPanelOpen = false
    }
    onActiveChanged: root.sync()
    Connections {
        target: GlobalStates
        function onControlPanelOpenChanged(): void {
            if (root.active && !GlobalStates.controlPanelOpen) root.closeRequested()
        }
    }
    Component.onCompleted: {
        RyokuRuntime.acquire("sidebar")
        Qt.callLater(root.sync)
    }
    Component.onDestruction: {
        if (GlobalStates.controlPanelOpen) GlobalStates.controlPanelOpen = false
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
                standalone: true
            }
        }
    }
}
