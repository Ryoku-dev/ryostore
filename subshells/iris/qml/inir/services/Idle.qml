pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import inir
import inir.modules.common
import shell.services as Ryoku

// Idle bridge for the vendored frame. Ryoku owns the idle policy: the
// ryoku-idle daemon runs the timeouts and the shell process holds the single
// keep-awake inhibitor. The frame only reads and flips that flag through the
// reference's surface (inhibit / toggleInhibit), so no second swayidle ever
// starts beside the desktop's own.
Singleton {
    id: root

    // The reference's signal; nothing here drives it any more, but the frame
    // still connects to keep the surface intact.
    signal resumed()

    readonly property bool inhibit: Ryoku.Flags.keepAwake
    readonly property bool batteryProfileActive: !Ryoku.Battery.onAc

    function toggleInhibit(active = null): void {
        Ryoku.Flags.keepAwake = active !== null ? Boolean(active) : !Ryoku.Flags.keepAwake
    }

    function notifyResumed(): void {
        root.resumed()
    }

    // The rest screen is the item's own surface, so its idle timer is too; Ryoku keeps lock, screen off and sleep.
    readonly property int restTimeout: Config.options?.idle?.restTimeout ?? 120

    function showRest(): void {
        if (!GlobalStates.screenLocked && !GlobalStates.sessionOpen)
            GlobalStates.restOpen = true
    }
    function hideRest(): void {
        GlobalStates.restOpen = false
    }

    IdleMonitor {
        enabled: root.restTimeout > 0 && !root.inhibit
        timeout: Math.max(1, root.restTimeout)
        onIsIdleChanged: isIdle ? root.showRest() : root.hideRest()
    }

    IpcHandler {
        target: "rest"
        function show(): void { root.showRest() }
        function hide(): void { root.hideRest() }
        function toggle(): void { if (GlobalStates.restOpen) root.hideRest(); else root.showRest() }
        function status(): string { return GlobalStates.restOpen ? "shown" : "hidden" }
    }
}
