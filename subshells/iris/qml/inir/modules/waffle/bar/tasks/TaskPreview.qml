pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.waffle.looks
import inir.modules.waffle.state

PopupWindow {
    id: root

    required property bool tasksHovered
    property var appEntry: null
    property Item anchorItem: null
    property bool resident: false
    property bool shown: false
    readonly property real room: Lattice.space6
    readonly property bool paneOpen: GlobalStates.searchOpen || WaffleState.actionCenterOpen
        || WaffleState.notificationCenterOpen || WaffleState.widgetsOpen || WaffleState.altSwitcherOpen
        || WaffleState.clipboardOpen || WaffleState.taskViewOpen

    function show(appEntry: var, button: Item): void {
        release.stop()
        root.appEntry = appEntry
        root.anchorItem = button
        root.anchor.updateAnchor()
        root.resident = true
        root.visible = true
        root.shown = true
        if (CompositorService.isNiri && (appEntry?.toplevels ?? []).length > 0) {
            WindowPreviewService.initialize()
            WindowPreviewService.captureForTaskView()
        }
    }
    function close(): void {
        root.shown = false
        root.visible = false
        release.restart()
    }

    visible: false
    color: "transparent"
    implicitWidth: card.width + root.room * 2
    implicitHeight: card.height + root.room * 2
    mask: Region { item: card }
    anchor {
        adjustment: PopupAdjustment.Slide
        item: root.anchorItem
        gravity: Lattice.barBottom ? Edges.Top : Edges.Bottom
        edges: Lattice.barBottom ? Edges.Top : Edges.Bottom
    }
    onPaneOpenChanged: if (root.paneOpen && root.visible) root.close()

    Timer {
        interval: 250
        running: root.visible && !hover.hovered && !root.tasksHovered
        onTriggered: root.close()
    }
    Timer {
        id: release
        interval: 250
        onTriggered: {
            root.resident = false
            root.appEntry = null
        }
    }

    LSurface {
        id: card
        x: root.room
        y: root.room
        width: (row.item?.implicitWidth ?? 0) + Lattice.space2 * 2
        height: Math.min(Lattice.s(168), row.item?.implicitHeight ?? 0) + Lattice.space2 * 2
        level: "flyout"
        radius: Lattice.radiusPanel
        elevation: 28
        blurred: false
        color: Lattice.neutral(Lattice.dark ? 0.17 : 0.985, 1)
        opacity: root.shown ? 1 : 0
        transform: Translate {
            y: root.shown ? 0 : (Lattice.barBottom ? Lattice.space3 : -Lattice.space3)
            Behavior on y { NumberAnimation { duration: Lattice.calm; easing.type: Easing.BezierSpline; easing.bezierCurve: Lattice.decelerate } }
        }
        Behavior on opacity { NumberAnimation { duration: Lattice.brisk; easing.type: Easing.OutCubic } }

        HoverHandler { id: hover }

        Loader {
            id: row
            x: Lattice.space2
            y: Lattice.space2
            active: root.resident
            sourceComponent: Row {
                spacing: Lattice.space1
                Repeater {
                    model: ScriptModel { values: root.appEntry?.toplevels ?? [] }
                    WindowPreview {
                        required property var modelData
                        toplevel: modelData
                        live: root.visible
                        onBrought: root.close()
                    }
                }
            }
        }
    }
}
