import QtQuick

// The top of a screen with the bar in one of its two shapes: one strip across,
// or separate islands. Drawn on a 380 wide sheet and narrowed to fit.
Item {
    id: root

    property var look
    property string format: "full"

    readonly property real k: Math.min(1, root.width / 380)

    component Mark: Rectangle {
        y: 5
        height: 3
        radius: root.look.galdr ? 0 : 1.5
        color: root.look.alpha(root.look.text, 0.45)
    }
    component Strip: Plate {
        height: 14
        look: root.look
        corner: root.look.ink ? 7 : 2
        facet: 4
        fill: root.look.tile
    }

    Item {
        width: 380
        height: parent.height
        anchors.horizontalCenter: parent.horizontalCenter
        scale: root.k
        transformOrigin: Item.Top

        Item {
            visible: root.format === "full"
            y: 1
            Strip {
                width: 380
                corner: 2
                Mark { x: 8; width: 10; color: root.look.accent }
                Mark { x: 26; width: 50 }
                Mark { x: 168; width: 46 }
                Mark { x: 310; width: 62 }
            }
        }
        Item {
            visible: root.format === "islands"
            y: 6
            Strip {
                x: 8; width: 78
                Mark { x: 6; width: 8; color: root.look.accent }
                Mark { x: 20; width: 46 }
            }
            Strip {
                x: 154; width: 72
                Mark { x: 14; width: 46 }
            }
            Strip { x: 242; width: 54 }
            Strip {
                x: 302; width: 70
                Mark { x: 8; width: 52 }
            }
        }
    }
}
