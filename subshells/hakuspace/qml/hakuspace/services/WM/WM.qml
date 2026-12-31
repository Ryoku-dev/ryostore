pragma Singleton
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons as RyokuUi
import "../"

// Ryoku adapter for upstream services/WM/WM.qml. Upstream picks a Hyprland, niri,
// Mango or ext-workspace backend from environment variables and talks to each
// compositor itself. Here Ryoku's Wm facade is the only source: its workspace and
// window models and its actions behave the same on every compositor Ryoku
// supports, and capabilities come from Wm.caps. The public model (`workspaces`
// rows, `caps`, `activate`, `secondary`, `cycle`, `workspacesFor`) is upstream's.
Item {
    id: root

    readonly property bool supported: RyokuUi.Wm.ready && RyokuUi.Wm.caps.workspaces === true
    // Behaviour never branches on the compositor; this names the facade.
    readonly property string backendName: supported ? "ryoku" : "none"
    readonly property bool labwcSession: false
    // The compositor's own name, for rows that only one of them has.
    readonly property string compositor: String(RyokuUi.Wm.provider || "").toLowerCase()
    readonly property bool supportsIdle: false
    // Compositor animations and outputs are Ryoku Settings' own.
    readonly property bool supportsAnimationControl: false
    readonly property bool supportsDynamicDisplay: false
    // A provider that reports outputs filters workspaces per monitor, as niri did upstream.
    readonly property bool outputsReported: RyokuUi.Wm.workspaces.some(function(ws) { return String(ws.output || "").length > 0 })
    readonly property var caps: ({ occupied: true, windowCount: true, urgent: true, perOutput: root.outputsReported,
        special: RyokuUi.Wm.caps.specialWorkspace === true, secondary: RyokuUi.Wm.caps.specialWorkspace === true })

    // Settings consume session capabilities instead of repeating compositor rules.
    readonly property var uiCaps: ({
        screenshotDirectory: true,
        nativeScreenshot: false,
        workspaceSettings: supported,
        compositorAnimationSettings: false,
        currentWmConfig: backendName,
        windowNavigator: RyokuUi.Wm.caps.workspaces === true,
        dockbar: !ChromeLayout.taskbarMode,
        wallpaperRotation: AppState.wallpaperRotationActive
    })
    // Ryoku's provider names itself for display only.
    readonly property string displayName: RyokuUi.Wm.provider
        ? RyokuUi.Wm.provider.charAt(0).toUpperCase() + RyokuUi.Wm.provider.slice(1) : "Wayland"

    readonly property var focused: RyokuUi.Wm.focusedWindow
    readonly property string activeWindowClass: focused ? String(focused.appId || "") : ""
    readonly property string activeWindowTitle: focused ? String(focused.title || "") : ""

    // Upstream's row shape: key, label, name, output, active, focused, occupied,
    // windows, focusedTitle, urgent, special. Specials sort after normal ones.
    readonly property var workspaces: {
        var list = RyokuUi.Wm.workspaces || []
        var focusedOutput = RyokuUi.Wm.focusedOutput
        var rows = []
        for (var i = 0; i < list.length; ++i) {
            var ws = list[i]
            var id = String(ws.id !== undefined && ws.id !== "" ? ws.id : ws.name)
            var name = String(ws.name || id)
            var label = ws.special && name.startsWith("special:") ? name.substring(8) : name
            var active = ws.active === true
            rows.push({
                key: id,
                label: label,
                name: name,
                index: ws.index !== undefined ? ws.index : i,
                output: String(ws.output || ""),
                active: active,
                focused: active && (!root.outputsReported || String(ws.output || "") === focusedOutput),
                occupied: ws.occupied === true,
                windows: Number(ws.windows) || 0,
                focusedTitle: active && root.focused && String(root.focused.workspace || "") === id ? String(root.focused.title || "") : "",
                urgent: ws.urgent === true,
                special: ws.special === true
            })
        }
        rows.sort(function(a, b) {
            if (a.special !== b.special) return a.special ? 1 : -1
            return a.index - b.index
        })
        return rows
    }

    // Requests a session exit through Ryoku; returns true when it was asked.
    function quitSession() {
        return RyokuSession.power("logout")
    }

    function find(key) {
        return root.workspaces.find(function(ws) { return ws.key === key }) || null
    }

    // Delegates workspace activation to Ryoku's Wm facade.
    function activate(key) {
        var ws = root.find(key)
        if (!ws) return
        if (ws.special) RyokuUi.Wm.toggleSpecialWorkspace(ws.label)
        else RyokuUi.Wm.focusWorkspace(ws.key)
    }

    // Secondary action: toggle a special workspace where the compositor has them.
    function secondary(key) {
        var ws = root.find(key)
        if (ws && ws.special && caps.secondary) RyokuUi.Wm.toggleSpecialWorkspace(ws.label)
    }

    // Cycles workspace focus forward or backward by step on the specified monitor output.
    function cycle(step, outputName) {
        if (!supported) return;
        var wsList = workspacesFor(outputName);
        if (wsList.length === 0) return;

        var currentIdx = -1;
        for (var i = 0; i < wsList.length; i++) {
            if (wsList[i].focused || wsList[i].active) {
                currentIdx = i;
                if (wsList[i].focused) break;
            }
        }
        if (currentIdx === -1) currentIdx = 0;

        var nextIdx = currentIdx + step;
        if (nextIdx < 0) nextIdx = 0;
        if (nextIdx >= wsList.length) nextIdx = wsList.length - 1;

        activate(wsList[nextIdx].key);
    }

    // Workspaces of one output where the provider reports outputs, else all of them.
    function workspacesFor(outputName) {
        if (!supported) return [];
        if (!root.outputsReported || !outputName) return workspaces;
        return workspaces.filter(function(w) { return w.output === outputName || (w.special && !w.output) });
    }
}
