pragma ComponentBehavior: Bound

import QtQuick
import "../services"

// A title tag like the game's, drawn from a tag of the workshop (Tags.qml):
// its shape, colours, outline and glow, and its effects. One shader draws
// the tag and its surface effects (frost, sweep, sparks, pulse, flow,
// aurora, flame, orbit and the rest: tag.frag) and the scene inside; the
// text has a face of its own (TagFonts) and can shine, change its letters,
// be written, flicker, hop, wave and glitch on top. Without a
// `design` it is the plain capsule in `tone`, as the six tone chips show.
//
// The effects move on the shared ambient clock, only while the tag is seen
// and has any (Theme.live: not in game mode, not at rest).
Item {
    id: root

    property string text: ""
    property string tone: "ice"
    // A tag from Tags (Tags.current, a template, a saved one); null is the
    // plain capsule in `tone`.
    property var design: null
    // False keeps it still (a chip in a long list).
    property bool animate: true

    readonly property var d: root.design ?? Tags.make({
        tone: root.tone
    })
    readonly property var colors: Tags.colorsOf(root.d)
    readonly property string shown: {
        const w = root.d.text !== "" ? root.d.text : root.text;
        return root.d.caps ? w.toLocaleUpperCase() : w;
    }
    // Its size, and the colour of its words.
    // `room` is the most it may take across, 0 for no limit: long words make
    // the whole tag smaller instead of running out of the panel.
    property real room: 0
    // The least it takes across: a wider tag shows more of its scene, with
    // the words in the middle of what the picture leaves.
    property real atLeast: 0
    readonly property real asked: Math.max(0.7, Math.min(1.6, (root.d.size ?? 100) / 100))
    readonly property real zoom: {
        if (root.room <= 0)
            return root.asked;
        const pic = root.d.icon === "none" ? 0 : 24;
        const wide = (measure.advanceWidth + root.shown.length * root.tracking + pic + (root.scene > 0 ? 65 + root.ends * 0.8 : 2 * root.ends)) * root.asked;
        return Math.max(0.5, root.asked * Math.min(1, 0.93 * root.room / Math.max(1, wide)));
    }
    TextMetrics {
        id: measure
        text: root.room > 0 ? root.shown : ""
        font.family: root.face
        font.weight: root.heavy
        font.italic: root.d.italic ?? false
        font.pixelSize: root.size * root.fit
    }
    // What it is made of; such a tag is a little larger, to show it.
    readonly property int stuff: Tags.matter(root.d)
    readonly property real size: root.scene > 0 ? 14 : root.stuff > 0 ? 13.5 : 12
    readonly property color ink: /^#[0-9a-fA-F]{6}$/.test(root.d.ink ?? "") ? root.d.ink : "white"

    readonly property real letters: root.size * root.zoom * root.fit
    // The face of the words, how heavy, how far apart. Our own faces have
    // one weight, drawn as they are unless asked to be bold.
    readonly property string font: root.d.font ?? ""
    onFontChanged: TagFonts.need(root.font)
    readonly property string face: TagFonts.family(root.font)
    readonly property real fit: TagFonts.fit(root.font)
    readonly property int heavy: root.d.weight === "bold" ? Font.Black : root.d.weight === "light" ? Font.Light : root.font.charAt(0) === "@" ? Font.Normal : Font.DemiBold
    readonly property real tracking: (root.d.caps ? 1.2 : 0.3) + (root.d.spread ?? 0) * 0.05

    function amount(e) {
        const f = root.d.fx?.[e];
        return f && f.on ? Math.max(0, Math.min(1, (f.amount ?? 70) / 100)) : 0;
    }
    function speed(e) {
        return Math.max(0.1, (root.d.fx?.[e]?.speed ?? 100) / 100);
    }
    function tint(e) {
        const c = root.d.fx?.[e]?.color ?? "";
        return /^#[0-9a-fA-F]{6}$/.test(c) ? c : "transparent";
    }

    readonly property bool moving: root.visible && root.animate && Theme.live && Tags.anyMotion(root.d)
    property real stillT: 0
    readonly property real t: root.moving ? AmbientClock.t : root.stillT
    onMovingChanged: {
        AmbientClock.hold(root, root.moving);
        if (!root.moving)
            root.stillT = AmbientClock.t;
    }
    Component.onCompleted: {
        TagFonts.need(root.font);
        AmbientClock.hold(root, root.moving);
        Sound.hold(root, root.hears, true);
    }
    Component.onDestruction: {
        AmbientClock.hold(root, false);
        Sound.hold(root, false, true);
    }

    // The scene inside, and the room what stands at its left takes.
    readonly property int scene: Math.max(0, Tags.scenes.indexOf(root.d.scene ?? "none"))
    readonly property real art: root.scene > 0 ? root.implicitHeight * 1.50 : 0

    // The bass, for the beat.
    readonly property bool hears: root.moving && root.amount("beat") > 0
    onHearsChanged: Sound.hold(root, root.hears, true)
    // Its speed is how long a beat stays: slower, the light fades after it;
    // faster, only the hardest of it is left, a short flash.
    property real felt: 0
    property real feltAt: 0
    onTChanged: {
        if (!root.hears)
            return;
        const dt = Math.max(0, Math.min(0.1, root.t - root.feltAt)), s = root.speed("beat");
        const now = Math.pow(Math.max(0, Math.min(1, Sound.bass)), Math.max(1, s));
        root.feltAt = root.t;
        root.felt = s < 1 ? Math.max(now, root.felt * Math.exp(-dt * 7 * s * s)) : now;
    }

    // Room the shape needs at its ends, px each side.
    readonly property real ends: ({
            capsule: 12,
            ribbon: 20,
            diamond: 22,
            shard: 17,
            cut: 15,
            slant: 21,
            ticket: 20,
            crest: 16
        })[root.d.shape] ?? 12

    implicitWidth: Math.max(root.atLeast, Math.ceil(row.implicitWidth + (root.scene > 0 ? root.art + (4 + root.ends * 0.8) * root.zoom : 2 * root.ends * root.zoom)))
    implicitHeight: Math.round((root.scene > 0 ? 40 : root.stuff > 0 ? 32 : 26) * root.zoom)

    // How far a modelled frame's side pieces reach past its ends, px (tag.frag).
    readonly property real over: {
        const f = root.d.frame, trim = (root.d.trim ?? 60) / 100;
        return !Tags.carved[f] || f === "line" || trim <= 0 ? 0 : Math.min(18, 24 * 1.12 * (0.34 + 0.24 * trim) * root.implicitHeight / 33);
    }

    // Without a graphics card no shader draws.
    Rectangle {
        anchors.fill: parent
        visible: GraphicsInfo.api === GraphicsInfo.Software
        radius: height / 2
        color: root.colors[0]
        border.width: 1
        border.color: root.colors[1]
    }
    ShaderEffect {
        id: plate
        readonly property real margin: 18
        x: -plate.margin
        y: -plate.margin
        width: root.width + 2 * plate.margin
        height: root.height + 2 * plate.margin

        readonly property vector2d size: Qt.vector2d(plate.width, plate.height)
        readonly property vector4d body: Qt.vector4d(plate.margin, plate.margin, root.width, root.height)
        readonly property real shape: Math.max(0, Tags.shapes.indexOf(root.d.shape))
        readonly property real matter: root.stuff
        // The pieces of a modelled frame, and what the north looks like.
        readonly property Image art: Image {
            source: Tags.carved[root.d.frame] && (root.d.trim ?? 60) > 0 ? Frames.sheet(Tags.carved[root.d.frame]) : ""
            asynchronous: true
            mipmap: true
        }
        readonly property Image north: Image {
            source: root.scene > 3 ? Qt.resolvedUrl("../assets/tags/north.jpg") : ""
            asynchronous: true
            mipmap: true
        }
        readonly property real t: root.t
        readonly property real outline: Math.max(0, Math.min(1, (root.d.outline ?? 45) / 100))
        readonly property real glow: Math.max(0, Math.min(1, (root.d.glow ?? 0) / 100))
        readonly property real seed: {
            let h = 0;
            const s = String(root.d.id || root.d.tone);
            for (let i = 0; i < s.length; i++)
                h = (h * 31 + s.charCodeAt(i)) % 997;
            return h / 997;
        }
        readonly property color deep: root.colors[0]
        readonly property color light: root.colors[1]
        readonly property vector4d fxA: Qt.vector4d(root.amount("frost"), root.amount("sweep"), root.amount("sparks"), root.amount("pulse"))
        readonly property vector4d fxB: Qt.vector4d(root.amount("flow"), root.amount("aurora"), root.amount("flame"), root.amount("orbit"))
        readonly property vector4d spA: Qt.vector4d(root.speed("frost"), root.speed("sweep"), root.speed("sparks"), root.speed("pulse"))
        readonly property vector4d spB: Qt.vector4d(root.speed("flow"), root.speed("aurora"), root.speed("flame"), root.speed("orbit"))
        readonly property color cFrost: root.tint("frost")
        readonly property color cSweep: root.tint("sweep")
        readonly property color cSparks: root.tint("sparks")
        readonly property color cPulse: root.tint("pulse")
        readonly property color cFlow: root.tint("flow")
        readonly property color cAurora: root.tint("aurora")
        readonly property color cFlame: root.tint("flame")
        readonly property color cOrbit: root.tint("orbit")
        readonly property real scene: root.scene
        readonly property real trim: Math.max(0, Math.min(1, (root.d.trim ?? 0) / 100))
        readonly property real bass: root.hears ? root.felt : 0
        readonly property real frame: Math.max(0, Tags.frames.indexOf(root.d.frame ?? "none"))
        readonly property real pure: Tags.pure(root.d) ? 1 : 0
        readonly property color third: root.colors[2]
        readonly property color cFrame: /^#[0-9a-fA-F]{6}$/.test(root.d.frameColor ?? "") ? root.d.frameColor : "transparent"
        readonly property vector4d fxC: Qt.vector4d(root.amount("rays"), root.amount("maple"), root.amount("petals"), root.amount("water"))
        readonly property vector4d fxD: Qt.vector4d(root.amount("embers"), root.amount("slash"), root.amount("ink"), root.amount("veil"))
        readonly property vector4d fxE: Qt.vector4d(root.amount("stars"), root.amount("meteor"), root.amount("snow"), root.amount("constel"))
        readonly property vector4d fxF: Qt.vector4d(root.amount("mist"), root.amount("beat"), root.amount("koi"), root.amount("lantern"))
        readonly property vector4d fxG: Qt.vector4d(root.amount("crystal"), root.amount("rain"), root.amount("bolt"), root.amount("rockets"))
        readonly property vector4d spC: Qt.vector4d(root.speed("rays"), root.speed("maple"), root.speed("petals"), root.speed("water"))
        readonly property vector4d spD: Qt.vector4d(root.speed("embers"), root.speed("slash"), root.speed("ink"), root.speed("veil"))
        readonly property vector4d spE: Qt.vector4d(root.speed("stars"), root.speed("meteor"), root.speed("snow"), root.speed("constel"))
        readonly property vector4d spF: Qt.vector4d(root.speed("mist"), root.speed("beat"), root.speed("koi"), root.speed("lantern"))
        readonly property vector4d spG: Qt.vector4d(root.speed("crystal"), root.speed("rain"), root.speed("bolt"), root.speed("rockets"))
        readonly property color cRays: root.tint("rays")
        readonly property color cMaple: root.tint("maple")
        readonly property color cPetals: root.tint("petals")
        readonly property color cWater: root.tint("water")
        readonly property color cEmbers: root.tint("embers")
        readonly property color cSlash: root.tint("slash")
        readonly property color cInk: root.tint("ink")
        readonly property color cVeil: root.tint("veil")
        readonly property color cStars: root.tint("stars")
        readonly property color cMeteor: root.tint("meteor")
        readonly property color cSnow: root.tint("snow")
        readonly property color cConstel: root.tint("constel")
        readonly property color cMist: root.tint("mist")
        readonly property color cBeat: root.tint("beat")
        readonly property color cKoi: root.tint("koi")
        readonly property color cLantern: root.tint("lantern")
        readonly property color cCrystal: root.tint("crystal")
        readonly property color cRain: root.tint("rain")
        readonly property color cBolt: root.tint("bolt")
        readonly property color cRockets: root.tint("rockets")

        // One file for each scene: tools/build-shaders.sh.
        fragmentShader: [
            Qt.resolvedUrl("../shaders/tag0.frag.qsb"),
            Qt.resolvedUrl("../shaders/tag1.frag.qsb"),
            Qt.resolvedUrl("../shaders/tag2.frag.qsb"),
            Qt.resolvedUrl("../shaders/tag3.frag.qsb"),
            Qt.resolvedUrl("../shaders/tag4.frag.qsb"),
            Qt.resolvedUrl("../shaders/tag5.frag.qsb"),
            Qt.resolvedUrl("../shaders/tag6.frag.qsb")
        ][Math.min(6, root.scene)]
    }

    // Glitch: now and then (about every 2 s at speed 100) the text tears
    // for a moment into cyan and magenta, a few px apart.
    readonly property real glitchAmt: root.amount("glitch")
    readonly property real glitchNow: {
        if (root.glitchAmt <= 0)
            return 0;
        const k = Math.floor(root.t * root.speed("glitch") * 7);
        const r = Math.abs(Math.sin(k * 12.9898 + 78.233) * 43758.5453) % 1;
        return r > 0.88 ? (r - 0.88) / 0.12 : 0;
    }
    // Its two colours: cyan and magenta, or yours and the one across from it.
    readonly property color glitchA: /^#[0-9a-fA-F]{6}$/.test(root.d.fx?.glitch?.color ?? "") ? root.d.fx.glitch.color : "#5BF0FF"
    readonly property color glitchB: /^#[0-9a-fA-F]{6}$/.test(root.d.fx?.glitch?.color ?? "") ? Qt.hsla((Math.max(0, root.glitchA.hslHue) + 0.5) % 1, root.glitchA.hslSaturation, root.glitchA.hslLightness, 1) : "#FF4FD8"
    readonly property real tear: root.glitchNow > 0 ? (root.glitchNow - 0.5) * 6 * root.glitchAmt : 0

    // Wave: the letters rise and fall in turn.
    readonly property real waveAmt: root.amount("wave")

    // Shine: a light runs along the letters, then waits.
    readonly property real shineAmt: root.amount("shine")
    readonly property color shineTint: /^#[0-9a-fA-F]{6}$/.test(root.d.fx?.shine?.color ?? "") ? root.d.fx.shine.color : Qt.lighter(root.colors[1], 1.15)
    // Where the light is, in letters; it starts and ends off the word.
    readonly property real shineAt: {
        const u = (root.t * root.speed("shine") / 4.5) % 1;
        return -3 + u * 1.9 * (root.shown.length + 6);
    }
    // Tint: a colour runs through the letters, from one of the tag's lights to
    // the other.
    readonly property real tintAmt: root.amount("tint")
    readonly property color tintA: /^#[0-9a-fA-F]{6}$/.test(root.d.fx?.tint?.color ?? "") ? root.d.fx.tint.color : root.scene > 0 ? Qt.tint(root.colors[2], "#20ffffff") : Qt.hsla((Math.max(0, Qt.darker(root.colors[1], 1).hslHue) + 0.13) % 1, 1, 0.74, 1)
    readonly property color tintB: Qt.tint(root.colors[1], "#70ffffff")
    // Neon: the letters are tubes of light, and now and then one flickers.
    readonly property real neonAmt: root.amount("neon")
    readonly property color neonCol: /^#[0-9a-fA-F]{6}$/.test(root.d.fx?.neon?.color ?? "") ? root.d.fx.neon.color : root.colors[1]
    readonly property int neonTick: root.neonAmt > 0 ? Math.floor(root.t * root.speed("neon") * 11) : 0
    function lit(i) {
        if (root.neonAmt <= 0 || !root.moving)
            return 1;
        // Which letter is weak changes every few seconds.
        const turn = Math.floor(root.neonTick / 34), weak = (turn * 7 + 3) % Math.max(1, root.shown.length);
        const a = Math.abs(Math.sin(root.neonTick * 12.9898 + i * 4.1) * 43758.5453) % 1;
        return i === weak && root.neonTick % 34 < 13 && a > 0.45 ? 1 - 0.75 * root.neonAmt : 1;
    }
    // Typing: the words are written letter by letter, stand, and go.
    readonly property real typingAmt: root.amount("typing")
    readonly property int typed: {
        if (root.typingAmt <= 0 || !root.moving)
            return 1000;
        const n = root.shown.length, at = (root.t * root.speed("typing") * 7) % (n * 1.5 + 34);
        return at < n ? Math.floor(at) + 1 : at < n + 32 ? n : Math.max(0, Math.ceil(n - (at - n - 32) * 2));
    }
    // How well the letters to come can be read: not at all at full strength.
    readonly property real unwritten: Math.pow(1 - root.typingAmt, 1.5)
    // Hop: one letter after another jumps up and lands.
    readonly property real hopAmt: root.amount("hop")
    readonly property real hopAt: root.hopAmt > 0 && root.moving ? (root.t * root.speed("hop") * 5.5) % (root.shown.length + 9) : -9
    // Decode: every few seconds the letters are drawn again from kana, one
    // after the other: at full strength all of them. Its own beat of ten changes a second.
    readonly property real decodeAmt: root.amount("decode")
    readonly property real decodeAt: root.decodeAmt > 0 && root.moving ? (root.t * root.speed("decode")) % 7 : 7
    readonly property int decodeTick: root.decodeAt < 3 ? Math.floor(root.decodeAt * 12) : -1
    readonly property string kana: "アイウエオカキクケコサシスセソタチツテトナニヌネノハヒフヘホマミムメモヤユヨラリルレロワン"

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        x: root.scene > 0 ? root.art + 4 * root.zoom + Math.max(0, root.width - root.art - (4 + root.ends * 0.8) * root.zoom - width) / 2 : (root.width - width) / 2
        spacing: 6

        Item {
            id: iconBox
            visible: root.d.icon !== "none" && !(root.d.icon === "emoji" && (root.d.emoji ?? "") === "") && !(root.d.icon === "image" && (root.d.image ?? "") === "")
            anchors.verticalCenter: parent.verticalCenter
            width: root.d.icon === "image" ? 16 * root.zoom : (root.d.icon === "emoji" ? emoji.implicitWidth : (root.stuff > 0 ? 13 : 11) * root.zoom)
            height: 16 * root.zoom

            Star {
                visible: root.d.icon === "star"
                anchors.centerIn: parent
                size: (root.stuff > 0 ? 13 : 11) * root.zoom
                stretchY: 1.3
                color: "white"
            }
            Txt {
                id: emoji
                visible: root.d.icon === "emoji"
                anchors.centerIn: parent
                text: root.d.emoji ?? ""
                font.pixelSize: 13 * root.zoom
            }
            Loader {
                active: root.d.icon === "image" && (root.d.image ?? "") !== ""
                anchors.fill: parent
                sourceComponent: Art {
                    source: String(root.d.image ?? "").startsWith("/") ? "file://" + root.d.image.split("/").map(encodeURIComponent).join("/") : String(root.d.image ?? "")
                    loadHeight: 32
                    play: root.moving
                }
            }
        }

        Item {
            id: words
            anchors.verticalCenter: parent.verticalCenter
            width: plain.implicitWidth
            height: plain.implicitHeight

            readonly property bool apart: root.waveAmt > 0 || root.shineAmt > 0 || root.decodeAmt > 0 || root.tintAmt > 0 || root.neonAmt > 0 || root.typingAmt > 0 || root.hopAmt > 0
            // The text as one piece, unless its letters move apart.
            Txt {
                id: plain
                opacity: words.apart ? 0 : 1
                x: root.tear * 0.5
                text: root.shown
                color: root.ink
                weight: root.heavy
                font.pixelSize: root.letters
                font.family: root.face
                font.italic: root.d.italic ?? false
                font.letterSpacing: root.tracking
                style: Text.Raised
                styleColor: Qt.rgba(0, 0, 0, 0.35)
            }
            // Where each letter stands in the whole word, so that taken apart
            // it looks the same, in any face.
            FontMetrics {
                id: rule
                font: plain.font
            }
            readonly property var steps: {
                const out = [], all = Array.from(root.shown), f = rule.font;
                let before = "";
                for (const c of words.apart && f ? all : []) {
                    out.push(rule.advanceWidth(before));
                    before += c;
                }
                return out;
            }
            // Letter by letter, each on its own beat of the wave, lit as the
            // light passes. A letter keeps its place while it is a kana.
            Item {
                visible: words.apart
                x: root.tear * 0.5
                Repeater {
                    model: words.apart ? Array.from(root.shown) : []
                    Item {
                        id: cell
                        required property string modelData
                        required property int index
                        readonly property bool chosen: (cell.index * 0.618 + 0.05) % 1 < root.decodeAmt
                        readonly property bool veiled: cell.chosen && root.decodeTick >= 0 && cell.modelData !== " " && root.decodeTick < 5 + cell.index * 2 + (cell.index * 7) % 5
                        readonly property real lit: root.shineAmt > 0 ? root.shineAmt * Math.exp(-Math.pow((cell.index - root.shineAt) / 1.5, 2)) : 0
                        readonly property real on: root.lit(cell.index)
                        readonly property real up: root.hopAmt > 0 ? Math.max(0, 1 - Math.pow((cell.index + 0.8 - root.hopAt) / 1.1, 2)) : 0
                        readonly property color base: root.tintAmt > 0 ? Qt.tint(root.ink, Qt.alpha(Qt.tint(root.tintA, Qt.alpha(root.tintB, 0.5 + 0.5 * Math.sin(root.t * root.speed("tint") * 1.5 - cell.index * 0.55))), 0.35 + 0.65 * root.tintAmt)) : root.ink
                        x: words.steps[cell.index] ?? 0
                        width: glyph.implicitWidth
                        height: glyph.implicitHeight
                        opacity: cell.index < root.typed ? cell.on : root.unwritten * cell.on
                        transform: Translate {
                            y: -5.5 * root.zoom * root.hopAmt * cell.up
                        }
                        y: root.waveAmt > 0 ? -2.6 * root.waveAmt * Math.sin(root.t * root.speed("wave") * 4.2 - index * 0.55) : 0
                        Txt {
                            visible: cell.veiled
                            anchors.centerIn: parent
                            opacity: 0.35 + 0.65 * root.decodeAmt
                            text: cell.veiled ? root.kana.charAt((root.decodeTick * 17 + cell.index * 29) % root.kana.length) : ""
                            color: /^#[0-9a-fA-F]{6}$/.test(root.d.fx?.decode?.color ?? "") ? root.d.fx.decode.color : Qt.alpha(root.ink, 0.85)
                            font.pixelSize: 0.78 * root.letters
                        }
                    Txt {
                        id: glyph
                        text: cell.modelData
                        opacity: cell.veiled ? 0 : 1
                        scale: 1 + 0.10 * cell.lit
                        color: cell.lit > 0.01 ? Qt.tint(cell.base, Qt.rgba(root.shineTint.r, root.shineTint.g, root.shineTint.b, 0.6 * cell.lit)) : cell.base
                        weight: root.heavy
                        font.pixelSize: root.letters
                        font.family: root.face
                font.italic: root.d.italic ?? false
                font.letterSpacing: root.tracking
                        style: root.neonAmt > 0 ? Text.Outline : Text.Raised
                        styleColor: root.neonAmt > 0 ? Qt.alpha(root.neonCol, (0.35 + 0.65 * root.neonAmt) * (cell.on < 1 ? 0.2 : 1)) : cell.lit > 0.2 ? root.colors[1] : Qt.rgba(0, 0, 0, root.scene > 0 ? 0.6 : 0.35)
                    }
                    }
                }
            }
            // Where the next letter will be written.
            Rectangle {
                visible: root.typed < root.shown.length
                x: words.steps[root.typed] ?? 0
                anchors.verticalCenter: parent.verticalCenter
                width: 1.5
                height: root.letters
                color: root.ink
            }
            // The tear: two coloured copies to either side.
            Txt {
                visible: root.glitchNow > 0
                x: -root.tear - 1
                text: root.shown
                color: root.glitchA
                opacity: 0.75
                weight: root.heavy
                font.pixelSize: root.letters
                font.family: root.face
                font.italic: root.d.italic ?? false
                font.letterSpacing: root.tracking
            }
            Txt {
                visible: root.glitchNow > 0
                x: root.tear + 1
                y: root.glitchNow > 0.5 ? 1 : -1
                text: root.shown
                color: root.glitchB
                opacity: 0.7
                weight: root.heavy
                font.pixelSize: root.letters
                font.family: root.face
                font.italic: root.d.italic ?? false
                font.letterSpacing: root.tracking
            }
        }
    }
}
