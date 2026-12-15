/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../../theme"
import "../../primitives"

Item {
    id: root

    width: 108
    height: 108

    signal upClicked()
    signal downClicked()
    signal leftClicked()
    signal rightClicked()
    signal centerClicked()
    signal hoveredText(string text)

    property string activeDir: ""

    function flashDirection(dir) {
        activeDir = dir;
        flashTimer.restart();
    }

    Timer {
        id: flashTimer
        interval: 130
        onTriggered: root.activeDir = ""
    }

    readonly property real targetShiftX: activeDir === "left" ? -3.0 : (activeDir === "right" ? 3.0 : 0.0)
    readonly property real targetShiftY: activeDir === "up" ? -3.0 : (activeDir === "down" ? 3.0 : 0.0)
    readonly property real targetScale: activeDir.length > 0 ? 0.95 : 1.0

    ValenSpring {
        id: sxSpring
        stiffness: Motion.springSquish.stiffness
        dampingRatio: Motion.springSquish.dampingRatio
        target: root.targetShiftX
        Component.onCompleted: snapTo(0)
    }

    ValenSpring {
        id: sySpring
        stiffness: Motion.springSquish.stiffness
        dampingRatio: Motion.springSquish.dampingRatio
        target: root.targetShiftY
        Component.onCompleted: snapTo(0)
    }

    ValenSpring {
        id: scSpring
        stiffness: Motion.springSquish.stiffness
        dampingRatio: Motion.springSquish.dampingRatio
        target: root.targetScale
        Component.onCompleted: snapTo(1.0)
    }

    Item {
        anchors.fill: parent
        x: sxSpring.value
        y: sySpring.value
        scale: scSpring.value

        Image {
            anchors.fill: parent
            source: Qt.resolvedUrl("../../assets/synth/dpad_dark.webp")
            fillMode: Image.PreserveAspectFit
            smooth: true
            mipmap: true
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 22
            width: 5; height: 5; radius: 2.5
            color: root.activeDir === "up" ? ValenPalette.primary : "#38FFFFFF"
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 22
            width: 5; height: 5; radius: 2.5
            color: root.activeDir === "down" ? ValenPalette.primary : "#38FFFFFF"
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: 22
            width: 5; height: 5; radius: 2.5
            color: root.activeDir === "left" ? ValenPalette.primary : "#38FFFFFF"
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: 22
            width: 5; height: 5; radius: 2.5
            color: root.activeDir === "right" ? ValenPalette.primary : "#38FFFFFF"
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: root.hoveredText("D-Pad · Navigate list & switch banks")
        onExited: root.hoveredText("")
        onPressed: function(mouse) {
            var dx = mouse.x - width * 0.5;
            var dy = mouse.y - height * 0.5;
            var dist = Math.sqrt(dx * dx + dy * dy);
            if (dist < width * 0.16) {
                root.flashDirection("center");
                root.centerClicked();
            } else if (Math.abs(dx) > Math.abs(dy)) {
                if (dx < 0) { root.flashDirection("left"); root.leftClicked(); }
                else { root.flashDirection("right"); root.rightClicked(); }
            } else {
                if (dy < 0) { root.flashDirection("up"); root.upClicked(); }
                else { root.flashDirection("down"); root.downClicked(); }
            }
        }
    }
}
