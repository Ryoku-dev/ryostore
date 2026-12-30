import QtQuick
import Quickshell
import "../../../kit"

// Workspaces on a strip of film. The window exists only while it is open or leaving.
Scope {
    id: root
    property bool open: false
    property bool mounted: false
    property var target: null
    property var pending: null
    readonly property bool shown: root.open
    function show(mon) { leave.stop(); root.pending = null; root.target = Stagehand.screenFor(mon); root.mounted = true; root.open = true }
    function hide() { if (!root.open) return; root.open = false; leave.restart() }
    function toggle(mon) { root.open ? root.hide() : root.show(mon) }
    function stateDump() { return { shown: root.open, monitor: root.target?.name ?? "" } }
    // Switching runs after the window has let go of the keyboard, or the grab puts the old focus back.
    Timer { id: leave; interval: Look.ms(160) + 20; onTriggered: { root.mounted = false; const f = root.pending; root.pending = null; if (f) f() } }
    LazyLoader {
        active: root.mounted
        Reel {
            screen: root.target
            open: root.open
            onCloseAsked: then => { root.pending = then; root.hide() }
        }
    }
}
