/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../../theme"
import "../../../primitives"

Rectangle {
    implicitWidth: 220; implicitHeight: 112; color: Pyro.char0
    Item {
        anchors.centerIn: parent; width: 156; height: 74
        Chamfer { x: 4; y: 4; width: parent.width; height: parent.height; cut: 7; fill: Pyro.ink; strokeW: 0 }
        Chamfer { anchors.fill: parent; cut: 7; fill: Pyro.char1; strokeColor: Pyro.flame; strokeW: 2 }
        Label { x: 12; y: 10; voice: "display"; size: 11; color: Pyro.bone; text: "AUTHORIZE" }
        Rectangle {
            x: 12; y: 30; width: 132; height: 18; color: Pyro.ink; border.width: 1; border.color: Pyro.core
            Row {
                anchors { left: parent.left; leftMargin: 6; verticalCenter: parent.verticalCenter }
                spacing: 4
                Repeater {
                    model: 6
                    delegate: Rectangle { required property int index; width: 6; height: 8; color: index > 3 ? Pyro.core : (index > 1 ? Pyro.flame : Pyro.ember) }
                }
            }
        }
        Rectangle { x: 64; y: 54; width: 80; height: 12; color: Pyro.ember }
    }
}
