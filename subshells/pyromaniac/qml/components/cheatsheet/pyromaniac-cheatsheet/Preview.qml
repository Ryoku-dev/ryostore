/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../../theme"
import "../../../primitives"

Rectangle {
    implicitWidth: 220; implicitHeight: 112; color: Pyro.char0
    Item {
        anchors.centerIn: parent; width: 176; height: 82
        Chamfer { x: 4; y: 4; width: parent.width; height: parent.height; cut: 6; fill: Pyro.ink; strokeW: 0 }
        Chamfer { anchors.fill: parent; cut: 6; fill: Pyro.char1; strokeColor: Pyro.ink; strokeW: 2 }
        Label { x: 10; y: 7; voice: "display"; size: 10; color: Pyro.bone; text: "KEY MAP" }
        Grid {
            x: 10; y: 26; columns: 2; spacing: 6
            Repeater {
                model: 6
                delegate: Rectangle {
                    required property int index
                    width: 75; height: 12
                    color: Pyro.char0; border.width: 1; border.color: Pyro.char3
                    Rectangle { x: 2; y: 2; width: 28; height: 8; color: Pyro.core }
                }
            }
        }
    }
}
