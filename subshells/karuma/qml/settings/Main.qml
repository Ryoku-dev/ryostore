// Super+. (`ryoku-shell subshell-settings`): the desktop's controller for Karuma's hub.
import QtQuick
import Quickshell
import ".."

Scope {
    readonly property bool shown: KarumaSheet.hubOpen

    // the hub is drawn by the primary screen's bar, whichever screen asked
    function show(mon) { KarumaSheet.hubOpen = true; }
    function hide() { KarumaSheet.hubOpen = false; }
    function toggle(mon) { if (shown) hide(); else show(mon); }
}
