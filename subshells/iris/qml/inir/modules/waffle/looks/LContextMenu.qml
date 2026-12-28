pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Item {
    id: root

    property var rows: []
    property bool open: false
    property point at: Qt.point(0, 0)
    property var screen: null
    property string namespace: "waffle-menu"
    property bool above: Lattice.barBottom
    property bool centerAnchor: true
    signal closed()

    function popup(screen: var, point: point): void {
        root.screen = screen
        root.at = point
        root.open = true
    }
    function popupFrom(item: Item): void {
        root.popup(item?.QsWindow?.window?.screen ?? null, Lattice.screenPoint(item, item.width / 2, root.above ? 0 : item.height))
    }
    function close(): void {
        if (!root.open) return
        root.open = false
        root.closed()
    }

    Timer {
        id: retire
        interval: Lattice.brisk + 50
    }

    onOpenChanged: {
        if (open) retire.stop()
        else retire.restart()
    }

    LazyLoader {
        active: root.open || retire.running

        LFlyoutWindow {
            id: window
            open: root.open
            screen: root.screen ?? Quickshell.screens[0]
            namespace: root.namespace
            from: root.above ? "bottom" : "top"
            travel: Lattice.s(12)
            blurPieces: [card.region]
            onDismissed: root.close()

            LSurface {
                id: card
                level: "flyout"
                radius: Lattice.radiusCard
                width: list.implicitWidth
                height: list.implicitHeight
                x: Lattice.clamp(root.at.x - (root.centerAnchor && root.above ? width / 2 : 0), Lattice.space3, window.width - width - Lattice.space3)
                y: Lattice.clamp((root.above || root.at.y + height + Lattice.space3 > window.height) && root.at.y > height ? root.at.y - height - Lattice.space2 : root.at.y + Lattice.space2,
                    Lattice.space3, window.height - height - Lattice.space3)

                LMenuList {
                    id: list
                    anchors.fill: parent
                    rows: root.rows
                    focus: true
                    onChosen: row => { if (!row.keep) root.close() }
                }
            }
        }
    }
}
