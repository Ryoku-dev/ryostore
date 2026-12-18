/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../../theme"

Item {
    id: root

    property real radius: 12
    property color tintTop: ValenPalette.withAlpha(ValenPalette.container, 0.72)
    property color tintBottom: ValenPalette.withAlpha(ValenPalette.washFloor, 0.90)
    property color bounceTint: ValenPalette.withAlpha(ValenPalette.primary, 0.28)
    property color borderColor: ValenPalette.withAlpha(ValenPalette.primary, 0.65)
    property real borderWidth: 1.0
    property real glossOpacity: 0.42
    property bool horizonSplit: true
    property bool sunken: false
    property real innerBevelAlpha: 0.34

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.tintTop }
            GradientStop { position: 0.52; color: root.tintBottom }
            GradientStop { position: 1.0; color: root.sunken ? root.tintTop : Qt.tint(root.tintBottom, root.bounceTint) }
        }
        border.width: root.borderWidth
        border.color: root.borderColor
    }

    Item {
        anchors.fill: parent
        anchors.margins: root.borderWidth
        clip: true
        visible: !root.sunken && root.glossOpacity > 0.01

        Rectangle {
            width: parent.width
            height: root.horizonSplit ? Math.round(parent.height * 0.50) : Math.round(parent.height * 0.65)
            radius: Math.max(0, root.radius - root.borderWidth)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, root.glossOpacity) }
                GradientStop { position: 0.85; color: Qt.rgba(1, 1, 1, root.glossOpacity * 0.24) }
                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, root.horizonSplit ? root.glossOpacity * 0.10 : 0.0) }
            }
        }
    }

    Rectangle {
        visible: root.sunken
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 1
        height: Math.min(12, parent.height * 0.4)
        radius: Math.max(0, root.radius - 1)
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#78000000" }
            GradientStop { position: 1.0; color: "#00000000" }
        }
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: root.borderWidth
        radius: Math.max(0, root.radius - root.borderWidth)
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, root.sunken ? 0.14 : root.innerBevelAlpha)
    }
}
