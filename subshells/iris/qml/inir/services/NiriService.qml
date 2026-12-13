pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons

// The window, workspace and output model the family reads, in the shapes the reference's compositor service
// publishes (numeric ids, `workspace_id`, `layout.pos_in_scrolling_layout`, `focus_timestamp`, outputs keyed by
// name with a `logical` rectangle). Every fact comes from Ryoku's window-manager seam (Wm, through the
// CompositorService adapter) and every action rides Wm's neutral actions, so the same API serves any compositor
// Ryoku runs. What the running compositor cannot do is reported by the flags below (Wm.caps), never dropped:
// a call it cannot honour returns false.
Singleton {
    id: root

    // The family keeps window and workspace ids in `int` properties. Wm ids are opaque strings: a decimal one
    // (niri) keeps its number, any other (a Hyprland address) gets a stable number from 2^30 up for the session.
    // The maps are plain objects filled in place, so a binding that meets a new id never rebinds the others.
    readonly property var _toInt: ({ next: 1073741824 })
    readonly property var _toWm: ({})
    function _intId(kind: string, key: var): int {
        const text = String(key ?? "")
        if (text.length === 0) return -1
        const slot = kind + ":" + text
        const known = root._toInt[slot]
        if (known !== undefined) return known
        const id = /^\d{1,9}$/.test(text) ? Number(text) : root._toInt.next++
        root._toInt[slot] = id
        root._toWm[kind + "#" + id] = text
        return id
    }
    function _wmId(kind: string, id: var): string {
        const back = root._toWm[kind + "#" + Number(id)]
        return back !== undefined ? back : String(id)
    }
    // Wm's own id for a window or workspace of this model, and back: for surfaces that also hold seam rows.
    function nativeWindowId(windowId: int): string { return root._wmId("w", windowId) }
    function nativeWorkspaceId(workspaceId: int): string { return root._wmId("s", workspaceId) }
    function windowIdOf(nativeId: var): int { return root._intId("w", nativeId) }
    function workspaceIdOf(nativeId: var): int { return root._intId("s", nativeId) }

    // ---- what the compositor can do (Wm.caps) ----
    readonly property bool actionReady: Wm.ready
    readonly property bool overviewAvailable: Wm.caps.nativeOverview === true
    readonly property bool workspacesAvailable: Wm.caps.workspaces === true
    readonly property bool floatAvailable: Wm.caps.windowFloat === true
    readonly property bool keyboardLayoutSwitchAvailable: Wm.caps.keyboardLayoutSwitch === true
    readonly property bool outputPowerAvailable: Wm.caps.outputPower === true
    readonly property bool sessionExitAvailable: Wm.caps.sessionExit === true
    // Screencasts: Ryoku's seam publishes none and cannot stop one (stopCast answers false).
    readonly property var casts: []
    readonly property bool castsAvailable: false
    // The daemon's doctor owns compositor config health, so the model reports loaded.
    readonly property bool configLoaded: Wm.ready
    readonly property bool configLoadFailed: false
    readonly property string configError: ""
    signal configLoadFinished(bool ok, string error)
    onConfigLoadedChanged: if (root.configLoaded) root.configLoadFinished(true, "")

    // ---- outputs ----
    // { name: { name, make, model, logical: { x, y, width, height, scale, transform }, modes, current_mode } }.
    // Modes come from the full output read CompositorConfig keeps (refresh in mHz, as niri gives it).
    readonly property var outputs: {
        const out = {}
        const full = CompositorConfig.outputs
        for (const o of Wm.outputs) {
            const read = full.find(entry => entry.name === o.name)
            const modes = Array.from(read?.resolutions ?? []).reduce((all, res) =>
                all.concat(Array.from(res.rates ?? []).map(rate => ({ width: res.width, height: res.height,
                    refresh_rate: Math.round(Number(rate.rate) * 1000), is_preferred: rate.preferred === true }))), [])
            const current = read ? modes.findIndex(mode => `${mode.width}x${mode.height}` === read.current_resolution
                && Math.abs(mode.refresh_rate - Math.round(Number(read.current_rate) * 1000)) < 2) : -1
            out[o.name] = {
                name: o.name,
                make: o.make ?? "",
                model: o.model ?? "",
                logical: { x: o.x || 0, y: o.y || 0, width: o.width || 0, height: o.height || 0, scale: o.scale || 1,
                    transform: ["Normal", "90", "180", "270", "Flipped", "Flipped90", "Flipped180", "Flipped270"][o.transform ?? 0] ?? "Normal" },
                modes: modes,
                current_mode: current >= 0 ? current : null
            }
        }
        return out
    }
    readonly property var displayScales: {
        const scales = {}
        for (const name of Object.keys(root.outputs)) scales[name] = root.outputs[name].logical.scale
        return scales
    }
    readonly property string currentOutput: Wm.focusedOutput
    Component.onCompleted: CompositorConfig.askOutputs()

    // ---- workspaces ----
    readonly property var allWorkspaces: {
        const byOutput = {}
        const list = []
        for (const w of Wm.workspaces) {
            if (w.special) continue
            const rank = (byOutput[w.output] = (byOutput[w.output] ?? 0) + 1)
            const activeWindow = (CompositorService.allWorkspaces.find(entry => entry.id === w.id)?.active_window_id) ?? ""
            list.push({
                id: root._intId("s", w.id),
                idx: Number(w.index) > 0 ? Number(w.index) : (/^\d+$/.test(String(w.name)) ? Number(w.name) : rank),
                name: w.name ?? null,
                output: w.output || "",
                is_active: w.active === true,
                is_focused: w.active === true && (w.output || "") === Wm.focusedOutput,
                is_urgent: w.urgent === true,
                is_occupied: w.occupied === true,
                active_window_id: String(activeWindow).length > 0 ? root._intId("w", activeWindow) : null,
                canActivate: w.canActivate !== false
            })
        }
        return list
    }
    readonly property var workspaces: {
        const map = {}
        for (const w of root.allWorkspaces) map[w.id] = w
        return map
    }
    readonly property int focusedWorkspaceIndex: root.allWorkspaces.findIndex(w => w.is_focused)
    readonly property string focusedWorkspaceId: {
        const w = root.allWorkspaces[root.focusedWorkspaceIndex]
        return w ? String(w.id) : ""
    }
    readonly property var currentOutputWorkspaces: root.currentOutput.length > 0
        ? root.allWorkspaces.filter(w => w.output === root.currentOutput) : root.allWorkspaces

    signal windowUrgentChanged
    signal windowOrderChanged
    signal windowFocusRequested

    // ---- windows ----
    // Focus order as time: the seam's focus history where the compositor keeps one, else when this shell saw each
    // window take focus. Either way the newest focus has the largest stamp.
    property var _seen: ({})
    readonly property double _started: Date.now()
    Connections {
        target: Wm
        function onFocusedWindowChanged(): void {
            const id = String(Wm.focusedWindow?.id ?? "")
            if (id.length > 0) root._seen[id] = Date.now()
        }
        function onWindowsChanged(): void { root.windowOrderChanged() }
    }
    function _stamp(w: var): double {
        const seen = root._seen[String(w.id)]
        if (seen !== undefined) return seen
        return typeof w.focusOrder === "number" && w.focusOrder >= 0 ? root._started - 1000 * (w.focusOrder + 1) : 0
    }

    // Columns and rows read from window geometry where the compositor reports it: tiled windows sharing a left edge
    // are one column, numbered from 1 left to right, their tiles from 1 top to bottom.
    function _columns(list: var): var {
        const pos = {}
        if (Wm.caps.windowGeometry !== true) return pos
        const byWs = {}
        for (const w of list) if (!w.is_floating && w.width > 0) (byWs[w.workspace_id] = byWs[w.workspace_id] ?? []).push(w)
        for (const ws of Object.keys(byWs)) {
            const xs = [...new Set(byWs[ws].map(w => Math.round(w.x)))].sort((a, b) => a - b)
            for (const x of xs) {
                const column = byWs[ws].filter(w => Math.round(w.x) === x).sort((a, b) => a.y - b.y)
                column.forEach((w, row) => pos[w.id] = [xs.indexOf(x) + 1, row + 1])
            }
        }
        return pos
    }

    readonly property var windows: {
        const list = CompositorService.windows
        const pos = root._columns(list)
        return list.map(w => {
            const ws = Wm.workspaceById(w.workspace_id)
            const at = pos[w.id] ?? null
            const ms = root._stamp(w)
            return {
                id: root._intId("w", w.id),
                nativeWindowId: w.id,
                title: w.title,
                app_id: w.app_id,
                pid: null,
                workspace_id: root._intId("s", w.workspace_id),
                is_focused: w.is_active === true,
                is_floating: w.is_floating === true,
                is_urgent: w.is_urgent === true,
                is_minimized: w.is_minimized === true,
                is_visible: w.is_visible === true,
                scratchpad: ws?.special === true ? String(ws.name ?? "") : "",
                layout: {
                    pos_in_scrolling_layout: at,
                    tile_size: [w.width, w.height],
                    window_size: [w.width, w.height],
                    tile_pos_in_workspace_view: at ? [w.x, w.y] : null,
                    window_offset_in_tile: [0, 0]
                },
                focus_timestamp: { secs: Math.floor(ms / 1000), nanos: Math.round(ms % 1000) * 1000000 },
                toplevel: w.toplevel
            }
        })
    }
    readonly property var liveWindows: root.windows
    readonly property var mruWindowIds: root.windows.slice()
        .sort((a, b) => (b.focus_timestamp.secs * 1e9 + b.focus_timestamp.nanos) - (a.focus_timestamp.secs * 1e9 + a.focus_timestamp.nanos))
        .map(w => w.id)
    readonly property var activeWindow: root.windows.find(w => w.is_focused) ?? null

    // ---- overview ----
    readonly property bool inOverview: Wm.overviewOpen

    // ---- keyboard ----
    readonly property var keyboardLayoutNames: CompositorService.keyboardLayoutNames
    readonly property int currentKeyboardLayoutIndex: CompositorService.currentKeyboardLayoutIndex
    readonly property bool hasMultipleKeyboardLayouts: root.keyboardLayoutNames.length > 1

    // ---- scratchpad: the compositor's scratch workspace (Wm window.hide / special workspaces) ----
    readonly property bool scratchpadAvailable: Wm.caps.specialWorkspace === true
    readonly property var scratchpadWindows: root.windows.filter(w => w.scratchpad.length > 0)
    readonly property bool scratchpadShown: root.scratchpadWindows.some(w => w.is_visible)

    // ---- actions ----
    // The reference's IPC requests, read and carried out through Wm. Answers false for one the running compositor
    // cannot do or this seam does not carry.
    function send(request: var): bool {
        const action = request?.Action ?? {}
        const name = Object.keys(action)[0] ?? ""
        const args = action[name] ?? {}
        const ref = args.reference ?? {}
        switch (name) {
        case "ToggleOverview": return root.toggleOverview()
        case "FocusWorkspace": return ref.Id !== undefined ? root.switchToWorkspaceById(ref.Id) : root.switchToWorkspace(Number(ref.Index ?? 1))
        case "FocusWorkspaceUp": return root.focusWorkspaceUp()
        case "FocusWorkspaceDown": return root.focusWorkspaceDown()
        case "FocusWindow": return root.focusWindow(args.id)
        case "CloseWindow": return root.closeWindow(args.id ?? root.activeWindow?.id ?? -1)
        case "MoveWindowToWorkspace":
            return ref.Id !== undefined ? root.moveWindowToWorkspaceById(args.window_id ?? root.activeWindow?.id ?? -1, ref.Id, args.focus)
                : root.moveWindowToWorkspace(args.window_id ?? root.activeWindow?.id ?? -1, Number(ref.Index ?? 1), args.focus)
        case "ToggleWindowFloating": return root.toggleWindowFloating(args.id ?? root.activeWindow?.id ?? -1)
        case "MaximizeColumn": return root.maximizeColumn()
        case "SwitchLayout": return args.layout === "Prev" ? root.switchLayoutPrevious() : root.switchLayout()
        case "PowerOffMonitors": return root.powerOffMonitors()
        case "PowerOnMonitors": return root.powerOnMonitors()
        case "Quit": return root.quit()
        case "MoveWindowToScratchpad": return root.moveWindowToScratchpad(args.id ?? root.activeWindow?.id ?? -1)
        case "RestoreWindowFromScratchpad": return root.restoreWindowFromScratchpad(args.id ?? -1)
        case "ToggleScratchpad": return root.toggleScratchpad(args.scratchpad ?? "")
        case "StopCast": return root.stopCast(args.session_id)
        }
        return false
    }

    function stopCast(sessionId: var): bool { return false }

    function toggleOverview(): bool {
        if (!root.overviewAvailable) return false
        CompositorService.toggleOverview()
        return true
    }
    function switchToWorkspace(workspaceIndex: int): bool {
        const target = root.currentOutputWorkspaces.find(w => w.idx === workspaceIndex)
        return target ? root.switchToWorkspaceById(target.id) : false
    }
    function switchToWorkspaceById(workspaceId: var): bool {
        if (!root.workspacesAvailable) return false
        CompositorService.switchToWorkspaceById(root._wmId("s", workspaceId))
        return true
    }
    function focusWindow(windowId: var): bool {
        if (Number(windowId) < 0) return false
        root.windowFocusRequested()
        CompositorService.focusWindow(root._wmId("w", windowId))
        return true
    }
    function moveWindowToWorkspace(windowId: var, workspaceIndex: int, focus: var): bool {
        const target = root.currentOutputWorkspaces.find(w => w.idx === workspaceIndex)
        return target ? root.moveWindowToWorkspaceById(windowId, target.id, focus) : false
    }
    // `focus`: follow the window there; otherwise the view stays where it is.
    function moveWindowToWorkspaceById(windowId: var, workspaceId: var, focus: var): bool {
        if (!root.workspacesAvailable || Number(windowId) < 0) return false
        CompositorService.moveWindowToWorkspaceById(root._wmId("w", windowId), root._wmId("s", workspaceId))
        if (focus === true) root.switchToWorkspaceById(workspaceId)
        return true
    }
    function toggleWindowFloating(windowId: var): bool {
        if (!root.floatAvailable || Number(windowId) < 0) return false
        Wm.floatWindow(root._wmId("w", windowId))
        return true
    }
    function moveWindowToScratchpad(windowId: var): bool {
        if (!root.scratchpadAvailable || Number(windowId) < 0) return false
        Wm._act("window.hide", "specialWorkspace", [root._wmId("w", windowId)])
        return true
    }
    // Back onto the workspace in front, focused.
    function restoreWindowFromScratchpad(windowId: var): bool {
        const ws = root.allWorkspaces[root.focusedWorkspaceIndex]
        if (!root.scratchpadAvailable || !ws || Number(windowId) < 0) return false
        root.moveWindowToWorkspaceById(windowId, ws.id, false)
        return root.focusWindow(windowId)
    }
    function toggleScratchpad(name: string): bool {
        if (!root.scratchpadAvailable) return false
        Wm.toggleSpecialWorkspace(name || (root.scratchpadWindows[0]?.scratchpad ?? ""))
        return true
    }
    function closeWindow(windowId: var): bool {
        if (Number(windowId) < 0) return false
        CompositorService.closeWindow(root._wmId("w", windowId))
        return true
    }
    function powerOffMonitors(): bool {
        if (!root.outputPowerAvailable) return false
        CompositorService.powerOffMonitors()
        return true
    }
    function powerOnMonitors(): bool {
        if (!root.outputPowerAvailable) return false
        CompositorService.powerOnMonitors()
        return true
    }
    function quit(): bool {
        if (!root.sessionExitAvailable) return false
        CompositorService.quit()
        return true
    }
    function focusWorkspaceUp(): bool {
        if (!root.workspacesAvailable) return false
        Wm.cycleWorkspace(-1)
        return true
    }
    function focusWorkspaceDown(): bool {
        if (!root.workspacesAvailable) return false
        Wm.cycleWorkspace(1)
        return true
    }
    // The focused window's column fills the screen (Wm window.maximize), and back.
    function maximizeColumn(): bool {
        if (!root.floatAvailable) return false
        Wm._act("window.maximize", "windowFloat", [])
        return true
    }
    function switchLayout(): bool {
        if (!root.keyboardLayoutSwitchAvailable) return false
        Wm.cycleKeyboardLayout()
        return true
    }
    // The seam cycles forward only: back one is forward all the way round.
    function switchLayoutPrevious(): bool {
        if (!root.keyboardLayoutSwitchAvailable) return false
        for (let i = 1; i < Math.max(2, root.keyboardLayoutNames.length); i++) Wm.cycleKeyboardLayout()
        return true
    }
    function getCurrentOutputWorkspaceNumbers(): var { return root.currentOutputWorkspaces.map(w => w.idx) }
    function getCurrentWorkspaceNumber(): int { return root.allWorkspaces[root.focusedWorkspaceIndex]?.idx ?? 1 }
    function getCurrentKeyboardLayoutName(): string { return root.keyboardLayoutNames[root.currentKeyboardLayoutIndex] ?? "" }

    // A window a toplevel handle belongs to, as { niriIndex, niriWindow }.
    function findNiriWindow(toplevel: var): var {
        const at = root.windows.findIndex(w => w.toplevel === toplevel
            || (w.app_id === toplevel?.appId && (!w.title || w.title === toplevel?.title)))
        return at >= 0 ? { niriIndex: at, niriWindow: root.windows[at] } : null
    }
    // Umbriel's own window keys: Ryoku runs no Umbriel.
    function umbrielWindowKey(id: int): var { return null }

    // The compositor's overview hot corner, in the shell's corner names: niri's top-left one while Ryoku's
    // `wm.niri.hotCorners` is on (CompositorConfig reads it).
    function overviewHotCornersForOutput(outputName: string): var {
        return CompositorConfig.cornerTaken(outputName, "topLeft") ? ["topLeft"] : []
    }
    function isOverviewHotCornerActive(outputName: string, cornerName: string): bool {
        return CompositorConfig.cornerTaken(outputName, cornerName)
    }
}
