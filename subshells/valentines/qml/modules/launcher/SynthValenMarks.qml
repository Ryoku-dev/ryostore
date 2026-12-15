/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Shapes
import "../../theme"

Item {
    id: root

    property string kind: "swipe"
    property color ink: kind === "swipe" ? ValenPalette.container : ValenPalette.primary
    property real fillAlpha: 0.80
    property real strokeWidth: 2.8
    property bool active: true
    property real dripPosition: 0.24
    property real progress: (active || Motion.reducedMotion) ? 1.0 : 0.0
    property real dripProgress: (active || Motion.reducedMotion) ? 1.0 : 0.0

    function replay() {
        if (Motion.reducedMotion) {
            progress = 1.0;
            dripProgress = 1.0;
            return;
        }
        if (kind === "underline") {
            underlineSeq.restart();
        } else {
            drawAnim.restart();
        }
    }

    onActiveChanged: {
        if (active) {
            replay();
        } else {
            underlineSeq.stop();
            drawAnim.stop();
            progress = 0.0;
            dripProgress = 0.0;
        }
    }

    Component.onCompleted: {
        if (active) {
            if (Motion.reducedMotion) {
                progress = 1.0;
                dripProgress = 1.0;
            } else if (kind === "underline") {
                underlineSeq.restart();
            } else if (kind === "loop") {
                drawAnim.restart();
            } else {
                progress = 1.0;
            }
        }
    }

    NumberAnimation {
        id: drawAnim
        target: root
        property: "progress"
        from: 0.0
        to: 1.0
        duration: root.kind === "loop" ? 420 : Motion.enterMs
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveEnter
    }

    SequentialAnimation {
        id: underlineSeq
        PropertyAction { target: root; property: "progress"; value: 0.0 }
        PropertyAction { target: root; property: "dripProgress"; value: 0.0 }
        NumberAnimation {
            target: root
            property: "progress"
            from: 0.0
            to: 1.0
            duration: Motion.markerMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.curveEnter
        }
        NumberAnimation {
            target: root
            property: "dripProgress"
            from: 0.0
            to: 1.0
            duration: Motion.dripMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.curveEnter
        }
    }

    Shape {
        id: swipeShape
        anchors.fill: parent
        visible: root.kind === "swipe" && root.progress > 0.01 && width > 8 && height > 8
        preferredRendererType: Shape.GeometryRenderer
        antialiasing: true

        readonly property real w: Math.max(12, width * root.progress)
        readonly property real h: height
        readonly property real r: Math.min(16, h * 0.42)
        readonly property real tilt: Math.min(3.0, h * 0.065)

        ShapePath {
            strokeColor: "transparent"
            strokeWidth: 0
            fillColor: Qt.rgba(root.ink.r, root.ink.g, root.ink.b, root.fillAlpha)

            startX: swipeShape.r
            startY: swipeShape.tilt

            PathQuad {
                x: swipeShape.w - swipeShape.r
                y: swipeShape.tilt * 0.35
                controlX: swipeShape.w * 0.52
                controlY: 0
            }
            PathQuad {
                x: swipeShape.w - 1
                y: swipeShape.h * 0.52
                controlX: swipeShape.w
                controlY: swipeShape.tilt * 0.45
            }
            PathQuad {
                x: swipeShape.w - swipeShape.r
                y: swipeShape.h - swipeShape.tilt * 0.45
                controlX: swipeShape.w - 1.5
                controlY: swipeShape.h - swipeShape.tilt
            }
            PathQuad {
                x: swipeShape.r
                y: swipeShape.h - swipeShape.tilt * 0.85
                controlX: swipeShape.w * 0.48
                controlY: swipeShape.h
            }
            PathQuad {
                x: 1.5
                y: swipeShape.h * 0.48
                controlX: 0.5
                controlY: swipeShape.h - swipeShape.tilt * 1.05
            }
            PathQuad {
                x: swipeShape.r
                y: swipeShape.tilt
                controlX: 1.5
                controlY: swipeShape.tilt
            }
        }
    }

    Item {
        anchors.fill: parent
        visible: root.kind === "underline" && root.progress > 0.01 && width > 8

        Item {
            width: Math.max(2, parent.width * root.progress)
            height: parent.height
            clip: true

            Shape {
                width: root.width
                height: root.height
                preferredRendererType: Shape.GeometryRenderer
        antialiasing: true

                ShapePath {
                    strokeColor: root.ink
                    strokeWidth: root.strokeWidth
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    fillColor: "transparent"

                    startX: 2
                    startY: 5.5
                    PathQuad {
                        x: Math.max(8, root.width - 3)
                        y: 3.8
                        controlX: root.width * 0.48
                        controlY: 8.6
                    }
                }
            }
        }

        Rectangle {
            readonly property real dx: 2 + (root.width - 5) * root.dripPosition
            readonly property real baseY: 5.5 + Math.sin(root.dripPosition * Math.PI) * 2.2 - root.dripPosition * 1.6
            readonly property real maxLen: Math.max(4, root.height - baseY - 1.5)
            visible: root.dripProgress > 0.02
            x: dx - width * 0.5
            y: baseY
            width: Math.max(2.6, root.strokeWidth * 0.92)
            height: Math.max(width, maxLen * root.dripProgress)
            radius: width * 0.5
            color: root.ink
        }
    }

    Shape {
        id: loopShape
        anchors.fill: parent
        visible: root.kind === "loop" && root.progress > 0.02 && width > 12 && height > 12
        preferredRendererType: Shape.GeometryRenderer
        antialiasing: true
        opacity: Math.min(1.0, root.progress * 1.4)

        ShapePath {
            strokeColor: root.ink
            strokeWidth: root.strokeWidth
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            fillColor: "transparent"

            PathPolyline {
                path: {
                    var pts = [];
                    var steps = 36;
                    var maxI = Math.max(2, Math.floor(steps * root.progress));
                    var cx = loopShape.width * 0.5;
                    var cy = loopShape.height * 0.5;
                    var rx = loopShape.width * 0.47;
                    var ry = loopShape.height * 0.46;
                    var totalA = Math.PI * 2.16;
                    var startA = -Math.PI * 0.82;
                    for (var i = 0; i <= maxI; ++i) {
                        var t = i / steps;
                        var a = startA + t * totalA;
                        var wob = 1.0 + 0.04 * Math.sin(a * 3.0 + 0.7);
                        pts.push(Qt.point(cx + Math.cos(a) * rx * wob, cy + Math.sin(a) * ry * wob));
                    }
                    return pts;
                }
            }
        }
    }
}
