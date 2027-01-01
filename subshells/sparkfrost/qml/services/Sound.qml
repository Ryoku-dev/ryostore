pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"

// What the ornaments hear, worked out once for all of them: sixteen bands
// that glide up quickly and sink slowly, their peaks, the bass, and each beat
// as it runs out. The feed gives thirty readings a second; between two of
// them the bands go on moving, so a faster clock shows more,
// not the same twice. It steps on the ambient clock's tick, and only while
// something shown holds it, so a faster feed never draws more frames.
Singleton {
    id: root

    // Four bands in each, as `var` and not `vector4d`: a binding from one
    // vector4d property to another costs 17 µs in Qt 6.12, through a var
    // under 2, and these are read by every ornament at every frame.
    property var l0: Qt.vector4d(0, 0, 0, 0)
    property var l1: Qt.vector4d(0, 0, 0, 0)
    property var l2: Qt.vector4d(0, 0, 0, 0)
    property var l3: Qt.vector4d(0, 0, 0, 0)
    property var p0: Qt.vector4d(0, 0, 0, 0)
    property var p1: Qt.vector4d(0, 0, 0, 0)
    property var p2: Qt.vector4d(0, 0, 0, 0)
    property var p3: Qt.vector4d(0, 0, 0, 0)
    // The same bands as a list, for items that want just one.
    property var bands: root.zeros()
    property real bass: 0
    // 0 at rest .. 1 with sound.
    property real act: 0
    // How far the last beat has run, 0..1; below 0, none.
    property real beat: -1
    property real glow: 0

    // Who listens. `ask` also keeps the spectrum coming where the bar's own
    // reaction is off (a panel does).
    property var holders: []
    property var askers: []
    function hold(who, on, ask) {
        const has = root.holders.includes(who);
        if (on && !has)
            root.holders = root.holders.concat([who]);
        else if (!on && has)
            root.holders = root.holders.filter(h => h !== who);
        const asks = root.askers.includes(who);
        if (on && ask && !asks) {
            root.askers = root.askers.concat([who]);
            Cava.watch(true);
        } else if (!on && asks) {
            root.askers = root.askers.filter(h => h !== who);
            Cava.watch(false);
        }
    }

    // How fast each band moves, per second.
    property var speeds: root.zeros()
    // Loud and quiet passages, over a second or two.
    property real swell: 0

    function zeros() {
        return new Array(16).fill(0);
    }
    // Waves on screen (SoundWave.qml), which draw the peaks too.
    property int waves: 0
    property var peaks: root.zeros()
    property var falls: root.zeros()
    property real mean: 0
    property real since: 1
    property real lastT: -1

    Connections {
        target: AmbientClock
        enabled: root.holders.length > 0
        function onTChanged() {
            let dt = root.lastT < 0 ? 0.033 : AmbientClock.t - root.lastT;
            root.lastT = AmbientClock.t;
            root.step(dt < 0 || dt > 0.2 ? 0.033 : dt);
        }
    }

    // What each band aims for, worked out once per reading: the clock ticks
    // up to twice as often as the feed comes.
    property var aims: root.zeros()
    property bool stale: true
    readonly property real gain: Settings.o.sensitivity / 100
    onGainChanged: root.stale = true
    Connections {
        target: Cava
        function onLevelsChanged() {
            root.stale = true;
        }
        function onHeardChanged() {
            root.stale = true;
        }
    }
    function aim(l, n) {
        const a = root.aims, gain = root.gain;
        // Lifted a little, so quiet passages still show.
        for (let i = 0; i < 16; i++)
            a[i] = n > 0 ? Math.min(1, 1.2 * Math.pow(Math.max(0, (l[Math.min(n - 1, Math.floor(i * n / 16))] || 0) * gain), 0.75)) : 0;
        root.playing = n > 0;
        root.stale = false;
    }
    property bool playing: false

    function step(dt) {
        if (root.stale) {
            const l = Cava.levels;
            root.aim(l, Cava.heard ? (l?.length ?? 0) : 0);
        }
        const playing = root.playing;
        // Nothing heard and all settled: leave every value alone.
        if (!playing && root.act === 0 && root.beat < 0 && root.swell === 0)
            return;
        // Each band hangs on a spring that never swings over: tight going up,
        // slack coming down (Settings → Sound → smoothing).
        const up = 40, down = 17 - 0.11 * Settings.o.smoothing, eu = Math.exp(-up * dt), ed = Math.exp(-down * dt), sp = root.speeds;
        // Each property is read once: in the loop it would be looked up anew.
        const a = root.aims, was = root.bands, b = new Array(16), p = root.peaks, f = root.falls;
        for (let i = 0; i < 16; i++) {
            const v = a[i], off = was[i] - v, rise = off < 0, w = rise ? up : down, e = rise ? eu : ed, go = (sp[i] + w * off) * dt;
            sp[i] = (sp[i] - w * go) * e;
            let now = v + (off + go) * e;
            if (now < 0.0005) {
                now = 0;
                sp[i] = Math.max(0, sp[i]);
            }
            b[i] = now;
            if (now >= p[i]) {
                p[i] = now;
                f[i] = 0;
            } else {
                f[i] += dt * 1.6;
                p[i] = Math.max(now, p[i] - f[i] * dt);
            }
        }
        root.bands = b;
        root.l0 = Qt.vector4d(b[0], b[1], b[2], b[3]);
        root.l1 = Qt.vector4d(b[4], b[5], b[6], b[7]);
        root.l2 = Qt.vector4d(b[8], b[9], b[10], b[11]);
        root.l3 = Qt.vector4d(b[12], b[13], b[14], b[15]);
        // Only a wave draws the peaks.
        if (root.waves > 0) {
            root.p0 = Qt.vector4d(p[0], p[1], p[2], p[3]);
            root.p1 = Qt.vector4d(p[4], p[5], p[6], p[7]);
            root.p2 = Qt.vector4d(p[8], p[9], p[10], p[11]);
            root.p3 = Qt.vector4d(p[12], p[13], p[14], p[15]);
        }

        const low = (b[0] + b[1] + b[2]) / 3;
        root.bass = low;
        const goal = playing ? 1 : 0;
        const act = root.act + (goal - root.act) * Math.min(1, dt * 4);
        root.act = Math.abs(goal - act) < 0.004 ? goal : act;

        const whole = playing ? Math.min(1, (b[0] + b[2] + b[4] + b[6] + b[8] + b[10]) / 5) : 0;
        const swell = root.swell + (whole - root.swell) * (1 - Math.exp(-dt / 1.1));
        root.swell = !playing && swell < 0.004 ? 0 : swell;

        // A beat is the bass jumping above its own recent average, as it was
        // just heard: the bands themselves are still on their way.
        const hit = (a[0] + a[1] + a[2]) / 3;
        root.since += dt;
        if (playing && root.since > 0.26 && hit > 0.16 && hit > root.mean * 1.22) {
            root.since = 0;
            root.beat = 0;
            root.glow = Math.min(1, 0.45 + hit * 0.7);
        } else if (root.beat >= 0) {
            const next = root.beat + dt / 0.85;
            root.beat = next >= 1 ? -1 : next;
        }
        root.mean += (hit - root.mean) * Math.min(1, dt * 3);
    }
}
