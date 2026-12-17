/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Effects
import "../theme"
import "../services"

Item {
    id: root

    property url source: ""
    property string direction: "bottom"
    property real radius: Dimens.radiusCard
    property real strength: 0.62
    property real fadeStart: 0.18
    property real fadeEnd: 0.82
    property real insetPx: 2.0
    property bool lit: true

    readonly property bool hasArt: String(source || "").length > 0 && coverImg.status === Image.Ready
    readonly property real _dirCode: direction === "right" ? 0.0 : (direction === "top" ? 2.0 : 1.0)
    readonly property real _litMul: lit ? 1.0 : 0.60

    property real _effectiveMul: _litMul
    Behavior on _effectiveMul {
        NumberAnimation {
            duration: root.lit ? Motion.lightsUpMs : Motion.lightsDownMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root.lit ? Motion.curveEnter : Motion.curveStandard
        }
    }

    opacity: hasArt ? 1.0 : 0.0
    visible: String(source || "").length > 0
    Behavior on opacity {
        NumberAnimation {
            duration: Motion.artworkCrossfadeMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.curveStandard
        }
    }

    onVisibleChanged: if (visible) _refreshBlur()

    function _refreshBlur() {
        if (coverImg.status === Image.Ready && blurW > 8 && blurH > 8) {
            coverSrc.scheduleUpdate();
            blurTick.restart();
        }
    }

    Timer {
        id: blurTick
        interval: 32
        repeat: false
        onTriggered: {
            coverSrc.scheduleUpdate();
            blurredTex.scheduleUpdate();
        }
    }

    Component.onCompleted: _refreshBlur()

    readonly property int blurW: Math.max(96, Math.min(320, Math.round(root.width * 0.65)))
    readonly property int blurH: Math.max(64, Math.min(320, Math.round(root.height * 0.72)))

    onBlurWChanged: _refreshBlur()
    onBlurHChanged: _refreshBlur()
    onSourceChanged: _refreshBlur()

    Image {
        id: coverImg
        width: root.blurW
        height: root.blurH
        visible: false
        source: root.source
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        smooth: true
        sourceSize: Qt.size(256, 256)
        onStatusChanged: if (status === Image.Ready) root._refreshBlur()
    }

    ShaderEffectSource {
        id: coverSrc
        sourceItem: coverImg
        width: root.blurW
        height: root.blurH
        live: false
        smooth: true
        visible: false
    }

    MultiEffect {
        id: blurredCover
        source: coverSrc
        width: root.blurW
        height: root.blurH
        visible: false
        blurEnabled: true
        blurMax: 32
        blurMultiplier: 1.0
        blur: Motion.reducedMotion ? 0.45 : 0.68
        autoPaddingEnabled: false
    }

    ShaderEffectSource {
        id: blurredTex
        sourceItem: blurredCover
        width: root.blurW
        height: root.blurH
        live: false
        smooth: true
        visible: false
    }

    ShaderEffect {
        anchors.fill: parent
        visible: root.hasArt && width > 4 && height > 4

        property variant source: blurredTex
        property vector2d uSize: Qt.vector2d(width, height)
        property real uRadius: root.radius
        property real uDirection: root._dirCode
        property real uFadeStart: root.fadeStart
        property real uFadeEnd: root.fadeEnd
        property real uStrength: root.strength * root._effectiveMul
        property real uInset: root.insetPx
        property real uGrain: 0.025 * Settings.grainStrength

        fragmentShader: Qt.resolvedUrl("../shaders/cover_bleed.frag.qsb")
    }
}
