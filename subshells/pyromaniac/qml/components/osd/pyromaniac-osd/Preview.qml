/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../../theme"
import "../../../primitives"

// Static lightweight preview thumbnail for Ryoku Settings OSD picker.
Rectangle {
    id: prev
    implicitWidth: 220
    implicitHeight: 110
    color: Pyro.char0

    // Miniature horizontal match illustration
    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 24
        width: 120
        height: 20

        // Shaft
        Rectangle {
            x: 6; y: 6
            width: 88; height: 8
            color: Pyro.bone2
            border.width: 2; border.color: Pyro.ink
        }
        // Char collar
        Rectangle {
            x: 84; y: 6
            width: 12; height: 8
            color: Pyro.coal
        }
        // Bulbous match head
        Rectangle {
            x: 94; y: 3
            width: 14; height: 14
            color: Pyro.ember
            border.width: 2; border.color: Pyro.ink
        }
        // Pixel flame
        Rectangle {
            x: 97; y: -12
            width: 8; height: 14
            color: Pyro.flame
        }
        Rectangle {
            x: 99; y: -7
            width: 4; height: 8
            color: Pyro.core
        }
    }

    // Mini OSD slab below
    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 52
        width: 158
        height: 40

        Chamfer { x: 3; y: 3; width: parent.width; height: parent.height; cut: 5; fill: Pyro.ink; strokeW: 0 }
        Chamfer { anchors.fill: parent; cut: 5; fill: Pyro.char1; strokeColor: Pyro.ink; strokeW: 2 }

        Label {
            x: 10; y: 6
            voice: "mono"; size: 9; color: Pyro.bone
            text: "VOL"
        }
        Label {
            anchors { right: parent.right; rightMargin: 10 }
            y: 6
            voice: "mono"; size: 10; color: Pyro.core
            text: "75%"
        }
        Row {
            x: 10; y: 24; spacing: 2
            Repeater {
                model: 12
                delegate: Rectangle {
                    required property int index
                    width: 9; height: 8
                    color: index >= 9 ? Pyro.char2
                        : (index < 3 ? Pyro.blood
                        : (index < 6 ? Pyro.ember : Pyro.flame))
                }
            }
        }
    }
}
