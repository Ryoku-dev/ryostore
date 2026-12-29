.pragma library

// The Tacet-mark glyphs of sunet-waveform-reference.html, shared by the
// Redare progress line (panels/TacetSeek.qml) and the bar's sound
// (common/TacetWave.qml): the seeded needle stacks, their colours and how
// a body is drawn, and the sound waves that run along a row of them.

// The reference's sizes for its 18 glyphs; longer rows repeat them.
var pat = [0.2, 0.38, 0.62, 0.4, 0.28, 0.75, 0.45, 0.3, 0.55, 0.35, 0.22, 0.48, 0.3, 0.6, 0.36, 0.24, 0.42, 0.2];
var SEED = 11;

function rng(s) {
    return function () {
        s = (s * 16807) % 2147483647;
        return s / 2147483647;
    };
}

// glyph(): a main needle (the bass), 2–3 pairs of inner ones (the mids),
// two hairs (the treble) and one along the line (the loudness).
function glyph(seed, seedBase) {
    var r = rng(seed * 9973 + (seedBase === undefined ? SEED : seedBase)), st = [];
    st.push({ kind: "main", v: 0, L: 0.85 + r() * 0.3, R: 0.85 + r() * 0.3, t: 0.12, ph: r() * 6 });
    var n = 2 + Math.floor(r() * 2);
    for (var k = 1; k <= n; k++) {
        for (var j = 0; j < 2; j++) {
            var sg = j === 0 ? -1 : 1;
            var f = Math.pow(0.52, k) * (0.7 + r() * 0.6);
            var v = sg * (k * 0.105 + r() * 0.03);
            var L = f * (0.5 + r() * 0.9);
            var R = f * (0.5 + r() * 0.9);
            st.push({ kind: "inner", v: v, L: L, R: R, t: 0.075 * Math.pow(0.78, k), ph: r() * 6 });
        }
    }
    for (var h = 0; h < 2; h++) {
        var s2 = r() < 0.5 ? -1 : 1, side = r() < 0.5;
        var v2 = s2 * (0.03 + r() * 0.1);
        var L2 = side ? 0.55 + r() * 0.5 : 0.1;
        var R2 = side ? 0.1 : 0.55 + r() * 0.5;
        st.push({ kind: "hair", v: v2, L: L2, R: R2, t: 0.018, ph: r() * 6 });
    }
    var La = 0.32 + r() * 0.1;
    var Ra = 0.28 + r() * 0.1;
    st.push({ kind: "axial", L: La, R: Ra, t: 0.05, ph: 0 });
    return st;
}

// Fill colours from dim slate to cream, and the white-hot core's, made once.
var fills = (function () {
    var out = [];
    for (var i = 0; i <= 255; i++) {
        var k = i / 255;
        out.push("rgb(" + Math.round(70 + 185 * k) + "," + Math.round(82 + 162 * k) + "," + Math.round(98 + 116 * k) + ")");
    }
    return out;
})();
var cores = (function () {
    var out = [];
    for (var i = 0; i <= 255; i++)
        out.push("rgba(255,255,250," + (i / 255 * 0.9) + ")");
    return out;
})();

// One glyph's body, as drawG() fills it (its glow is in the shaders).
// d: { px, S, b, time, wob, amps }; y: the line.
function paint(x, g, d, y) {
    var amps = d.amps, S = d.S;
    x.setTransform(0, S, -S, 0, d.px, y);
    x.beginPath();
    for (var i = 0; i < g.length; i++) {
        var n = g[i];
        var a = amps ? amps[n.kind] : 1;
        var m = a * (1 + d.wob * 0.12 * Math.sin(d.time * 2.2 + n.ph));
        var L = n.L * m, R = n.R * m;
        if (n.kind === "axial") {
            x.moveTo(0, -L);
            x.bezierCurveTo(-n.t, -L * 0.3, -n.t, R * 0.3, 0, R);
            x.bezierCurveTo(n.t, R * 0.3, n.t, -L * 0.3, 0, -L);
        } else {
            x.moveTo(-L, n.v);
            x.bezierCurveTo(-L * 0.28, n.v - n.t, R * 0.28, n.v - n.t, R, n.v);
            x.bezierCurveTo(R * 0.28, n.v + n.t, -L * 0.28, n.v + n.t, -L, n.v);
        }
    }
    var kb = Math.min(1, Math.max(0, d.b));
    x.fillStyle = fills[Math.round(kb * 255)];
    x.fill();
    if (d.b > 0.35) {
        var mn = g[0], am = amps ? amps.main : 1, Lm = mn.L * am, Rm = mn.R * am;
        x.beginPath();
        x.moveTo(-Lm * 0.8, 0);
        x.bezierCurveTo(-Lm * 0.2, -mn.t * 0.35, Rm * 0.2, -mn.t * 0.35, Rm * 0.8, 0);
        x.bezierCurveTo(Rm * 0.2, mn.t * 0.35, -Lm * 0.2, mn.t * 0.35, -Lm * 0.8, 0);
        x.fillStyle = cores[Math.round(kb * 255)];
        x.fill();
    }
}

