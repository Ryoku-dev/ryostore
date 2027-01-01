import QtQuick

// The life between the bar's islands. It never stands still: at rest the
// stars breathe and the dust drifts; with music it follows the sound.
// Modes: stardust, constellation, rings, rays, crystals, spectrum.
//
// One shader draws it. It moves on the shared ambient clock and takes the
// sound (sixteen numbers) on the same tick.
ShaderEffect {
    id: root

    property var levels: []
    property string mode: "stardust"

    // Uniforms
    property real time: 0
    readonly property vector2d size: Qt.vector2d(root.width, root.height)
    readonly property real kind: ({
            stardust: 0,
            constellation: 1,
            rings: 2,
            rays: 3,
            crystals: 4,
            spectrum: 5
        })[root.mode] ?? 0
    readonly property real idle: Settings.o.ambience / 100
    property real energy: 0
    property real pulse: 0
    property real seed: Math.round(Math.random() * 1000)
    property color accent: Theme.rawAccent
    readonly property vector4d shift: Theme.shift
    property color warm: "#ffc78c"
    property vector4d bandsA: Qt.vector4d(0, 0, 0, 0)
    property vector4d bandsB: Qt.vector4d(0, 0, 0, 0)
    property vector4d bandsC: Qt.vector4d(0, 0, 0, 0)
    property vector4d bandsD: Qt.vector4d(0, 0, 0, 0)

    property real beats: 0
    property real bass: 0

    property real slowEnergy: 0
    property var shown: new Array(16).fill(0)
    property real lastBeat: 0
    // The clock's time of the beat that is fading; -1 for none.
    property real beatAt: -1

    fragmentShader: Qt.resolvedUrl("../shaders/ambience.frag.qsb")

    function feed() {
        const l = root.levels;
        // The same at any rate of the clock; written for 30 a second.
        const share = k => 1 - Math.pow(1 - k, AmbientClock.spacing * 0.03);
        const n = l ? l.length : 0;
        const s = Settings.o.sensitivity / 100;
        let e = 0;
        if (n > 0) {
            const m = Math.min(n, 10);
            for (let i = 0; i < m; i++)
                e += l[i];
            e = Math.min(1, e / m * 1.5 * s);
        }
        root.energy += (e - root.energy) * share(0.45);
        root.slowEnergy += (e - root.slowEnergy) * share(0.06);

        // A beat is the energy jumping above its own recent average.
        const now = Date.now();
        if (n > 0 && root.energy > 0.12 && root.energy > root.slowEnergy * 1.3 && now - root.lastBeat > 220) {
            root.lastBeat = now;
            root.beats = (root.beats + 1) % 997;
            // The ticks below fade it.
            root.beatAt = AmbientClock.t;
        }

        const b = root.shown, near = share(0.55), away = share(0.30);
        for (let i = 0; i < 16; i++) {
            const v = n > 0 ? Math.min(1, l[Math.min(n - 1, Math.floor(i * n / 16))] * s) : 0;
            b[i] += (v - b[i]) * (v > b[i] ? near : away);
        }
        root.bandsA = Qt.vector4d(b[0], b[1], b[2], b[3]);
        root.bandsB = Qt.vector4d(b[4], b[5], b[6], b[7]);
        root.bandsC = Qt.vector4d(b[8], b[9], b[10], b[11]);
        root.bandsD = Qt.vector4d(b[12], b[13], b[14], b[15]);
        const lows = (b[0] + b[1] + b[2]) / 3;
        root.bass = root.bass + (lows - root.bass) * share(lows > root.bass ? 0.6 : 0.15);
    }

    // The sound is taken on the clock's tick, so a faster feed (Ryoku's
    // analysis, or cava) does not make the bar draw more frames.
    Connections {
        target: AmbientClock
        enabled: root.ticking
        function onTChanged() {
            root.feed();
            if (root.beatAt < 0)
                return;
            let dt = AmbientClock.t - root.beatAt;
            if (dt < 0)
                dt += 3600;
            const u = Theme.k > 0 ? dt / (0.76 * Theme.k) : 1;
            root.pulse = 1 - AmbientClock.easeOut(u);
            if (u >= 1)
                root.beatAt = -1;
        }
    }

    // The shared ambient clock: the same tick as the bar's other ornaments.
    readonly property bool alive: root.visible && Theme.live && !ShellState.coveredOutputs.includes(root.Screen.name)
    readonly property bool ticking: root.alive
    onTickingChanged: AmbientClock.hold(root, root.ticking)
    Component.onCompleted: AmbientClock.hold(root, root.ticking)
    Component.onDestruction: AmbientClock.hold(root, false)
    Binding {
        target: root
        property: "time"
        value: AmbientClock.t
        when: root.ticking
    }
}
