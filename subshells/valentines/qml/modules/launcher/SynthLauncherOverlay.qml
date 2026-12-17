/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

PanelWindow {
    id: synthWin

    property var targetScreen: Runtime.targetScreen
    property bool openRequested: true
    screen: targetScreen

    readonly property string query: synthBody.screenItem ? synthBody.screenItem.query : ""
    readonly property var results: synthBody.screenItem ? synthBody.screenItem.results : []

    signal closeRequested()
    signal exitFinished()

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "valentines:launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    property real lift: Motion.reducedMotion ? 0 : 120
    property real tiltIn: Motion.reducedMotion ? 0 : 1.0
    property real bodyScale: Motion.reducedMotion ? 1.0 : 0.90
    property real bodyOpacity: Motion.reducedMotion ? 1.0 : 0.0
    property real scrimAlpha: Motion.reducedMotion ? 1.0 : 0.0
    property real tubeOpen: Motion.reducedMotion ? 1.0 : 0.04
    property bool isClosing: false
    property bool _exitEmitted: false
    property real _exitFade: 1.0

    readonly property real fitScale: {
        var sw = Math.max(640, synthWin.width);
        var sh = Math.max(480, synthWin.height);
        return Math.min(1.0, (sw * 0.86) / 1040.0, (sh * 0.84) / 680.0);
    }

    function setQuery(text) {
        if (synthBody.screenItem) synthBody.screenItem.setQuery(text);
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
            lift = 0; tiltIn = 0; bodyScale = 1.0; bodyOpacity = 1.0; scrimAlpha = 1.0; tubeOpen = 1.0;
        } else {
            enterAnim.restart();
            pourKickTimer.restart();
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
        if (synthBody.screenItem) synthBody.screenItem.reset();
        if (!Motion.reducedMotion) {
            enterAnim.restart();
            pourKickTimer.restart();
        } else {
            lift = 0; tiltIn = 0; bodyScale = 1.0; bodyOpacity = 1.0; scrimAlpha = 1.0; tubeOpen = 1.0;
        }
        focusTimer.restart();
    }

    Timer {
        id: pourKickTimer
        interval: 120
        onTriggered: {
            if (!synthWin.isClosing && synthBody.screenItem) {
                synthBody.screenItem.playArrivalPour();
            }
        }
    }

    Timer {
        id: focusTimer
        interval: 25
        onTriggered: {
            if (synthBody.screenItem) synthBody.screenItem.focusSearch();
        }
    }

    ParallelAnimation {
        id: enterAnim
        NumberAnimation {
            target: synthWin; property: "scrimAlpha"
            from: 0.0; to: 1.0; duration: Motion.enterMs
            easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveEnter
        }
        NumberAnimation {
            target: synthWin; property: "bodyOpacity"
            from: 0.0; to: 1.0; duration: 180
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: synthWin; property: "lift"
            from: 110; to: 0; duration: Motion.kineticMs
            easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveKinetic
        }
        NumberAnimation {
            target: synthWin; property: "bodyScale"
            from: 0.90; to: 1.0; duration: Motion.kineticMs
            easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveKinetic
        }
        NumberAnimation {
            target: synthWin; property: "tiltIn"
            from: 1.0; to: 0.0; duration: Motion.kineticMs
            easing.type: Easing.OutCubic
        }
        SequentialAnimation {
            PauseAnimation { duration: 75 }
            NumberAnimation {
                target: synthWin; property: "tubeOpen"
                from: 0.04; to: 1.0; duration: Motion.tubeOnMs
                easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveEnter
            }
        }
    }

    SequentialAnimation {
        id: exitAnim
        ParallelAnimation {
            NumberAnimation {
                target: synthWin; property: "tubeOpen"
                to: 0.04; duration: 110
                easing.type: Easing.InCubic
            }
            NumberAnimation {
                target: synthWin; property: "lift"
                to: 90; duration: Motion.exitMs
                easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveExit
            }
            NumberAnimation {
                target: synthWin; property: "bodyScale"
                to: 0.92; duration: Motion.exitMs
                easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveExit
            }
            NumberAnimation {
                target: synthWin; property: "bodyOpacity"
                to: 0.0; duration: Motion.exitMs
                easing.type: Easing.InCubic
            }
            NumberAnimation {
                target: synthWin; property: "scrimAlpha"
                to: 0.0; duration: Motion.exitMs
                easing.type: Easing.InCubic
            }
        }
        ScriptAction { script: synthWin._finishExit() }
    }

    SequentialAnimation {
        id: reducedExit
        NumberAnimation {
            target: synthWin; property: "_exitFade"
            to: 0.0; duration: Motion.reducedMs; easing.type: Easing.Linear
        }
        ScriptAction { script: synthWin._finishExit() }
    }

    property real pointerNx: 0
    property real pointerNy: 0
    readonly property bool tiltEnabled: Settings.synthPointerTilt && !Motion.reducedMotion && !isClosing

    ValenSpring {
        id: yawSpring
        stiffness: Motion.springLean.stiffness
        dampingRatio: Motion.springLean.dampingRatio
        target: synthWin.tiltEnabled ? (synthWin.pointerNx * 4.5) : 0.0
    }

    ValenSpring {
        id: pitchSpring
        stiffness: Motion.springLean.stiffness
        dampingRatio: Motion.springLean.dampingRatio
        target: synthWin.tiltEnabled ? (-synthWin.pointerNy * 3.0) : 0.0
    }

    HoverHandler {
        id: globalHover
        enabled: synthWin.tiltEnabled
        onPointChanged: {
            if (synthWin.width < 1 || synthWin.height < 1) return;
            synthWin.pointerNx = Math.max(-1, Math.min(1, (point.position.x / synthWin.width) * 2.0 - 1.0));
            synthWin.pointerNy = Math.max(-1, Math.min(1, (point.position.y / synthWin.height) * 2.0 - 1.0));
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#66050408"
        opacity: synthWin.scrimAlpha * synthWin._exitFade

        MouseArea {
            anchors.fill: parent
            onClicked: synthWin.beginClose()
        }
    }

    Item {
        id: synthStage
        anchors.centerIn: parent
        anchors.verticalCenterOffset: synthWin.lift
        width: synthBody.width
        height: synthBody.height
        scale: synthWin.bodyScale
        opacity: synthWin.bodyOpacity * synthWin._exitFade

        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (synthBody.screenItem) synthBody.screenItem.focusSearch();
            }
        }

        SynthBody {
            id: synthBody
            uiScale: synthWin.fitScale
            active: !synthWin.isClosing
            tubeOpen: synthWin.tubeOpen
            yawOffset: yawSpring.value
            pitchOffset: pitchSpring.value + synthWin.tiltIn * 9.0
            rollOffset: -synthWin.tiltIn * 1.4

            onCloseRequested: synthWin.beginClose()
            onAppLaunched: synthWin.beginClose()
        }
    }
}
