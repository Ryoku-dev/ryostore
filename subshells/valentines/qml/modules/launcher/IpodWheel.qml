/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../../theme"
import "../../primitives"
import "../../services"

Item {
    id: wheel

    property bool locked: false
    property bool playing: false
    property string finish: "obsidian-pink"

    signal step(int delta)
    signal menuClicked()
    signal prevClicked()
    signal nextClicked()
    signal playPauseClicked()
    signal selectClicked()

    width: 332
    height: 332

    readonly property real outerR: width * 0.5
    readonly property real innerR: width * 0.178
    readonly property color ringBase: {
        if (finish === "aluminum") return "#25272E";
        if (finish === "tinted") return Qt.darker(ValenPalette.container, 1.55);
        return "#18171C";
    }
    readonly property color ringTop: {
        if (finish === "aluminum") return "#353842";
        if (finish === "tinted") return Qt.darker(ValenPalette.container, 1.15);
        return "#26242C";
    }

    property real _arcAngle: -Math.PI * 0.5
    property real _arcGlow: 0.0
    property real _pulseScale: 1.0
    property string _pressedZone: ""
    property string _hoveredZone: ""

    Behavior on _arcGlow {
        NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
    }

    function flashDetent(delta) {
        if (Motion.reducedMotion) return;
        _arcAngle += delta * 0.42;
        _arcGlow = 1.0;
        glowFade.restart();
    }

    Timer {
        id: glowFade
        interval: 260
        onTriggered: wheel._arcGlow = 0.0
    }

    readonly property real rockTargetX: _pressedZone === "menu" ? 5.5 : (_pressedZone === "play" ? -5.5 : 0.0)
    readonly property real rockTargetY: _pressedZone === "next" ? 5.5 : (_pressedZone === "prev" ? -5.5 : 0.0)

    ValenSpring {
        id: rockX
        stiffness: Motion.springSquish.stiffness
        dampingRatio: Motion.springSquish.dampingRatio
        target: wheel.rockTargetX
    }
    ValenSpring {
        id: rockY
        stiffness: Motion.springSquish.stiffness
        dampingRatio: Motion.springSquish.dampingRatio
        target: wheel.rockTargetY
    }
    ValenSpring {
        id: centerSquish
        stiffness: Motion.springSquish.stiffness
        dampingRatio: Motion.springSquish.dampingRatio
        target: wheel._pressedZone === "center" ? 0.91 : 1.0
        Component.onCompleted: snapTo(1.0)
    }

    Rectangle {
        anchors.centerIn: parent
        width: parent.width + 8
        height: parent.height + 8
        radius: width * 0.5
        color: "#55000000"
        border.width: 1
        border.color: "#1AFFFFFF"
    }

    Item {
        id: wheelDish
        anchors.fill: parent

        transform: [
            Rotation {
                origin.x: wheelDish.width * 0.5
                origin.y: wheelDish.height * 0.5
                axis { x: 1; y: 0; z: 0 }
                angle: rockX.value
            },
            Rotation {
                origin.x: wheelDish.width * 0.5
                origin.y: wheelDish.height * 0.5
                axis { x: 0; y: 1; z: 0 }
                angle: rockY.value
            }
        ]

        Canvas {
            id: ringCanvas
            anchors.fill: parent
            property real ang: wheel._arcAngle
            property real glow: wheel._arcGlow
            property color pri: ValenPalette.primary
            property color rb: wheel.ringBase
            property color rt: wheel.ringTop
            property bool isLocked: wheel.locked

            onAngChanged: requestPaint()
            onGlowChanged: requestPaint()
            onPriChanged: requestPaint()
            onRbChanged: requestPaint()
            onRtChanged: requestPaint()
            onIsLockedChanged: requestPaint()
            onWidthChanged: requestPaint()

            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                var cx = width * 0.5, cy = height * 0.5;
                var oR = width * 0.5 - 1.5;
                var iR = wheel.innerR;

                var bodyGrad = ctx.createLinearGradient(0, 0, width * 0.85, height);
                bodyGrad.addColorStop(0.0, wheel.ringTop.toString());
                bodyGrad.addColorStop(0.55, wheel.ringBase.toString());
                bodyGrad.addColorStop(1.0, "#0E0D11");
                ctx.beginPath();
                ctx.arc(cx, cy, oR, 0, Math.PI * 2);
                ctx.fillStyle = bodyGrad;
                ctx.fill();

                ctx.save();
                ctx.beginPath();
                ctx.arc(cx, cy, oR - 1, 0, Math.PI * 2);
                ctx.clip();

                var sheen = ctx.createLinearGradient(0, 0, width, height);
                sheen.addColorStop(0.0, "rgba(255,255,255,0.08)");
                sheen.addColorStop(0.28, "rgba(255,255,255,0.0)");
                sheen.addColorStop(0.50, "rgba(255,255,255,0.05)");
                sheen.addColorStop(0.74, "rgba(255,255,255,0.0)");
                sheen.addColorStop(1.0, "rgba(255,255,255,0.07)");
                ctx.fillStyle = sheen;
                ctx.fillRect(0, 0, width, height);

                ctx.strokeStyle = "rgba(255,255,255,0.024)";
                ctx.lineWidth = 1.0;
                for (var r = iR + 14; r < oR - 8; r += 9) {
                    ctx.beginPath();
                    ctx.arc(cx, cy, r, 0, Math.PI * 2);
                    ctx.stroke();
                }

                if (glow > 0.01 && !isLocked) {
                    var pr = Math.round(pri.r * 255);
                    var pg = Math.round(pri.g * 255);
                    var pb = Math.round(pri.b * 255);
                    var midR = (oR + iR) * 0.5;
                    ctx.lineCap = "round";
                    ctx.beginPath();
                    ctx.arc(cx, cy, midR, ang - 0.65, ang + 0.65);
                    ctx.strokeStyle = "rgba(" + pr + "," + pg + "," + pb + "," + (0.20 * glow).toFixed(3) + ")";
                    ctx.lineWidth = (oR - iR) * 0.55;
                    ctx.stroke();

                    ctx.beginPath();
                    ctx.arc(cx, cy, oR - 4, ang - 0.55, ang + 0.55);
                    ctx.strokeStyle = "rgba(" + pr + "," + pg + "," + pb + "," + (0.88 * glow).toFixed(3) + ")";
                    ctx.lineWidth = 2.6;
                    ctx.stroke();
                }
                ctx.restore();

                var rimGrad = ctx.createLinearGradient(0, 0, width, height);
                rimGrad.addColorStop(0.0, "rgba(255,255,255,0.34)");
                rimGrad.addColorStop(0.45, "rgba(255,255,255,0.07)");
                rimGrad.addColorStop(1.0, "rgba(255,255,255,0.18)");
                ctx.beginPath();
                ctx.arc(cx, cy, oR - 0.5, 0, Math.PI * 2);
                ctx.strokeStyle = rimGrad;
                ctx.lineWidth = 1.5;
                ctx.stroke();

                ctx.beginPath();
                ctx.arc(cx, cy, iR + 3, 0, Math.PI * 2);
                ctx.strokeStyle = "rgba(0,0,0,0.65)";
                ctx.lineWidth = 3.0;
                ctx.stroke();

                var p2 = Math.round(pri.r * 255) + "," + Math.round(pri.g * 255) + "," + Math.round(pri.b * 255);
                ctx.beginPath();
                ctx.arc(cx, cy, iR + 4.5, 0, Math.PI * 2);
                ctx.strokeStyle = isLocked ? "rgba(255,90,95,0.30)" : ("rgba(" + p2 + ",0.28)");
                ctx.lineWidth = 1.0;
                ctx.stroke();
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 26
            text: "Menu"
            color: (wheel._pressedZone === "menu" || wheel._hoveredZone === "menu")
                ? ValenPalette.primary : ValenPalette.text2
            font.family: Type.uiFamily
            font.weight: Font.DemiBold
            font.pixelSize: 15
            font.letterSpacing: Type.tracking(15, -0.02)
            Behavior on color { ColorAnimation { duration: 140 } }
        }

        MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            x: 24
            icon: "fast_rewind"
            size: 22
            filled: true
            color: (wheel._pressedZone === "prev" || wheel._hoveredZone === "prev")
                ? ValenPalette.primary : ValenPalette.text2
            Behavior on color { ColorAnimation { duration: 140 } }
        }

        MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            x: parent.width - width - 24
            icon: "fast_forward"
            size: 22
            filled: true
            color: (wheel._pressedZone === "next" || wheel._hoveredZone === "next")
                ? ValenPalette.primary : ValenPalette.text2
            Behavior on color { ColorAnimation { duration: 140 } }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height - height - 24
            spacing: 2
            MaterialIcon {
                icon: wheel.playing ? "pause" : "play_arrow"
                size: 22
                filled: true
                color: (wheel._pressedZone === "play" || wheel._hoveredZone === "play" || wheel.playing)
                    ? ValenPalette.primary : ValenPalette.text2
                Behavior on color { ColorAnimation { duration: 140 } }
            }
        }

        Item {
            id: centerLensBg
            visible: Settings.glassBlur && !Motion.reducedMotion
            anchors.centerIn: parent
            width: wheel.innerR * 2 + 44
            height: width

            Rectangle {
                anchors.fill: parent
                color: wheel.ringBase
            }

            Rectangle {
                anchors.centerIn: parent
                width: wheel.innerR * 1.9
                height: width
                radius: width * 0.5
                gradient: Gradient {
                    GradientStop { position: 0.0; color: ValenPalette.withAlpha(ValenPalette.primary, wheel._hoveredZone === "center" ? 0.55 : 0.34) }
                    GradientStop { position: 0.6; color: ValenPalette.withAlpha(ValenPalette.container, 0.50) }
                    GradientStop { position: 1.0; color: "#00000000" }
                }
            }

            Rectangle {
                anchors.centerIn: parent
                width: wheel.innerR * 1.45
                height: width
                radius: width * 0.5
                color: "transparent"
                border.width: 1.5
                border.color: ValenPalette.withAlpha(ValenPalette.primary, 0.45)
            }
        }

        ShaderEffectSource {
            id: centerLensSrc
            sourceItem: (Settings.glassBlur && !Motion.reducedMotion) ? centerLensBg : null
            hideSource: true
            live: wheel.visible && (wheel._hoveredZone === "center" || wheel._pressedZone === "center")
            mipmap: true
            smooth: true
            visible: false
            Component.onCompleted: if (sourceItem) scheduleUpdate()
        }

        Item {
            id: centerBtn
            anchors.centerIn: parent
            width: wheel.innerR * 2
            height: width
            scale: centerSquish.value

            ShaderEffect {
                visible: Settings.glassBlur && !Motion.reducedMotion
                x: -6; y: -6
                width: parent.width + 12
                height: parent.height + 12
                fragmentShader: Qt.resolvedUrl("../../shaders/valen_liquidglass.frag.qsb")
                property variant src: centerLensSrc
                property vector2d itemSize: Qt.vector2d(width, height)
                property vector2d glassSize: Qt.vector2d(centerBtn.width, centerBtn.height)
                property vector2d srcSize: Qt.vector2d(centerLensBg.width, centerLensBg.height)
                property vector2d srcOffset: Qt.vector2d(16, 16)
                property real pad: 6
                property real radius: centerBtn.width * 0.5
                property real bezel: centerBtn.width * 0.38
                property real thickness: 22.0 * Settings.glassLiquid
                property real dispersion: 0.11 * Settings.glassDispersion
                property real blurPx: 1.4
                property real tintMix: 0.24
                property real saturation: 1.55
                property real rim: 1.05
                property real grain: 0.012
                property real magnify: 0.12
                property real shadowAmt: 0.55
                property real rimTint: 0.35
                property real ringW: 1.2
                property real flatInner: 0.2
                property color tintColor: ValenPalette.glassVeil
                property color accentColor: Qt.rgba(ValenPalette.primary.r, ValenPalette.primary.g, ValenPalette.primary.b, 0.34)
            }

            Rectangle {
                visible: Settings.glassBlur && !Motion.reducedMotion
                anchors.horizontalCenter: parent.horizontalCenter
                y: 4
                width: parent.width * 0.72
                height: parent.height * 0.42
                radius: height * 0.5
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#48FFFFFF" }
                    GradientStop { position: 1.0; color: "#04FFFFFF" }
                }
            }

            Rectangle {
                visible: !Settings.glassBlur || Motion.reducedMotion
                anchors.fill: parent
                radius: width * 0.5
                gradient: Gradient {
                    GradientStop { position: 0.0; color: ValenPalette.container }
                    GradientStop { position: 1.0; color: ValenPalette.surface }
                }
                border.width: 1.5
                border.color: ValenPalette.withAlpha(ValenPalette.primary, 0.55)
            }

            MaterialIcon {
                anchors.centerIn: parent
                icon: wheel.locked ? "lock" : "subdirectory_arrow_left"
                size: wheel.locked ? 20 : 22
                color: wheel.locked
                    ? ValenPalette.danger
                    : ((wheel._hoveredZone === "center" || wheel._pressedZone === "center")
                        ? ValenPalette.text
                        : ValenPalette.withAlpha(ValenPalette.textOnContainer, 0.72))
                scale: wheel._hoveredZone === "center" ? 1.12 : 1.0
                Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack } }
            }
        }
    }

    MouseArea {
        id: wheelMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: wheel.locked ? Qt.ForbiddenCursor : Qt.PointingHandCursor
        preventStealing: true

        property bool draggingWheel: false
        property real pressX: 0
        property real pressY: 0
        property real lastAngle: 0
        property real angleAccum: 0
        readonly property real detentRad: 0.34

        function _zoneAt(mx, my) {
            var dx = mx - wheel.outerR;
            var dy = my - wheel.outerR;
            var dist = Math.sqrt(dx * dx + dy * dy);
            if (dist > wheel.outerR + 4) return "";
            if (dist <= wheel.innerR + 2) return "center";
            var ang = Math.atan2(dy, dx);
            if (ang >= -Math.PI * 0.75 && ang < -Math.PI * 0.25) return "menu";
            if (ang >= Math.PI * 0.25 && ang < Math.PI * 0.75) return "play";
            if (ang >= -Math.PI * 0.25 && ang < Math.PI * 0.25) return "next";
            return "prev";
        }

        onPositionChanged: (ev) => {
            var z = _zoneAt(ev.x, ev.y);
            wheel._hoveredZone = z;
            if (!pressed || wheel.locked) return;

            var dx = ev.x - wheel.outerR;
            var dy = ev.y - wheel.outerR;
            var dist = Math.sqrt(dx * dx + dy * dy);
            var moved = Math.hypot(ev.x - pressX, ev.y - pressY);

            if (!draggingWheel && dist > wheel.innerR + 4 && moved > 9) {
                draggingWheel = true;
                wheel._pressedZone = "";
                lastAngle = Math.atan2(dy, dx);
                angleAccum = 0;
            }

            if (draggingWheel) {
                var a = Math.atan2(dy, dx);
                var diff = a - lastAngle;

                if (diff > Math.PI) diff -= Math.PI * 2;
                else if (diff < -Math.PI) diff += Math.PI * 2;
                lastAngle = a;
                angleAccum += diff;
                wheel._arcAngle = a;
                wheel._arcGlow = 1.0;
                glowFade.restart();

                while (angleAccum >= detentRad) {
                    angleAccum -= detentRad;
                    wheel.step(1);
                }
                while (angleAccum <= -detentRad) {
                    angleAccum += detentRad;
                    wheel.step(-1);
                }
            }
        }

        onExited: {
            wheel._hoveredZone = "";
        }

        onPressed: (ev) => {
            if (wheel.locked) return;
            pressX = ev.x;
            pressY = ev.y;
            draggingWheel = false;
            angleAccum = 0;
            wheel._pressedZone = _zoneAt(ev.x, ev.y);
        }

        onReleased: (ev) => {
            var zone = wheel._pressedZone;
            wheel._pressedZone = "";
            if (wheel.locked || draggingWheel) {
                draggingWheel = false;
                return;
            }
            if (zone === "center") wheel.selectClicked();
            else if (zone === "menu") wheel.menuClicked();
            else if (zone === "prev") wheel.prevClicked();
            else if (zone === "next") wheel.nextClicked();
            else if (zone === "play") wheel.playPauseClicked();
        }

        onCanceled: {
            wheel._pressedZone = "";
            draggingWheel = false;
        }

        onWheel: (ev) => {
            if (wheel.locked || ev.angleDelta.y === 0) {
                ev.accepted = false;
                return;
            }
            var d = ev.angleDelta.y < 0 ? 1 : -1;
            wheel.flashDetent(d);
            wheel.step(d);
        }
    }
}
