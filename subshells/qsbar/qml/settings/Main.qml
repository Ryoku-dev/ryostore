// Super+. (`ryoku-shell subshell-settings`): the desktop's controller for the bar's settings.
import QtQuick
import Quickshell
import ".."

Scope {
    readonly property var center: QsbarSettings.center
    readonly property bool shown: center !== null && center.root.controlVisible

    function show(mon) { if (center !== null) center.open(""); }
    function hide() { if (center !== null) center.close(); }
    function toggle(mon) { if (shown) hide(); else show(mon); }
}
