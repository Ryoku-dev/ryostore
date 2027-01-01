/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../../theme"
import "../../../primitives"

// Lightweight static preview thumbnail for Ryoku Settings notifications picker.
Rectangle {
    implicitWidth: 220
    implicitHeight: 112
    color: Pyro.char0

    // Stylized outer pixel flame pips around preview card
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 16
        spacing: 8
        Repeater {
            model: 9
            delegate: Rectangle {
                required property int index
                width: 10
                height: (index % 2 === 0) ? 14 : 8
                y: (index % 2 === 0) ? 0 : 6
                color: (index % 3 === 0) ? Pyro.core : (index % 2 === 0 ? Pyro.flame : Pyro.ember)
            }
        }
    }

    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 28
        width: 176
        height: 58

        Chamfer { x: 3; y: 3; width: parent.width; height: parent.height; cut: 6; fill: Pyro.ink; strokeW: 0 }
        Chamfer { anchors.fill: parent; cut: 6; fill: Pyro.char1; strokeColor: Pyro.ink; strokeW: 2 }

        Label { x: 14; y: 9; voice: "mono"; size: 8; color: Pyro.flame; text: "pyromaniac" }
        Label { x: 14; y: 22; voice: "label"; size: 11; color: Pyro.bone; text: "Match struck" }
        Label { x: 14; y: 37; voice: "mono"; size: 8; color: Pyro.ash; text: "Card text stays clear" }

        // Mini fuse bar
        Rectangle { x: 8; y: 51; width: 120; height: 3; color: Pyro.flame }
        Rectangle { x: 126; y: 50; width: 4; height: 5; color: Pyro.hot }
    }
}
