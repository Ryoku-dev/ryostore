/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Item {
    id: root

    property bool active: true
    property real pourProgress: 1.0
    property real seed: 1.73
    property color paintInk: ValenPalette.primary
    property real waveAmplitude: 11.0
    property real dripMax: 155.0
    property var easingCurve: [0.35, 0.16, 0.16, 1.0, 1.0, 1.0]
    property real startProgress: 0.035

    default property alias contentData: pageContainer.data

    readonly property bool animating: pourAnim.running || startTick.running
    readonly property bool _shaderActive: active && pourProgress < 0.999 && width > 4 && height > 4

    signal pourFinished()

    function triggerPour(newSeed) {
        if (newSeed !== undefined) seed = newSeed;
        startTick.stop();
        if (Motion.reducedMotion || !active) {
            pourAnim.stop();
            pourProgress = 1.0;
            pourFinished();
            return;
        }
        pourProgress = root.startProgress;
        startTick.restart();
    }

    Timer {
        id: startTick
        interval: 16
        repeat: false
        onTriggered: pourAnim.restart()
    }

    NumberAnimation {
        id: pourAnim
        target: root
        property: "pourProgress"
        from: root.startProgress
        to: 1.0
        duration: Motion.pourMs
        easing.type: Easing.BezierSpline
        easing.bezierCurve: root.easingCurve
        onFinished: root.pourFinished()
    }

    Item {
        id: pageContainer
        anchors.fill: parent
        visible: !root.active || root.pourProgress > 0.0 || root._shaderActive

        layer.enabled: root._shaderActive
        layer.smooth: false
        layer.effect: ShaderEffect {
            property vector2d uSize: Qt.vector2d(root.width, root.height)
            property real uProgress: root.pourProgress
            property real uLead: Math.min(1.0, root.pourProgress + (Motion.pourLead > 0 ? Motion.pourLead : 0.045))
            property real uSeed: root.seed
            property color uPaintColor: root.paintInk
            property real uWaveAmp: root.waveAmplitude
            property real uDripMax: root.dripMax

            fragmentShader: Qt.resolvedUrl("../shaders/pour_mask.frag.qsb")
        }
    }
}
