pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.modules.common
import inir.modules.iris.style
import inir.services

// iRiS has two faces, and each keeps its own arrangement whole: where the Island and the Dock stand, the frame, the
// bubbles, the side panels, the player, the widgets' drawing. Taking one off puts its arrangement away as it is and brings back the other's, so
// what a person builds in Album never touches the iRiS they had. Every setting stays what it always was, a value in its
// own place: only a change of face moves them, all at once.
Singleton {
    id: root

    readonly property bool worn: Plugins.active === "iris" && Config.ready
    // The arrangement the config holds now, and the one the design on asks for (every other Design is worn over iRiS's).
    readonly property string held: String(Config.options?.iris?.faces?.worn ?? "iris")
    readonly property string wanted: IrisDesign.requested === "album" ? "album" : "iris"
    readonly property bool due: root.worn && root.held !== root.wanted
    onDueChanged: if (root.due) Qt.callLater(root.turn)
    Component.onCompleted: if (root.due) Qt.callLater(root.turn)

    readonly property var parts: ["bar", "dock", "surround", "bubbles", "sidebars", "player", "osd", "notifications", "controlCenter", "widgets"]
    // What a person sets of the look itself, tuned against one face: fills thinned for a glass are nothing on Album's black.
    readonly property var looks: ["scheme", "theme", "surfaces", "glass", "controlPlate", "texture"]
    // Album as it first opens, over what the person already has: no frame, the Island a capsule that floats, one body, and
    // the look at the strength its Design was drawn at.
    readonly property var album: ({
        "appearance.scheme": "auto", "appearance.controlPlate": "none", "appearance.texture": "flat",
        "appearance.theme.surface": "wallpaper", "appearance.theme.designSurface": "design",
        "appearance.theme.fill": 100, "appearance.theme.lines": 100, "appearance.theme.contrast": 100, "appearance.theme.shadow": 100,
        "appearance.theme.shape": 100, "appearance.theme.melt": 0, "appearance.theme.glow": 0, "appearance.theme.lightReach": 100,
        "appearance.surfaces.menus.density": "compact",
        "appearance.theme.pieceShape": "circle", "appearance.theme.linkShapes": false,
        "surround.enable": false,
        "bar.composition": "unified", "bar.layout": "island", "bar.design": "halo", "bar.designFace": true, "bar.notch": false,
        "bar.height": 42, "bar.margin": 8, "bar.shape": "round", "bar.padding": 100, "bar.clockStyle": "dateTime", "bar.clockScale": 100,
        "bar.pageWidth": 420, "bar.mediaBlocks": ["player", "timeline", "transport", "levels", "players"],
        "dock.notch": true, "dock.material": "inherit",
        "sidebars.left.notch": false, "sidebars.right.notch": false,
        "player.cover": "tile", "player.artworkBackground": true,
        "controlCenter.controls": "tiles",
        "widgets.design": "auto", "widgets.material": "glass", "widgets.opacity": 100, "widgets.radius": 28, "widgets.tint": "wallpaper", "widgets.rim": false
    })

    // A config node as plain data: its values, without the signals and names an object carries.
    function plain(value: var): var {
        if (value === null || value === undefined || typeof value === "function") return null
        if (typeof value !== "object") return value
        if (typeof value.length === "number") return Array.from(value, root.plain)
        const out = {}
        for (const key of Object.keys(value)) {
            if (key === "objectName" || typeof value[key] === "function") continue
            out[key] = root.plain(value[key])
        }
        return out
    }
    function arrangement(): var {
        const out = {}
        for (const part of root.parts) out[part] = root.plain(Config.getNestedValue("iris." + part, {}))
        out.appearance = {}
        for (const look of root.looks) out.appearance[look] = root.plain(Config.getNestedValue("iris.appearance." + look, null))
        return out
    }
    // Every value of an arrangement by its path; a list is one value.
    function leaves(node: var, path: string, out: var): var {
        for (const key of Object.keys(node ?? {})) {
            const value = node[key], at = path.length > 0 ? path + "." + key : key
            if (value !== null && typeof value === "object" && !Array.isArray(value)) root.leaves(value, at, out)
            else if (value !== null) out[at] = value
        }
        return out
    }
    function turn(): void {
        if (!root.due) return
        const from = root.held, to = root.wanted
        const now = root.arrangement()
        const kept = Config.getNestedValue("iris.faces.kept." + to, null)
        const next = kept && Object.keys(kept).length > 0 ? root.leaves(root.plain(kept), "", {}) : to === "album" ? root.album : {}
        const have = root.leaves(now, "", {})
        const changes = {}
        for (const path of Object.keys(next))
            if (JSON.stringify(have[path]) !== JSON.stringify(next[path])) changes["iris." + path] = next[path]
        changes["iris.faces.kept." + from] = now
        changes["iris.faces.worn"] = to
        Config.setNestedValues(changes)
    }
}
