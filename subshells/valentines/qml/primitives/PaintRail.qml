/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"
import "../services"

Item {
    id: root

    property real value: 0.0
    property bool interactive: true
    property real restThickness: 5
    property real activeThickness: 8
    property color ink: ValenPalette.primary
    property color trackColor: ValenPalette.fillStrong
    property color backdropColor: ValenPalette.surface
    property string badgeText: ""
    property bool showDropBubble: true

    readonly property real displayValue: dragging ? _dragFrac : Math.max(0, Math.min(1, value))
    readonly property bool bubbleOpen: _dropUp > 0.01

    signal moved(real newValue)
    signal committed(real newValue)

    implicitWidth: 180
    implicitHeight: Math.max(28, activeThickness + 20)

    readonly property bool hovered: interactive && dragArea.containsMouse
    readonly property bool dragging: interactive && dragArea.pressed
    readonly property real hoverFrac: Math.max(0, Math.min(1, dragArea.mouseX / Math.max(1, width)))

    property real _dragFrac: Math.max(0, Math.min(1, value))
    property bool _wheelDrop: false

    ValenSpring {
        id: paintSpring
        stiffness: Motion.springRun.stiffness
        dampingRatio: Motion.springRun.dampingRatio
        target: Math.max(0, Math.min(1, root.value))
        Component.onCompleted: snapTo(Math.max(0, Math.min(1, root.value)))
    }

    onValueChanged: {
        var clamped = Math.max(0, Math.min(1, value));
        if (dragging) return;
        if (Math.abs(clamped - paintSpring.value) < 0.012) {
            paintSpring.snapTo(clamped);
        } else {
            paintSpring.target = clamped;
        }
    }

    property real _thickness: (hovered || dragging) ? activeThickness : restThickness
    Behavior on _thickness {
        NumberAnimation {
            duration: Motion.standardMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.curveStandard
        }
    }

    readonly property real shownFrac: dragging ? _dragFrac : Math.max(0, Math.min(1, paintSpring.value))
    readonly property real headSpeed: Math.min(1.0, Math.abs(paintSpring.velocity) / 3.2)
    readonly property real beadDiameter: _thickness * (1.0 + Motion.beadSwell * headSpeed)
    readonly property real fillWidth: Math.max(0, Math.min(width, width * shownFrac))

    readonly property bool _wantDrop: showDropBubble && badgeText.length > 0 && (dragging || _wheelDrop) && !Motion.reducedMotion
    property real _dropUp: 0.0

    ValenSpring {
        id: dropBloomSpring
        stiffness: Motion.springBloom.stiffness
        dampingRatio: Motion.springBloom.dampingRatio
        value: 0.0
        target: 0.0
        onValueChanged: {
            if (root._wantDrop) root._dropUp = value;
        }
    }

    NumberAnimation {
        id: dropRetractAnim
        target: root
        property: "_dropUp"
        to: 0.0
        duration: Motion.exitMs
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveExit
    }

    ValenSpring {
        id: dropAtSpring
        stiffness: Motion.springLiquidTrail.stiffness
        dampingRatio: Motion.springLiquidTrail.dampingRatio
        value: root.shownFrac
        target: root.shownFrac
    }

    onShownFracChanged: {
        if (_wantDrop) dropAtSpring.target = shownFrac;
    }

    on_WantDropChanged: {
        if (_wantDrop) {
            dropRetractAnim.stop();
            dropAtSpring.snapTo(shownFrac);
            dropBloomSpring.impulse(Math.max(0.05, _dropUp), 1.0, 0.0);
        } else {
            dropRetractAnim.from = _dropUp;
            dropRetractAnim.restart();
        }
    }

    Timer {
        id: wheelDropTimer
        interval: 620
        onTriggered: root._wheelDrop = false
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: root._thickness
        radius: height * 0.5
        color: root.trackColor

        Rectangle {
            visible: root.hovered && !root.dragging
            width: Math.max(parent.height, parent.width * root.hoverFrac)
            height: parent.height
            radius: parent.radius
            color: ValenPalette.fill
        }

        Rectangle {
            visible: root.shownFrac > 0.001
            width: Math.max(parent.height, Math.min(parent.width, root.fillWidth))
            height: parent.height
            radius: parent.radius
            color: root.ink
        }
    }

    Rectangle {
        visible: !root.dragging && root.shownFrac > 0.001 && root.beadDiameter > root._thickness + 0.35
        width: root.beadDiameter
        height: width
        radius: width * 0.5
        x: Math.max(0, Math.min(root.width - width, Math.max(root._thickness, root.fillWidth) - root._thickness * 0.5 - width * 0.5))
        anchors.verticalCenter: parent.verticalCenter
        color: root.ink
    }

    Item {
        id: dropOverlay
        z: 50
        x: -44
        y: -52
        width: root.width + 88
        height: root.height + 52
        visible: root._dropUp > 0.01

        TextMetrics {
            id: tm
            font.family: Type.uiFamily
            font.weight: Font.DemiBold
            font.pixelSize: 12
            font.features: Type.tabularFeatures
            text: root.badgeText
        }

        Canvas {
            id: dropCanvas
            anchors.fill: parent
            readonly property real up: root._dropUp
            readonly property real baseFrac: root.shownFrac
            readonly property real bodyFrac: dropAtSpring.value
            readonly property string lbl: root.badgeText
            readonly property color paintInk: root.ink
            readonly property color txtInk: ValenPalette.textOnPrimary

            onUpChanged: requestPaint()
            onBaseFracChanged: requestPaint()
            onBodyFracChanged: requestPaint()
            onLblChanged: requestPaint()
            onPaintInkChanged: requestPaint()
            onWidthChanged: requestPaint()

            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                if (up <= 0.01 || root.width <= 4) return;

                var ox = 44.0;
                var oy = 52.0;
                var cy = oy + root.height * 0.5;
                var track = root._thickness;
                var dropRise = 11.0;

                var padX = 11.0;
                var padY = 4.5;
                var w = Math.max(32.0, tm.advanceWidth + padX * 2.0);
                var h = Math.max(22.0, tm.height + padY * 2.0);

                var baseX = ox + Math.max(track * 0.5, Math.min(root.width - track * 0.5, root.width * baseFrac));
                var baseY = cy;

                var restX = ox + root.width * bodyFrac;
                var restY = cy - track * 0.5 - dropRise - h * 0.5;

                var clampUp = Math.max(0.0, Math.min(1.0, up));
                var bodyX = baseX + (restX - baseX) * clampUp;
                var bodyY = baseY + (restY - baseY) * up;

                var s = Math.max(0.0, up);
                var bw = w * s;
                var bh = h * s;

                ctx.fillStyle = paintInk;

                var topY = bodyY + bh * 0.5 - bh * 0.20;
                var halfW = bh * 0.32;
                ctx.beginPath();
                ctx.moveTo(bodyX - halfW, topY);
                ctx.quadraticCurveTo(bodyX - halfW * 0.30, (topY + baseY) * 0.5, baseX - track * 0.24, baseY);
                ctx.lineTo(baseX + track * 0.24, baseY);
                ctx.quadraticCurveTo(bodyX + halfW * 0.30, (topY + baseY) * 0.5, bodyX + halfW, topY);
                ctx.closePath();
                ctx.fill();

                var rx = bodyX - bw * 0.5;
                var ry = bodyY - bh * 0.5;
                var cr = bh * 0.5;
                ctx.beginPath();
                ctx.roundedRect(rx, ry, bw, bh, cr, cr);
                ctx.fill();

                if (s > 0.58 && lbl.length > 0) {
                    var alpha = Math.max(0.0, Math.min(1.0, (s - 0.58) / 0.42));
                    ctx.save();
                    ctx.globalAlpha = alpha;
                    ctx.fillStyle = txtInk;
                    ctx.font = "600 12px \"" + Type.uiFamily + "\"";
                    ctx.textAlign = "center";
                    ctx.textBaseline = "middle";
                    ctx.fillText(lbl, bodyX, bodyY + 0.5);
                    ctx.restore();
                }
            }
        }
    }

    MouseArea {
        id: dragArea
        anchors.fill: parent
        enabled: root.interactive
        hoverEnabled: true
        preventStealing: true
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor

        function _applyAt(mx) {
            var frac = Math.max(0, Math.min(1, mx / Math.max(1, width)));
            root._dragFrac = frac;
            paintSpring.snapTo(frac);
            root.moved(frac);
        }

        onPressed: (ev) => _applyAt(ev.x)
        onPositionChanged: (ev) => { if (pressed) _applyAt(ev.x); }
        onReleased: (ev) => {
            var frac = Math.max(0, Math.min(1, ev.x / Math.max(1, width)));
            root._dragFrac = frac;
            paintSpring.snapTo(frac);
            root.committed(frac);
        }
        onWheel: (ev) => {
            var step = ev.angleDelta.y > 0 ? 0.05 : -0.05;
            var next = Math.max(0, Math.min(1, root.value + step));
            root._wheelDrop = true;
            wheelDropTimer.restart();
            root.moved(next);
            root.committed(next);
        }
    }
}
