import QtQuick
import Quickshell
import "../../../services"
import "../../../modules/tansu/cheatSheet"

// Tansu's shortcut board (upstream CheatSheet: the cork board of notes) on
// Ryoku's cheatsheet route (Super+K). Built only while it is open.
Scope {
    id: root

    readonly property bool shown: entry.shown

    function screenFor(mon) {
        for (const s of Quickshell.screens)
            if (s.name === mon) return s
        return entry.focusedScreen()
    }
    function show(mon) { entry.open(root.screenFor(mon)) }
    function hide() { entry.close() }
    function toggle(mon) { entry.toggle(root.screenFor(mon)) }
    function stateDump() {
        return { open: entry.isOpen, shown: entry.shown,
                 monitor: entry.item && entry.item.targetScreen ? entry.item.targetScreen.name : "" }
    }

    ActivationEntry {
        id: entry
        name: "cheatSheet"
    }

    LazyLoader {
        active: ComponentActivation.cheatSheetActive

        CheatSheet {
            id: board
            quickPanel: PhoneLink.panel
            Component.onCompleted: entry.attach(board)
            Component.onDestruction: entry.detach(board)
        }
    }
}
