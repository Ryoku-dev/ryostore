/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

PanelWindow {
    id: launcherWin

    property var targetScreen: Runtime.targetScreen
    property bool openRequested: true
    screen: targetScreen

    readonly property var results: ipodBody.screenItem ? ipodBody.screenItem.results : []

    signal closeRequested()
    signal exitFinished()

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "valentines:launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    property real lift: Motion.reducedMotion ? 0 : 480
    property real tilt: Motion.reducedMotion ? 0 : 1.0
    property real scrimAlpha: Motion.reducedMotion ? 1.0 : 0.0
    property real backlight: Motion.reducedMotion ? 1.0 : 0.0
    property bool landscapeFlipped: false
    property real flipProgress: 0.0
    property bool isClosing: false
    property bool _exitEmitted: false
    property real _exitFade: 1.0

    readonly property bool isPocket: Settings.ipodPlacement === "pocket"
    readonly property bool isMoving: enterAnim.running || exitAnim.running || flipAnim.running

    Behavior on flipProgress {
        NumberAnimation {
            id: flipAnim
            duration: Motion.reducedMotion ? 120 : 420
            easing.type: Easing.OutBack
            easing.overshoot: 1.35
        }
    }

    function setQuery(text) {}

    function toggleLandscape() {
        landscapeFlipped = !landscapeFlipped;
        flipProgress = landscapeFlipped ? 1.0 : 0.0;
    }

    function _finishExit() {
        if (_exitEmitted) return;
        _exitEmitted = true;
        reducedExit.stop();
        exitFinished();
    }

    function _resetEnter() {
        _exitEmitted = false;
        reducedExit.stop();
        _exitFade = 1.0;
        if (Motion.reducedMotion) {
            lift = 0; tilt = 0; scrimAlpha = 1; backlight = 1;
        } else {
            enterAnim.restart();
        }
        focusTimer.restart();
    }

    function beginClose() {
        if (isClosing) return;
        isClosing = true;
        closeRequested();
        enterAnim.stop();
        if (Motion.reducedMotion) {
            reducedExit.restart();
            return;
        }
        exitAnim.restart();
    }

    onOpenRequestedChanged: {
        if (!openRequested && !isClosing) {
            beginClose();
        } else if (openRequested && isClosing) {
            isClosing = false;
            exitAnim.stop();
            _resetEnter();
        }
    }

    Component.onCompleted: {
        _exitEmitted = false;
        _exitFade = 1.0;
        ipodBody.screenItem.reset();
        if (!Motion.reducedMotion) {
            enterAnim.restart();
        } else {
            lift = 0; tilt = 0; scrimAlpha = 1; backlight = 1;
        }
        focusTimer.restart();
    }

    Timer {
        id: focusTimer
        interval: 40
        onTriggered: ipodBody.screenItem.focusInput()
    }

    ParallelAnimation {
        id: enterAnim

        NumberAnimation {
            target: launcherWin
            property: "scrimAlpha"
            to: 1.0
            duration: 280
            easing.type: Easing.OutCubic
        }

        SequentialAnimation {
            NumberAnimation { target: launcherWin; property: "lift"; to: -32; duration: 270; easing.type: Easing.OutQuart }
            NumberAnimation { target: launcherWin; property: "lift"; to: 0; duration: 160; easing.type: Easing.InOutSine }
            NumberAnimation { target: launcherWin; property: "lift"; to: -6; duration: 100; easing.type: Easing.OutQuad }
            NumberAnimation { target: launcherWin; property: "lift"; to: 0; duration: 100; easing.type: Easing.InQuad }
        }

        NumberAnimation {
            target: launcherWin
            property: "tilt"
            to: 0.0
            duration: 780
            easing.type: Easing.OutElastic
            easing.amplitude: 1.0
            easing.period: 0.42
        }

        SequentialAnimation {
            PauseAnimation { duration: 90 }
            NumberAnimation {
                target: launcherWin
                property: "backlight"
                from: 0.0
                to: 1.0
                duration: 260
                easing.type: Easing.OutCubic
            }
        }
    }

    ParallelAnimation {
        id: exitAnim
        onFinished: launcherWin._finishExit()

        NumberAnimation {
            target: launcherWin
            property: "scrimAlpha"
            to: 0.0
            duration: 320
            easing.type: Easing.InCubic
        }

        NumberAnimation {
            target: launcherWin
            property: "backlight"
            to: 0.0
            duration: 180
            easing.type: Easing.InQuad
        }

        SequentialAnimation {
            NumberAnimation { target: launcherWin; property: "lift"; to: -20; duration: 105; easing.type: Easing.OutQuad }
            NumberAnimation { target: launcherWin; property: "lift"; to: 560; duration: 310; easing.type: Easing.InCubic }
        }

        NumberAnimation {
            target: launcherWin
            property: "tilt"
            to: 1.0
            duration: 390
            easing.type: Easing.InQuad
        }
    }

    SequentialAnimation {
        id: reducedExit
        NumberAnimation {
            target: launcherWin; property: "_exitFade"
            to: 0.0; duration: Motion.reducedMs; easing.type: Easing.Linear
        }
        ScriptAction { script: launcherWin._finishExit() }
    }

    HoverHandler {
        id: winHover
        enabled: Settings.ipodPointerTilt && !Motion.reducedMotion
    }

    readonly property real ptrNx: (winHover.hovered && width > 1)
        ? Math.max(-1, Math.min(1, (winHover.point.position.x / width) * 2.0 - 1.0)) : 0.0
    readonly property real ptrNy: (winHover.hovered && height > 1)
        ? Math.max(-1, Math.min(1, (winHover.point.position.y / height) * 2.0 - 1.0)) : 0.0

    ValenSpring {
        id: tiltYawSpring
        stiffness: Motion.springLean.stiffness
        dampingRatio: Motion.springLean.dampingRatio
        target: (Settings.ipodPointerTilt && !launcherWin.isMoving && !launcherWin.landscapeFlipped) ? (-launcherWin.ptrNx * 6.5) : 0.0
    }

    ValenSpring {
        id: tiltPitchSpring
        stiffness: Motion.springLean.stiffness
        dampingRatio: Motion.springLean.dampingRatio
        target: (Settings.ipodPointerTilt && !launcherWin.isMoving && !launcherWin.landscapeFlipped) ? (launcherWin.ptrNy * 4.5) : 0.0
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0.01, 0.01, 0.015, (launcherWin.isPocket ? 0.36 : 0.64) * launcherWin.scrimAlpha)
        opacity: launcherWin._exitFade

        AmbientWash {
            anchors.fill: parent
            opacity: (launcherWin.isPocket ? 0.16 : 0.30) * launcherWin.scrimAlpha
            lit: true
            strength: 0.75 * Settings.washStrength
            pourOrigin: Qt.point(launcherWin.isPocket ? 0.22 : 0.50, 0.50)
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (!ipodBody.holdLocked) launcherWin.beginClose();
            }
        }
    }

    readonly property real ipodScale: {
        var availH = Math.max(420, height - 110);
        var availW = Math.max(420, width - 110);
        var baseS = Math.min(availH / Math.max(1, ipodBody.height), availW / Math.max(1, ipodBody.width));
        return Math.min(launcherWin.isPocket ? 0.78 : 0.84, baseS);
    }

    Item {
        id: ipodContainer
        width: ipodBody.width * launcherWin.ipodScale
        height: ipodBody.height * launcherWin.ipodScale
        opacity: launcherWin._exitFade

        x: launcherWin.isPocket
            ? (38 + launcherWin.flipProgress * 120)
            : ((parent.width - width) * 0.5)
        y: (launcherWin.isPocket
            ? (parent.height - height + 44 - launcherWin.flipProgress * 64)
            : ((parent.height - height) * 0.5)) + launcherWin.lift

        Behavior on x { NumberAnimation { duration: 360; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveEnter } }

        IpodBody {
            id: ipodBody
            anchors.centerIn: parent
            scale: launcherWin.ipodScale
            renderScale: launcherWin.ipodScale
            moving: launcherWin.isMoving
            backlight: launcherWin.backlight

            yaw: 20 * (1.0 - launcherWin.flipProgress * 0.75)
            pitch: 13 * (1.0 - launcherWin.flipProgress * 0.72)
            roll: 0
            yawOffset: (-8 * launcherWin.tilt) + tiltYawSpring.value
            pitchOffset: (11 * launcherWin.tilt) + tiltPitchSpring.value
            rollOffset: (13 * launcherWin.tilt) - (90 * launcherWin.flipProgress)
            landscapeMode: launcherWin.landscapeFlipped

            onPowerClicked: launcherWin.beginClose()
            onCloseRequested: launcherWin.beginClose()
            onToggleLandscapeRequested: launcherWin.toggleLandscape()
        }
    }

    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 24
        anchors.bottomMargin: 20
        spacing: 8
        opacity: launcherWin.scrimAlpha * 0.88 * launcherWin._exitFade

        ValenTap {
            width: placeLbl.implicitWidth + 24
            height: 32
            radius: 16
            baseColor: "#C8121116"
            onClicked: {
                Settings.ipodPlacement = (Settings.ipodPlacement === "center") ? "pocket" : "center";
            }
            Row {
                id: placeLbl
                anchors.centerIn: parent
                spacing: 6
                MaterialIcon {
                    icon: launcherWin.isPocket ? "center_focus_strong" : "dock_to_left"
                    size: 15
                    color: ValenPalette.primary
                }
                Text {
                    text: launcherWin.isPocket ? "Center Stage" : "Pocket Corner"
                    color: ValenPalette.text2
                    font.family: Type.uiFamily
                    font.weight: Font.DemiBold
                    font.pixelSize: 12
                }
            }
        }

        ValenTap {
            width: finLbl.implicitWidth + 24
            height: 32
            radius: 16
            baseColor: "#C8121116"
            onClicked: {
                if (Settings.ipodFinish === "obsidian-pink") Settings.ipodFinish = "aluminum";
                else if (Settings.ipodFinish === "aluminum") Settings.ipodFinish = "tinted";
                else Settings.ipodFinish = "obsidian-pink";
            }
            Row {
                id: finLbl
                anchors.centerIn: parent
                spacing: 6
                MaterialIcon { icon: "auto_awesome"; size: 15; color: ValenPalette.primary }
                Text {
                    text: Settings.ipodFinish === "aluminum" ? "Aluminum" : (Settings.ipodFinish === "tinted" ? "Tinted" : "Obsidian")
                    color: ValenPalette.text2
                    font.family: Type.uiFamily
                    font.weight: Font.DemiBold
                    font.pixelSize: 12
                }
            }
        }
    }
}
