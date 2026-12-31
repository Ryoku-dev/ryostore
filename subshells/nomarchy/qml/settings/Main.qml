import QtQuick
import Quickshell
import nomarchy

// Super+. under Nomarchy: Omarchy's settings are the Setup menu (it names it "settings" too).
Scope {
    readonly property bool shown: Runtime.settingsOpen
    function show(mon) { Runtime.openSettings("setup") }
    function hide() { Runtime.settingsOpen = false }
    function toggle(mon) { if (shown) hide(); else show(mon) }
}
