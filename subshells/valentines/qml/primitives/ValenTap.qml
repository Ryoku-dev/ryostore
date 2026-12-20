/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Item {
    id: root

    property real radius: Dimens.radiusPill
    property bool enabled: true
    property bool showHighlight: true
    property color baseColor: "transparent"
    property int acceptedButtons: Qt.LeftButton
    property bool acceptWheel: false
    readonly property bool hovered: enabled && mouse.containsMouse
    readonly property bool pressed: enabled && mouse.pressed

    signal clicked(var mouseEvent)
    signal rightClicked()
    signal middleClicked()
    signal wheelDelta(int angleY)

    default property alias contentData: contentHost.data

    ValenSpring {
        id: scaleSpring
        stiffness: Motion.springSquish.stiffness
        dampingRatio: Motion.springSquish.dampingRatio
        target: root.pressed ? Motion.pressedScale : 1.0
        Component.onCompleted: snapTo(1.0)
    }

    property real _hoverAlpha: pressed ? 0.10 : (hovered ? 0.06 : 0.0)
    Behavior on _hoverAlpha {
        NumberAnimation {
            duration: Motion.pressMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.curveStandard
        }
    }

    Item {
        anchors.fill: parent
        scale: scaleSpring.value

        Rectangle {
            anchors.fill: parent
            radius: Math.min(root.radius, Math.min(width, height) * 0.5)
            color: root.baseColor
        }

        Rectangle {
            anchors.fill: parent
            visible: root.showHighlight
            radius: Math.min(root.radius, Math.min(width, height) * 0.5)
            color: Qt.rgba(1, 1, 1, root._hoverAlpha)
        }

        Item {
            id: contentHost
            anchors.fill: parent
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.enabled
        hoverEnabled: true
        acceptedButtons: root.acceptedButtons | Qt.RightButton | Qt.MiddleButton
        cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

        onClicked: (ev) => {
            if (ev.button === Qt.RightButton) root.rightClicked();
            else if (ev.button === Qt.MiddleButton) root.middleClicked();
            else root.clicked(ev);
        }
        onWheel: (ev) => {
            if (root.acceptWheel) {
                ev.accepted = true;
                root.wheelDelta(ev.angleDelta.y);
            } else {
                ev.accepted = false;
            }
        }
    }
}
