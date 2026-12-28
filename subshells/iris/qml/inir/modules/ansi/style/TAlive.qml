import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.widgets

// A written picture kept as one texture, and what moves in its cells: `motion` and the real picture under the pointer. At
// rest it draws the kept texture and nothing else; moving, it takes fifteen steps a second, or as many as the sound was
// given. A video goes straight to the screen until something is asked over it: then the texture follows its frames.
Item {
    id: root

    required property TPicture written
    property string motion: "none"
    property real strength: 1
    property bool running: true
    // The picture moves by itself (a video).
    property bool live: false
    property point eye: Qt.point(0, 0)
    property bool looking: false
    // What the sound draws, and whether it draws a made up one instead of what plays (a sample of an option).
    property var way: Tui.sound
    property bool sample: false
    readonly property Item texture: cache

    readonly property var motions: ["none", "rain", "swell", "stars", "sound"]
    readonly property bool moves: root.motion !== "none" && Appearance.animationsEnabled
    readonly property bool straight: root.live && !effect.visible
    readonly property bool hears: root.moves && root.running && root.motion === "sound"
    CavaProcess { id: sound; active: root.hears && !root.sample; sampleCount: 64 }

    // The thirty-two bands from one end to the other, as the person wants their bass.
    function bands(): var {
        const points = sound.points, count = points.length, most = Math.max(1, sound.normalizationCeiling), out = []
        const read = at => Math.max(0, Math.min(1, (points[Math.max(0, Math.min(count - 1, Math.floor(at)))] ?? 0) / most * root.way.gain))
        const ear = (x, right) => sound.mirrored ? read(right ? count * (1 + x) / 2 : count * (1 - x) / 2 - 0.5) : read(x * count)
        for (let i = 0; i < 32; i++) {
            const u = (i + 0.5) / 32, off = Math.abs(u - 0.5) * 2, t = effect.time
            if (root.sample) { out.push(Math.max(0.06, 0.44 + 0.34 * Math.sin(i * 0.55 + t * 1.9) * Math.sin(i * 0.17 - t * 0.8) + 0.2 * Math.sin(i * 1.3 + t * 3.1))); continue }
            const x = root.way.bass === "first" ? u : root.way.bass === "last" ? 1 - u : root.way.bass === "ends" ? 1 - off : off
            out.push(count === 0 ? 0 : root.way.bass === "first" || root.way.bass === "last" ? Math.max(ear(x, false), ear(x, true)) : ear(x, u > 0.5))
        }
        return out
    }
    QtObject {
        id: heard
        property var now: Array.from({ length: 32 }, () => 0)
        property var peaks: Array.from({ length: 32 }, () => 0)
        property var past: Array.from({ length: 32 }, () => 0)
        property real quiet: 0
        property real since: 0
    }
    readonly property var none: Array.from({ length: 32 }, () => 0)
    function pour(name: string, list: var): void {
        for (let i = 0; i < 8; i++) effect[name + i] = Qt.vector4d(list[i * 4], list[i * 4 + 1], list[i * 4 + 2], list[i * 4 + 3])
    }
    // A step of `by` seconds. In silence it settles, and then nothing is drawn again until something sounds.
    function listen(by: real): void {
        const asked = root.bands()
        const silent = asked.every(value => value < 0.02)
        heard.quiet = silent ? heard.quiet + by : 0
        if (heard.quiet > 3 && !root.way.breathes) return
        effect.time += by
        const breath = heard.quiet > 1.5 && root.way.breathes
        const drop = by / (0.06 + root.way.fall * 1.8)
        let low = 0, all = 0
        const now = heard.now.map((was, i) => {
            const to = breath ? 0.14 + 0.1 * Math.sin(i * 0.4 + effect.time * 0.7) * Math.sin(effect.time * 0.45) : asked[i]
            const next = breath ? was + (to - was) * Math.min(1, by * 2) : to > was ? was + (to - was) * Math.min(1, by * 14) : Math.max(to, was - drop)
            all += next / 32
            return next
        })
        heard.now = now
        const deep = root.way.bass === "first" ? 0 : root.way.bass === "last" ? 26 : 13
        for (let i = 0; i < 6; i++) low = Math.max(low, root.way.bass === "ends" ? now[i < 3 ? i : 26 + i] : now[deep + i])
        effect.bass += (low - effect.bass) * Math.min(1, by * 10)
        heard.peaks = heard.peaks.map((was, i) => Math.max(now[i], was - by * 0.4))
        heard.since += by
        if (heard.since >= 0.066) { heard.since = 0; heard.past = [Math.min(1, low * 0.7 + all * 0.6)].concat(heard.past.slice(0, 31)) }
        effect.drift = heard.since / 0.066
        root.pour("s", root.way.form === "ripples" ? heard.past : now)
        root.pour("p", root.way.peaks ? heard.peaks : root.none)
    }
    Timer {
        interval: root.motion === "sound" ? Math.round(1000 / root.way.rate) : 66
        repeat: true
        running: root.moves && root.running
        onTriggered: { if (root.motion === "sound") root.listen(interval / 1000); else effect.time += 0.066 }
    }
    // The colours of the sound from its quiet end to its loud one, or along its bands.
    readonly property var ramp: {
        const tint = root.way.tint, own = i => {
            const low = Tui.tint(root.way.low, Tui.accent), high = Tui.tint(root.way.high, Tui.fg), t = i / 5
            return Qt.rgba(low.r + (high.r - low.r) * t, low.g + (high.g - low.g) * t, low.b + (high.b - low.b) * t, 1)
        }
        return [0, 1, 2, 3, 4, 5].map(i => tint === "accent" ? Tui.accent : tint === "heat" ? [Tui.calm, Tui.calm, Tui.warm, Tui.warm, Tui.hot, Tui.hot][i]
            : tint === "hues" ? [Tui.red, Tui.yellow, Tui.green, Tui.cyan, Tui.blue, Tui.magenta][i] : tint === "own" ? own(i) : root.written.ink)
    }

    ShaderEffectSource {
        id: cache
        anchors.fill: parent
        sourceItem: root.written
        hideSource: !root.straight
        visible: !root.live && !effect.visible
        live: !root.straight
    }
    ShaderEffect {
        id: effect
        anchors.fill: parent
        visible: root.written.ready && (effect.amount > 0 || effect.lens > 1)
        property variant cells: cache
        property variant real: root.written.texture
        // What was moving goes on until it has faded.
        property real kind: 1
        readonly property int asked: root.motions.indexOf(root.motion)
        onAskedChanged: if (effect.asked > 0) effect.kind = effect.asked
        Component.onCompleted: if (effect.asked > 0) effect.kind = effect.asked
        property real amount: root.moves ? root.strength : 0
        Behavior on amount { NumberAnimation { duration: Tui.ms(900) } }
        property real time: 40
        property real lens: root.looking ? Tui.cw * 20 : 0
        Behavior on lens { NumberAnimation { duration: Tui.ms(260); easing.type: Easing.OutCubic } }
        property vector2d box: Qt.vector2d(root.width, root.height)
        property vector2d cell: root.written.cell
        property vector2d eye: Qt.vector2d((Math.floor(root.eye.x / cell.x) + 0.5) * cell.x, (Math.floor(root.eye.y / cell.y) + 0.5) * cell.y)
        property color back: root.written.ground
        property color ink: root.written.ink
        property vector4d s0
        property vector4d s1
        property vector4d s2
        property vector4d s3
        property vector4d s4
        property vector4d s5
        property vector4d s6
        property vector4d s7
        property vector4d p0
        property vector4d p1
        property vector4d p2
        property vector4d p3
        property vector4d p4
        property vector4d p5
        property vector4d p6
        property vector4d p7
        property color r0: root.ramp[0]
        property color r1: root.ramp[1]
        property color r2: root.ramp[2]
        property color r3: root.ramp[3]
        property color r4: root.ramp[4]
        property color r5: root.ramp[5]
        property real form: ["columns", "wave", "ring", "ripples", "tear", "mosaic"].indexOf(root.way.form)
        property real edge: ["bottom", "top", "left", "right", "both", "middle"].indexOf(root.way.edge)
        property real fill: ["light", "solid", "shades", "dots", "letters", "line"].indexOf(root.way.fill)
        property real reach: root.way.reach
        property real wide: root.way.wide
        property real space: root.way.space
        property real inked: root.way.tint === "picture" ? 0 : 1
        property real climbs: root.way.tint === "hues" ? 0 : 1
        property real beat: root.way.beat
        property real bass: 0
        property real drift: 0
        fragmentShader: Qt.resolvedUrl("alive.frag.qsb")
    }
}
