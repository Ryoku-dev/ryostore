import QtQuick
import Quickshell
import "../../../kit"

// App Select. The window exists only while it is open or leaving.
Scope {
    id: root
    property bool open: false
    property bool mounted: false
    property var target: null
    readonly property bool shown: root.open
    function show(mon) { leave.stop(); root.target = Stagehand.screenFor(mon); root.mounted = true; root.open = true }
    function hide() { if (!root.open) return; root.open = false; leave.restart() }
    function toggle(mon) { root.open ? root.hide() : root.show(mon) }
    function stateDump() { return { shown: root.open, monitor: root.target?.name ?? "", query: win.item?.query ?? "", resultCount: win.item?.count ?? 0 } }
    Timer { id: leave; interval: Look.ms(160) + 20; onTriggered: root.mounted = false }
    LazyLoader {
        id: win
        active: root.mounted
        Wall {
            screen: root.target
            open: root.open
            onCloseAsked: root.hide()
        }
    }
}
