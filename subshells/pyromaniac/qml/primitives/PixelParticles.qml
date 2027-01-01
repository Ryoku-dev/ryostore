/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../theme"

// Hard square particles stepped at the pixel frame rate: sparks (fast, fall)
// or smoke (slow, rise, grow). Call burst(x, y, n) or set `emitting`.
Item {
    id: pp

    property string kind: "sparks"          // "sparks" | "smoke"
    property bool emitting: false
    property point emitAt: Qt.point(0, 0)
    property int rate: kind === "smoke" ? 3 : 0   // particles per second when emitting
    property real block: kind === "smoke" ? 6 : 4
    property real drift: 0                  // smoke: px/s pulled to the right
    readonly property bool busy: _parts.length > 0 || emitting

    property var _parts: []
    property real _acc: 0

    function burst(x, y, n) {
        var list = _parts.slice();
        for (var i = 0; i < n; ++i) list.push(_spawn(x, y));
        _parts = list;
    }

    function burstArc(x, y, n, angleRad, spreadRad) {
        var list = _parts.slice();
        for (var i = 0; i < n; ++i) {
            var a = angleRad + (Math.random() - 0.5) * spreadRad;
            var v = 240 + Math.random() * 340;
            var kick = 6 + Math.random() * 26;
            list.push({
                x: x + Math.cos(a) * kick, y: y + Math.sin(a) * kick,
                vx: Math.cos(a) * v, vy: Math.sin(a) * v,
                life: 0, max: 0.34 + Math.random() * 0.38,
                s: Math.random() < 0.55 ? 2 : 1, ph: 0
            });
        }
        _parts = list;
    }

    function _spawn(x, y) {
        if (kind === "smoke") {
            return { x: x + (Math.random() - 0.5) * 8, y: y - 4, vx: 10 + Math.random() * 14, vy: -(52 + Math.random() * 34),
                     life: 0, max: 3.4 + Math.random() * 1.6, s: 1 + Math.floor(Math.random() * 2), ph: Math.random() * 6.28 };
        }
        var a = -Math.PI / 2 + (Math.random() - 0.5) * 2.2;
        var v = 180 + Math.random() * 260;
        var kick = 4 + Math.random() * 18;
        return { x: x + Math.cos(a) * kick, y: y + Math.sin(a) * kick, vx: Math.cos(a) * v, vy: Math.sin(a) * v,
                 life: 0, max: 0.34 + Math.random() * 0.32, s: Math.random() < 0.45 ? 2 : 1, ph: 0 };
    }

    function _step(dt) {
        var out = [];
        for (var i = 0; i < _parts.length; ++i) {
            var p = _parts[i];
            p.life += dt;
            if (p.life >= p.max) continue;
            if (kind === "smoke") {
                p.x += (p.vx + drift + Math.sin(p.ph + p.life * 2.2) * 18) * dt;
                p.y += p.vy * dt;
                p.vy *= 0.985;
            } else {
                p.vy += 900 * dt;
                p.x += p.vx * dt;
                p.y += p.vy * dt;
            }
            out.push(p);
        }
        if (emitting && rate > 0) {
            _acc += dt * rate;
            while (_acc >= 1) { out.push(_spawn(emitAt.x, emitAt.y)); _acc -= 1; }
        }
        _parts = out;
    }

    Timer {
        interval: Pyro.pixelFrameMs
        repeat: true
        running: pp.visible && pp.busy && !Pyro.reducedMotion
        onTriggered: pp._step(interval / 1000)
    }

    Repeater {
        model: pp._parts.length
        Rectangle {
            id: partRect
            required property int index
            readonly property var p: pp._parts[partRect.index] || { x: 0, y: 0, life: 0, max: 1, s: 1 }
            readonly property real t: p.life / p.max
            readonly property real sz: pp.kind === "smoke"
                ? pp.block * Math.round(p.s + t * 3) : pp.block * p.s
            x: Math.round((p.x - sz / 2) / pp.block) * pp.block
            y: Math.round((p.y - sz / 2) / pp.block) * pp.block
            width: sz
            height: sz
            antialiasing: false
            border.width: pp.kind === "smoke" ? 2 : 1
            border.color: Pyro.ink
            color: pp.kind === "smoke"
                ? (t < 0.35 ? Pyro.bone : t < 0.7 ? Pyro.bone2 : Pyro.ash)
                : (t < 0.28 ? Pyro.hot : t < 0.58 ? Pyro.core : t < 0.82 ? Pyro.flame : Pyro.ember)
        }
    }
}
