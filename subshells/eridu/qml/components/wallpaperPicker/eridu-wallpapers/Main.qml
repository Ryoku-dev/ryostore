import QtQuick
import Quickshell
import "../../../kit"

Scope {
    id: root
    property bool open: false
    property var target: null
    readonly property bool shown: root.open
    function show(mon) { root.target = Stagehand.screenFor(mon); hold.active = true; root.open = true }
    function hide() { root.open = false }
    function toggle(mon) { root.open ? root.hide() : root.show(mon) }
    function stateDump() { return { shown: root.open, monitor: root.target?.name ?? "" } }

    LazyLoader {
        id: hold
        Wall {
            screen: root.target
            open: root.open
            onCloseAsked: root.hide()
            onGone: hold.active = false
        }
    }
}
