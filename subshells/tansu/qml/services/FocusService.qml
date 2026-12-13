pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons
import stage as Stage
import shell.modules.stage.Singletons as StageCfg
import "../modules/common/functions/FocusMath.js" as FM

// Ryoku adapter for upstream's FocusService (Desktop Focus Mode): the facts come from
// Ryoku's window manager seam (`Wm.windows`, `Wm.outputs`, both kept current by the
// daemon's event stream) instead of Quickshell's Hyprland models and refresh calls.
// Nothing is polled; a change of either list schedules one recompute. The rules stay
// in FocusMath.js and the public API is upstream's.
//
// Two things live here, kept apart on purpose:
//   1. VISIBILITY: which monitor's widgets should be on screen (hiddenOn). Ryoku's
//      desktop hosts the faces; each face's `slotHidden` follows this, so the whole slot
//      leaves with it.
//   2. SUSPENSION: what a widget that is not on screen may stop doing (the switches);
//      each widget decides what they mean for it through its FocusGate.
//
// Only while Focus Mode is on: with it off nothing is listened to and every monitor
// reads "not hidden".
Singleton {
    id: root

    // ===== the switches (Settings -> Desktop -> Desktop Focus Mode) =====
    readonly property bool enabled: SettingsService.loaded && SettingsService.flag("focus.enabled")
    readonly property bool hideTiled: SettingsService.flag("focus.hideTiled")
    readonly property bool hideFloating: SettingsService.flag("focus.hideFloating")
    readonly property bool suspendWorkloads: SettingsService.flag("focus.suspend")
    readonly property bool visualizerBackground: SettingsService.flag("focus.visualizerBackground")
    readonly property bool reduceEffects: SettingsService.flag("focus.reduceEffects") || SettingsService.flag("perf.lowEnd")
    readonly property bool unloadHidden: (SettingsService.flag("focus.unload") || SettingsService.flag("perf.lowEnd")) && root.suspendWorkloads
    readonly property bool visualizerKeepsListening: root.visualizerBackground || !root.suspendWorkloads

    // ===== what is published =====
    // monitor name -> { hidden, busy, tiled, floating, workspaceId } (FocusMath.compute).
    property var screens: ({})
    property var detail: ({})

    readonly property bool editing: EditMode.active || EditMode.screenName !== ""

    // Ryoku's own desktop editing (Edit Widgets, or the Stage Editor composing a monitor)
    // counts like Tansu's Edit Desktop: a hidden widget comes back so it can be arranged.
    // (editModeMonitor keeps the last edited monitor after Edit Mode closes; editMode says it is open.)
    function hostEditing(screenName) {
        return (Stage.GlobalStates.editMode && Stage.GlobalStates.editModeMonitor === screenName)
            || StageCfg.StageSession.onMonitor(screenName)
    }

    function hiddenOn(screenName) {
        if (!root.enabled || root.editing || !screenName || root.hostEditing(screenName))
            return false
        const s = root.screens[screenName]
        return !!s && s.hidden
    }

    function busyOn(screenName) {
        if (!root.enabled || !screenName)
            return false
        const s = root.screens[screenName]
        return !!s && s.busy
    }

    function effectsReducedOn(screenName) {
        return root.reduceEffects && !root.editing && root.busyOn(screenName)
    }

    // ===== collecting the facts (from Wm) =====
    function gather() {
        const wins = []
        const wl = Wm.windows
        for (let i = 0; i < wl.length; i++) {
            const w = wl[i]
            wins.push({
                address: w.id,
                workspaceId: w.workspace !== "" ? Wm._wsId(w.workspace) : 0,
                monitor: w.output,
                floating: w.floating === true,
                mapped: true,
                hidden: false,
                pinned: false,
                fullscreen: w.toplevel && w.toplevel.fullscreen === true ? 1 : 0,
                cls: w.appId,
                known: true
            })
        }

        const mons = []
        const ol = Wm.outputs || []
        for (let i = 0; i < ol.length; i++) {
            const o = ol[i]
            if (!o || !o.name)
                continue
            mons.push({
                name: o.name,
                workspaceId: o.activeWorkspace ? Wm._wsId(o.activeWorkspace) : 0,
                specialId: 0
            })
        }
        return { wins: wins, mons: mons }
    }

    function recompute(settled) {
        if (!root.enabled) {
            root.clear()
            return
        }
        const g = root.gather()
        const next = FM.compute(g.wins, g.mons, {
            enabled: true,
            hideTiled: root.hideTiled,
            hideFloating: root.hideFloating
        })
        // Hide at once; come back only when the answer has held for a moment.
        const hold = FM.holding(root.screens, next)
        const pub = FM.publish(root.screens, next, settled === true)
        if (hold && !settled) {
            if (!settleTimer.running)
                settleTimer.start()
        } else {
            settleTimer.stop()
        }
        root.detail = pub
        if (!FM.same(root.screens, pub))
            root.screens = pub
    }

    function clear() {
        settleTimer.stop()
        root.detail = ({})
        if (Object.keys(root.screens).length > 0)
            root.screens = ({})
    }

    // One recompute per turn of the event loop, however many lists changed.
    function schedule() {
        if (root.enabled)
            recalcTimer.restart()
    }

    Timer {
        id: recalcTimer
        interval: 0
        onTriggered: root.recompute(false)
    }

    // The answer has been "back to visible" for the whole settle time.
    Timer {
        id: settleTimer
        interval: 90
        onTriggered: root.recompute(true)
    }

    Connections {
        target: Wm
        enabled: root.enabled
        function onWindowsChanged() { root.schedule() }
        function onOutputsChanged() { root.schedule() }
        function onWorkspacesChanged() { root.schedule() }
    }

    onEnabledChanged: {
        if (root.enabled)
            root.schedule()
        else
            root.clear()
    }

    onHideTiledChanged: root.schedule()
    onHideFloatingChanged: root.schedule()

    Component.onCompleted: root.schedule()

    // ===== ipc =====
    //   qs ... ipc call tansu-focus toggle | enable | disable | status
    IpcHandler {
        target: "tansu-focus"

        function toggle(): void { SettingsService.toggle("focus.enabled") }
        function enable(): void { SettingsService.set("focus.enabled", true) }
        function disable(): void { SettingsService.set("focus.enabled", false) }

        function status(): string {
            const lines = ["focus mode " + (root.enabled ? "on" : "off")
                + (root.editing ? " (Edit Desktop: widgets shown)" : "")]
            const d = root.detail
            for (const name of Object.keys(d).sort()) {
                const s = d[name]
                lines.push(name + ": " + (root.hiddenOn(name) ? "widgets hidden" : "widgets shown")
                    + " (workspace " + s.workspaceId + ", " + s.tiled + " tiled, " + s.floating + " floating)")
            }
            return lines.join("\n")
        }
    }
}
