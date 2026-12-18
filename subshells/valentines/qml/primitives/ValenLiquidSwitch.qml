/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"
import "../services"

Item {
    id: s

    property bool checked: false
    property bool interactive: true
    property color accentColor: ValenPalette.primary
    property color offColor: ValenPalette.fillStrong
    property color baseColor: ValenPalette.surface

    signal toggled(bool value)

    implicitWidth: 50
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight
    opacity: enabled ? 1.0 : 0.45

    readonly property real inset: 3
    readonly property real kh0: height - 2 * inset
    readonly property real kw0: Math.round(kh0 * 1.48)
    readonly property real travel: Math.max(1, width - 2 * inset - kw0)

    property real pL: 0
    property real pR: 0
    property bool ready: false
    property bool dragging: false
    property bool holdGlass: false
    readonly property real pm: Math.max(0, Math.min(1, (pL + pR) * 0.5))

    readonly property bool useGlass: Settings.glassBlur && !Motion.reducedMotion
    readonly property bool glassOn: ma.pressed || holdGlass
    property real pressT: glassOn ? 1.0 : 0.0
    Behavior on pressT {
        NumberAnimation {
            duration: s.glassOn ? 360 : 280
            easing.type: Easing.OutBack
            easing.overshoot: 2.1
        }
    }

    Timer { id: holdTimer; interval: 420; onTriggered: s.holdGlass = false }

    readonly property real kw: kw0 + height * 0.42 * pressT
    readonly property real kh: kh0 + height * 0.22 * pressT
    readonly property real leftEdge: inset + pL * travel - (kw - kw0) * 0.5
    readonly property real rightEdge: inset + kw0 + pR * travel + (kw - kw0) * 0.5

    readonly property color trackCol: Qt.rgba(
        offColor.r + (accentColor.r - offColor.r) * pm,
        offColor.g + (accentColor.g - offColor.g) * pm,
        offColor.b + (accentColor.b - offColor.b) * pm,
        offColor.a + (accentColor.a - offColor.a) * pm
    )

    NumberAnimation { id: animL; target: s; property: "pL" }
    NumberAnimation { id: animR; target: s; property: "pR" }

    function settleTo(t) {
        if (!ready || Motion.reducedMotion) {
            pL = t; pR = t;
            return;
        }
        var up = t >= (pL + pR) * 0.5;
        animL.stop(); animR.stop();
        var lead = up ? animR : animL;
        var trail = up ? animL : animR;
        lead.duration = 280; lead.easing.type = Easing.OutBack; lead.easing.overshoot = 1.6;
        trail.duration = 410; trail.easing.type = Easing.OutBack; trail.easing.overshoot = 0.85;
        animL.to = t; animR.to = t;
        animL.start(); animR.start();
    }

    onCheckedChanged: {
        if (ready && !dragging && !ma.pressed) settleTo(checked ? 1 : 0);
    }

    Component.onCompleted: {
        pL = checked ? 1 : 0;
        pR = pL;
        ready = true;
    }

    Rectangle {
        anchors.fill: parent
        radius: height * 0.5
        color: s.trackCol
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.14)
    }

    readonly property real m: 20
    Item {
        id: lyr
        visible: s.useGlass && s.pressT > 0.02
        x: -s.m; y: -s.m
        width: s.width + 2 * s.m
        height: s.height + 2 * s.m
        Rectangle { anchors.fill: parent; color: s.baseColor }
        Rectangle {
            x: s.m; y: s.m
            width: s.width; height: s.height
            radius: height * 0.5
            color: s.trackCol
            opacity: 0.42
        }
    }

    ShaderEffectSource {
        id: ses
        sourceItem: (s.useGlass && s.pressT > 0.02) ? lyr : null
        hideSource: true
        live: s.useGlass && s.pressT > 0.02
        mipmap: true
        smooth: true
        visible: false
    }

    Item {
        id: knob
        x: s.leftEdge
        y: (s.height - height) * 0.5
        width: Math.max(height, s.rightEdge - s.leftEdge)
        height: s.kh
        readonly property real rad: height * 0.5

        Rectangle {
            anchors.fill: parent
            radius: knob.rad
            color: s.checked ? ValenPalette.textOnPrimary : ValenPalette.text
            opacity: s.useGlass ? Math.max(0.0, 1.0 - s.pressT * 1.35) : 1.0
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.20)
        }

        ShaderEffect {
            visible: s.useGlass && s.pressT > 0.02
            opacity: Math.min(1.0, s.pressT * 1.55)
            x: -6; y: -6
            width: knob.width + 12
            height: knob.height + 12
            fragmentShader: Qt.resolvedUrl("../shaders/valen_liquidglass.frag.qsb")
            property variant src: ses
            property vector2d itemSize: Qt.vector2d(width, height)
            property vector2d glassSize: Qt.vector2d(knob.width, knob.height)
            property vector2d srcSize: Qt.vector2d(lyr.width, lyr.height)
            property vector2d srcOffset: Qt.vector2d(s.m + knob.x - 6, s.m + knob.y - 6)
            property real pad: 6
            property real radius: knob.rad
            property real bezel: knob.rad * 0.82
            property real thickness: Math.round(s.kh0 * 0.95) * Settings.glassLiquid
            property real dispersion: 0.075 * Settings.glassDispersion
            property real blurPx: 0.9
            property real tintMix: 0.14
            property real saturation: 1.55
            property real rim: 0.92
            property real grain: 0.008
            property real magnify: 0.12
            property real shadowAmt: 0.40
            property real rimTint: 0.25
            property real ringW: 0.95
            property real flatInner: 1.0
            property color tintColor: ValenPalette.glassVeil
            property color accentColor: Qt.rgba(s.accentColor.r, s.accentColor.g, s.accentColor.b, 0.30)
        }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        anchors.margins: -4
        enabled: s.interactive && s.enabled
        preventStealing: true
        cursorShape: Qt.PointingHandCursor

        property real pressX: 0
        property real lastX: 0
        property real grabDx: 0
        property real vx: 0

        function _sx(mEv) { return ma.mapToItem(s, mEv.x, mEv.y).x; }

        onPressed: (ev) => {
            holdTimer.stop();
            s.holdGlass = false;
            animL.stop(); animR.stop();
            var a = (s.pL + s.pR) * 0.5;
            s.pL = a; s.pR = a;
            pressX = _sx(ev);
            lastX = pressX;
            vx = 0;
            grabDx = pressX - (s.inset + s.kw0 * 0.5 + a * s.travel);
            s.dragging = false;
        }
        onPositionChanged: (ev) => {
            if (!pressed) return;
            var x = _sx(ev);
            if (!s.dragging && Math.abs(x - pressX) > 3) s.dragging = true;
            if (!s.dragging) return;
            var lo = s.inset + s.kw0 * 0.5;
            var hi = s.width - s.inset - s.kw0 * 0.5;
            var c = Math.max(lo, Math.min(hi, x - grabDx));
            var p = (c - lo) / Math.max(1, hi - lo);
            s.pL = p; s.pR = p;
            vx = vx * 0.5 + (x - lastX) * 0.5;
            lastX = x;
        }
        onReleased: {
            var nextVal;
            if (s.dragging) {
                var p = (s.pL + s.pR) * 0.5;
                nextVal = Math.abs(vx) > 3.5 ? vx > 0 : p > 0.5;
            } else {
                nextVal = !s.checked;
            }
            s.dragging = false;
            s.holdGlass = true;
            holdTimer.restart();
            s.settleTo(nextVal ? 1 : 0);
            if (nextVal !== s.checked) s.toggled(nextVal);
        }
    }
}
