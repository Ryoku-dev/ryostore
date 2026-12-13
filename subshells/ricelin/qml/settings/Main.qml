import QtQuick
import Quickshell
import "../App" as App

Item {
    id: root
    property bool open: false
    readonly property bool shown: open

    function show(mon) { open = true; }
    function hide() { open = false; }
    function toggle(mon) { if (open) hide(); else show(mon); }

    LazyLoader {
        active: root.open
        App.AppWindow { onDismissed: root.hide() }
    }
}
