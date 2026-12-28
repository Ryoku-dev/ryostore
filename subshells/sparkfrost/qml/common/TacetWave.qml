pragma ComponentBehavior: Bound

import QtQuick
import "Tacet.js" as Tacet
import "../services/SunetBands.js" as Bands

// The bar's sound in the manner of the Redare line: a row of Tacet glyphs,
// dim at rest, whose needles follow the music near the middle while every
// beat runs out from there along the row as a wave, swelling the needles
// and lighting them as it goes; at the middle, a soft light with rings on
// the beats and a few motes. Without music it settles and stops.
Item {
    id: root

    // Levels 0..1, any count (the shared feed).
    property var levels: []
    // False stops it (nothing shows it).
    property bool animate: true
    property bool playing: false
    property real sensitivity: 1
    // With it, the paint times are logged every ten seconds.
    property bool debug: false

    // The reference's canvas is 130 px tall and 760 wide for 18 glyphs;
    // the bar is thin, so its glyphs are drawn as for a 95 px canvas.
    readonly property real k: Math.max(0.2, root.height / 95)
    readonly property real step: 760 / 18 * root.k
    readonly property int count: Math.max(3, Math.min(32, Math.floor(root.width / root.step)))
    readonly property real span: root.count * root.step
    readonly property real pad: (root.width - root.span) / 2
    // The line the glyphs stand on, px from the top.
    property real cy: root.height / 2
    readonly property real middle: root.width / 2

    readonly property bool alive: root.visible && root.animate && root.width > 0 && Theme.live && !ShellState.coveredOutputs.includes(root.Screen.name)
    property bool settled: false

    property var st: null

    function makeState() {
        const G = [], drawn = [], wv = [], amps = [];
        for (let i = 0; i < 32; i++) {
            G.push(Tacet.glyph(i + 1));
            drawn.push({
                px: 0,
                S: 1,
                b: 0,
                time: 0,
                wob: 0,
                amps: null
            });
            wv.push(Tacet.still({}));
            amps.push({
                main: 1,
                inner: 1,
                hair: 1,
                axial: 1
            });
        }
        return {
            G: G,
            drawn: drawn,
            wv: wv,
            amps: amps,
            b: new Array(32).fill(0),
            B: new Array(32).fill(0),
            S: Bands.state(),
            wave: Tacet.waves(),
            live: Tacet.live({}, Bands.state()),
            beatFlash: 0,
            act: 0,
            tt: 0,
            clock: 0,
            acc: 0,
            lastSig: -1,
            quiet: 0
        };
    }

    // It moves on the shared ambient clock (Settings → Motion → frames per
    // second, 30 unless set), the same tick as the star, the workspaces and
    // the stardust, so the bar draws that many frames with music and no
    // more. A running animation would keep the window drawing at the
    // screen's full rate.
    readonly property bool ticking: root.alive && !root.settled
    property real lastT: -1
    onTickingChanged: {
        AmbientClock.hold(root, root.ticking);
        root.lastT = -1;
    }
    Component.onDestruction: AmbientClock.hold(root, false)
    Connections {
        target: AmbientClock
        enabled: root.ticking

        function onTChanged() {
            if (!root.st)
                return;
            const t = AmbientClock.t;
            let dt = root.lastT < 0 ? 1 / AmbientClock.rate : t - root.lastT;
            if (dt < 0)
                dt += 3600;
            root.lastT = t;
            root.tick(Math.min(0.05, dt));
        }
    }

    function tick(dt) {
        const s = root.st, k = root.k, n = root.count;
        const playing = root.playing && (root.levels?.length ?? 0) > 0;
        s.clock += dt;
        light.now = s.clock;
        if (playing)
            s.tt += dt;

        const raw = playing ? Bands.bandsOf(root.levels) : null;
        if (raw) {
            raw.bass = Math.min(1, raw.bass * root.sensitivity);
            raw.mid = Math.min(1, raw.mid * root.sensitivity);
            raw.treb = Math.min(1, raw.treb * root.sensitivity);
            raw.rms = Math.min(1, raw.rms * root.sensitivity);
        }
        const S = s.S;
        Bands.smooth(S, raw, playing, dt);
        const beat = playing && Bands.beat(S, dt);
        if (beat) {
            light.ring(false);
            s.beatFlash = 1;
        }
        s.beatFlash *= Bands.decay(0.88, dt);
        const act = playing && S.rms > 0.02 ? 1 : 0;
        s.act += (act - s.act) * Bands.share(act > s.act ? 0.55 : 0.10, dt);

        const live = Tacet.live(s.live, S);
        Tacet.record(s.wave, live, S.rms, dt);

        const sig = 38 * k, lerp = Bands.share(0.08, dt);
        for (let i = 0; i < n; i++) {
            const px = root.pad + root.step * (i + 0.5), d = px - root.middle;
            const prox = Math.exp(-d * d / (2 * sig * sig));
            const wv = Tacet.at(s.wave, Math.abs(d), k, s.wv[i]);
            const a = s.amps[i];
            a.main = wv.main + (live.main - wv.main) * prox;
            a.inner = wv.inner + (live.inner - wv.inner) * prox;
            a.hair = wv.hair + (live.hair - wv.hair) * prox;
            a.axial = wv.axial + (live.axial - wv.axial) * prox;
            // Lit while music plays, dim slate at rest; the middle and the
            // passing waves light it more.
            const goal = (0.32 + prox * (0.35 + 0.5 * S.rms + 0.3 * s.beatFlash)) * s.act;
            s.B[i] += (goal - s.B[i]) * lerp;
            const g = s.drawn[i];
            g.px = px;
            g.S = ((15 + 9 * s.act) * Tacet.pat[i % Tacet.pat.length] + 5 + prox * 10 * S.rms) * k;
            g.b = s.B[i] + wv.light;
            g.time = s.tt + i;
            g.wob = 0.25 * s.act + prox * 1.2;
            g.amps = a;
            s.b[i] = g.b;
        }

        // The light at the middle: only with sound, softer than the Redare line's.
        const br = 0.7 * s.act * (0.55 + 0.6 * S.rms + 0.35 * s.beatFlash);
        light.head = root.middle;
        light.br = br;
        light.bass = S.bass;
        light.mid = S.mid;
        light.treb = S.treb;
        light.rms = S.rms;
        light.flash = s.beatFlash;
        light.tt = s.tt;
        if (playing) {
            let m = Math.min(1, 0.05 + S.treb * 0.3 + S.rms * 0.1) * 60 * dt;
            for (; m >= 1; m--)
                root.emit(s);
            if (Math.random() < m)
                root.emit(s);
        }

        row.send(s.b);
        // Repaint only what changed; once quiet for two seconds, stop.
        let h = s.tt * 1000 + root.width + n;
        for (let i = 0; i < n; i++) {
            const g = s.drawn[i], a = g.amps;
            h += (i + 1) * (g.b * 3.1 + g.S * 0.7 + a.main + a.inner * 1.3 + a.hair * 1.7 + a.axial * 2.3);
        }
        if (Math.abs(h - s.lastSig) >= 1e-4) {
            s.lastSig = h;
            s.quiet = 0;
            row.repaint();
        } else {
            s.quiet += dt;
        }
        root.settled = !playing && s.quiet > 2;
        if (root.debug) {
            s.frames = (s.frames ?? 0) + 1;
            if (s.clock - (s.logged ?? 0) >= 10) {
                const p = row.stats;
                console.log("tacet wave (bar): " + s.frames + " frames, " + n + " glyphs; paint with raster avg " + (p.rasterMs / Math.max(1, p.rasters)).toFixed(2) + " ms max " + p.rasterMax + " ms over " + p.rasters + " paints");
                s.logged = s.clock;
                s.frames = 0;
                p.paints = p.paintMs = p.paintMax = 0;
                p.rasters = p.rasterMs = p.rasterMax = 0;
            }
        }
    }

    function emit(s) {
        const k = root.k;
        light.mote(root.middle + (Math.random() - 0.5) * 6 * k, root.cy + (Math.random() - 0.5) * 6 * k, (Math.random() - 0.5) * 36 * k, (Math.random() - 0.5) * 26 * k, 0.6 + Math.random() * 1.1, Math.random() * 6);
    }

    onPlayingChanged: {
        if (root.playing)
            root.settled = false;
    }
    onCountChanged: {
        if (root.st)
            row.drawn = root.st.drawn.slice(0, root.count);
    }
    Component.onCompleted: {
        const s = root.makeState();
        root.st = s;
        row.glyphs = s.G;
        row.drawn = s.drawn.slice(0, root.count);
        root.tick(0);
        AmbientClock.hold(root, root.ticking);
    }

    TacetRow {
        id: row
        anchors.fill: parent
        debug: root.debug
        k: root.k
        pad: root.pad
        span: root.span
        count: root.count
        cy: root.cy
    }
    TacetLight {
        id: light
        anchors.fill: parent
        k: root.k
        cy: root.cy
        head: root.middle
    }
}
