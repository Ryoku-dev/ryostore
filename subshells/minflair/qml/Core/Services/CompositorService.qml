// Ryoku adapter for minflair's CompositorService: workspaces, fullscreen and
// launching through the Wm facade on every compositor. Upstream's per-compositor
// backends and niri settings are not adopted; the compositor's look is Ryoku's.
pragma Singleton

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons as RyokuUi

Item {
    id: root

    // "Hyprland" to the maker's files: numbered workspaces and a focus grab.
    readonly property bool isHyprland: RyokuUi.Wm.workspaceModel === "fixed" && RyokuUi.Wm.caps.focusGrab === true
    readonly property bool isNiri: false
    readonly property real shellAnimationSpeed: HyprlandService.enableAnimations ? HyprlandService.animationSpeedFactor : 0
    readonly property bool shellAnimationsEnabled: shellAnimationSpeed > 0
    readonly property bool shellShadow: HyprlandService.hyprShadow
    readonly property bool shadowsActive: shellShadow && !DisplayProfileService.gameModeActive && SystemInfoService.powerProfile !== "power-saver"
    readonly property int shellShadowRange: HyprlandService.hyprShadowRange
    readonly property int shellShadowSpread: HyprlandService.hyprShadowRenderPower

    // Numbered model: a workspace's number is its id. Otherwise each output has
    // its own list, addressed by the compositor's id and shown by position.
    readonly property bool numbered: RyokuUi.Wm.workspaceModel === "fixed"

    function number(ws) {
        return parseInt(ws.name, 10) || parseInt(ws.id, 10) || 0;
    }

    function workspacesForOutput(output) {
        const all = RyokuUi.Wm.workspaces.filter((ws) => ws && !ws.special);
        if (numbered)
            return all.map((ws) => ({ "id": number(ws), "position": number(ws), "hasWindows": ws.occupied === true })).filter((ws) => ws.id > 0);

        return all.filter((ws) => ws.output === output).sort((a, b) => a.index - b.index).map((ws) => ({ "id": ws.id, "position": ws.index, "hasWindows": ws.occupied === true }));
    }

    function activeWorkspaceForOutput(output) {
        const ws = RyokuUi.Wm.workspaces.find((w) => w && !w.special && w.active && w.output === output);
        if (numbered)
            return ws ? number(ws) : 1;

        return ws ? ws.id : null;
    }

    function workspaceHasFullscreenForOutput(output) {
        return RyokuUi.Wm.outputHasFullscreen(output);
    }

    function focusWorkspace(id) {
        RyokuUi.Wm.focusWorkspace(String(id));
    }

    function launchShell(command) {
        if (command)
            Quickshell.execDetached(["sh", "-c", command]);
    }
}
