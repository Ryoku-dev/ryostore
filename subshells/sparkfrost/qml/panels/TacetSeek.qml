pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"
import "../common/Tacet.js" as Tacet
import "../services/SunetBands.js" as Bands

// The progress line of the music cards, ported from
// sunet-waveform-reference.html. A row of glyphs in the manner of a Tacet
// mark: smooth needles stacked across the line, a main one the bass drives,
// inner pairs the mids, two hairs the treble and one along the line the
// loudness. The playhead is light only. As it passes a glyph, the glyph
// keeps the sound of that moment, so the played part shows the song's
// history; near the playhead the glyphs grow and follow the live sound,
// and every beat runs out from the playhead along the whole row as a
// wave, swelling the needles and lighting them as it goes. A click or a
// drag moves the playhead on a critically damped spring; the player seeks
// on release.
//
// The glyphs are common/TacetRow.qml (a Canvas for the bodies, shaders for
// their glow and the played line), the playhead common/TacetLight.qml; the
// unplayed line and the dots between glyphs are plain items. Sizes are the
// reference's (a 760 px wide canvas) times k.
Item {
    id: root

    property real waveHeight: 44
    // How far above its slot the light may reach: the gap above it.
    property real bleed: 14

    implicitHeight: root.waveHeight + 18
    activeFocusOnTab: Media.canSeek
    Accessible.role: Accessible.Slider
    Accessible.name: I18n.t("position")
    Keys.onLeftPressed: root.jump(-5)
    Keys.onRightPressed: root.jump(5)

    readonly property real k: root.width / 760
    readonly property real pad: 24 * root.k
    readonly property real span: Math.max(1, root.width - 2 * root.pad)
    readonly property real cy: root.waveHeight / 2
    // The reference's canvas reaches 65 px above and below its line.
    readonly property real reachUp: Math.min(65 * root.k, root.cy + root.bleed)
    readonly property real reachDown: 65 * root.k
    readonly property int count: Tacet.pat.length

    readonly property bool alive: root.visible && ShellState.panelOpen && root.width > 0
    readonly property bool still: Theme.k <= 0
    readonly property bool debug: SunetCava.debug

    // The playhead, px from the left of the stage; bound by the plain items.
    property real headX: root.pad
    // The time shown on the left, whole seconds.
    property int shownSec: 0

    // Everything that changes from frame to frame, as plain JS, so a frame
    // makes no bindings run and allocates next to nothing.
    property var st: null

    // The sound is wanted only while a line shows it.
    property bool claimed: false
    function claim(on) {
        if (on === root.claimed)
            return;
        root.claimed = on;
        SunetCava.use(on);
    }
    onAliveChanged: root.claim(root.alive)

    function makeState() {
        const G = [], drawn = [], blend = [], wv = [], waved = [];
        for (let i = 0; i < root.count; i++) {
            G.push(Tacet.glyph(i + 1));
            drawn.push({
                px: 0,
                S: 1,
                b: 0,
                time: 0,
                wob: 0,
                amps: null
            });
            blend.push({
                main: 1,
                inner: 1,
                hair: 1,
                axial: 1
            });
            wv.push(Tacet.still({}));
            waved.push({
                main: 1,
                inner: 1,
                hair: 1,
                axial: 1
            });
        }
        return {
            G: G,
            drawn: drawn,
            blend: blend,
            wv: wv,
            waved: waved,
            B: new Array(root.count).fill(0),
            b: new Array(root.count).fill(0),
            snap: new Array(root.count).fill(null),
            S: Bands.state(),
            wave: Tacet.waves(),
            live: Tacet.live({}, Bands.state()),
            one: {
                main: 1,
                inner: 1,
                hair: 1,
                axial: 1
            },
            beatFlash: 0,
            act: 0,
            tt: 0,
            clock: 0,
            lastPaint: -1,
            lastSig: -1,
            target: 0,
            shown: 0,
            vel: 0,
            dragging: false,
            wanted: -1,
            holdUntil: 0,
            // debug: bands at 10 Hz, frame times each 10 s
            nextLog: 0,
            beats: 0,
            statFrom: Date.now(),
            ticks: 0,
            tickMs: 0,
            tickMax: 0
        };
    }

    // The position to show: the player's, as Quickshell works it out when
    // read, unless a drag or a seek the player has not caught up with.
    function playerTarget(s) {
        const len = Media.length;
        if (!(len > 0))
            return Media.live ? 1 : 0;
        const p = Math.max(0, Math.min(1, (Media.player?.position ?? 0) / len));
        if (s.wanted >= 0) {
            if (Date.now() < s.holdUntil && Math.abs(p - s.wanted) * len > 1)
                return s.wanted;
            s.wanted = -1;
        }
        return p;
    }

    function setFrom(x) {
        root.st.target = Math.max(0, Math.min(1, (x - root.pad) / root.span));
    }
    function seekTo(p) {
        const s = root.st;
        s.wanted = p;
        s.holdUntil = Date.now() + 1500;
        Media.seek(p);
    }
    function jump(seconds) {
        if (!Media.canSeek || !root.st)
            return;
        const p = Math.max(0, Math.min(1, ((Media.player?.position ?? 0) + seconds) / Media.length));
        root.st.target = p;
        root.ring(true);
        root.seekTo(p);
    }
    function ring(big) {
        if (!root.still)
            light.ring(big);
    }
    function emit(s, head, y) {
        const k = root.k;
        light.mote(head + (Math.random() - 0.5) * 6 * k, y + (Math.random() - 0.5) * 6 * k, ((Math.random() - 0.7) * 18 - s.vel * 60) * k, (Math.random() - 0.5) * 26 * k, 0.6 + Math.random() * 1.1, Math.random() * 6);
    }

    // Glyphs behind the playhead when the line appears were played before
    // it listened: they keep the template's shape until it passes them again.
    function seed(s) {
        const head = root.pad + root.span * s.shown;
        const kept = SunetCava.recall(root.trackKey());
        for (let i = 0; i < root.count; i++) {
            const px = root.pad + root.span * (i + 0.5) / root.count;
            s.snap[i] = px < head ? (kept?.[i] ?? s.one) : null;
            s.B[i] = px < head ? 0.5 + 0.2 * (1 - (head - px) / root.span) : 0;
        }
    }
    function trackKey() {
        return Media.track + "\u0001" + Math.round(Media.length);
    }

    // One frame of the reference's frame(), dt seconds after the last.
    function tick(rawDt) {
        const s = root.st;
        if (!s)
            return;
        const t0 = root.debug ? Date.now() : 0;
        const dt = Math.min(0.05, Math.max(0, rawDt));
        const playing = Media.playing;
        const k = root.k;
        s.clock += dt;
        light.now = s.clock;
        if (playing && !root.still)
            s.tt += dt;
        if (!s.dragging)
            s.target = root.playerTarget(s);

        // A critically damped spring: the playhead glides, never jumps.
        if (root.still) {
            s.shown = s.target;
            s.vel = 0;
        } else {
            const kk = 90, c = 2 * Math.sqrt(kk);
            s.vel += ((s.target - s.shown) * kk - s.vel * c) * dt;
            s.shown += s.vel * dt;
        }
        const speed = Math.abs(s.vel);

        const S = s.S;
        Bands.smooth(S, SunetCava.bands(), playing, dt);
        const beat = playing && Bands.beat(S, dt);
        if (beat && !root.still) {
            root.ring(false);
            s.beatFlash = 1;
            s.beats++;
        }
        s.beatFlash *= Bands.decay(0.88, dt);
        // Sound present: 1 while it plays, fading out with the bands in a
        // pause or a silence, when the idle breath shows.
        const act = playing && S.rms > 0.02 ? 1 : 0;
        s.act += (act - s.act) * Bands.share(act > s.act ? 0.55 : 0.10, dt);

        const live = Tacet.live(s.live, S);
        if (!root.still)
            Tacet.record(s.wave, live, S.rms, dt);

        const W = root.span, y = root.reachUp;
        const head = root.pad + W * s.shown;
        const n = root.count, lerp = Bands.share(0.08, dt), sig = 38 * k;
        for (let i = 0; i < n; i++) {
            const px = root.pad + W * (i + 0.5) / n, on = px < head, d = px - head;
            const prox = Math.exp(-d * d / (2 * sig * sig));
            // The sound the moment the playhead passes: the song's history.
            if (on && !s.snap[i])
                s.snap[i] = {
                    main: live.main,
                    inner: live.inner,
                    hair: live.hair,
                    axial: live.axial
                };
            if (!on)
                s.snap[i] = null;
            // The sound waves reaching this glyph from the playhead.
            const wv = root.still ? Tacet.still(s.wv[i]) : Tacet.at(s.wave, Math.abs(d), k, s.wv[i]);
            const base = on ? s.snap[i] : s.one, w = s.waved[i];
            w.main = base.main * wv.main;
            w.inner = base.inner * wv.inner;
            w.hair = base.hair * wv.hair;
            w.axial = base.axial * wv.axial;
            let amps = w;
            // Near the playhead: toward the live sound, as the reference.
            if (prox > 0.05) {
                const b = s.blend[i];
                b.main = w.main + (live.main - w.main) * prox;
                b.inner = w.inner + (live.inner - w.inner) * prox;
                b.hair = w.hair + (live.hair - w.hair) * prox;
                b.axial = w.axial + (live.axial - w.axial) * prox;
                amps = b;
            }
            const goal = (on ? 0.5 + 0.2 * (1 - (head - px) / W) : 0) + prox * (0.45 + 0.5 * S.rms + 0.3 * s.beatFlash);
            s.B[i] = root.still ? goal : s.B[i] + (goal - s.B[i]) * lerp;
            const g = s.drawn[i];
            g.px = px;
            g.S = ((on ? 24 : 15) * Tacet.pat[i] + 5 + prox * 10 * S.rms) * k;
            // A passing wave lights played glyphs, and unplayed ones less.
            g.b = s.B[i] + wv.light * (on ? 1 : 0.6);
            g.time = s.tt + i;
            g.wob = (on ? 0.4 : 0) + prox * 1.2;
            g.amps = amps;
            s.b[i] = g.b;
        }

        // The playhead's strength. The reference's floor of 0.55 hid its idle
        // breath; here the floor follows the sound, so a pause or a silence
        // breathes at about 0.25 and playing music looks as it does there.
        const idle = 0.25 + 0.08 * Math.sin(Date.now() / 600);
        const br = Math.max(idle, 0.55 * s.act + 0.6 * S.rms + 0.35 * s.beatFlash + Math.min(0.5, speed * 3));

        // Motes: the reference's chance per 60 Hz frame (at most one), as a rate.
        if (!root.still) {
            let m = Math.min(1, playing ? 0.1 + S.treb * 0.6 + S.rms * 0.2 + speed * 4 : 0.03) * 60 * dt;
            for (; m >= 1; m--)
                root.emit(s, head, y);
            if (Math.random() < m)
                root.emit(s, head, y);
        }

        root.headX = head;
        const sec = Math.max(0, Math.floor(s.shown * Media.length));
        if (sec !== root.shownSec)
            root.shownSec = sec;
        row.head = head;
        row.send(s.b);
        light.head = head;
        light.br = br;
        light.bass = S.bass;
        light.mid = S.mid;
        light.treb = S.treb;
        light.rms = S.rms;
        light.flash = s.beatFlash;
        light.tt = s.tt;
        // The glyphs at up to about 120 frames a second, every frame while
        // the playhead glides; not at all once a pause has settled.
        const fast = s.dragging || speed > 0.02;
        if ((fast || s.clock - s.lastPaint >= 0.006) && root.changed(s)) {
            s.lastPaint = s.clock;
            row.repaint();
        }
        if (root.debug)
            root.report(s, t0, beat);
    }

    // Whether the glyphs would be drawn differently from the last time.
    function changed(s) {
        let h = s.tt * 1000 + root.width;
        for (let i = 0; i < s.drawn.length; i++) {
            const g = s.drawn[i], a = g.amps;
            h += (i + 1) * (g.b * 3.1 + g.S * 0.7 + g.px * 0.013 + (a ? a.main + a.inner * 1.3 + a.hair * 1.7 + a.axial * 2.3 : 0));
        }
        if (Math.abs(h - s.lastSig) < 1e-4)
            return false;
        s.lastSig = h;
        return true;
    }

    // SPARKFROST_DEBUG_SUNET=1: the bands ten times a second, and the time a
    // frame takes every ten seconds.
    function report(s, t0, beat) {
        const now = Date.now();
        const ms = now - t0;
        s.ticks++;
        s.tickMs += ms;
        s.tickMax = Math.max(s.tickMax, ms);
        if (now >= s.nextLog) {
            s.nextLog = now + 100;
            const S = s.S;
            console.log("sunet bass=" + S.bass.toFixed(2) + " mid=" + S.mid.toFixed(2) + " treb=" + S.treb.toFixed(2) + " rms=" + S.rms.toFixed(2) + " beats=" + s.beats + (beat ? " BEAT" : "") + " src=" + (SunetCava.running ? SunetCava.listening : "none"));
        }
        if (now - s.statFrom >= 10000) {
            const p = row.stats;
            console.log("sunet frames: " + s.ticks + " in " + ((now - s.statFrom) / 1000).toFixed(1) + " s; tick avg " + (s.tickMs / Math.max(1, s.ticks)).toFixed(2) + " ms max " + s.tickMax + " ms; onPaint avg " + (p.paintMs / Math.max(1, p.paints)).toFixed(2) + " ms max " + p.paintMax + " ms; paint with raster avg " + (p.rasterMs / Math.max(1, p.rasters)).toFixed(2) + " ms max " + p.rasterMax + " ms over " + p.rasters + " paints");
            s.statFrom = now;
            s.ticks = s.tickMs = s.tickMax = 0;
            p.paints = p.paintMs = p.paintMax = 0;
            p.rasters = p.rasterMs = p.rasterMax = 0;
        }
    }

    Component.onCompleted: {
        Cava.watch(true);
        root.claim(root.alive);
        AmbientClock.hold(root, root.clocked);
        const s = root.makeState();
        s.target = s.shown = root.playerTarget(s);
        root.st = s;
        row.glyphs = s.G;
        row.drawn = s.drawn;
        root.seed(s);
        root.tick(0);
    }
    Component.onDestruction: {
        if (root.st)
            SunetCava.keep(root.trackKey(), root.st.snap);
        Cava.watch(false);
        root.claim(false);
        AmbientClock.hold(root, false);
    }

    Connections {
        target: Media
        // A new song: its history starts empty.
        function onTrackSerialChanged() {
            const s = root.st;
            if (!s)
                return;
            for (let i = 0; i < s.snap.length; i++)
                s.snap[i] = null;
        }
    }

    // On the shared clock, with the rest of the panel; at the screen's own
    // rate only while a hand is on it.
    readonly property bool clocked: root.alive && Theme.live && !mouse.pressed
    property real lastT: -1
    onClockedChanged: {
        AmbientClock.hold(root, root.clocked);
        root.lastT = -1;
    }
    Connections {
        target: AmbientClock
        enabled: root.clocked
        function onTChanged() {
            const dt = AmbientClock.t - root.lastT;
            const first = root.lastT < 0;
            root.lastT = AmbientClock.t;
            root.tick(first || dt < 0 ? 0.033 : Math.min(0.1, dt));
        }
    }
    FrameAnimation {
        running: root.alive && !root.still && mouse.pressed
        onTriggered: root.tick(frameTime)
    }
    // Without motion: the state of the moment, four times a second.
    Timer {
        interval: 250
        repeat: true
        running: root.alive && !root.clocked && (root.still || !mouse.pressed)
        onTriggered: root.tick(0.25)
    }

    // ── Drawing, over the slot and a little beyond it, as the reference's
    // canvas reaches beyond its line.
    Item {
        id: stage
        y: root.cy - root.reachUp
        width: root.width
        height: root.reachUp + root.reachDown

        // The unplayed line.
        Rectangle {
            x: root.headX
            y: root.reachUp - height / 2
            width: Math.max(0, root.pad + root.span - root.headX)
            height: Math.max(1, root.k)
            antialiasing: true
            color: Qt.rgba(110 / 255, 125 / 255, 140 / 255, 0.4)
        }
        // A tiny diamond between each two glyphs.
        Repeater {
            model: root.count - 1

            delegate: Rectangle {
                id: dot
                required property int index
                readonly property real at: root.pad + root.span * (dot.index + 1) / root.count
                x: dot.at - width / 2
                y: root.reachUp - height / 2
                width: 2.4 * root.k
                height: width
                rotation: 45
                antialiasing: true
                color: dot.at < root.headX ? Qt.rgba(1, 236 / 255, 200 / 255, 0.75) : Qt.rgba(110 / 255, 125 / 255, 140 / 255, 0.55)
            }
        }

        TacetRow {
            id: row
            width: stage.width
            height: stage.height
            k: root.k
            pad: root.pad
            span: root.span
            count: root.count
            cy: root.reachUp
            debug: root.debug
        }

        // The playhead: light only.
        TacetLight {
            id: light
            width: stage.width
            height: stage.height
            k: root.k
            cy: root.reachUp
        }
    }

    // ── As the old line had them: the pointer's place and time, the focus
    // frame, the times.
    Rectangle {
        x: Math.round(Math.max(0, Math.min(root.width - 1, mouse.mouseX)))
        y: 3
        width: 1
        height: root.waveHeight - 6
        color: Theme.alpha(Theme.khaki, 0.75)
        opacity: mouse.containsMouse && Media.canSeek ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.t100
            }
        }
    }

    Rectangle {
        visible: root.activeFocus
        width: root.width + 6
        height: root.waveHeight + 6
        x: -3
        y: -3
        color: "transparent"
        border.width: 1
        border.color: Theme.khaki
    }

    Tag {
        x: Math.max(-4, Math.min(root.width - width + 4, mouse.mouseX - width / 2))
        y: -height - 1
        z: 2
        text: Media.time(Math.max(0, Math.min(1, (mouse.mouseX - root.pad) / root.span)) * Media.length)
        shown: mouse.containsMouse && Media.canSeek
    }

    MouseArea {
        id: mouse
        width: root.width
        height: root.waveHeight
        hoverEnabled: true
        preventStealing: true
        cursorShape: Media.canSeek ? Qt.PointingHandCursor : Qt.ArrowCursor
        onPressed: m => {
            if (!Media.canSeek || !root.st)
                return;
            root.st.dragging = true;
            root.setFrom(m.x);
            root.ring(true);
        }
        onPositionChanged: m => {
            if (root.st?.dragging)
                root.setFrom(m.x);
        }
        onReleased: {
            if (!root.st?.dragging)
                return;
            root.st.dragging = false;
            root.seekTo(root.st.target);
        }
        onCanceled: {
            if (root.st)
                root.st.dragging = false;
        }
    }

    Item {
        y: root.waveHeight + 2
        width: root.width
        height: 16

        Txt {
            visible: !Media.live
            anchors.left: parent.left
            text: Media.time(root.shownSec)
            mono: true
            font.pixelSize: 10
            color: Theme.text3
        }
        Txt {
            visible: !Media.live
            anchors.right: parent.right
            text: Media.length > 0 ? Media.time(Media.length) : "—"
            mono: true
            font.pixelSize: 10
            color: Theme.text3
        }
        // A broadcast has no length: say so instead of 0:00.
        Row {
            visible: Media.live
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 6
                height: 6
                rotation: 45
                antialiasing: true
                color: Theme.badge

                opacity: blink.on ? 0.675 + 0.325 * Math.cos(blink.t * 4.5) : 1
                Pulse {
                    id: blink
                    anchors.fill: parent
                    want: Media.live && ShellState.panelOpen
                }
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: "LIVE"
                mono: true
                font.pixelSize: 10
                weight: Font.DemiBold
                color: Theme.badge
            }
        }
    }
}
