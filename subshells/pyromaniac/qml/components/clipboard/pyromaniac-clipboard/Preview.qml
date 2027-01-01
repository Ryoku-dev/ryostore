/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../../theme"
import "../../../primitives"

Rectangle {
    implicitWidth: 220; implicitHeight: 112; color: Pyro.char0
    Item {
        anchors.centerIn: parent; width: 184; height: 84
        Chamfer { x: 4; y: 4; width: parent.width; height: parent.height; cut: 6; fill: Pyro.ink; strokeW: 0 }
        Chamfer { anchors.fill: parent; cut: 6; fill: Pyro.char1; strokeColor: Pyro.ink; strokeW: 2 }
        Label { x: 10; y: 7; voice: "display"; size: 10; color: Pyro.bone; text: "CLIP" }
        // Left index slips
        Rectangle { x: 10; y: 24; width: 72; height: 15; color: Pyro.ember; border.width: 1; border.color: Pyro.core }
        Rectangle { x: 10; y: 43; width: 72; height: 15; color: Pyro.char0; border.width: 1; border.color: Pyro.ink }
        Rectangle { x: 10; y: 62; width: 72; height: 15; color: Pyro.char0; border.width: 1; border.color: Pyro.ink }
        // Divider
        Rectangle { x: 88; y: 24; width: 2; height: 53; color: Pyro.ink }
        // Right preview pane + COPY button
        Rectangle { x: 96; y: 24; width: 78; height: 35; color: Pyro.ink; border.width: 1; border.color: Pyro.char3 }
        Rectangle { x: 96; y: 63; width: 78; height: 14; color: Pyro.ember }
    }
}
