pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// Upstream's per-compositor backend, which WM instantiated. WM now reads Ryoku's
// Wm facade itself, so this is a thin view of WM kept for direct readers
// (SessionScreen reads NiriBackend.focusedMonitor). It is a singleton so those
// reads resolve; nothing instantiates it.
Singleton {
    id: root

    readonly property var windowList: WM.windowList
    readonly property var workspaces: WM.workspaces
    readonly property var workspaceById: WM.workspaceById
    readonly property var activeWorkspace: WM.activeWorkspace
    readonly property var monitors: WM.monitors
    readonly property var focusedMonitor: WM.focusedMonitor

    function switchWorkspaceRelative(direction) { WM.switchWorkspaceRelative(direction); }
    // WM.windowList entries are already normalized.
    function normalizeWindow(w) { return w; }
    function focusWindow(id) { WM.focusWindow(id); }
    function closeWindow(id) { WM.closeWindow(id); }
    function switchWorkspace(id) { WM.switchWorkspace(id); }
    function moveWindowToWorkspace(id, wsId) { WM.moveWindowToWorkspace(id, wsId); }
    function monitorFor(screen) { return WM.monitorFor(screen); }
    function activeWorkspaceForMonitor(monitorName) { return WM.activeWorkspaceForMonitor(monitorName); }
    function biggestWindowForWorkspace(wsId) { return WM.biggestWindowForWorkspace(wsId); }
    function fullscreenOnMonitor(monitorName) { return WM.fullscreenOnMonitor(monitorName); }
    function monitorGeometry(screen) { return WM.monitorGeometry(screen); }
    // Upstream re-runs its compositor queries here; WM is live, so nothing to do.
    function updateAll() {}
}
