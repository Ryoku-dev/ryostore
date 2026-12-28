pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.waffle.looks

Item {
    id: root

    property bool open: false
    property Item menuOwner: null
    property point at: Qt.point(0, 0)
    property var screen: null
    readonly property int count: TrayService.unpinnedItems.length

    function popupFrom(item: Item): void {
        root.screen = item?.QsWindow?.window?.screen ?? null
        root.at = Lattice.screenPoint(item, item.width / 2, Lattice.barBottom ? 0 : item.height)
        root.open = true
    }
    function close(): void {
        root.open = false
        root.menuOwner = null
    }

    onCountChanged: if (root.count === 0) root.close()
    onOpenChanged: {
        if (open) retire.stop()
        else retire.restart()
    }

    Timer {
        id: retire
        interval: Lattice.brisk + 50
    }

    LazyLoader {
        active: root.open || retire.running

        LFlyoutWindow {
            id: window
            open: root.open
            screen: root.screen ?? Quickshell.screens[0]
            namespace: "waffle-tray-overflow"
            keyboardEnabled: root.menuOwner === null
            travel: Lattice.s(12)
            blurPieces: [card.region]
            onDismissed: root.close()

            LSurface {
                id: card
                level: "flyout"
                radius: Lattice.radiusCard
                width: grid.width + Lattice.space2 * 2
                height: grid.height + Lattice.space2 * 2
                x: Lattice.clamp(root.at.x - width / 2, Lattice.space3, window.width - width - Lattice.space3)
                y: Lattice.clamp(Lattice.barBottom ? root.at.y - height - Lattice.space2 : root.at.y + Lattice.space2,
                    Lattice.space3, window.height - height - Lattice.space3)

                DropArea {
                    id: inside
                    anchors.fill: parent
                }

                Grid {
                    id: grid
                    x: Lattice.space2
                    y: Lattice.space2
                    rows: Math.max(1, Math.floor(Math.sqrt(root.count)))
                    columns: Math.max(1, Math.ceil(root.count / rows))

                    Repeater {
                        model: ScriptModel { values: TrayService.unpinnedItems }
                        TrayButton {
                            id: button
                            required property var modelData
                            property point home
                            item: modelData
                            implicitWidth: Lattice.rowHeight
                            implicitHeight: Lattice.rowHeight
                            pointer.drag.target: button
                            pointer.drag.threshold: 2
                            Drag.active: button.pointer.drag.active
                            Drag.hotSpot.x: button.width / 2
                            Drag.hotSpot.y: button.height / 2
                            onMenuOpenChanged: {
                                if (button.menuOpen) {
                                    root.menuOwner = button
                                } else if (root.menuOwner === button) {
                                    root.menuOwner = null
                                    if (!button.dragged) root.close()
                                }
                            }

                            Connections {
                                target: button.pointer
                                function onPressed(): void {
                                    button.home = Qt.point(button.x, button.y)
                                }
                                function onReleased(): void {
                                    if (!button.pointer.drag.active) return
                                    button.dragged = true
                                    if (!inside.containsDrag) {
                                        button.visible = false
                                        TrayService.togglePin(button.item.id)
                                    } else {
                                        button.x = button.home.x
                                        button.y = button.home.y
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
