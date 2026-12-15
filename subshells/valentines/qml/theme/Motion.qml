/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick

QtObject {
    id: motion

    property bool reducedMotion: false

    readonly property int standardMs: reducedMotion ? reducedTweenMs : 280
    readonly property int enterMs: reducedMotion ? reducedMs : 320
    readonly property int exitMs: reducedMotion ? reducedMs : 200
    readonly property int pressMs: 120
    readonly property int artworkCrossfadeMs: 320
    readonly property int sheetEnterMs: reducedMotion ? reducedMs : 320
    readonly property int sheetExitMs: reducedMotion ? reducedMs : 240
    readonly property int pageMs: 160
    readonly property int pourMs: reducedMotion ? reducedMs : 620
    readonly property int tagWriteMs: reducedMotion ? 1 : 1500
    readonly property int tagInitialMs: reducedMotion ? 1 : 750
    readonly property int kineticStaggerMs: reducedMotion ? 0 : 22
    readonly property int kineticMs: reducedMotion ? reducedMs : 520
    readonly property int orbitMs: 6400
    readonly property int tubeOnMs: reducedMotion ? reducedMs : 1100
    readonly property int staticMs: 650
    readonly property int tvLoopMs: 12000
    readonly property int staggerMs: reducedMotion ? 0 : 38
    readonly property int staggerCap: 10
    readonly property int staggerWindowMs: 650
    readonly property int markerMs: reducedMotion ? 1 : 720
    readonly property int dripMs: reducedMotion ? 1 : 900
    readonly property int sweepMs: 1200
    readonly property int tintMs: reducedMotion ? reducedTweenMs : 600
    readonly property int ambientMs: reducedMotion ? reducedTweenMs : 1400
    readonly property int playingBarsMs: 1400
    readonly property int playingBarsStepMs: 110
    readonly property int toastMs: 2600
    readonly property int morphMs: 260
    readonly property int slapMs: reducedMotion ? reducedMs : 600
    readonly property int tearMs: reducedMotion ? reducedMs : 680
    readonly property int tearLeadMs: 150
    readonly property int repaintMs: reducedMotion ? reducedTweenMs : 1150
    readonly property int lightsDownMs: 900
    readonly property int lightsUpMs: 520
    readonly property int tickMs: 360
    readonly property int tickDelayMs: 140
    readonly property int kickMs: 90
    readonly property int waitStepMs: 400
    readonly property int previewHoverMs: 140
    readonly property int reducedMs: 120
    readonly property int reducedTweenMs: 160

    readonly property real pourLead: 0.04
    readonly property real tvSwayDegrees: 14.0
    readonly property real pasteDegrees: 1.6
    readonly property real riseDistance: 18.0
    readonly property real pausedScale: 0.90
    readonly property real tiltDegrees: 7.0
    readonly property real hoverScale: 1.035
    readonly property real pressedScale: 0.94
    readonly property real pausedLight: 0.42
    readonly property real slapScale: 1.12
    readonly property real slapDegrees: 3.0
    readonly property real liftScale: 1.06
    readonly property real posterSlapScale: 1.20
    readonly property real posterSlapDegrees: 5.0
    readonly property real tearDegrees: 24.0
    readonly property real peelDegrees: 7.0
    readonly property real kickDistance: 6.0
    readonly property real beadSwell: 0.90
    readonly property real dropletPinchMax: 0.15
    readonly property real dropletBulgeX: 0.032
    readonly property real dropletBulgeY: 0.048
    readonly property int menuPourStaggerMs: 36
    readonly property real menuLiquidStretchX: 0.045
    readonly property real menuLiquidSquashY: 0.032
    readonly property real dockCoverHoverScale: 1.05
    readonly property real dockCoverHoverDegrees: -2.2
    readonly property real ambientLoopSeconds: 96.0
    readonly property real waitStep: 0.36

    readonly property var curveStandard: [0.22, 0.61, 0.36, 1.0, 1.0, 1.0]
    readonly property var curveEnter:    [0.32, 0.72, 0.00, 1.0, 1.0, 1.0]
    readonly property var curveExit:     [0.40, 0.00, 1.00, 1.0, 1.0, 1.0]
    readonly property var curvePour:     [0.55, 0.00, 0.18, 1.0, 1.0, 1.0]
    readonly property var curveKinetic:  [0.34, 1.56, 0.64, 1.0, 1.0, 1.0]

    readonly property var springSquish:         ({ stiffness: 700, dampingRatio: 0.50 })
    readonly property var springLiquid:         ({ stiffness: 420, dampingRatio: 0.68 })
    readonly property var springJelly:          ({ stiffness: 300, dampingRatio: 0.32 })
    readonly property var springBloom:          ({ stiffness: 170, dampingRatio: 0.70 })
    readonly property var springLiquidLead:     ({ stiffness: 900, dampingRatio: 0.72 })
    readonly property var springLiquidTrail:    ({ stiffness: 240, dampingRatio: 0.78 })
    readonly property var springMenuPourAcross: ({ stiffness: 560, dampingRatio: 0.62 })
    readonly property var springMenuPourDown:   ({ stiffness: 240, dampingRatio: 0.64 })
    readonly property var springMenuRetract:    ({ stiffness: 680, dampingRatio: 0.88 })
    readonly property var springLean:           ({ stiffness: 260, dampingRatio: 0.72 })
    readonly property var springRun:            ({ stiffness: 320, dampingRatio: 0.80 })
    readonly property var springChrome:         ({ stiffness: 400, dampingRatio: 0.82 })

    function stepSpring(value, target, velocity, stiffness, dampingRatio, dtSec, epsilon) {
        var eps = epsilon !== undefined ? epsilon : 0.0008;
        var dt = Math.min(Math.max(dtSec, 0.001), 0.033);
        var omega = Math.sqrt(stiffness);
        var c = 2.0 * dampingRatio * omega;
        var substeps = 2;
        var h = dt / substeps;
        var x = value;
        var v = velocity;
        for (var i = 0; i < substeps; ++i) {
            var a = stiffness * (target - x) - c * v;
            v += a * h;
            x += v * h;
        }
        var settled = Math.abs(target - x) < eps && Math.abs(v) < eps * 10.0;
        if (settled) {
            x = target;
            v = 0.0;
        }
        return { value: x, velocity: v, settled: settled };
    }
}
