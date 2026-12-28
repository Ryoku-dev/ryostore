pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir
import inir.modules.common
import inir.services

Scope {
    id: root

    function open(action, mode): void {
        GlobalStates.regionSelectorAction = action
        GlobalStates.regionSelectorMode = mode
        GlobalStates.regionSelectorWholeScreen = false
        GlobalStates.regionSelectorOpen = true
    }
    // Dedicated screenshot calls are always a rectangular capture. The unified
    // menu is the only entry point allowed to restore a previous toolbar choice.
    function screenshot(): void { GlobalStates.openRegionScreenshot() }
    function screen(): void { GlobalStates.openScreenScreenshot() }
    // Niri shoots a window itself; on Umbriel a window's id is the identifier grim captures it by.
    function window(): void {
        if (CompositorService.niriNative) {
            Quickshell.execDetached(["niri", "msg", "action", "screenshot-window"]
                .concat((Config.options?.regionSelector?.saveToDisk ?? true) ? [] : ["--write-to-disk", "false"]))
            return
        }
        const focused = (NiriService.windows ?? []).find(w => w.is_focused)
        const key = focused ? NiriService.umbrielWindowKey(focused.id) : null
        const size = focused?.layout?.window_size
        if (key && size?.[0] > 0 && size?.[1] > 0)
            GlobalStates.openWindowScreenshot(String(key), size)
    }
    function search(): void {
        open(RegionSelection.SnipAction.Search,
            (Config.options?.search?.imageSearch?.useCircleSelection ?? false)
                ? RegionSelection.SelectionMode.Circle : RegionSelection.SelectionMode.RectCorners)
    }
    function ocr(): void { open(RegionSelection.SnipAction.CharRecognition, RegionSelection.SelectionMode.RectCorners) }
    function record(): void { open(RegionSelection.SnipAction.Record, RegionSelection.SelectionMode.RectCorners) }
    function recordWithSound(): void { open(RegionSelection.SnipAction.RecordWithSound, RegionSelection.SelectionMode.RectCorners) }
    function menu(): void { GlobalStates.openRememberedRegionTool() }
    function pin(): void { LivePins.frame() }

    // Ryoku owns screen capture: whatever opens a selector or asks for a colour gets ryoshot or Ryoku's picker.
    Connections {
        target: GlobalStates
        function onRegionSelectorOpenChanged(): void {
            if (!GlobalStates.regionSelectorOpen) return
            // In SnipAction's order: copy, edit, search, text, record, record with sound.
            const action = ["", "edit", "search", "ocr", "record", "record"][GlobalStates.regionSelectorAction] ?? ""
            const env = ["env", "RYOSHOT_ACTION=" + action,
                "RYOSHOT_AUDIO=" + (GlobalStates.regionSelectorAction === 5 ? "1" : ""),
                "RYOSHOT_MODE=" + (GlobalStates.regionSelectorWindow ? "window"
                    : GlobalStates.regionSelectorWholeScreen ? "monitor" : "")]
            GlobalStates.regionSelectorOpen = false
            Quickshell.execDetached(env.concat("ryoku-cmd-ryoshot"))
        }
        function onScreenColorPickerOpenChanged(): void {
            if (!GlobalStates.screenColorPickerOpen) return
            GlobalStates.screenColorPickerOpen = false
            // The sidebar or panel that asked is still sliding out.
            Quickshell.execDetached(["sh", "-c", "sleep 0.3; exec ryoku-cmd-color-picker"])
        }
    }

    /// Region selection tools. Screenshots, OCR, recording. Draw a box, get stuff done.
    ///
    /// ```kdl
    /// Super+Shift+S { spawn "inir" "region" "screenshot"; }
    /// Super+Shift+X { spawn "inir" "region" "ocr"; }
    /// Super+Shift+A { spawn "inir" "region" "search"; }
    /// Ctrl+Shift+S { spawn "inir" "region" "menu"; }
    /// ```
    IpcHandler {
        target: "region"
        /// Take a rectangular region screenshot
        function screenshot(): void { root.screenshot() }
        /// Screenshot the focused screen whole: saved and copied, nothing to draw
        function screen(): void { root.screen() }
        /// Screenshot the focused window: its own pixels, saved and copied
        function window(): void { root.window() }
        /// Image search (Google Lens)
        function search(): void { root.search() }
        /// Start a region capture for Google Lens
        function googleLens(): void { root.search() }
        /// OCR text recognition
        function ocr(): void { root.ocr() }
        /// Record region (no audio)
        function record(): void { root.record() }
        /// Record region with audio
        function recordWithSound(): void { root.recordWithSound() }
        /// Open the unified snip menu, optionally restoring its last toolbar choice
        function menu(): void { root.menu() }
        /// Pin part of a window live: pick the window, drag over the part to keep (qs-rs on niri)
        function pin(): void { root.pin() }
        /// Close the selector overlay
        function dismiss(): void { GlobalStates.regionSelectorOpen = false }
        /// Return the selector state (open/action/mode) as JSON
        function current(): string {
            return JSON.stringify({
                open: GlobalStates.regionSelectorOpen,
                action: GlobalStates.regionSelectorAction,
                mode: GlobalStates.regionSelectorMode
            })
        }
    }
}
