pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir
import inir.services

// Ryoshot owns screenshot and recording selection. Live pins open Shima's
// window framer instead, without changing Ryoshot's capture flow.
Scope {
    id: root

    function screenshot(): void { GlobalStates.launchRegionCapture("") }
    function search(): void { GlobalStates.launchRegionCapture("search") }
    function ocr(): void { GlobalStates.launchRegionCapture("ocr") }
    function record(): void { GlobalStates.launchRegionCapture("record") }
    function menu(): void { GlobalStates.launchRegionCapture("") }
    function pin(): bool {
        if (!LivePins.supported) return false
        LivePins.frame()
        return true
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
        function recordWithSound(): void { root.record() }
        function menu(): void { root.menu() }
        function pin(): bool { return root.pin() }
        function dismiss(): void { Quickshell.execDetached(["pkill", "-x", "-f", "qs -c ryoshot"]) }
        function current(): string { return JSON.stringify({ delegated: "ryoshot" }) }
    }
}
