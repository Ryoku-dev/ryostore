import QtQuick
import Quickshell
import ".." as Island

// The bar hosts the window when present. Otherwise the controller hosts the
// same window, so the settings contribution also works without the bar.
Scope {
    id: root
    readonly property bool shown: Island.Hub.settingsOpen
    property string monitor: ""

    function show(mon) {
        monitor = mon ? String(mon) : ""
        Island.Hub.settingsOpen = true
    }
    function hide() { Island.Hub.settingsOpen = false }
    function toggle(mon) { if (shown) hide(); else show(mon) }
    function stateDump() { return { shown: shown, monitor: monitor } }

    Loader {
        active: root.shown && Island.Runtime.barUsers === 0
        sourceComponent: Island.SettingsWindow {}
    }
}
