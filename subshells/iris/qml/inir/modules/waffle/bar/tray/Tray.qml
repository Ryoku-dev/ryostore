pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.modules.waffle.looks
import inir.modules.waffle.bar

RowLayout {
    id: root

    property bool dragging: false

    Layout.fillHeight: true
    spacing: 0

    BarButton {
        id: chevron
        visible: TrayService.unpinnedItems.length > 0 || root.dragging
        checked: overflow.open || drop.containsDrag
        tip: Translation.tr("Show hidden icons")
        tipWhen: !overflow.open
        onClicked: overflow.open ? overflow.close() : overflow.popupFrom(chevron)

        LIcon {
            anchors.centerIn: parent
            name: "chevron-up"
            rotation: (Lattice.barBottom ? 0 : 180) + (overflow.open ? 180 : 0)
            Behavior on rotation { NumberAnimation { duration: Lattice.calm; easing.type: Easing.BezierSpline; easing.bezierCurve: Lattice.glide } }
        }
        DropArea {
            id: drop
            anchors.fill: parent
        }
        TrayOverflowMenu {
            id: overflow
        }
    }

    Repeater {
        model: ScriptModel { values: TrayService.pinnedItems }
        TrayButton {
            id: button
            required property var modelData
            property real home: 0
            item: modelData
            pointer.drag.target: button
            pointer.drag.axis: Drag.XAxis
            pointer.drag.threshold: 2
            Drag.active: button.pointer.drag.active
            Drag.hotSpot.x: button.width / 2
            Drag.hotSpot.y: button.height / 2

            Connections {
                target: button.pointer
                function onPressed(): void {
                    button.home = button.x
                }
                function onReleased(): void {
                    if (!button.pointer.drag.active) return
                    button.dragged = true
                    root.dragging = false
                    if (drop.containsDrag) {
                        button.visible = false
                        TrayService.togglePin(button.item.id)
                    } else {
                        button.x = button.home
                    }
                }
            }
            Connections {
                target: button.pointer.drag
                function onActiveChanged(): void {
                    if (button.pointer.drag.active) root.dragging = true
                }
            }
        }
    }
}
