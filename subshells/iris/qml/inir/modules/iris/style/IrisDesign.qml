pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.modules.common
import inir.services
import inir.host

// The Designs iRiS can wear (DESIGN.md › Layers, L3): iRiS's own, in designs/iris, and every hub plugin of kind
// "design" made for iRiS (plugin.json `families: ["iris"]`), linked at its `provides`. A Design is data: design.json
// holds its values (tokens, designs/design.schema.json), read over iRiS's own, so a value it leaves out is iRiS's and
// one it sets is its. A value the person also sets (a face, the preset, the motion) is theirs under iRiS and the
// Design's under a Design; their config is never written, so taking a Design off gives their own look back. Beyond
// its values a Design draws at most three parts of its own: the Island's resting face, its insignia and its picture.
// Album is the one Design iRiS ships beside its own, a whole second face: its colours come from the picture (IrisTone)
// and its surfaces are its own (`albumParts`, `albumSkins`, in album/). iRiS as it always was knows nothing of it.
Singleton {
    id: root

    readonly property var installed: Object.keys(Plugins.manifests).filter(id => {
        const manifest = Plugins.manifests[id]
        return manifest?.kind === "design" && Array.from(manifest.families ?? []).includes("iris")
    }).sort()
    readonly property var builtIn: ["iris", "album"]
    readonly property var known: root.builtIn.concat(root.installed)
    readonly property string requested: String(Config.options?.iris?.appearance?.design ?? "iris")
    // A Design asked for and not installed (removed, or not fetched yet) shows iRiS; the person's choice stays.
    readonly property string asked: root.known.includes(root.requested) ? root.requested : "iris"
    // A Design changes every colour, corner and part: its colours travel with the rest of the shell (Recolour).
    property string landed: ""
    readonly property string current: root.landed || root.asked
    onAskedChanged: { const next = root.asked; Recolour.turn("iris.design", () => root.landed = next) }
    readonly property bool custom: root.current !== "iris"
    readonly property bool album: root.current === "album"
    readonly property var plugin: root.custom && !root.builtIn.includes(root.current) ? Plugins.manifests[root.current] ?? null : null
    readonly property string name: root.nameOf(root.current)
    function nameOf(id: string): string { return id === "iris" ? "Shima" : id === "album" ? "Album" : String(Plugins.manifests[id]?.name ?? id) }
    // Where a Design's files are, from the shell's root.
    function folderOf(id: string): string {
        return root.builtIn.includes(id) ? `modules/iris/designs/${id}` : String(Plugins.manifests[id]?.provides ?? `modules/${id}`)
    }

    function parse(text: string, where: string): var {
        if (text.length === 0) return ({})
        try {
            const tokens = JSON.parse(text)?.tokens
            return tokens && typeof tokens === "object" ? tokens : ({})
        } catch (e) {
            console.warn(`[IrisDesign] ${where}/design.json: ${e}`)
            return ({})
        }
    }
    readonly property FileView baseFile: FileView {
        path: Host.shellPath("modules/iris/designs/iris/design.json")
        blockLoading: true
    }
    // An author editing their design.json sees it on the desktop as they save.
    readonly property FileView ownFile: FileView {
        path: root.custom ? Host.shellPath(`${root.folderOf(root.current)}/design.json`) : ""
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: this.reload()
        // The tokens and the folder they came from are taken together once the file is in: its path moves first,
        // and a binding over both read one Design's fonts in the next one's folder mid-switch.
        onLoaded: root.read = ({ dir: path.slice(0, path.lastIndexOf("/")), tokens: root.parse(text(), root.current) })
        onLoadFailed: root.read = ({ dir: "", tokens: ({}) })
        onPathChanged: if (path.length === 0) root.read = ({ dir: "", tokens: ({}) })
    }
    readonly property var base: root.parse(root.baseFile.text(), "iris")
    property var read: ({ dir: "", tokens: ({}) })
    readonly property var own: root.custom ? root.read.tokens : ({})

    function at(tree: var, path: string): var {
        let node = tree
        for (const key of path.split(".")) {
            if (node === undefined || node === null || typeof node !== "object") return undefined
            node = node[key]
        }
        return node
    }
    function given(value: var): bool {
        if (value === undefined || value === null || value === "") return false
        if (Array.isArray(value)) return value.length > 0
        return typeof value !== "object" || Object.keys(value).length > 0
    }
    // The worn Design's own value at a token path, or undefined where it leaves the choice to iRiS and the person.
    function ownToken(path: string): var {
        const value = root.at(root.own, path)
        return root.given(value) ? value : undefined
    }
    // What is worn: the Design's value, else iRiS's.
    function token(path: string): var {
        const value = root.ownToken(path)
        return value !== undefined ? value : root.at(root.base, path)
    }
    // A value the person sets too: the Design's wins, then theirs, then iRiS's.
    function worn(path: string, person: var): var {
        const value = root.ownToken(path)
        if (value !== undefined) return value
        return root.given(person) ? person : root.at(root.base, path)
    }

    // What the surfaces read, as primitives (one change of Design re-runs each binding once).
    readonly property string palette: String(root.ownToken("colour.language") ?? "")
    // The accent or highlight a surface paints with: the Design's own pigment when it names one (colour.accent,
    // colour.highlight), else the person's choice, or the colour theme's while they follow one.
    function colourChoice(role: string, person: string, followsTheme: bool): string {
        const own = String(root.ownToken(`colour.${role}`) ?? "")
        return own.length > 0 ? own : followsTheme ? "theme" : person
    }
    readonly property string preset: String(root.ownToken("colour.preset") ?? "")
    // Album is as light or as dark as its picture, unless the person holds it to one.
    readonly property var schemes: root.album ? [IrisTone.light ? "light" : "dark"] : Array.from(root.token("colour.schemes") ?? ["dark", "ink", "light"])
    // A Design may keep its original surface as a choice rather than enforce it.
    // Existing fixed Designs still own their colours unless they explicitly opt in.
    readonly property bool surfaceChoice: root.ownToken("material.surfaceChoice") === true && root.fixedRole("surface")
    readonly property string chosenSurface: {
        const value = String(Config.options?.iris?.appearance?.theme?.designSurface ?? "design")
        return root.surfaceChoice ? (["design", "black", "graphite", "midnight", "wallpaper", "theme"].includes(value) ? value : "design") : ""
    }
    function roles(scheme: string): var {
        if (root.album) return scheme === "dark" ? IrisTone.rolesDark : IrisTone.rolesLight
        const own = root.ownToken(`colour.roles.${scheme}`) ?? null
        if (!own || !root.surfaceChoice || root.chosenSurface === "design") return own
        // The alternative material needs its own solved surface ladder and legible
        // reading inks. Keep the Design's selection and identity pigments.
        const roles = Object.assign({}, own)
        for (const key of ["surface", "surfaceHigh", "surfaceHighest", "text", "textSecondary", "textTertiary"])
            delete roles[key]
        return roles
    }
    readonly property bool fixesColour: ["dark", "ink", "light"].some(scheme => root.roles(scheme) !== null)
    function font(role: string): string { return String(root.ownToken(`type.${role}`) ?? "") }
    function baseFont(role: string): string { return String(root.at(root.base, `type.${role}`) ?? "") }
    readonly property real figureLean: Number(root.token("type.figureLean") ?? 0)
    readonly property string figureWeight: String(root.ownToken("type.figureWeight") ?? "")
    readonly property var ladder: root.token("shape.ladder") ?? ({})
    function rung(name: string): int {
        const own = root.ownToken(`shape.ladder.${name}`)
        return Number(own ?? root.at(root.base, `shape.ladder.${name}`) ?? 0)
    }
    readonly property string piece: String(root.ownToken("shape.piece") ?? "")
    readonly property real tileShare: Number(root.token("shape.tile") ?? 0.26)
    readonly property bool refusesGlass: root.token("material.glass") === "refuse"
    readonly property string texture: String(root.ownToken("material.texture") ?? "")
    // Album's black needs its silhouette over another black: a hair of light round every body at night, none on paper.
    readonly property string edge: root.album ? (IrisTone.light ? "none" : "line") : String(root.ownToken("material.edge") ?? "")
    readonly property int edgeWidth: Number(root.ownToken("material.edgeWidth") ?? 0)
    // How much of its surface glass keeps under this Design, at least: 0 leaves the person's tint alone.
    readonly property real glassTint: Number(root.ownToken("material.tint") ?? 0)
    readonly property real shadow: Number(root.token("material.shadow") ?? 1)
    function plate(tone: string, rungIndex: int): string { return String(root.token(`material.plates.${tone}`)?.[rungIndex] ?? "#000000") }
    readonly property string morph: String(root.ownToken("motion.morph") ?? "")
    readonly property int motionDuration: Number(root.ownToken("motion.duration") ?? 0)
    readonly property string look: String(root.ownToken("look.look") ?? "")
    // The design every desktop widget wears while this Design is on (`DesktopWidgetDesign.worn`); a widget's own pick stays.
    readonly property string widgets: root.album ? "album" : String(root.ownToken("look.widgets") ?? "")
    // The light of the widgets' Prism faces while this Design is on: "white" or "spectrum"; empty keeps the person's.
    readonly property string light: String(root.ownToken("look.light") ?? "")
    // How the Design reads, as traits any surface honours: marks "glyph" (no tinted squircles), selection "plate" (the
    // chosen row is a solid plate, not an accent wash), index (lists numbered 01, 02…), captions "mono" (labels in mono
    // capitals), titles "lower" (page titles in lower case), sections "line", hover "plate", rings "edge", pages "hang".
    readonly property var traits: root.ownToken("look.traits") ?? ({})
    function trait(name: string): var { return root.traits?.[name] }

    // The faces a Design brings, loaded from its folder.
    readonly property var fontFiles: !root.custom || root.read.dir.length === 0 ? [] : Array.from(root.at(root.read.tokens, "type.files") ?? [])
        .map(file => `${root.read.dir}/${file}`)
    readonly property Instantiator fontLoaders: Instantiator {
        model: root.fontFiles
        delegate: FontLoader {
            required property string modelData
            source: "file://" + modelData.replace(/[%#?]/g, encodeURIComponent)
        }
    }

    // A Design's own parts: nothing else of iRiS is drawn by a Design (one component set).
    readonly property var partNames: ["islandFace", "insignia", "preview"]
    // What Album draws its own way: parts the base loads by name (plugin.json `parts`) and parts iRiS asks a Design for.
    readonly property var albumParts: ({ editStage: "album/edit/AlbumStage.qml", widgetOutfit: "album/edit/AlbumOutfit.qml" })
    readonly property var albumSkins: ({ islandFace: "island/Face.qml", islandNav: "island/Nav.qml", islandDesktop: "island/Desktop.qml", islandMedia: "island/Media.qml", islandActivity: "island/Activity.qml", islandArtBackdrop: "island/Air.qml",
        controlTile: "control/Tile.qml", controlPlate: "control/Plate.qml", controlMedia: "control/Song.qml", meter: "control/Meter.qml",
        session: "session/Scene.qml", lockAir: "lock/Air.qml", lockMedia: "lock/Player.qml",
        cardWeather: "cards/Weather.qml", cardVitals: "cards/Vitals.qml",
        widgetStock: "widgets/Stock.qml", widgetClock: "widgets/Clock.qml", widgetDate: "widgets/Today.qml", widgetDay: "widgets/Day.qml",
        widgetWeather: "widgets/Weather.qml", widgetVitals: "widgets/Vitals.qml", widgetUptime: "widgets/Uptime.qml", widgetBattery: "widgets/Battery.qml",
        widgetScreenTime: "widgets/Hours.qml", widgetNowPlaying: "widgets/Song.qml", widgetTimers: "widgets/Timers.qml",
        widgetWorldClock: "widgets/World.qml", widgetTodo: "widgets/Tasks.qml", widgetAgenda: "widgets/Agenda.qml" })
    // Each surface wears the look of the Design on, or the one the person gave it (`iris.looks`): Album's under any Design, or
    // iRiS's own under Album. What a part belongs to is said once, here.
    readonly property var surfaceOf: ({ editStage: "edit", widgetOutfit: "edit", session: "session", lockAir: "lock", lockMedia: "lock",
        islandFace: "island", islandNav: "island", islandDesktop: "island", islandMedia: "island", islandActivity: "island", islandArtBackdrop: "island",
        controlTile: "controls", controlPlate: "controls", controlMedia: "controls", meter: "controls", cardWeather: "cards", cardVitals: "cards" })
    readonly property var surfaces: ["island", "dock", "controls", "cards", "home", "edit", "session", "lock", "settings"]
    function lookOf(surface: string): string {
        const pick = String(Config.options?.iris?.looks?.[surface] ?? "auto")
        return ["iris", "album"].includes(pick) ? pick : "auto"
    }
    function wears(surface: string): bool {
        const look = root.lookOf(surface)
        return look === "auto" ? root.album : look === "album"
    }
    // Whether a shared control is drawn by Album: by the surface it stands on (its root names it, `irisPlace`), a widget's by
    // the widget.
    readonly property var placeSurfaces: ({ island: "island", dock: "dock", control: "controls", osd: "controls", notifications: "cards", cards: "cards", sidebar: "cards", spotlight: "home", lock: "lock", settings: "settings" })
    readonly property bool surfacesDiffer: root.surfaces.some(surface => root.wears(surface) !== root.album)
    function albumAt(item: var): bool {
        for (let p = item; p; p = p.parent) {
            if (typeof p.irisPlace !== "string") continue
            if (p.irisPlace === "widgets") return p.album === true
            return root.surfacesDiffer && root.placeSurfaces[p.irisPlace] ? root.wears(root.placeSurfaces[p.irisPlace]) : root.album
        }
        return root.album
    }
    // Album's palette is made while anything wears it.
    readonly property bool albumSomewhere: root.album || root.surfaces.some(surface => root.lookOf(surface) === "album")
    readonly property var dress: root.wears("edit") ? root.albumParts : null
    onDressChanged: Plugins.dress("iris", root.dress)
    Component.onCompleted: Plugins.dress("iris", root.dress)
    function brings(part: string): string {
        const surface = root.surfaceOf[part] ?? ""
        if (surface.length > 0 ? root.wears(surface) : root.album) return root.albumSkins[part] ? Qt.resolvedUrl(`../album/${root.albumSkins[part]}`).toString() : ""
        if (surface.length > 0 && root.lookOf(surface) === "iris") return ""
        return root.custom && root.partNames.includes(part) ? Plugins.part(root.current, part) : ""
    }
    // The resting Island is the person's to choose: a Design's face is worn until they turn it off (`iris.bar.designFace`).
    function skin(part: string): string {
        if (part === "islandFace" && !(Config.options?.iris?.bar?.designFace ?? true)) return ""
        return root.brings(part)
    }
    function has(part: string): bool { return root.skin(part).length > 0 }
    // A desktop widget is dressed by the design it wears, not by the shell's: Album's under any Design, iRiS's own under Album.
    function widgetSkin(part: string, album: bool): string {
        if (album) return root.albumSkins[part] ? Qt.resolvedUrl(`../album/${root.albumSkins[part]}`).toString() : ""
        return root.album ? "" : root.brings(part)
    }

    // Every Design installed, with its name and its picture for Settings › Style › Design.
    readonly property var catalogue: root.known.map(id => ({
        value: id,
        label: root.nameOf(id),
        detail: id === "iris" ? "The original: glass, round bodies and the wallpaper's accent." : id === "album" ? "Every surface a page of your picture's colour." : "",
        preview: root.builtIn.includes(id) ? Qt.resolvedUrl(`../designs/${id}/parts/Preview.qml`).toString() : Plugins.part(id, "preview"),
        folder: root.builtIn.includes(id) ? "" : Host.shellPath(root.folderOf(id))
    }))

    // The rows a worn Design decides for itself: Settings leaves them out, and they apply again under another Design.
    readonly property var ownedBy: ({
        "iris.appearance.language": "colour.language",
        "iris.appearance.variant": "colour.language",
        "iris.appearance.preset": "colour.preset",
        "iris.appearance.fontFamily": "type.text",
        "iris.appearance.titleFontFamily": "type.title",
        "iris.appearance.figureWeight": "type.figureWeight",
        "iris.appearance.theme.pieceShape": "shape.piece",
        "iris.appearance.texture": "material.texture",
        "iris.appearance.theme.edges": "material.edge",
        "iris.appearance.theme.rim": "material.edge",
        "iris.appearance.morph": "motion.morph",
        "iris.appearance.look": "look.look"
    })
    function fixedRole(role: string): bool {
        return ["dark", "ink", "light"].some(scheme => root.ownToken(`colour.roles.${scheme}.${role}`) !== undefined)
    }
    function owns(path: string): bool {
        if (!root.custom) return false
        if (root.album && ["iris.appearance.accent", "iris.appearance.highlight", "iris.appearance.theme.surface"].includes(path)) return true
        const token = root.ownedBy[path]
        if (token) return root.ownToken(token) !== undefined
        switch (path) {
        case "iris.appearance.numbersFontFamily": return root.font("dot").length > 0 || root.font("numbers").length > 0
        case "iris.appearance.theme.rimWidth": return root.edgeWidth > 0
        case "iris.appearance.motionDuration": return root.motionDuration > 0
        case "iris.appearance.glass.mode": return root.refusesGlass
        case "iris.appearance.scheme": return Array.from(root.ownToken("colour.schemes") ?? []).length === 1
        case "iris.appearance.accent": return root.fixedRole("accent") || String(root.ownToken("colour.accent") ?? "").length > 0
        case "iris.appearance.highlight": return root.fixedRole("highlight") || String(root.ownToken("colour.highlight") ?? "").length > 0
        case "iris.appearance.theme.surface": return root.fixedRole("surface")
        case "iris.widgets.design": return !root.album && root.widgets.length > 0
        case "iris.widgets.prismLight": return root.light.length > 0
        // A Design that draws the resting Island decides its design and the time's accent; a bar across the edge still
        // shows the engine's clock in its zones.
        case "iris.bar.design": return root.has("islandFace")
        case "iris.bar.clockAccent": return root.has("islandFace")
            && !["full", "capsule", "menubar", "pods"].includes(String(Config.options?.iris?.bar?.layout ?? "island"))
        }
        return false
    }
}
