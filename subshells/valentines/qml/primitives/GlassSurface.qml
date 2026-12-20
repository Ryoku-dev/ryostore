/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Effects
import "../theme"
import "../services"

Item {
    id: root

    property real radius: Dimens.radiusPill
    property bool mediaTinted: false
    property bool dockStyle: false
    property bool blurEnabled: Settings.glassBlur
    property bool passthrough: false

    property bool necked: false
    property vector4d bodyBox: Qt.vector4d(0, 0, width, height)
    property vector4d neckBox: Qt.vector4d(0, 0, 0, 0)
    property real neckRadius: 10
    property real filletRadius: 16

    property var backdrop: null
    property real screenX: 0
    property real screenY: 0

    property real liquidStrength: Settings.glassLiquid
    property real blurRadius: Settings.glassBlurRadius
    property real tintStrength: Settings.glassTint
    property real rimStrength: Settings.glassRim
    property real dispersionStrength: Settings.glassDispersion
    property real magnifyMul: 0.65
    property real shadowAmt: 0.85
    property real flatInner: 0.0
    property real ringW: -1.1
    property real accentRimWeight: 0.20

    property bool interactiveGlint: true
    property var sweepKey: null
    property var gulpKey: null
    property bool orbitActive: false

    default property alias contentData: contentHost.data

    readonly property bool _sameBackdropWindow: backdrop !== null
        && backdrop.surfaceItem !== null
        && root.Window.window !== null
        && backdrop.surfaceItem.Window.window === root.Window.window
    readonly property bool realGlassActive: !passthrough && blurEnabled && backdrop !== null && backdrop.ready && _sameBackdropWindow && visible && !Motion.reducedMotion && width > 4 && height > 4
    readonly property real effectiveRadius: Math.min(radius, Math.min(width, height) * 0.5)

    readonly property color veilColor: {
        if (!blurEnabled || Motion.reducedMotion) {
            return mediaTinted ? ValenPalette.mediaGlassFill : ValenPalette.glassFill;
        }
        return mediaTinted ? ValenPalette.mediaGlassVeil : ValenPalette.glassVeil;
    }

    ValenSpring {
        id: gulpSpring
        stiffness: Motion.springJelly.stiffness
        dampingRatio: Motion.springJelly.dampingRatio
        value: 0
        target: 0
    }

    transform: Scale {
        origin.x: root.width * 0.5
        origin.y: root.height * 0.5
        xScale: 1.0 + 0.03 * gulpSpring.value
        yScale: 1.0 - 0.10 * gulpSpring.value
    }

    property bool _sweepInit: false
    property bool _gulpInit: false

    function triggerSweep() {
        if (Motion.reducedMotion) return;
        gulpSpring.impulse(1.0, 0.0, 0.0);
        sweepAnim.restart();
    }

    function triggerGulp(amount) {
        if (Motion.reducedMotion) return;
        gulpSpring.impulse(amount !== undefined ? amount : 0.75, 0.0, 0.0);
    }

    function triggerOrbit() {
        if (Motion.reducedMotion || !orbitActive) return;
        _orbitElapsed = 0;
        _orbitRunning = true;
    }

    onSweepKeyChanged: {
        if (!_sweepInit) { _sweepInit = true; return; }
        if (sweepKey !== null && sweepKey !== undefined) {
            triggerSweep();
            if (orbitActive) triggerOrbit();
        }
    }

    onGulpKeyChanged: {
        if (!_gulpInit) { _gulpInit = true; return; }
        if (gulpKey !== null && gulpKey !== undefined) triggerGulp(0.75);
    }

    onOrbitActiveChanged: {
        if (orbitActive && !Motion.reducedMotion) triggerOrbit();
        else _orbitRunning = false;
    }

    property real _sweep: 1.0
    NumberAnimation {
        id: sweepAnim
        target: root
        property: "_sweep"
        from: 0.0
        to: 1.0
        duration: Motion.sweepMs
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveStandard
    }

    property bool _orbitRunning: false
    property real _orbitElapsed: 0
    property real _orbitPhase: 0
    property real _orbitStrength: _orbitRunning ? 1.0 : 0.0
    Behavior on _orbitStrength {
        NumberAnimation {
            duration: Motion.tintMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.curveStandard
        }
    }

    FrameAnimation {
        running: root.visible && root._orbitRunning && !Motion.reducedMotion
        onTriggered: {
            root._orbitElapsed += frameTime * 1000.0;
            root._orbitPhase = (root._orbitPhase + frameTime * 1000.0 / Motion.orbitMs) % 1.0;
            if (root._orbitElapsed >= Motion.orbitMs * 2.0) {
                root._orbitRunning = false;
            }
        }
    }

    Loader {
        id: realGlassLoader
        anchors.fill: parent
        active: root.realGlassActive
        sourceComponent: Item {
            id: lg
            readonly property real m: 68
            readonly property real p: root.dockStyle ? 4 : 10
            readonly property real patchW: Math.max(8, root.width + 2 * (p + m))
            readonly property real patchH: Math.max(8, root.height + 2 * (p + m))

            readonly property real ds: root.blurRadius >= 8.0 ? 0.5 : 1.0
            readonly property real bn: Math.min(1.0, root.blurRadius * 1.45 * ds / 64.0)
            readonly property real ePad: root.backdrop ? root.backdrop.edgePad : 160

            ShaderEffectSource {
                id: bsrc
                sourceItem: root._sameBackdropWindow ? root.backdrop.surfaceItem : null
                hideSource: false
                live: root.visible && root.realGlassActive && sourceItem !== null
                visible: false
                onSourceItemChanged: if (sourceItem) scheduleUpdate()
                sourceRect: Qt.rect(
                    lg.ePad + root.screenX - (lg.p + lg.m),
                    lg.ePad + root.screenY - (lg.p + lg.m),
                    lg.patchW,
                    lg.patchH
                )
                textureSize: Qt.size(
                    Math.max(4, Math.round(lg.patchW * lg.ds)),
                    Math.max(4, Math.round(lg.patchH * lg.ds))
                )
            }

            MultiEffect {
                id: bblurFx
                source: bsrc
                width: Math.max(4, Math.round(lg.patchW * lg.ds))
                height: Math.max(4, Math.round(lg.patchH * lg.ds))
                blurEnabled: root.blurRadius > 0.5
                blurMax: 64
                blur: lg.bn
                autoPaddingEnabled: false
                visible: false
            }

            ShaderEffectSource {
                id: bblur
                sourceItem: bblurFx
                live: root.visible && root.realGlassActive && bsrc.sourceItem !== null
                mipmap: true
                smooth: true
                visible: false
            }

            Component.onCompleted: {
                if (bsrc.sourceItem) bsrc.scheduleUpdate();
                bblur.scheduleUpdate();
            }

            Timer {
                interval: 60
                running: root.realGlassActive && bsrc.sourceItem !== null
                repeat: false
                onTriggered: {
                    if (bsrc.sourceItem) bsrc.scheduleUpdate();
                    bblur.scheduleUpdate();
                }
            }

            ShaderEffect {
                id: fx
                x: -lg.p
                y: -lg.p
                width: root.width + 2 * lg.p
                height: root.height + 2 * lg.p
                fragmentShader: root.necked
                    ? Qt.resolvedUrl("../shaders/valen_liquidglass_neck.frag.qsb")
                    : (root.dockStyle
                        ? Qt.resolvedUrl("../shaders/valen_dockglass.frag.qsb")
                        : Qt.resolvedUrl("../shaders/valen_liquidglass.frag.qsb"))

                property vector4d bodyBox: root.bodyBox
                property vector4d neckBox: root.neckBox
                property real neckRadius: root.neckRadius
                property real filletR: root.filletRadius

                property variant src: bblur
                property vector2d itemSize: Qt.vector2d(width, height)
                property vector2d glassSize: Qt.vector2d(root.width, root.height)
                property vector2d srcSize: Qt.vector2d(lg.patchW, lg.patchH)
                property vector2d srcOffset: Qt.vector2d(lg.m, lg.m)
                property real pad: lg.p
                property real radius: root.effectiveRadius
                property real bezel: Math.min(Math.min(root.width, root.height) * 0.40, 26.0)
                property real thickness: (root.dockStyle ? 24.0 : 26.0) * root.liquidStrength
                property real dispersion: 0.08 * root.dispersionStrength * root.liquidStrength
                property real blurPx: 1.6
                property real tintMix: Math.min(0.82, root.tintStrength * (root.mediaTinted ? 1.18 : 1.0))
                property real saturation: 1.48
                property real rim: root.rimStrength
                property real grain: Settings.glassGrain * Settings.grainStrength
                property real magnify: 0.055 * root.liquidStrength * root.magnifyMul
                property real shadowAmt: root.shadowAmt
                property real rimTint: root.mediaTinted ? 0.55 : 0.35
                property real ringW: root.ringW
                property real flatInner: root.flatInner
                property color tintColor: root.mediaTinted ? ValenPalette.mediaGlassVeil : ValenPalette.glassVeil
                property color accentColor: Qt.rgba(
                    ValenPalette.primary.r,
                    ValenPalette.primary.g,
                    ValenPalette.primary.b,
                    root.mediaTinted ? Math.min(0.35, root.accentRimWeight + 0.10) : root.accentRimWeight
                )
            }
        }
    }

    Rectangle {
        x: root.necked ? root.bodyBox.x : 0
        y: root.necked ? root.bodyBox.y : 0
        width: root.necked ? root.bodyBox.z : parent.width
        height: root.necked ? root.bodyBox.w : parent.height
        visible: !realGlassLoader.active && !root.passthrough
        radius: root.effectiveRadius
        color: root.veilColor
    }

    Item {
        id: contentHost
        anchors.fill: parent
        clip: true
    }

    GlassLight {
        id: lightLayer
        anchors.fill: parent
        z: 99
        visible: !root.passthrough && !root.necked
        radius: root.radius
        hovered: root.interactiveGlint && glintHover.hovered
        pointerPos: glintHover.point.position
        sweepProgress: root._sweep
        orbitPhase: root._orbitPhase
        orbitStrength: root._orbitStrength

        subtleBase: realGlassLoader.active
    }

    HoverHandler {
        id: glintHover
        enabled: root.interactiveGlint && !root.passthrough && !Motion.reducedMotion
    }
}
