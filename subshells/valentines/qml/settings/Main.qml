// Super+. (`ryoku-shell subshell-settings`): the desktop's controller for the Valentines Control Panel.
import QtQuick
import Quickshell
import "../services"

Scope {
    readonly property bool shown: Runtime.settingsOpen

    function show(mon) {
        Runtime.openSettings(Quickshell.screens.find(screen => screen.name === mon) ?? null);
    }
    function hide() { Runtime.settingsOpen = false; }
    function toggle(mon) { if (shown) hide(); else show(mon); }
}
