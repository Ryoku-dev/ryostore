/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../../theme"
import "../../../primitives"

Rectangle {
    implicitWidth: 220; implicitHeight: 112; color: Pyro.char0

    Item {
        anchors.centerIn: parent
        width: 176; height: 92

        Chamfer { x: 4; y: 4; width: parent.width; height: parent.height; cut: 7; fill: Pyro.ink; strokeW: 0 }
        Chamfer { anchors.fill: parent; cut: 7; fill: Pyro.char1; strokeColor: Pyro.ink; strokeW: 2 }

        Label { x: 10; y: 7; voice: "display"; size: 10; color: Pyro.bone; text: "MATCHBOX" }

        // Mini matchbox + pulled burning match silhouette
        Rectangle { x: 12; y: 26; width: 32; height: 54; color: Pyro.char2; border.width: 2; border.color: Pyro.ink }
        Rectangle { x: 18; y: 32; width: 4; height: 42; color: Pyro.bone2 }
        Rectangle { x: 26; y: 32; width: 4; height: 42; color: Pyro.bone2 }
        Rectangle { x: 34; y: 32; width: 4; height: 42; color: Pyro.bone2 }
        Rectangle { x: 18; y: 26; width: 4; height: 7; color: Pyro.blood }
        Rectangle { x: 26; y: 26; width: 4; height: 7; color: Pyro.ember }
        Rectangle { x: 34; y: 26; width: 4; height: 7; color: Pyro.flame }

        // Pulled match + flame
        Rectangle { x: 58; y: 36; width: 6; height: 42; color: Pyro.bone2; border.width: 1; border.color: Pyro.ink }
        Rectangle { x: 57; y: 29; width: 8; height: 9; color: Pyro.ember; border.width: 1; border.color: Pyro.ink }
        Rectangle { x: 58; y: 22; width: 6; height: 7; color: Pyro.flame }
        Rectangle { x: 59; y: 18; width: 4; height: 4; color: Pyro.core }

        // Console slats
        Column {
            x: 74; y: 28; spacing: 6
            Repeater {
                model: 4
                delegate: Rectangle {
                    required property int index
                    width: 88; height: 9
                    color: index === 0 ? Pyro.ember : Pyro.char2
                    border.width: 1; border.color: Pyro.ink
                }
            }
        }
    }
}
