/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Item {
    id: root

    property url screenSource: ""
    property color cabinetTint: ValenPalette.primary
    property bool sway: true
    property bool interactive: true
    property bool tubeFlashOnMount: true
    property string fallbackText: ""
    property string channelBadge: ""

    signal clicked()

    implicitWidth: 140
    implicitHeight: Math.round(implicitWidth * (665.0 / 640.0))

    readonly property var _quads: [
        [112.28, 302.57, 297.04, 314.67, 297.34, 509.42, 114.73, 480.39],
        [110.71, 303.46, 304.46, 314.76, 304.66, 509.63, 113.20, 482.53],
        [109.71, 304.36, 311.93, 314.82, 312.03, 509.77, 112.23, 484.70],
        [109.27, 305.27, 319.43, 314.84, 319.43, 509.82, 111.81, 486.89],
        [109.42, 306.19, 326.93, 314.83, 326.84, 509.78, 111.98, 489.09],
        [110.16, 307.12, 334.41, 314.78, 334.22, 509.66, 112.73, 491.31],
        [111.52, 308.04, 341.83, 314.69, 341.55, 509.46, 114.09, 493.53],
        [113.49, 308.97, 349.19, 314.57, 348.81, 509.17, 116.05, 495.75],
        [116.09, 309.89, 356.44, 314.42, 355.96, 508.81, 118.64, 497.96],
        [119.31, 310.81, 363.56, 314.23, 363.00, 508.36, 121.84, 500.15],
        [123.17, 311.71, 370.53, 314.01, 369.88, 507.83, 125.67, 502.32],
        [127.67, 312.61, 377.33, 313.76, 376.59, 507.23, 130.12, 504.46],
        [132.79, 313.48, 383.93, 313.48, 383.11, 506.56, 135.19, 506.56],
        [138.53, 314.34, 390.31, 313.17, 389.41, 505.82, 140.88, 508.61],
        [144.90, 315.17, 396.45, 312.83, 395.48, 505.01, 147.17, 510.61],
        [151.87, 315.98, 402.34, 312.47, 401.29, 504.13, 154.07, 512.54],
        [159.43, 316.76, 407.95, 312.08, 406.83, 503.19, 161.54, 514.40],
        [167.57, 317.50, 413.27, 311.66, 412.09, 502.20, 169.58, 516.18],
        [176.26, 318.21, 418.29, 311.22, 417.05, 501.15, 178.16, 517.88],
        [185.47, 318.88, 422.98, 310.77, 421.69, 500.06, 187.27, 519.48],
        [195.20, 319.50, 427.35, 310.29, 426.00, 498.92, 196.87, 520.98],
        [205.39, 320.08, 431.37, 309.80, 429.98, 497.73, 206.93, 522.37],
        [216.02, 320.62, 435.04, 309.29, 433.61, 496.51, 217.42, 523.64],
        [227.05, 321.10, 438.35, 308.76, 436.89, 495.26, 228.31, 524.79],
        [238.45, 321.52, 441.30, 308.23, 439.80, 493.98, 239.56, 525.81]
    ]

    property real _swayTime: 0
    property real _tubeOpen: 1.0
    property real _staticBurst: 0.0
    property int _staticSeed: 0

    function triggerStatic() {
        if (Motion.reducedMotion) return;
        staticAnim.restart();
        tubeAnim.restart();
    }

    readonly property real targetYaw: {
        if (interactive && tvHover.hovered && width > 1) {
            var nx = (tvHover.point.position.x / width) * 2.0 - 1.0;
            return Math.max(-36, Math.min(36, nx * 36.0));
        }
        if (sway && !Motion.reducedMotion) {
            return Math.sin(_swayTime * 6.28318 / (Motion.tvLoopMs / 1000.0)) * Motion.tvSwayDegrees;
        }
        return 0;
    }

    ValenSpring {
        id: yawSpring
        stiffness: Motion.springLean.stiffness
        dampingRatio: Motion.springLean.dampingRatio
        target: root.targetYaw
    }

    ValenSpring {
        id: tapSpring
        stiffness: Motion.springSquish.stiffness
        dampingRatio: Motion.springSquish.dampingRatio
        target: tvMouse.pressed ? 0.94 : 1.0
        Component.onCompleted: snapTo(1.0)
    }

    readonly property int frameIndex: {
        var norm = (yawSpring.value + 36.0) / 72.0;
        return Math.max(0, Math.min(24, Math.round(norm * 24)));
    }

    function _pad2(n) { return n < 10 ? "0" + n : String(n); }

    readonly property var currentQuad: _quads[frameIndex]
    readonly property real sx: width / 640.0
    readonly property real sy: height / 665.0
    readonly property real tubeX: Math.min(currentQuad[0], currentQuad[6]) * sx
    readonly property real tubeY: Math.min(currentQuad[1], currentQuad[3]) * sy
    readonly property real tubeW: (Math.max(currentQuad[2], currentQuad[4]) - Math.min(currentQuad[0], currentQuad[6])) * sx
    readonly property real tubeH: (Math.max(currentQuad[5], currentQuad[7]) - Math.min(currentQuad[1], currentQuad[3])) * sy

    FrameAnimation {
        running: root.visible && root.sway && !Motion.reducedMotion && !(root.interactive && tvHover.hovered)
        onTriggered: root._swayTime += frameTime
    }

    NumberAnimation {
        id: tubeAnim
        target: root
        property: "_tubeOpen"
        from: 0.04
        to: 1.0
        duration: Motion.tubeOnMs
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveEnter
    }

    SequentialAnimation {
        id: staticAnim
        PropertyAction { target: root; property: "_staticBurst"; value: 0.95 }
        NumberAnimation {
            target: root
            property: "_staticBurst"
            from: 0.95
            to: 0.0
            duration: 210
            easing.type: Easing.OutCubic
        }
    }

    Timer {
        interval: 32
        repeat: true
        running: root.visible && root._staticBurst > 0.02
        onTriggered: {
            root._staticSeed++;
            staticCanvas.requestPaint();
        }
    }

    Component.onCompleted: {
        if (tubeFlashOnMount && !Motion.reducedMotion) {
            _tubeOpen = 0.0;
            tubeAnim.restart();
        }
    }

    Item {
        anchors.fill: parent
        scale: tapSpring.value

        Image {
            id: bodyImg
            anchors.fill: parent
            source: Qt.resolvedUrl("../assets/tv/tv_body_" + root._pad2(root.frameIndex) + ".webp")
            sourceSize: Qt.size(
                Math.min(640, Math.max(160, Math.round(root.width * 2))),
                Math.min(665, Math.max(166, Math.round(root.height * 2)))
            )
            fillMode: Image.PreserveAspectFit
            smooth: true
            visible: false
        }

        ShaderEffectSource {
            id: bodySrc
            sourceItem: bodyImg
            live: root.visible
            hideSource: true
            visible: false
        }

        ShaderEffect {
            anchors.fill: parent
            property variant source: bodySrc
            property color tintColor: root.cabinetTint
            fragmentShader: Qt.resolvedUrl("../shaders/tint_modulate.frag.qsb")
        }

        Item {
            x: root.tubeX
            y: root.tubeY
            width: Math.max(4, root.tubeW)
            height: Math.max(4, root.tubeH)
            clip: true

            Rectangle {
                anchors.fill: parent
                radius: Math.min(width, height) * 0.14
                color: "#09080B"
                clip: true

                Item {
                    anchors.centerIn: parent
                    width: parent.width
                    height: Math.max(2, parent.height * root._tubeOpen)
                    clip: true

                    Image {
                        id: tubePic
                        anchors.fill: parent
                        source: root.screenSource
                        sourceSize: Qt.size(
                            Math.min(384, Math.max(128, Math.round(root.tubeW * 2))),
                            Math.min(384, Math.max(128, Math.round(root.tubeH * 2)))
                        )
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        smooth: true
                        visible: status === Image.Ready
                    }

                    Rectangle {
                        anchors.fill: parent
                        visible: tubePic.status !== Image.Ready
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: ValenPalette.container }
                            GradientStop { position: 1.0; color: ValenPalette.washFloor }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: root.fallbackText.length > 0 ? root.fallbackText : "V"
                            color: ValenPalette.textOnContainer
                            font.family: Type.displayFamily
                            font.weight: Font.DemiBold
                            font.pixelSize: Math.max(14, Math.round(parent.height * 0.44))
                        }
                    }

                    Text {
                        visible: root.channelBadge.length > 0 && root._tubeOpen > 0.85
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.margins: Math.max(3, Math.round(parent.width * 0.06))
                        text: root.channelBadge
                        color: ValenPalette.primary
                        font.family: Type.uiFamily
                        font.weight: Font.DemiBold
                        font.pixelSize: Math.max(8, Math.round(parent.height * 0.12))
                        font.features: Type.tabularFeatures
                    }

                    Rectangle {
                        anchors.fill: parent
                        color: "#FFFFFF"
                        opacity: Math.max(0, 1.0 - root._tubeOpen * 1.35)
                    }
                }

                Canvas {
                    id: staticCanvas
                    anchors.fill: parent
                    visible: root._staticBurst > 0.02
                    opacity: root._staticBurst
                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        var cell = Math.max(2, Math.round(width / 26));
                        var seed = root._staticSeed * 137;
                        for (var y = 0; y < height; y += cell) {
                            for (var x = 0; x < width; x += cell) {
                                seed = (seed * 1664525 + 1013904223) & 0x7fffffff;
                                var v = (seed >> 16) & 255;
                                ctx.fillStyle = "rgba(" + v + "," + v + "," + v + ",0.85)";
                                ctx.fillRect(x, y, cell, cell);
                            }
                        }
                    }
                }

                Repeater {
                    model: Math.max(0, Math.min(30, Math.floor(parent.height / 4)))
                    Rectangle {
                        required property int index
                        x: 0
                        y: index * 4
                        width: parent.width
                        height: 1
                        color: "#24000000"
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: "transparent"
                    border.width: Math.max(1.5, parent.width * 0.04)
                    border.color: "#44000000"
                }
            }
        }

        Image {
            anchors.fill: parent
            source: Qt.resolvedUrl("../assets/tv/tv_detail_" + root._pad2(root.frameIndex) + ".webp")
            sourceSize: Qt.size(
                Math.min(640, Math.max(160, Math.round(root.width * 2))),
                Math.min(665, Math.max(166, Math.round(root.height * 2)))
            )
            fillMode: Image.PreserveAspectFit
            smooth: true
        }
    }

    HoverHandler {
        id: tvHover
        enabled: root.interactive
    }

    MouseArea {
        id: tvMouse
        anchors.fill: parent
        enabled: root.interactive
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.triggerStatic();
            root.clicked();
        }
    }
}
