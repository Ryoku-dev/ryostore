import QtQuick
import Quickshell
import "../../../services"
import "../../../modules/tansu/overview"

// Tansu's overview board (upstream Overview: a live picture of every window,
// one card per workspace) on Ryoku's overview route (Super+Tab). Built only
// while it is open, the way upstream's shell.qml builds it.
Scope {
    id: root

    readonly property bool shown: entry.shown

    function screenFor(mon) {
        for (const s of Quickshell.screens)
            if (s.name === mon) return s
        return entry.focusedScreen()
    }
    function show(mon) { entry.openOn(root.screenFor(mon)) }
    function hide() { entry.hide() }
    function toggle(mon) { entry.toggleOn(root.screenFor(mon)) }
    function stateDump() {
        return { open: entry.isOpen, shown: entry.shown,
                 monitor: entry.item && entry.item.targetScreen ? entry.item.targetScreen.name : "" }
    }

    OverviewEntry {
        id: entry
    }

    LazyLoader {
        active: ComponentActivation.overviewActive

        Overview {
            id: board
            Component.onCompleted: entry.attach(board)
            Component.onDestruction: entry.detach(board)
        }
    }
}
