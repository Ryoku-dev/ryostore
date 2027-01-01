/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../../theme"
import "../../../primitives"

// Lightweight static preview thumbnail for Ryoku Settings wallpaper picker selector.
Rectangle {
    implicitWidth: 220
    implicitHeight: 124
    color: Pyro.char0

    // Left charred card
    Rectangle {
        x: 34; y: 24; width: 58; height: 42
        rotation: -14
        color: Pyro.coal
        border.width: 2; border.color: Pyro.ember
    }
    // Right charred card
    Rectangle {
        x: 128; y: 24; width: 58; height: 42
        rotation: 14
        color: Pyro.coal
        border.width: 2; border.color: Pyro.flame
    }
    // Center unburned hero card
    Rectangle {
        x: 72; y: 12; width: 76; height: 52
        color: Pyro.char2
        border.width: 3; border.color: Pyro.core
    }
    // Hand silhouette rising below
    Image {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: -6 }
        height: 62
        fillMode: Image.PreserveAspectFit
        source: Qt.resolvedUrl("../../../assets/hand.png")
        smooth: false
    }
}
