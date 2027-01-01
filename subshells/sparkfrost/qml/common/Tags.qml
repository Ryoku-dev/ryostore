pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// The title tags of the tag workshop (Settings → Identity → Tags).
//
// A tag is a plain object kept in Settings.o.tags:
//   id        unique
//   text      what it says; "" is the profile's title (Profile.titleTag)
//   icon      "star" | "emoji" | "image" | "none", with `emoji` or `image`
//   shape     "capsule" | "ribbon" | "diamond" | "shard" | "cut" |
//             "slant" | "ticket" | "crest"
//   tone      "auto", one of `tones`, "custom" (deep → light → third) or
//             "wallpaper". "auto" is the tag's own three colours, turned to
//             the shell's when its colours come from the wallpaper or are
//             picked by hand (Theme.colours), so the tag goes with the rest
//   outline, glow   0..100
//   size      percent;  caps  capitals;  ink  the words' colour, "" white
//   font      a face (TagFonts), "" the shell's;  weight  "", "light" or
//             "bold";  italic;  spread  0..100, how far apart the letters
//   scene     "none" or one of `scenes`: what is painted inside
//   third     the scene's light (aurora, sun, nebula, moon); "" by itself
//   frame     one of `frames`, `frameColor` ("" by itself) and `trim`,
//             0..100, how much of it
//   fx        per effect: { on, speed (percent), amount (percent), color }
//             where color "" is the tag's own
// Settings.o.tagCurrent names the one in use: "" is the edition's own (its
// first template, so it changes with the edition), "plain" the bare capsule
// in Settings.o.tagTone.
Singleton {
    id: root

    // A tag has been drawn since the shell started. The first one can keep a
    // slow graphics driver busy for seconds, so its page opens before it.
    property bool drawn: false

    // [light, deep] per tone, as the game's title tags.
    readonly property var tones: ({
            ice: ["#5BE2FA", "#12508F"],
            amethyst: ["#C356FC", "#3F1A78"],
            gold: ["#FFD978", "#7A4A12"],
            ember: ["#FF6A2B", "#8C1A10"],
            storm: ["#A07CFF", "#2A2290"],
            jade: ["#4FE0C0", "#0F5560"],
            sun: ["#E2342A", "#3A0A07"],
            bone: ["#CDC4BA", "#3A3631"]
        })
    readonly property var toneNames: ["ice", "amethyst", "gold", "ember", "storm", "jade", "sun", "bone"]
    readonly property var shapes: ["capsule", "ribbon", "diamond", "shard", "cut", "slant", "ticket", "crest"]
    // What a tag can hold inside: three of the red forest, three of the
    // north (tag.frag knows them by their place here).
    readonly property var scenes: ["none", "torii", "redsun", "bamboo", "polar", "galaxy", "moon"]
    // The frames round it, in the shader's order.
    readonly property var frames: ["none", "line", "corners", "brush", "ice", "gold", "blossom", "rope", "neon", "lacquer", "gilt", "dial", "lava", "wings"]
    // The modelled ones: whose pieces each wears (Frames.sheet).
    readonly property var carved: ({
            line: "aurora",
            corners: "aurora",
            ice: "frost",
            gilt: "gilt",
            dial: "orbit",
            lava: "ember",
            wings: "blades"
        })
    // What the body is made of (tag.frag's `matter`): the frame's own stuff.
    // Without one, and with the other edition's tones and frames, it is a
    // plain plate.
    readonly property var stuff: ({
            ice: 1,
            gilt: 2,
            line: 3,
            corners: 3,
            lava: 4,
            wings: 5,
            neon: 5,
            dial: 7
        })
    function matter(t) {
        if (["sun", "bone"].includes(t.tone) || ["brush", "gold", "blossom", "rope", "lacquer"].includes(t.frame) || (t.scene ?? "none") !== "none")
            return 0;
        if (t.fx?.flame?.on)
            return 6;
        return root.stuff[t.frame] ?? 0;
    }
    // The third colour of each tone, far from the other two.
    readonly property var accents: ({
            ice: "#9B7BFF",
            amethyst: "#45D9FF",
            gold: "#FF7A4D",
            ember: "#FFD24A",
            storm: "#3DF5B0",
            jade: "#FFCF6B"
        })
    // The light of each scene when a tag names none.
    readonly property var lights: ({
            torii: "#FFB27A",
            redsun: "#FFC873",
            bamboo: "#FFC98A",
            polar: "#42F5A6",
            galaxy: "#D04CFF",
            moon: "#FFF1D2"
        })
    // The effects, as the workshop lists them; the last group is
    // the words', the rest tag.frag's.
    readonly property var effectGroups: [
        {
            key: "fxgRyoku",
            edition: "ryoku",
            list: ["rays", "maple", "petals", "water", "koi", "lantern", "embers", "slash", "ink"]
        },
        {
            key: "fxgFrost",
            edition: "sparkfrost",
            list: ["veil", "aurora", "stars", "meteor", "snow", "rain", "constel", "mist", "frost", "crystal"]
        },
        {
            key: "fxgLight",
            edition: "",
            list: ["sweep", "sparks", "pulse", "flow", "flame", "orbit", "bolt", "rockets", "beat"]
        },
        {
            key: "fxgWords",
            edition: "",
            list: ["shine", "tint", "neon", "typing", "hop", "decode", "wave", "glitch"]
        }
    ]
    readonly property var effects: root.effectGroups.reduce((all, g) => all.concat(g.list), [])

    function fx(on, speed, amount) {
        return {
            on: on,
            speed: speed ?? 100,
            amount: amount ?? 70,
            color: ""
        };
    }
    function blankFx() {
        const out = {};
        for (const e of root.effects)
            out[e] = root.fx(false);
        return out;
    }

    // A whole tag: the defaults, then `over` (fx merged effect by effect).
    function make(over) {
        const o = over ?? {};
        const base = {
            id: "",
            text: "",
            icon: "star",
            emoji: "",
            image: "",
            shape: "capsule",
            tone: "ice",
            deep: "#1E6F93",
            light: "#5BE2FA",
            outline: 45,
            glow: 0,
            size: 100,
            scene: "none",
            third: "",
            frame: "none",
            frameColor: "",
            trim: 60,
            caps: false,
            ink: "",
            font: "",
            weight: "",
            italic: false,
            spread: 0,
            fx: root.blankFx()
        };
        const out = Object.assign({}, base, o);
        const fxs = root.blankFx();
        for (const e of root.effects) {
            const given = (o.fx ?? {})[e];
            if (given)
                fxs[e] = Object.assign({}, fxs[e], given);
        }
        out.fx = fxs;
        return out;
    }

    // Starting points in the workshop. The first of each edition is what its
    // people wear until they choose; the last of each is an empty one, for
    // words and effects of their own.
    readonly property var themed: ({
            ryoku: [root.make({
                    id: "tpl-torii",
                    frame: "blossom",
                    trim: 60,
                    tone: "auto",
                    deep: "#7A0A14",
                    light: "#FF3140",
                    shape: "cut",
                    scene: "torii",
                    icon: "none",
                    outline: 55,
                    glow: 45,
                    caps: true,
                    fx: {
                        rays: root.fx(true, 100, 75),
                        maple: root.fx(true, 90, 55),
                        water: root.fx(true, 80, 45),
                        shine: root.fx(true, 70, 70)
                    }
                }), root.make({
                    id: "tpl-redsun",
                    frame: "gold",
                    trim: 55,
                    tone: "auto",
                    deep: "#5A0D0A",
                    light: "#FF4A2E",
                    shape: "slant",
                    scene: "redsun",
                    icon: "none",
                    outline: 60,
                    glow: 35,
                    caps: true,
                    fx: {
                        petals: root.fx(true, 80, 55),
                        embers: root.fx(true, 80, 40),
                        sweep: root.fx(true, 60, 40)
                    }
                }), root.make({
                    id: "tpl-bamboo",
                    frame: "rope",
                    trim: 45,
                    tone: "auto",
                    deep: "#5A1016",
                    light: "#F0423C",
                    shape: "cut",
                    scene: "bamboo",
                    icon: "none",
                    outline: 50,
                    glow: 30,
                    fx: {
                        slash: root.fx(true, 100, 90),
                        mist: root.fx(true, 90, 45),
                        maple: root.fx(true, 70, 25)
                    }
                })],
            sparkfrost: [root.make({
                    id: "tpl-polar",
                    frame: "ice",
                    trim: 60,
                    tone: "auto",
                    deep: "#1B4E86",
                    light: "#7FEBFF",
                    shape: "cut",
                    scene: "polar",
                    icon: "none",
                    outline: 60,
                    glow: 45,
                    fx: {
                        veil: root.fx(true, 100, 80),
                        meteor: root.fx(true, 80, 80),
                        sparks: root.fx(true, 70, 35),
                        shine: root.fx(true, 70, 60)
                    }
                }), root.make({
                    id: "tpl-galaxy",
                    frame: "corners",
                    trim: 55,
                    tone: "auto",
                    deep: "#2E2A86",
                    light: "#8FC2FF",
                    shape: "capsule",
                    scene: "galaxy",
                    icon: "none",
                    outline: 55,
                    glow: 50,
                    fx: {
                        constel: root.fx(true, 90, 60),
                        orbit: root.fx(true, 60, 60),
                        meteor: root.fx(true, 60, 60)
                    }
                }), root.make({
                    id: "tpl-moon",
                    frame: "dial",
                    trim: 55,
                    tone: "auto",
                    deep: "#1D3F78",
                    light: "#BFE6FF",
                    shape: "crest",
                    scene: "moon",
                    icon: "none",
                    outline: 55,
                    glow: 35,
                    fx: {
                        snow: root.fx(true, 80, 65),
                        mist: root.fx(true, 70, 40)
                    }
                })]
        })
    // The two for everyone's own words and effects, one in each hand.
    readonly property var blanks: [root.make({
            id: "own-ryoku",
            frame: "brush",
            trim: 70,
            frameColor: "#F3E6D8",
            tone: "auto",
            deep: "#6E0F12",
            light: "#F0403A",
            shape: "cut",
            outline: 60,
            glow: 40,
            caps: true,
            fx: {
                ink: root.fx(true, 70, 70),
                embers: root.fx(true, 90, 60),
                rays: root.fx(true, 90, 50)
            }
        }), root.make({
            id: "own-sparkfrost",
            frame: "ice",
            trim: 55,
            tone: "auto",
            deep: "#143E70",
            light: "#4FB4DE",
            shape: "cut",
            outline: 60,
            glow: 50,
            fx: {
                veil: root.fx(true, 90, 70),
                stars: root.fx(true, 90, 45),
                aurora: root.fx(true, 70, 30)
            }
        })]
    readonly property var templates: [root.make({
            id: "tpl-frost",
            frame: "ice",
            trim: 45,
            tone: "ice",
            shape: "cut",
            outline: 60,
            glow: 55,
            fx: {
                frost: root.fx(true, 100, 80),
                sweep: root.fx(true, 100, 70),
                sparks: root.fx(true, 90, 55)
            }
        }), root.make({
            id: "tpl-gold",
            frame: "gilt",
            trim: 50,
            tone: "gold",
            shape: "ribbon",
            outline: 55,
            glow: 45,
            fx: {
                sweep: root.fx(true, 120, 85),
                pulse: root.fx(true, 70, 45)
            }
        }), root.make({
            id: "tpl-aurora",
            frame: "corners",
            trim: 45,
            tone: "storm",
            shape: "capsule",
            outline: 40,
            glow: 50,
            fx: {
                aurora: root.fx(true, 80, 75),
                flow: root.fx(true, 70, 50),
                sparks: root.fx(true, 70, 40)
            }
        }), root.make({
            id: "tpl-ember",
            frame: "lava",
            trim: 50,
            tone: "ember",
            shape: "diamond",
            outline: 50,
            glow: 60,
            fx: {
                pulse: root.fx(true, 110, 70),
                sparks: root.fx(true, 130, 60),
                wave: root.fx(true, 80, 45)
            }
        }), root.make({
            id: "tpl-glitch",
            frame: "wings",
            trim: 50,
            tone: "amethyst",
            shape: "shard",
            outline: 70,
            glow: 40,
            fx: {
                glitch: root.fx(true, 100, 70),
                flow: root.fx(true, 140, 60),
                sweep: root.fx(true, 160, 50)
            }
        }), root.make({
            id: "tpl-flame",
            frame: "line",
            trim: 50,
            tone: "ember",
            shape: "slant",
            outline: 60,
            glow: 50,
            fx: {
                flame: root.fx(true, 100, 80),
                flow: root.fx(true, 90, 50)
            }
        }), root.make({
            id: "tpl-orbit",
            frame: "dial",
            trim: 50,
            tone: "jade",
            shape: "ticket",
            outline: 50,
            glow: 35,
            fx: {
                orbit: root.fx(true, 100, 85),
                sweep: root.fx(true, 70, 45)
            }
        }), root.make({
            id: "tpl-sun",
            tone: "sun",
            shape: "cut",
            outline: 70,
            glow: 30,
            caps: true,
            fx: {
                sweep: root.fx(true, 80, 60),
                pulse: root.fx(true, 60, 35)
            }
        })]

    readonly property var saved: Settings.o.tags ?? []
    // Something made is worn, not the bare capsule.
    readonly property bool own: Settings.o.tagCurrent !== "plain"
    // The edition's own.
    readonly property var house: root.themed[Theme.ryoku ? "ryoku" : "sparkfrost"][0]
    readonly property var current: {
        const id = Settings.o.tagCurrent;
        const found = id !== "" ? root.saved.find(t => t.id === id) : undefined;
        if (found)
            return root.make(found);
        if (id !== "plain")
            return root.house;
        return root.make({
            tone: Settings.o.tagTone
        });
    }
    // Shown after it, in the order they were picked.
    readonly property var extras: (Settings.o.tagExtra ?? []).filter(id => id !== Settings.o.tagCurrent).map(id => root.saved.find(t => t.id === id)).filter(t => t).map(t => root.make(t)).filter((t, i, l) => !root.same(t, root.current) && l.findIndex(x => root.same(x, t)) === i)
    // Whether two tags look and say the same.
    function same(a, b) {
        const flat = t => {
            // Colours nobody sees do not count: the tone has its own.
            const own = ["auto", "custom"].includes(t.tone);
            const q = Object.assign({}, root.make(t), {
                id: "",
                deep: own ? t.deep : "",
                light: own ? t.light : ""
            });
            const parts = Object.keys(q).filter(k => k !== "fx").sort().map(k => k + "=" + q[k]);
            for (const e of root.effects)
                parts.push([e, q.fx[e].on, q.fx[e].speed, q.fx[e].amount, q.fx[e].color].join(":"));
            return parts.join("|");
        };
        return flat(a) === flat(b);
    }
    // One of each look, for the lists to choose from: copies that nothing
    // tells apart are one choice, and of them the one already chosen.
    function apart(list, chosen) {
        const out = [];
        for (const t of list) {
            const i = out.findIndex(x => root.same(x, t));
            if (i < 0)
                out.push(t);
            else if (chosen.includes(t.id) && !chosen.includes(out[i].id))
                out[i] = t;
        }
        return out;
    }
    function toggleExtra(id) {
        const list = Array.from(Settings.o.tagExtra ?? []);
        Settings.o.tagExtra = list.includes(id) ? list.filter(x => x !== id) : list.concat([id]).slice(-4);
    }
    // The ribbon's design; null is the edition's own.
    readonly property var ribbon: {
        const found = Settings.o.ribbonTag !== "" ? root.saved.find(t => t.id === Settings.o.ribbonTag) : undefined;
        return found ? root.make(found) : null;
    }
    readonly property bool custom: root.saved.some(t => t.id === Settings.o.tagCurrent)

    // A colour with the hue of another, keeping its own depth: the picture
    // stays as it was painted, in other colours. `off` turns further.
    function dye(base, hue, vivid, off) {
        const c = Qt.darker(base, 1);
        const h = (hue + (off ?? 0) + 2) % 1;
        return Qt.hsla(h, Math.min(1, c.hslSaturation * vivid), c.hslLightness, 1);
    }
    readonly property bool dyed: Theme.colours !== "theme"
    // [deep, light, third] for a tag.
    function colorsOf(t) {
        const hex = c => /^#[0-9a-fA-F]{6}$/.test(String(c ?? ""));
        const own = [hex(t.deep) ? t.deep : "#1E6F93", hex(t.light) ? t.light : "#5BE2FA"];
        const light = hex(t.third) ? t.third : root.lights[t.scene] ?? "";
        let pair = own;
        let from = null;
        if (t.tone === "wallpaper" || (t.tone === "auto" && root.dyed)) {
            from = Qt.darker(t.tone === "auto" || Theme.colours === "wallpaper" ? Theme.worn.main : WallAccent.color, 1);
        } else if (t.tone !== "custom" && t.tone !== "auto") {
            const p = root.tones[t.tone] ?? root.tones.ice;
            pair = [p[1], p[0]];
        }
        if (!from)
            return pair.concat([light !== "" ? light : (t.tone !== "custom" && t.tone !== "auto" && root.accents[t.tone]) || Qt.tint(pair[1], "#80ffffff")]);
        // A grey wallpaper makes a grey tag.
        const vivid = from.hslSaturation < 0.12 ? 0.15 : Math.min(1.1, 0.55 + from.hslSaturation * 0.7);
        const hue = from.hslHue < 0 ? 0 : from.hslHue;
        const was = Qt.darker(own[1], 1).hslHue;
        const lamp = light !== "" ? light : Qt.tint(own[1], "#80ffffff");
        // The light keeps its distance from the main colour, a little less.
        let off = Qt.darker(lamp, 1).hslHue - was;
        off = off > 0.5 ? off - 1 : off < -0.5 ? off + 1 : off;
        return [root.dye(own[0], hue, vivid), root.dye(own[1], hue, vivid), root.dye(lamp, hue, vivid, Math.max(-0.16, Math.min(0.16, off)))];
    }
    // Whether a tag shows its scene's own colours.
    function pure(t) {
        return t.tone !== "wallpaper" && !(t.tone === "auto" && root.dyed);
    }
    function anyMotion(t) {
        if (root.matter(t) > 0)
            return true;
        for (const e of root.effects)
            if (t.fx?.[e]?.on && (t.fx[e].amount ?? 0) > 0)
                return true;
        return false;
    }

    property int made: 0
    function newId() {
        // Many can be made in one millisecond (a file of tags).
        root.made += 1;
        return "t" + Date.now().toString(36) + root.made.toString(36) + "x" + Math.floor(Math.random() * 1296).toString(36);
    }
    function store(list) {
        Settings.o.tags = list;
    }

    // Change the tag in use. A plain capsule becomes a saved tag first.
    function edit(changes) {
        const cur = root.current;
        const next = root.make(Object.assign({}, cur, changes));
        if (!root.custom) {
            next.id = root.newId();
            // It keeps saying what it said.
            if (next.text === "")
                next.text = Settings.o.titleTag;
            root.store(root.saved.concat([next]));
            Settings.o.tagCurrent = next.id;
            return;
        }
        root.store(root.saved.map(t => t.id === next.id ? next : t));
    }
    // One of the three colours, picked by hand; the others stay as seen.
    function paint(which, hex) {
        const c = root.colorsOf(root.current).map(x => {
            const q = Qt.darker(x, 1), h = v => Math.round(v * 255).toString(16).padStart(2, "0");
            return "#" + h(q.r) + h(q.g) + h(q.b);
        });
        root.edit(Object.assign({
            tone: "custom",
            deep: c[0],
            light: c[1],
            third: c[2]
        }, {
            [which]: hex
        }));
    }
    function editFx(effect, changes) {
        const fxs = Object.assign({}, root.current.fx);
        fxs[effect] = Object.assign({}, fxs[effect], changes);
        root.edit({
            fx: fxs
        });
    }
    // A new saved tag from a template (or a copy of the one in use). One that
    // is already there, untouched, is worn instead of piling up.
    function addFrom(t, copy) {
        const there = root.saved.find(s => root.same(s, t) && !(copy && s.id === Settings.o.tagCurrent));
        if (there) {
            Settings.o.tagCurrent = there.id;
            return;
        }
        const next = root.make(Object.assign({}, t, {
            id: root.newId(),
            text: t.text ?? ""
        }));
        root.store(root.saved.concat([next]));
        Settings.o.tagCurrent = next.id;
    }
    function select(id) {
        Settings.o.tagCurrent = id;
    }
    // The next of yours is worn after it.
    function remove(id) {
        const at = root.saved.findIndex(t => t.id === id);
        const next = root.saved[at + 1] ?? root.saved[at - 1];
        root.store(root.saved.filter(t => t.id !== id));
        if ((Settings.o.tagExtra ?? []).includes(id))
            Settings.o.tagExtra = Settings.o.tagExtra.filter(x => x !== id);
        if (Settings.o.ribbonTag === id)
            Settings.o.ribbonTag = "";
        if (Settings.o.tagCurrent === id)
            Settings.o.tagCurrent = at >= 0 && next ? next.id : "";
    }
}
