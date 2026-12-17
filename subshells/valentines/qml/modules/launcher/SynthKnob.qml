/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../../theme"
import "../../primitives"

Item {
    id: root

    property bool hero: false
    property string label: ""
    property var detentLabels: []
    property int currentIndex: 0
    property real continuousAngle: 0
    property bool continuous: false
    property string hoverReadout: ""

    signal stepped(int delta)
    signal clicked()
    signal hoveredText(string text)

    width: hero ? 126 : 92
    height: hero ? 126 : 92

    readonly property real targetAngle: {
        if (continuous) return continuousAngle;
        var n = Math.max(1, detentLabels.length);
        if (n <= 1) return 0;
        var span = 220.0;
        return -span * 0.5 + (currentIndex / (n - 1)) * span;
    }

    ValenSpring {
        id: angleSpring
        stiffness: Motion.springLiquid.stiffness
        dampingRatio: Motion.springLiquid.dampingRatio
        target: root.targetAngle
        Component.onCompleted: snapTo(root.targetAngle)
    }

    ValenSpring {
        id: pressSpring
        stiffness: Motion.springSquish.stiffness
        dampingRatio: Motion.springSquish.dampingRatio
        target: knobArea.pressed ? 0.93 : (knobArea.containsMouse ? 1.03 : 1.0)
        Component.onCompleted: snapTo(1.0)
    }

    Repeater {
        model: root.continuous ? 0 : root.detentLabels.length
        Rectangle {
            required property int index
            readonly property int total: Math.max(2, root.detentLabels.length)
            readonly property real deg: -110.0 + (index / (total - 1)) * 220.0
            readonly property real rad: (deg - 90.0) * Math.PI / 180.0
            readonly property real orbit: root.width * 0.56
            readonly property bool isCurrent: index === root.currentIndex
            x: root.width * 0.5 + Math.cos(rad) * orbit - width * 0.5
            y: root.height * 0.5 + Math.sin(rad) * orbit - height * 0.5
            width: isCurrent ? 7 : 5
            height: width
            radius: width * 0.5
            color: isCurrent ? ValenPalette.primary : "#52141016"
            border.width: 1
            border.color: isCurrent ? "#AAFFFFFF" : "#38000000"
        }
    }

    Text {
        visible: root.label.length > 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: root.hero ? 5 : 2
        text: root.label
        color: "#D818121B"
        font.family: Type.uiFamily
        font.weight: Font.DemiBold
        font.pixelSize: 10
    }

    Item {
        anchors.fill: parent
        scale: pressSpring.value

        Image {
            anchors.fill: parent
            source: Qt.resolvedUrl("../../assets/synth/" + (root.hero ? "knob_hero.webp" : "knob_small.webp"))
            fillMode: Image.PreserveAspectFit
            smooth: true
            mipmap: true
        }

        Item {
            anchors.fill: parent
            rotation: angleSpring.value

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: root.hero ? parent.height * 0.17 : parent.height * 0.22
                width: root.hero ? 6 : 4.5
                height: root.hero ? 12 : 16
                radius: width * 0.5
                color: root.hero ? ValenPalette.primary : "#2A242D"
                border.width: 1
                border.color: root.hero ? "#CCFFFFFF" : "#55FFFFFF"
            }
        }
    }

    MouseArea {
        id: knobArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onEntered: {
            if (root.hoverReadout.length > 0) root.hoveredText(root.hoverReadout);
        }
        onExited: root.hoveredText("")
        onClicked: root.clicked()
        onWheel: function(wheel) {
            if (wheel.angleDelta.y === 0) return;
            root.stepped(wheel.angleDelta.y > 0 ? -1 : 1);
            wheel.accepted = true;
        }
    }
}
