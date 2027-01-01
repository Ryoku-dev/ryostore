/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../../theme"
import "../../../primitives"

Rectangle {
    implicitWidth: 220; implicitHeight: 112; color: Pyro.char0
    Item {
        anchors.centerIn: parent; width: 184; height: 64
        Chamfer { x: 4; y: 4; width: parent.width; height: parent.height; cut: 6; fill: Pyro.ink; strokeW: 0 }
        Chamfer { anchors.fill: parent; cut: 6; fill: Pyro.char1; strokeColor: Pyro.ink; strokeW: 2 }
        Row {
            anchors.centerIn: parent; spacing: 5
            Repeater {
                model: 5
                delegate: Rectangle {
                    required property int index
                    width: 28; height: 38
                    color: index === 0 ? Pyro.ember : Pyro.char0
                    border.width: 2; border.color: index === 0 ? Pyro.core : Pyro.ink
                }
            }
        }
    }
}
