/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

// Exact Footer.png etched 2px highlight + 1px gap + 2px shadow divider
Item {
    id: div
    property bool vertical: true

    implicitWidth: vertical ? 5 : 100
    implicitHeight: vertical ? 28 : 5

    Rectangle {
        visible: div.vertical
        x: 0
        y: 0
        width: 2
        height: parent.height
        color: WindosePalette.bevelLight
    }
    Rectangle {
        visible: div.vertical
        x: 3
        y: 0
        width: 2
        height: parent.height
        color: WindosePalette.bevelDark
    }

    Rectangle {
        visible: !div.vertical
        x: 0
        y: 0
        width: parent.width
        height: 2
        color: WindosePalette.bevelDark
    }
    Rectangle {
        visible: !div.vertical
        x: 0
        y: 2
        width: parent.width
        height: 2
        color: WindosePalette.bevelLight
    }
}
