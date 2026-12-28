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
    readonly property var styles: ["gilt", "frost", "ember", "aurora", "orbit", "blades", "resonance", "burin"]
    readonly property var bannerShapes: ["arch", "round", "cut", "gate", "shield", "plate"]
    readonly property var avatarShapes: ["circle", "diamond", "hexagon", "square"]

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
            tone: "storm",
            size: 65,
            glow: 70,
            gems: 0,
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
            gems: 0,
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
        })]

    readonly property var saved: Settings.o.frames ?? []
    // The one in use; null is the classic.
    readonly property var current: {
        const found = Settings.o.frameCurrent !== "" ? root.saved.find(f => f.id === Settings.o.frameCurrent) : undefined;
        return found ? root.make(found) : null;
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
