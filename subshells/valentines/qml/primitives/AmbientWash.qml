/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Item {
    id: root

    property bool drift: true
    property bool lit: true
    property real fade: 1.0
    property real strength: 1.0
    property point pourOrigin: Qt.point(0.25, 0.25)
    property bool animatePour: true

    property color _prevFloor: ValenPalette.washFloor
    property color _prevHigh: ValenPalette.washHigh
    property color _prevMid: ValenPalette.washMid
    property color _prevLow: ValenPalette.washLow
    property real _pourProgress: 1.0
    property real _pourSeed: 1.0
    property real _time: 0.0
    property real _light: lit ? 1.0 : Motion.pausedLight

    Behavior on _light {
        NumberAnimation {
            duration: root.lit ? Motion.lightsUpMs : Motion.lightsDownMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root.lit ? Motion.curveEnter : Motion.curveStandard
        }
    }

    function triggerPour(originNorm) {
        if (originNorm !== undefined) pourOrigin = originNorm;
        if (!animatePour || Motion.reducedMotion || !visible) {
            _pourProgress = 1.0;
            return;
        }
        _prevFloor = washEffect.uFloor;
        _prevHigh = washEffect.uPoolHigh;
        _prevMid = washEffect.uPoolMid;
        _prevLow = washEffect.uPoolLow;
        _pourSeed += 1.37;
        pourAnim.restart();
    }

    Connections {
        target: ValenPalette
        function onSeedRepainted() {
            root.triggerPour();
        }
    }

    NumberAnimation {
        id: pourAnim
        target: root
        property: "_pourProgress"
        from: 0.0
        to: 1.0
        duration: Motion.repaintMs
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveEnter
    }

    FrameAnimation {
        running: root.visible && root.drift && !Motion.reducedMotion && root.opacity > 0.01
        onTriggered: {
            root._time = (root._time + frameTime) % Motion.ambientLoopSeconds;
        }
    }

    ShaderEffect {
        id: washEffect
        anchors.fill: parent
        property vector2d uSize: Qt.vector2d(width, height)
        property color uFloor: ValenPalette.washFloor
        property color uPoolHigh: ValenPalette.washHigh
        property color uPoolMid: ValenPalette.washMid
        property color uPoolLow: ValenPalette.washLow
        property color uBg: ValenPalette.background
        property color uPrevFloor: root._prevFloor
        property color uPrevHigh: root._prevHigh
        property color uPrevMid: root._prevMid
        property color uPrevLow: root._prevLow
        property vector2d uOrigin: Qt.vector2d(root.pourOrigin.x, root.pourOrigin.y)
        property real uTime: root._time
        property real uPour: root._pourProgress
        property real uLight: root._light
        property real uFade: root.fade
        property real uStrength: root.strength
        property real uPourSeed: root._pourSeed

        fragmentShader: Qt.resolvedUrl("../shaders/ambient_wash.frag.qsb")
    }
}
