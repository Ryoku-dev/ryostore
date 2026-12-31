// Super+. (`ryoku-shell subshell-settings`): the desktop's controller for MacShell's preferences.
import QtQuick
import Quickshell
import gokko

Scope {
    readonly property bool shown: Runtime.dock !== null && Runtime.dock.prefsShown

    function show(mon) { Runtime.openSettings("general"); }
    function hide() { if (shown) Runtime.dock.togglePrefs("general"); }
    function toggle(mon) { if (shown) hide(); else show(mon); }
}
