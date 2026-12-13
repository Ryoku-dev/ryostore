pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import "../../"

// Serpantinum's compositor abstraction, answered by Ryoku's Wm instead of
// upstream's per-compositor event streams and CLIs (NiriState, MangoState,
// SwayState, UmbrielState, KeyboardLayout, CurrentFocus). The daemon owns the
// compositor connection, so every member here reads Wm's live frames and
// every action rides Wm's neutral verbs; nothing spawns a compositor tool.
// Workspace slots are zero-based like upstream: Hyprland numbers globally by
// workspace id, the other providers by their one-based rank on the output.
Item {
    id: root

    readonly property string name: Wm.provider !== "" ? Wm.provider : "unknown"

    readonly property int interactiveKeyboardFocus: name === "mango" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand
    readonly property bool requiresBottomExclusionLayer: name === "mango"
    readonly property bool supportsPerMonitorWorkspaceNumbering: name === "hyprland"
    readonly property bool hasOverviewBackdrop: Wm.caps.overviewBackdrop === true

    property int workspacesRevision: 0

    // Ryoku additions for the excluded KeyboardLayout and CurrentFocus
    // singletons: layout is upstream's two-letter code, full the provider's
    // layout name.
    readonly property string keyboardLayoutFull: Wm.keyboardLayout
    readonly property string keyboardLayout: keyboardLayoutFull !== "" ? keyboardLayoutFull.substring(0, 2).toUpperCase() : "US"
    readonly property bool keyboardLayoutReady: Wm.ready && Wm.keyboardLayout !== ""
    readonly property string focusedOutput: Wm.focusedOutput
    readonly property var focusedWindow: Wm.focusedWindow

    Connections {
        target: Wm
        function onWorkspacesChanged() { root.workspacesRevision++; }
        function onFocusedOutputChanged() { root.workspacesRevision++; }
        function onOutputsChanged() { root.workspacesRevision++; }
    }

    // Wm is always live; upstream's stream subscriptions have nothing to start.
    function subscribe() {}
    function unsubscribe() {}

    function _screensList() {
        let out = [];
        try {
            let screens = Quickshell.screens;
            if (!screens) return out;
            let len = screens.length !== undefined ? screens.length : (screens.count !== undefined ? screens.count : 0);
            for (let i = 0; i < len; i++) {
                let s = screens[i] !== undefined ? screens[i] : (typeof screens.get === "function" ? screens.get(i) : null);
                if (s) out.push(s);
            }
        } catch (e) {}
        return out;
    }

    function _sanitizeName(screenName) {
        return String(screenName || "").trim().replace(/[^a-zA-Z0-9_-]/g, "_");
    }

    function screenByName(screenName) {
        if (screenName === undefined || screenName === null) return null;
        let raw = String(screenName).trim();
        if (raw === "") return null;
        let safeRaw = _sanitizeName(raw);
        let screens = _screensList();

        for (let i = 0; i < screens.length; i++) {
            let s = screens[i];
            if (!s || !s.name) continue;
            let nm = String(s.name).trim();
            let safeNm = _sanitizeName(nm);
            if (nm === raw || safeNm === raw || safeNm === safeRaw) return s;
        }

        let rawLower = raw.toLowerCase();
        let safeLower = safeRaw.toLowerCase();
        for (let i = 0; i < screens.length; i++) {
            let s = screens[i];
            if (!s || !s.name) continue;
            let nmLower = String(s.name).trim().toLowerCase();
            let safeNmLower = _sanitizeName(nmLower).toLowerCase();
            if (nmLower === rawLower || safeNmLower === rawLower || safeNmLower === safeLower) return s;
        }

        return null;
    }

    function focusedScreen() {
        if (Wm.focusedOutput !== "") {
            let s = screenByName(Wm.focusedOutput);
            if (s) return s;
        }
        try {
            if (Quickshell.cursorScreen) return Quickshell.cursorScreen;
        } catch (e) {}
        try {
            if (Quickshell.primaryScreen) return Quickshell.primaryScreen;
        } catch (e) {}
        let screens = _screensList();
        return screens.length > 0 ? screens[0] : null;
    }

    function resolveTargetScreen(preferred) {
        if (preferred === undefined || preferred === null || preferred === "") {
            return focusedScreen();
        }

        let screens = _screensList();

        if (typeof preferred === "object") {
            for (let i = 0; i < screens.length; i++) {
                if (screens[i] === preferred) return screens[i];
            }
            if (preferred.name) {
                let byName = screenByName(preferred.name);
                if (byName) return byName;
            }
            return preferred;
        }

        if (typeof preferred === "number") {
            let idx = Math.floor(preferred);
            if (idx >= 0 && idx < screens.length) return screens[idx];
            return focusedScreen();
        }

        if (typeof preferred === "string") {
            let byName = screenByName(preferred);
            if (byName) return byName;
        }

        return focusedScreen();
    }

    function isFullscreenOn(screen) {
        let target = (typeof screen === "object" && screen !== null) ? screen : (typeof screen === "string" ? screenByName(screen) : null);
        let targetName = (target && target.name) ? String(target.name) : (typeof screen === "string" ? String(screen).trim() : "");
        if (targetName === "") targetName = Wm.focusedOutput;
        return targetName !== "" && Wm.outputHasFullscreen(targetName);
    }

    // One-based slot of a workspace, or -1 when it has none.
    function _slotOf(ws) {
        if (!ws || ws.special) return -1;
        if (root.name !== "hyprland" && ws.index !== undefined && Number(ws.index) > 0) return Number(ws.index);
        let n = parseInt(ws.name !== undefined && ws.name !== "" ? ws.name : ws.id);
        return (!isNaN(n) && n > 0) ? n : -1;
    }

    // Hyprland numbers workspaces globally, so its slots ignore the output.
    function _onOutput(ws, outputName) {
        if (root.name === "hyprland" || !outputName) return true;
        return !ws.output || ws.output === outputName;
    }

    function _workspaceAt(outputName, index) {
        let list = Wm.workspaces;
        for (let i = 0; i < list.length; i++) {
            let ws = list[i];
            if (root._onOutput(ws, outputName) && root._slotOf(ws) === index + 1) return ws;
        }
        return null;
    }

    function activeWorkspaceIndexFor(outputName) {
        let list = Wm.workspaces;
        let ws = null;
        if (outputName) {
            for (let i = 0; i < list.length; i++) {
                if (list[i].active && list[i].output === outputName && !list[i].special) {
                    ws = list[i];
                    break;
                }
            }
        }
        if (!ws) ws = Wm.focusedWorkspace;
        let slot = root._slotOf(ws);
        return slot > 0 ? slot - 1 : -1;
    }

    function isWorkspaceOccupied(outputName, index) {
        if (index < 0) return false;
        let ws = root._workspaceAt(outputName, index);
        return ws !== null && (ws.occupied === true || (ws.windows || 0) > 0);
    }

    function workspaceCountFor(outputName, fallbackCount) {
        let base = (fallbackCount !== undefined && fallbackCount !== null && Number(fallbackCount) > 0) ? Math.floor(Number(fallbackCount)) : 8;
        let count = base;
        let act = activeWorkspaceIndexFor(outputName);
        if (act >= count) count = act + 1;
        let list = Wm.workspaces;
        for (let i = 0; i < list.length; i++) {
            let ws = list[i];
            if (!root._onOutput(ws, outputName)) continue;
            if (root.name === "hyprland" && outputName && ws.output && ws.output !== outputName) continue;
            let slot = root._slotOf(ws);
            if (slot <= count) continue;
            // Hyprland lists empty workspaces it keeps alive; only occupied
            // ones widen the row, as upstream does.
            if (root.name === "hyprland" && !(ws.occupied === true || (ws.windows || 0) > 0)) continue;
            count = slot;
        }
        return Math.max(2, count);
    }

    function focusWorkspace(outputName, index) {
        let slot = Math.floor(Number(index)) + 1;
        if (isNaN(slot) || slot < 1) return;
        let ws = root._workspaceAt(outputName, slot - 1);
        Wm.focusWorkspace(ws ? String(ws.id) : String(slot));
    }

    function stepWorkspace(outputName, delta, count) {
        if (!delta) return;
        let step = delta > 0 ? 1 : -1;
        if (root.name === "niri") {
            Wm.cycleWorkspace(step);
            return;
        }
        let total = (count !== undefined && count !== null && Number(count) > 0) ? Math.floor(Number(count)) : workspaceCountFor(outputName, 8);
        if (total <= 1) return;
        let cur = activeWorkspaceIndexFor(outputName);
        let nextIndex = cur < 0 ? (step > 0 ? 0 : (total - 1)) : ((cur + step + total) % total);
        if (nextIndex !== cur) focusWorkspace(outputName, nextIndex);
    }

    function setDpms(enabled) {
        let outs = Wm.outputs;
        for (let i = 0; i < outs.length; i++) {
            if (outs[i] && outs[i].name) Wm.setOutputPower(outs[i].name, Boolean(enabled));
        }
    }

    function switchKeyboardLayout() {
        Wm.cycleKeyboardLayout();
    }
}
