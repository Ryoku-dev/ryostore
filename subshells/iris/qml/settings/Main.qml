// The controller Ryoku's `subshell-settings` (Super+.) drives: it opens the Settings of the family that is on.
import QtQuick
import Quickshell
import inir

Scope {
    id: root

    readonly property bool shown: GlobalStates.settingsOverlayOpen || GlobalStates.settingsWindowOpen

    function show(mon) { GlobalStates.openSettings() }
    function hide() {
        GlobalStates.settingsOverlayOpen = false
        GlobalStates.settingsWindowOpen = false
    }
    function toggle(mon) {
        if (root.shown) root.hide()
        else root.show(mon)
    }
}
