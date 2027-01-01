pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// The profile's frames, from the frame workshop (Settings → Identity →
// Frame). "Classic" is no frame object at all: the thin gold lines, drawn by
// ProfileArch as they always were, and nothing here can change them. Any
// other is a plain object kept in Settings.o.frames:
//   id       unique
//   style    one of `styles`
//   tone     as a tag's (Tags.colorsOf): a tone, "custom" or "wallpaper"
//   width, size, glow, gems   0..100
//   speed    percent
//   music    whether it follows the sound
//   banner   one of `bannerShapes`
//   avatar   one of `avatarShapes`
// Settings.o.frameCurrent names the one in use; "" is the classic.
Singleton {
    id: root

    // In the shader's order (frame.frag).
    readonly property var styles: ["gilt", "frost", "ember", "aurora", "orbit", "blades", "resonance", "burin", "sakura", "waves", "moon", "dragon", "kintsugi", "storm"]
    readonly property var bannerShapes: ["arch", "round", "cut", "gate", "shield", "plate"]
    readonly property var avatarShapes: ["circle", "diamond", "hexagon", "square"]

    // The sculpted ones have their pieces in a picture (ornate.frag); the
    // engraved one is lines alone (frame.frag). The living ones are a fine line
    // with one thing on it that moves as nothing else does (living.frag).
    readonly property var living: ["sakura", "waves", "moon", "dragon", "kintsugi", "storm"]
    function sheet(style) {
        return style === "burin" ? "" : root.living.includes(style) ? Qt.resolvedUrl("../assets/frames/living.jpg") : Qt.resolvedUrl("../assets/frames/" + (root.styles.includes(style) ? style : "gilt") + ".jpg");
    }
    function shader(style) {
        return style === "burin" ? Qt.resolvedUrl("../shaders/frame.frag.qsb") : root.living.includes(style) ? Qt.resolvedUrl("../shaders/living.frag.qsb") : Qt.resolvedUrl("../shaders/ornate.frag.qsb");
    }

    function make(over) {
        return Object.assign({
            id: "",
            style: "gilt",
            tone: "gold",
            deep: "#8A6A2A",
            light: "#F7E3A3",
            width: 45,
            size: 55,
            glow: 45,
            gems: 100,
            speed: 100,
            music: true,
            banner: "arch",
            avatar: "circle"
        }, over ?? {});
    }

    readonly property var templates: [root.make({
            id: "tpl-gilt"
        }), root.make({
            id: "tpl-frost",
            style: "frost",
            tone: "ice",
            size: 70,
            glow: 60
        }), root.make({
            id: "tpl-ember",
            style: "ember",
            tone: "ember",
            size: 75,
            glow: 65,
            banner: "shield"
        }), root.make({
            id: "tpl-aurora",
            style: "aurora",
            tone: "custom",
            deep: "#5B3FB0",
            light: "#5FE0B8",
            size: 65,
            glow: 70,
            gems: 80,
            banner: "round"
        }), root.make({
            id: "tpl-orbit",
            style: "orbit",
            tone: "gold",
            size: 65,
            glow: 35,
            gems: 60
        }), root.make({
            id: "tpl-blades",
            style: "blades",
            tone: "amethyst",
            size: 60,
            glow: 40,
            banner: "gate",
            avatar: "diamond"
        }), root.make({
            id: "tpl-resonance",
            style: "resonance",
            tone: "jade",
            size: 80,
            glow: 45,
            gems: 80,
            banner: "cut",
            avatar: "hexagon"
        }), root.make({
            id: "tpl-burin",
            style: "burin",
            tone: "bone",
            width: 20,
            size: 70,
            glow: 30,
            banner: "plate"
        }), root.make({
            id: "tpl-sakura",
            style: "sakura",
            tone: "custom",
            deep: "#8A5A48",
            light: "#FFA9C6",
            size: 70,
            glow: 30
        }), root.make({
            id: "tpl-waves",
            style: "waves",
            tone: "custom",
            deep: "#E0442F",
            light: "#4C9BD8",
            size: 75,
            glow: 35,
            banner: "round"
        }), root.make({
            id: "tpl-moon",
            style: "moon",
            tone: "custom",
            deep: "#E8BE6A",
            light: "#B4C6F2",
            size: 70,
            glow: 50
        }), root.make({
            id: "tpl-dragon",
            style: "dragon",
            tone: "custom",
            deep: "#F0B94A",
            light: "#C4302C",
            size: 75,
            glow: 45,
            banner: "round"
        }), root.make({
            id: "tpl-kintsugi",
            style: "kintsugi",
            tone: "custom",
            deep: "#F2B53C",
            light: "#3A3438",
            size: 65,
            glow: 45,
            banner: "cut"
        }), root.make({
            id: "tpl-storm",
            style: "storm",
            tone: "custom",
            deep: "#6A4BD8",
            light: "#8FC6FF",
            size: 70,
            glow: 55,
            banner: "round"
        })]

    readonly property var saved: Settings.o.frames ?? []
    // The one in use; null is the classic.
    readonly property var current: {
        const found = Settings.o.frameCurrent !== "" ? root.saved.find(f => f.id === Settings.o.frameCurrent) : undefined;
        return found ? root.make(found) : null;
    }

    // For a card of the desktop, by what its setting holds: "auto" the
    // edition's own, "none", a style, or the id of one of yours. A style
    // wears its usual colours, turned to the shell's when those come from the
    // wallpaper or are picked by hand.
    function forCard(key) {
        if (key === "none")
            return null;
        const own = root.saved.find(f => f.id === key);
        if (own)
            return root.make(own);
        const t = root.templates.find(f => f.style === key) ?? root.templates.find(f => f.style === (Theme.ryoku ? "burin" : "aurora"));
        const pair = t.style === "aurora" ? ["#5FE0B8", "#5B3FB0"] : t.style === "burin" ? ["#CDC4BA", "#3A3631"] : t.tone === "custom" ? [t.light, t.deep] : Tags.tones[t.tone] ?? Tags.tones.ice;
        // Out on the desktop it is there all day: a calmer light.
        // A branch stays brown and a dragon red, whatever the wallpaper.
        return Object.assign({}, t, {
            tone: root.living.includes(t.style) ? "custom" : "auto",
            deep: pair[1],
            light: pair[0],
            width: Math.min(30, t.width),
            glow: t.glow * 0.45
        });
    }

    function addFrom(t) {
        const next = root.make(Object.assign({}, t, {
            id: Tags.newId()
        }));
        Settings.o.frames = root.saved.concat([next]);
        Settings.o.frameCurrent = next.id;
    }
    function edit(changes) {
        if (!root.current)
            return;
        const next = Object.assign({}, root.current, changes);
        Settings.o.frames = root.saved.map(f => f.id === next.id ? next : f);
    }
    function select(id) {
        Settings.o.frameCurrent = id;
    }
    function remove(id) {
        if (Settings.o.frameCurrent === id)
            Settings.o.frameCurrent = "";
        Settings.o.frames = root.saved.filter(f => f.id !== id);
    }
}
