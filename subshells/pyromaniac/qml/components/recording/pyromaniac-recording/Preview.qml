/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../../theme"
import "../../../primitives"

Rectangle {
    implicitWidth: 220; implicitHeight: 88; color: Pyro.char0
    Item {
        anchors.centerIn: parent; width: 162; height: 36
        Chamfer { x: 3; y: 3; width: parent.width; height: parent.height; cut: 5; fill: Pyro.ink; strokeW: 0 }
        Chamfer { anchors.fill: parent; cut: 5; fill: Pyro.char1; strokeColor: Pyro.ember; strokeW: 2 }
        Rectangle { x: 12; y: 12; width: 12; height: 12; color: Pyro.ember; border.width: 2; border.color: Pyro.ink }
        Label { x: 32; y: 11; voice: "mono"; size: 11; color: Pyro.bone; text: "01:24" }
        Rectangle { x: 96; y: 9; width: 22; height: 18; color: Pyro.char2; border.width: 1; border.color: Pyro.ink }
        Rectangle { x: 126; y: 9; width: 22; height: 18; color: Pyro.blood; border.width: 1; border.color: Pyro.ink }
    }
}