// The needles' live sizes from the smoothed bands (the reference's `live`).
function live(out, S) {
    out.main = 0.55 + 0.9 * S.bass;
    out.inner = 0.5 + 1.0 * S.mid;
    out.hair = 0.4 + 1.4 * S.treb;
    out.axial = 0.6 + 0.8 * S.rms;
    return out;
}

// ── Sound waves. What was heard is kept 120 times a second for two
// seconds; a glyph at some distance from where the sound starts (the
// playhead) gets what was heard a moment ago, weaker the farther it is, so
// each beat runs out along the row. Each needle kind swells by how far the
// sound is above its own slow average, and the wave brings some light.
var RATE = 120;
var SPEED = 380;      // reference px a second
var REACH = 420;      // reference px to fall to a third
var STRENGTH = 1.5;
var LIGHT = 3.0;
var KINDS = ["main", "inner", "hair", "axial", "rms"];

function waves() {
    var w = { n: 256, pos: 0, acc: 0, filled: 0, ch: {}, avg: { main: 0.55, inner: 0.5, hair: 0.4, axial: 0.6, rms: 0 } };
    for (var i = 0; i < KINDS.length; i++)
        w.ch[KINDS[i]] = new Float32Array(w.n);
    return w;
}

function record(w, lv, rms, dt) {
    var f = 1 - Math.pow(1 - 0.015, dt * 60);
    w.avg.main += (lv.main - w.avg.main) * f;
    w.avg.inner += (lv.inner - w.avg.inner) * f;
    w.avg.hair += (lv.hair - w.avg.hair) * f;
    w.avg.axial += (lv.axial - w.avg.axial) * f;
    w.avg.rms += (rms - w.avg.rms) * f;
    w.acc += dt;
    var step = 1 / RATE;
    while (w.acc >= step) {
        w.ch.main[w.pos] = lv.main;
        w.ch.inner[w.pos] = lv.inner;
        w.ch.hair[w.pos] = lv.hair;
        w.ch.axial[w.pos] = lv.axial;
        w.ch.rms[w.pos] = rms;
        w.pos = (w.pos + 1) % w.n;
        w.filled = Math.min(w.n, w.filled + 1);
        w.acc -= step;
    }
}

// What a channel held `delay` seconds ago.
function sample(w, name, delay) {
    if (w.filled === 0)
        return w.avg[name];
    var c = w.ch[name];
    var back = Math.min(w.filled - 1, Math.max(0, delay * RATE));
    var i0 = Math.floor(back), t = back - i0;
    var a = c[(w.pos - 1 - i0 + w.n * 2) % w.n];
    var b = c[(w.pos - 2 - i0 + w.n * 2) % w.n];
    return i0 + 1 < w.filled ? a + (b - a) * t : a;
}

// The wave at d px from where it starts (k: the reference's px in ours):
// out.main … out.axial multiply the needles, out.light adds to the glow.
function at(w, d, k, out) {
    var delay = d / (SPEED * k);
    var reach = Math.exp(-d / (REACH * k));
    for (var i = 0; i < 4; i++) {
        var name = KINDS[i];
        var v = sample(w, name, delay), avg = w.avg[name];
        var swell = 1 + STRENGTH * reach * (v - avg) / Math.max(0.3, avg);
        out[name] = Math.max(0.55, Math.min(1.9, swell));
    }
    out.light = reach * Math.min(0.6, LIGHT * Math.max(0, sample(w, "rms", delay) - w.avg.rms));
    return out;
}

function still(out) {
    out.main = out.inner = out.hair = out.axial = 1;
    out.light = 0;
    return out;
}
