/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../../theme"
import "../../../primitives"

// Lightweight static preview thumbnail for Ryoku Settings lockscreen picker.
Rectangle {
    implicitWidth: 220
    implicitHeight: 124
    color: Pyro.char0

    Image {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 12
        width: 72
        height: 62
        source: Qt.resolvedUrl("../../../assets/ryoku-logo.png")
        fillMode: Image.PreserveAspectFit
        smooth: false
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 62
        width: 68
        height: 6
        color: Pyro.ember
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 66
        width: 50
        height: 4
        color: Pyro.core
    }

    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 84
        width: 128
        height: 22
        Chamfer { x: 2; y: 2; width: parent.width; height: parent.height; cut: 4; fill: Pyro.ink; strokeW: 0 }
        Chamfer { anchors.fill: parent; cut: 4; fill: Pyro.char1; strokeColor: Pyro.ink; strokeW: 2 }
        Row {
            anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
            spacing: 4
            Repeater {
                model: 7
                delegate: Rectangle {
                    required property int index
                    width: 6; height: 8
                    color: index < 2 ? Pyro.ember : (index < 5 ? Pyro.flame : Pyro.core)
                }
            }
        }
    }
}
