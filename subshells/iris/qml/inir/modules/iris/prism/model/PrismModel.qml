pragma Singleton
import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.iris.settings
import inir.modules.iris.prism.core
import inir.modules.iris.frame
import inir.modules.iris.style
import inir.modules.iris.widgets

// Prism's one model, drawn from iRiS Settings' one registry (IrisOptions): every area is a page, every row of it a
// line of the chart, read, written, undone and said exactly as Classic and Folio do. What Prism adds is its dress:
// each page's place in the sidebar, its tint, the rows its hero says in big type, and the pages that are a view of
// their own (the Hub, Keyboard shortcuts, About). Views never touch Config themselves.
Singleton {
    id: root
    readonly property bool worn: Plugins.active === "iris"

    readonly property int revision: Config.revision

    // The sidebar's captions, in order; a page's group comes from its area's cluster in IrisOptions.
    // The compositor in use has one group under its own name (his 11-10: "todo bajo una sola categoría del compositor
    // en uso"): screens, layout, windows, glass, movement and input, each a page; nothing of it lives anywhere else.
    // The sidebar's captions are IrisOptions' categories, the same map Classic and Folio draw (his 11-14: "organizado de
    // forma perfecta en todos sus diseños"): Home alone at the top, the foot under iNiR.
    function captionOf(category: var): string { return category.foot ? "Shima" : String(category.title) }
    readonly property var hubChapter: ({ id: "hub", title: "Community Hub" })
    readonly property var chapterIds: IrisOptions.navChoices.map(choice => String(choice.value))
    function chapterById(id: string): var { return id === "hub" ? root.hubChapter : IrisOptions.categories.find(category => category.id === id) ?? null }
    readonly property var navOrder: {
        const saved = Array.from(Config.options?.iris?.appearance?.settingsNav ?? root.chapterIds, String)
        return saved.filter((id, at) => root.chapterIds.includes(id) && saved.indexOf(id) === at)
    }
    readonly property var groups: [""].concat(root.navOrder.map(id => root.captionOf(root.chapterById(id))))

    // Prism's dress per area: a shorter name where the sidebar wants one, its mark and tint.
    readonly property var dress: ({
        general: { name: "Home", glyph: "home", tint: "blue" },
        appearance: { name: "Style", glyph: "style", tint: "violet" },
        colour: { subtitle: "Scheme, accent and how colours follow the wallpaper", name: "Colour", glyph: "palette", tint: "pink" },
        surfaces: { subtitle: "Material, glass, light and the shape of every surface", name: "Surfaces", glyph: "layers", tint: "teal" },
        typeIcons: { subtitle: "Text sizes, typefaces, icons and badges", name: "Type & icons", glyph: "text_fields", tint: "orange" },
        appColours: { subtitle: "Your colours in GTK, Qt, terminals and apps", name: "App colours", glyph: "format_paint", tint: "blue" },
        wallpaper: { glyph: "wallpaper", tint: "teal" },
        motion: { glyph: "animation", tint: "pink" },
        bar: { name: "Island", glyph: "smart_button", tint: "indigo" },
        islandLive: { subtitle: "The open Island's pages, live activities and the notices it shows", name: "Island activity", glyph: "stream", tint: "indigo" },
        dock: { glyph: "dock_to_bottom", tint: "blue" },
        bubbles: { name: "Bubbles", glyph: "bubble_chart", tint: "pink" },
        bubbleKinds: { subtitle: "What each bubble shows and does", name: "Each bubble", glyph: "category", tint: "pink" },
        desktop: { glyph: "desktop_windows", tint: "amber" },
        widgets: { glyph: "widgets", tint: "amber" },
        // The compositor's pages (cluster 5), in the order of `order`. A lead with a colon names a compositor row.
        display: { name: "Displays", glyph: "desktop_windows", tint: "amber", cluster: 5, order: 0 },
        layout: { subtitle: "Gaps, columns and the room Shima keeps", name: "Layout", glyph: "view_column_2", tint: "teal", cluster: 5, order: 1 },
        windows: { subtitle: "Borders, corners and app rules", glyph: "select_window", tint: "blue", cluster: 5, order: 2 },
        glass: { subtitle: "Blur behind windows and the compositor's effects", name: "Glass & effects", glyph: "blur_on", tint: "violet", cluster: 5, order: 3 },
        movement: { subtitle: "How windows open, close and slide", name: "Movement", glyph: "animation", tint: "pink", cluster: 5, order: 4 },
        keyboard: { subtitle: "Layouts, repeat and how keys type", name: "Keyboard", glyph: "keyboard", tint: "indigo", cluster: 5, order: 5 },
        pointer: { subtitle: "Speed, scrolling, the cursor and hot corners", name: "Mouse & pointer", glyph: "mouse", tint: "orange", cluster: 5, order: 7 },
        sidebars: { name: "Side Panels", glyph: "dock_to_right", tint: "green" },
        controlCenter: { glyph: "toggle_on", tint: "green" },
        spotlight: { glyph: "search", tint: "orange" },
        orbit: { glyph: "grid_view", tint: "violet" },
        capture: { name: "Screenshots", glyph: "screenshot_region", tint: "orange" },
        player: { name: "Now Playing", glyph: "music_note", tint: "red" },
        anime: { glyph: "live_tv", tint: "pink" },
        notifications: { glyph: "notifications", tint: "red" },
        sound: { name: "Sound", glyph: "volume_up", tint: "orange" },
        shortcuts: { known: ["commands", "record", "terminal", "ipc", "hotkeys", "comandos", "atajos"], subtitle: "Every key and what it does", name: "Keyboard shortcuts", glyph: "keyboard_command_key", tint: "indigo", view: "IrisShortcutsPage.qml", cluster: 5, order: 6, after: "keyboard" },
        battery: { glyph: "battery_full", tint: "green", needs: "battery" },
        gaming: { name: "Gaming", glyph: "sports_esports", tint: "teal" },
        lock: { name: "Lock", glyph: "lock", tint: "indigo" },
        login: { name: "Login", glyph: "login", tint: "violet" },
        sources: { glyph: "cloud_sync", tint: "blue" },
        system: { glyph: "storefront", tint: "pink", view: "IrisHubPage.qml" },
        about: { name: "About", glyph: "info", tint: "holo", view: "IrisAboutPage.qml", cluster: 4, after: "system" }
    })

    // An area too long for one page is read as several (his 11-07: Style was "un chorizo", 126 rows in 31 groups): each
    // chapter a page of its own, in the sidebar after the area; a group no chapter names stays on the area's first page.
    readonly property var chapters: ({
        appearance: [
            { id: "appearance", groups: [] },
            { id: "colour", groups: ["Scheme", "Accent", "Highlight", "Intensity", "Signal", "Colour theme", "Day and night", "Wallpaper tint", "Adaptive", "Dark look", "Ink look", "Light look"] },
            { id: "surfaces", groups: ["Material", "Glass", "Texture", "Light", "Edges", "Shape", "Frame", "Menus"] },
            { id: "typeIcons", groups: ["Text", "Faces", "Icons", "Badges"] },
            { id: "appColours", groups: ["App colours"] }
        ],
        windows: [
            { id: "windows", groups: [], head: "Borders" },
            { id: "layout", groups: ["Layout", "Room for Shima"] },
            { id: "glass", groups: ["Glass behind apps", "Effects"] },
            { id: "movement", groups: ["Movement"] }
        ],
        // Island was sixteen groups on one page: how it looks and rests stays Island; what it opens on and what it
        // tells you (pages, live activities, notices) is a page of its own after it.
        bar: [
            { id: "bar", groups: [] },
            { id: "islandLive", groups: ["Pages", "Desktop page", "Player page", "Shelf", "Live activities", "Notices", "Connections"] }
        ],
        // Bubbles listed every bubble under the shared ones (some thirty groups): where they sit and what they share
        // stays Bubbles; each bubble's own groups, band by band, are Each bubble.
        bubbles: [
            { id: "bubbles", groups: [] },
            { id: "bubbleKinds", groups: [].concat(...Array.from(IrisOptions.groupBands.bubbles ?? [])
                .filter(band => ["Status", "Quick actions", "Sound and media", "Time and apps"].includes(String(band.title))).map(band => band.groups)) }
        ],
        keyboard: [
            { id: "keyboard", groups: [], head: "Keyboard" },
            { id: "pointer", groups: ["Mouse", "Trackpad", "Pointer", "Hot corners"] }
        ]
    })
    // Each page's lead (PrismLead, his 11-19: every page treated as what it is): `live`, the thing itself (the mixer,
    // the charge) and the groups it stands for; `tiles`, the page's own switches people flip most, each [path, glyph], said
    // there once (their rows leave the groups; a group whose master went still dims by it). "live:<id>" is one of
    // IrisOptions.dailySwitches. A surface's own on switch stays on its folder's tab when the folder is named as the page
    // (Orbit › Orbit): a tile there would say the page's name a third time.
    readonly property var leads: ({
        sound: { live: "sound", groups: ["Output", "Input", "Apps playing"] },
        battery: { live: "battery", tiles: [["battery.chargeLimit.enable", "battery_saver"], ["battery.automaticSuspend", "bedtime"]] },
        notifications: { tiles: [["iris.modules.notificationPopup", "notifications"], ["notifications.silent", "notifications_off"], ["sounds.notifications", "music_note"]] },
        gaming: { tiles: [["live:gameMode", "sports_esports"], ["gameMode.autoDetect", "auto_awesome"], ["gameMode.suppressNotifications", "do_not_disturb_on"]] },
        dock: { tiles: [["iris.dock.enable", "dock_to_bottom"], ["iris.dock.autoHide", "visibility_off"], ["iris.dock.badges", "circle_notifications"]] },
        bubbles: { tiles: [["iris.bubbles.autoHide", "visibility_off"], ["iris.bubbles.snap", "grid_view"]] },
        bar: { tiles: [["iris.bar.autoHide", "visibility_off"], ["iris.bar.hoverExpand", "unfold_more"]] },
        orbit: { tiles: [["iris.orbit.hotCorner", "north_west"], ["iris.orbit.previews", "preview"]] },
        spotlight: { tiles: [["search.sloppy", "spellcheck"], ["iris.palette.showHints", "lightbulb"]] },
        desktop: { tiles: [["iris.modules.desktopWidgets", "widgets"], ["background.autoWallpaper.enable", "shuffle"], ["background.parallax.enable", "layers"], ["background.effects.enableBlur", "blur_on"]] },
        capture: { tiles: [["regionSelector.targetRegions.windows", "web_asset"], ["regionSelector.annotation.useSatty", "draw"], ["search.imageSearch.useCircleSelection", "gesture"]] },
        display: { tiles: [["light.night.enabled", "nightlight"], ["light.night.automatic", "schedule"], ["light.antiFlashbang.enable", "flash_off"]] },
        sources: { tiles: [["weather.enable", "partly_cloudy_day"], ["calendar.externalSync.enable", "calendar_month"], ["shellUpdates.enabled", "system_update"]] },
        player: { tiles: [["background.edgeWidgets.organic.enable", "graphic_eq"], ["background.edgeWidgets.organic.audioReactive", "equalizer"]] },
        anime: { scene: "anime", tiles: [["iris.bubbles.extras.anime.enable", "live_tv"], ["iris.bubbles.extras.watching.enable", "play_circle"], ["iris.appearance.anime.enabled", "palette"]] }
    })
    // What a page shows of others: the few rows people come for, by group and name, each group with the page that
    // holds the rest. The same rows, never copies: a change here is the change there.
    readonly property var essentials: ({
        appearance: { after: "Presets", groups: [
            { title: "Colour", page: "colour", rows: ["Scheme/Scheme", "Accent/System accent", "Accent/Accent hue", "Highlight/Highlight", "Highlight/Highlight hue", "Intensity/Intensity"] },
            { title: "Surfaces", page: "surfaces", rows: ["Material/Material", "Glass/Glass", "Glass/Tint", "Texture/Texture", "Light/Light"] },
            { title: "Shape", page: "surfaces", group: "Shape", glyph: "rounded_corner", rows: ["Shape/Corners", "Shape/Spacing", "bar:Shape/All shapes", "Shape/Bubble shape", "bar:Shape/Island shape", "Shape/Dock shape", "Frame/Close the shell around the screen"] },
            { title: "Type & icons", page: "typeIcons", rows: ["Faces/Pairing", "Text/Size", "Text/Weight", "Icons/Icon pack", "Icons/Shape"] }
        ] }
    })
    function essentialsOf(id: string): var {
        return Array.from(root.essentials[id]?.groups ?? []).map(entry => {
            // "page:Group/Name" names a row that lives elsewhere than the group's own page.
            const find = name => {
                const at = name.indexOf(":")
                return root.rowsOf(at < 0 ? entry.page : name.slice(0, at)).find(row => row.section + "/" + row.label === name.slice(at + 1))
            }
            return { title: entry.title, glyph: String(entry.glyph ?? root.page(entry.page).glyph), more: { page: entry.page, group: String(entry.group ?? "") },
                rows: entry.rows.map(find).filter(row => row !== undefined) }
        }).filter(group => group.rows.length > 0)
    }
    // The page a row of IrisOptions' `section`, group `group` lives on.
    function pageOf(section: string, group: string): string {
        const list = root.chapters[section]
        if (!list) return section
        return (list.find(chapter => chapter.groups.includes(group)) ?? list[0]).id
    }

    // Every page: IrisOptions' areas in their order, each with Prism's dress, and Prism's own views where they belong.
    readonly property var pages: {
        const out = []
        const add = (id, base, area) => {
            const dress = root.dress[id] ?? {}
            if (dress.needs === "battery" && !Battery.available) return
            const cluster = Number(dress.cluster ?? base?.cluster ?? 4)
            const category = id === "system" ? root.hubChapter : IrisOptions.categoryOf(area)
            out.push({
                pageId: id,
                // The IrisOptions area it draws from: its stage's scenes are named by it.
                area: area,
                name: String(dress.name ?? base?.title ?? id),
                group: area === "general" ? "" : root.captionOf(category),
                chapter: area === "general" ? "" : String(category.id),
                glyph: String(dress.glyph ?? base?.icon ?? "circle"),
                tint: String(dress.tint ?? "grey"),
                // A view of Prism's own sits beside its parts; the rest are iRiS Settings' pages, shared with Classic.
                view: !dress.view ? "" : dress.view.startsWith("Prism") ? Qt.resolvedUrl("../parts/" + dress.view) : Qt.resolvedUrl("../../settings/" + dress.view),
                // A chapter of an area (Colour, Surfaces… of Style) never wears its area's line: it would say another page.
                subtitle: String(dress.subtitle ?? (id === base?.id ? base?.subtitle : "") ?? ""),
                order: Number(dress.order ?? 0),
                cluster: cluster,
                show: null
            })
        }
        const extras = Object.keys(root.dress).filter(id => root.dress[id].after)
        for (const section of IrisOptions.sections) {
            for (const chapter of root.chapters[section.id] ?? [{ id: section.id }]) add(chapter.id, section, section.id)
            for (const id of extras.filter(id => root.dress[id].after === section.id)) add(id, null, section.id)
        }
        // The compositor's pages stand together after the desktop's, in their own order, wherever their areas sit.
        const bare = root.bareCompositorPages.split(",")
        const own = out.filter(page => page.cluster === 5 && !bare.includes(page.pageId)).sort((a, b) => a.order - b.order)
        const rest = out.filter(page => page.cluster !== 5)
        const at = rest.reduce((last, page, i) => page.cluster <= 1 ? i : last, -1) + 1
        const placed = rest.slice(0, at).concat(own, rest.slice(at))
        const rank = page => page.chapter.length === 0 ? -1 : root.navOrder.includes(page.chapter) ? root.navOrder.indexOf(page.chapter)
            : root.navOrder.length + root.chapterIds.indexOf(page.chapter)
        return placed.map((page, at) => ({ page: page, at: at })).sort((a, b) => rank(a.page) - rank(b.page) || a.at - b.at).map(entry => entry.page)
    }
    readonly property var ids: root.pages.map(page => page.pageId)
    // The pages whose rows the compositor in use shows none of (Glass on one without blur): left out, never drawn
    // empty. A string, so the page list is rebuilt only when the set itself changes.
    readonly property string bareCompositorPages: {
        const bare = []
        // Only compositor pages consume this result. Looking at unrelated
        // settings would also subscribe the sidebar to their visibility.
        for (const id of Object.keys(root.dress)) {
            if (root.dress[id].cluster !== 5) continue
            const rows = root.pageRows(id).filter(row => row.spec && !row.spec.notice)
            if (rows.length > 0 && !rows.some(row => IrisOptions.shown(row.spec))) bare.push(id)
        }
        return bare.sort().join(",")
    }

    // ── Rows. Every IrisOptions row once, as a line of the chart: its spec, the page and group it lives in, the key
    // that names it and the cover it wears. Home's "Every day" copies are Prism's tiles, not rows; Settings window's
    // three ways to pick a design are one row of drawn layouts here.
    readonly property var designRow: ({
        key: "general|Settings window|settingsDesign", path: "settingsDesign", label: "Layout", kind: "designs", glyph: "settings_applications", page: "general",
        section: "Settings window", detail: "How Settings lays out its areas.", virtual: true, spec: null, keywords: ["settings", "layout", "design", "prism", "classic", "folio", "original"],
        choices: [
            { label: "Prism", value: "prism", sketch: [{ x: 0, y: 0, w: 0.22, h: 1, a: 0.16, r: 0.04 }, { x: 0.26, y: 0.06, w: 0.46, h: 0.3, tone: "spectrum", r: 0.04 }, { x: 0.26, y: 0.44, w: 0.46, h: 0.08, a: 0.22, r: 0.02 }, { x: 0.26, y: 0.58, w: 0.46, h: 0.08, a: 0.22, r: 0.02 }, { x: 0.26, y: 0.72, w: 0.46, h: 0.08, a: 0.22, r: 0.02 }, { x: 0.76, y: 0, w: 0.24, h: 1, a: 0.1, r: 0.04 }, { x: 0.8, y: 0.08, w: 0.08, h: 0.12, tone: "accent", r: 0.04 }] },
            { label: "Classic", value: "classic", sketch: [{ x: 0, y: 0, w: 0.28, h: 1, a: 0.14, r: 0.04 }, { x: 0.05, y: 0.1, w: 0.18, h: 0.06, a: 0.3, r: 0.02 }, { x: 0.05, y: 0.22, w: 0.14, h: 0.06, tone: "accent", r: 0.02 }, { x: 0.05, y: 0.34, w: 0.16, h: 0.06, a: 0.3, r: 0.02 }, { x: 0.34, y: 0.08, w: 0.3, h: 0.1, a: 0.4, r: 0.02 }, { x: 0.34, y: 0.28, w: 0.62, h: 0.14, a: 0.12, r: 0.03 }, { x: 0.34, y: 0.48, w: 0.62, h: 0.14, a: 0.12, r: 0.03 }, { x: 0.34, y: 0.68, w: 0.62, h: 0.14, a: 0.12, r: 0.03 }] },
            { label: "Folio", value: "folio", sketch: [{ x: 0.22, y: 0.08, w: 0.56, h: 0.12, a: 0.4, r: 0.02 }, { x: 0.22, y: 0.3, w: 0.56, h: 0.05, a: 0.22, r: 0.02 }, { x: 0.22, y: 0.4, w: 0.5, h: 0.05, a: 0.22, r: 0.02 }, { x: 0.22, y: 0.5, w: 0.56, h: 0.05, a: 0.22, r: 0.02 }, { x: 0.22, y: 0.66, w: 0.56, h: 0.05, a: 0.22, r: 0.02 }, { x: 0.22, y: 0.76, w: 0.38, h: 0.05, tone: "accent", r: 0.02 }] },
            { label: "v2.33", value: "original", sketch: [{ x: 0, y: 0, w: 0.2, h: 1, a: 0.14, r: 0.04 }, { x: 0.05, y: 0.1, w: 0.1, h: 0.14, tone: "accent", r: 0.03 }, { x: 0.05, y: 0.32, w: 0.1, h: 0.14, a: 0.35, r: 0.03 }, { x: 0.05, y: 0.54, w: 0.1, h: 0.14, a: 0.35, r: 0.03 }, { x: 0.26, y: 0.08, w: 0.7, h: 0.84, a: 0.1, r: 0.04 }, { x: 0.3, y: 0.18, w: 0.5, h: 0.05, a: 0.3, r: 0.02 }, { x: 0.3, y: 0.34, w: 0.6, h: 0.05, a: 0.22, r: 0.02 }, { x: 0.3, y: 0.5, w: 0.6, h: 0.05, a: 0.22, r: 0.02 }, { x: 0.3, y: 0.66, w: 0.6, h: 0.05, a: 0.22, r: 0.02 }] }
        ]
    })
    function designRowOf(spec: var): bool {
        return spec.section === "general" && spec.group === "Settings window"
            && (spec.path === "iris.appearance.settingsLayout" || spec.path === "iris.appearance.settingsOriginal" || (spec.kind === "action" && spec.label === "Prism"))
    }
    // Settings window rows Prism does not wear (it has its own look, light and way of opening): shown by the other
    // designs, never here, where they would change nothing.
    readonly property var unworn: ["iris.appearance.places.settings", "iris.appearance.surfaces.settings.light", "iris.appearance.surfaces.settings.morph"]
    function coverOf(spec: var): string {
        const own = PrismCovers.byPath[String(spec.path ?? "")]
        if (own) return own
        if (spec.glyph) return String(spec.glyph)
        return String(IrisOptions.groupGlyphs[String(spec.group ?? "")] ?? root.dress[String(spec.section ?? "")]?.glyph ?? "tune")
    }
    readonly property var rows: {
        const out = []
        let designPlaced = false
        for (let spec of IrisOptions.settingsRows) {
            if (spec.mirror || (spec.section === "general" && spec.group === "Every day") || root.unworn.includes(String(spec.path ?? ""))) continue
            if (root.designRowOf(spec)) {
                if (!designPlaced) { out.push(root.designRow); designPlaced = true }
                continue
            }
            // Prism sets Scale on one segmented line, as its mocks draw it; Classic keeps its picture tiles.
            if (String(spec.view ?? "").endsWith("IrisDisplayScale.qml")) spec = Object.assign({}, spec, { kind: "choice", comp: "display", key: "scale", view: undefined, bare: false, most: 6 })
            // One screen needs no picker: the page's drawing and the name under it already say which one it is.
            if (String(spec.view ?? "").endsWith("IrisDisplayScreens.qml")) { const shown = spec.showIf; spec = Object.assign({}, spec, { showIf: () => CompositorConfig.outputs.length > 1 && (!shown || shown()) }) }
            const path = String(spec.path ?? spec.modelKey)
            // What the compositor's file needs before anything here applies heads every page of its area.
            for (const chapter of spec.notice ? (root.chapters[String(spec.section)] ?? []) : []) {
                const head = String(chapter.head ?? chapter.groups[0])
                if (head === String(spec.group)) continue
                out.push({ key: [spec.section, head, path, spec.label].join("|"), spec: spec, path: path + "@" + chapter.id, page: chapter.id, section: head, part: "",
                    label: String(spec.label ?? ""), get detail() { return String(spec.description ?? "") }, kind: "action", glyph: root.coverOf(spec), choices: [], keywords: [] })
            }
            out.push({
                // Who the row is across rebuilds: the page's delegates keep their row while values change around it.
                // A bubble's rows share a label ("Icon", "Where it sits") with every other bubble's: the piece tells them apart.
                key: [spec.section, spec.group, path, spec.label].concat(spec.piece ? [spec.piece] : []).join("|"),
                spec: spec,
                path: path,
                page: root.pageOf(String(spec.section ?? ""), String(spec.group ?? "")),
                section: String(spec.group ?? ""),
                part: String(spec.part ?? ""),
                label: String(spec.label ?? ""),
                // A row's choices and description may be getters that read live values (a Design's name and
                // colours): read where the row is drawn, never here, or every one of them rebuilt the whole chart.
                get detail() { return String(spec.description ?? "") },
                kind: String(spec.kind ?? ""),
                glyph: root.coverOf(spec),
                get choices() { return spec.choices ?? [] },
                keywords: Array.from(spec.keywords ?? []),
                // Drawn by the page's stage (the keyboard, the login's styles), not again among the rows; search still
                // finds it.
                onStage: String(spec.view ?? "").endsWith("IrisKeyboardMap.qml") || String(spec.view ?? "").endsWith("IrisDisplayFacts.qml") || path === "lock.loginStyle"
            })
        }
        // One home per option (his 11-10: "cosas que están repetidas por cualquier lado"): where IrisOptions lists
        // the same control twice, Prism keeps the later one, its own place (the compositor's glass under Windows,
        // reserved room under Room for iRiS); a row shown under another condition is another control and stays.
        const homeOf = row => row.virtual ? "" : (row.spec.comp ? [row.spec.comp + ":" + row.spec.key, row.kind] : [row.path, row.kind, String(row.spec.visibleWhen ?? "")]).join("|")
        const homes = out.map(homeOf)
        const last = ({})
        homes.forEach((home, i) => { last[home] = i })
        return out.filter((row, i) => homes[i].length === 0 || row.path === "undefined" || last[homes[i]] === i)
    }

    function page(id: string): var { return root.pages.find(entry => entry.pageId === id) ?? root.pages[0] }
    function find(path: string): var { return root.rowIndex.byPath[path] ?? null }
    // What a page's head says: the machine's own facts only (the charge, what the screen can). A row's value is said by
    // its row on the same page, never again as a figure over it (his 11-17: "datos repetidos").
    function leadOf(page: var): var { return root.factsOf(String(page?.pageId ?? "")) }
    function factsOf(id: string): var {
        // Home's poster is the wallpaper: its name leads when it has one a person would say.
        if (id === "general") {
            const name = root.wallpaperName(String(Wallpapers.effectiveWallpaperPath ?? ""))
            return name === Translation.tr("Your wallpaper") || name.length > 18 ? [] : [{ fact: true, say: name, label: Translation.tr("Wallpaper") }]
        }
        if (id === "battery" && Battery.available)
            return [{ fact: true, say: Math.round(Battery.percentage * 100) + "%",
                      label: Battery.isCharging ? Translation.tr("Charging") : Translation.tr("On battery") }]
        return []
    }
    function index(id: string): int { return Math.max(0, root.ids.indexOf(id)) }
    function chapterTone(chapter: string): color {
        if (chapter.length === 0) return IrisStyle.accentTone(0)
        const order = root.navOrder.includes(chapter) ? root.navOrder : root.chapterIds
        return IrisStyle.accentTone(Math.max(0, order.indexOf(chapter)) / Math.max(1, order.length - 1))
    }
    function hueOf(id: string): color { return root.chapterTone(String(root.page(id)?.chapter ?? "")) }
    // A chapter's mark: the glyph the Sections list shows for it.
    function chapterGlyph(chapter: string): string {
        return String(IrisOptions.navChoices.find(choice => String(choice.value) === chapter)?.glyph ?? "folder")
    }
    // Home's covers, one per section in the sidebar's order: Appearance is Home's own picture. A cover opens its section's
    // first page, the one whose head wears the same.
    readonly property var homeChapters: root.navOrder.filter(id => id !== "look" && root.frontOf(id).length > 0)
    function chapterPages(chapter: string): var { return root.pages.filter(page => chapter.length > 0 && page.chapter === chapter) }
    function frontOf(chapter: string): string { return String(root.pages.find(page => page.chapter === chapter)?.pageId ?? "") }
    // How many widgets stand on the screen Settings is on. A function, so only a page being read counts them.
    function widgetsOut(): int {
        const _ = root.revision
        const output = String(GlobalStates.focusedScreen?.name ?? "")
        return IrisFaceData.ordered.filter(key => DesktopWidgetLayout.enabled(output, key, Config.getNestedValue("background.widgets." + key + ".enable", false))).length
    }
    // How a section is set, in one line: what a person would answer if asked, never a list of what is inside.
    function chapterSays(chapter: string): string {
        const _ = root.revision
        const now = path => { const row = root.find(path); return row ? String(root.sayNow(row) ?? "") : "" }
        const join = parts => parts.filter(part => String(part ?? "").length > 0).join(" · ")
        if (chapter === "look") return join([Translation.tr(IrisStyle.light ? "Light mode" : "Dark mode"), IrisStyle.fontMain])
        if (chapter === "notifications") {
            const quiet = Config.options?.notifications?.quietHours
            if (Notifications.silent) return Translation.tr("Do not disturb is on")
            if (quiet?.enable) return Translation.tr("Quiet hours") + ": " + quiet.start + " – " + quiet.end
            return Audio.sink?.audio?.muted ? Translation.tr("Muted") : Audio.ready ? Translation.tr("Volume") + ": " + Math.round(Audio.value * 100) + " %"
                : Translation.tr("Notification banners") + ": " + now("iris.modules.notificationPopup")
        }
        if (chapter === "compositor") {
            const screens = CompositorConfig.activeOutputs
            const out = CompositorConfig.output
            if (!out) return ""
            const size = String(out.current_resolution ?? "").replace("x", " × ")
            return screens.length > 1 ? screens.map(screen => String(screen.name)).join(" · ") : join([size, out.current_rate > 0 ? CompositorConfig.rateLabel(out.current_rate) : ""])
        }
        if (chapter === "islandDock") {
            const edges = ({ top: "Top", bottom: "Bottom", left: "Left", right: "Right" })
            return join([now("iris.bar.layout"), IrisFrame.dock?.enable ?? true ? "Dock: " + Translation.tr(edges[IrisFrame.dockEdge]) : Translation.tr("Dock off")])
        }
        if (chapter === "desk") {
            const out = root.widgetsOut()
            return out === 1 ? Translation.tr("1 widget on this screen") : Translation.tr("%1 widgets on this screen").arg(out)
        }
        if (chapter === "devices") return !Battery.available ? Translation.tr(GameMode.active ? "Game mode on" : "Game mode off")
            : join([Math.round(Battery.percentage * 100) + " %", Translation.tr(Battery.isCharging ? "Charging" : "On battery")])
        if (chapter === "lockLogin") return Translation.tr("Lock after") + ": " + now("idle.lockTimeout")
        if (chapter === "media") {
            const player = MprisController.activePlayer
            const title = player ? String(MprisController.titleOf(player) ?? "") : ""
            return title.length > 0 ? join([title, MprisController.artistOf(player)]) : Translation.tr("Nothing playing")
        }
        if (chapter === "hub") return Hub.readyUpdates > 0 ? Translation.tr("Hub updates ready") : Hub.loaded ? Translation.tr("Everything is up to date") : Translation.tr("Widgets, themes and web apps from other people")
        return root.pages.filter(page => page.chapter === chapter).map(page => Translation.tr(page.name)).join(" · ")
    }
    // Pages whose whole subject one switch turns off: the sidebar says "Off" beside them while it is off.
    readonly property var switches: ({ dock: "iris.dock.enable", anime: "iris.bubbles.extras.anime.enable" })
    function isOff(id: string): bool {
        const _ = root.revision
        const path = root.switches[id]
        return path !== undefined && Config.getNestedValue(path, true) === false
    }
    function inGroup(group: string): var { return root.pages.filter(page => page.group === group) }
    function shown(row: var): bool {
        const _ = root.revision
        return row.virtual ? true : IrisOptions.shown(row.spec)
    }
    // Index immutable row identities once, not on every page/layout lookup.
    readonly property var rowIndex: {
        const byPage = Object.create(null)
        const byPath = Object.create(null)
        for (const row of root.rows) {
            if (!byPage[row.page]) byPage[row.page] = []
            byPage[row.page].push(row)
            if (!(row.path in byPath)) byPath[row.path] = row
        }
        return { byPage: byPage, byPath: byPath }
    }
    function pageRows(id: string): var { return root.rowIndex.byPage[id] ?? [] }
    function rowsOf(id: string): var { return root.pageRows(id).filter(row => !row.onStage && root.shown(row)) }
    // A page's groups, in IrisOptions' order, each with the rows it shows now.
    function sectionsOf(id: string): var {
        const out = []
        for (const row of root.rowsOf(id)) {
            let group = out.find(entry => entry.title === row.section)
            if (!group) { group = { title: row.section, glyph: String(IrisOptions.groupGlyphs[row.section] ?? root.page(id).glyph), rows: [] }; out.push(group) }
            group.rows.push(row)
        }
        return out
    }
    // A page's groups with every row this machine allows, shown now or not: where a long page splits (IrisOptions.fits).
    function layoutOf(id: string): var {
        const _ = root.revision
        const out = []
        for (const row of root.pageRows(id)) {
            if (row.onStage || !(row.virtual || IrisOptions.fits(row.spec))) continue
            let group = out.find(entry => entry.title === row.section)
            if (!group) { group = { title: row.section, rows: [] }; out.push(group) }
            group.rows.push(row)
        }
        return out
    }
    // A long page is read one group at a time, picked from a strip under the hero; a short one stacks its charts.
    function paged(sections: var): bool {
        // Past about two screens of rows a page is read in parts; the group count alone never splits it.
        return sections.reduce((sum, group) => sum + group.rows.length, 0) > 44
    }

    // ── Values: read, written and said through IrisOptions, so a change takes the same side effects and the same
    // history (Undo, Redo, the settings island) in every Settings.
    function virtual(row: var): bool { return Boolean(row?.virtual) || row?.spec?.path === "panelFamily" }
    function choicesOf(row: var): var {
        const _ = root.revision
        if (row.virtual) return row.choices
        const choices = IrisOptions.choicesOf(row.spec)
        // Scale reads as factors (1×, 1.25, 2×), short enough for one segmented line.
        if (row.spec.comp === "display" && row.spec.key === "scale")
            return choices.map(choice => ({ label: Number.isInteger(Number(choice.value)) ? `${choice.value}×` : String(choice.value), value: choice.value }))
        return choices
    }
    // Which Settings opens: Prism, a classic layout, or the v2.33 design, as one choice over its three keys.
    function settingsDesign(): string {
        const _ = root.revision
        if (String(Config.getNestedValue("iris.appearance.settingsPanel", "prism")) === "prism") return "prism"
        if (Boolean(Config.getNestedValue("iris.appearance.settingsOriginal", false))) return "original"
        return String(Config.getNestedValue("iris.appearance.settingsLayout", "classic"))
    }
    function read(row: var): var {
        const _ = root.revision
        if (row.path === "settingsDesign") return root.settingsDesign()
        const value = IrisOptions.currentValue(row.spec)
        return row.spec.invert && (row.kind === "switch") ? !Boolean(value) : value
    }
    function locked(row: var): bool { const _ = root.revision; return Boolean(row.spec?.locked?.()) }
    function note(row: var): string { const _ = root.revision; return row.spec?.note ? String(row.spec.note() ?? "") : "" }
    // Where a level's drag holds: the value the row has with nothing set (NaN: none known).
    function home(row: var): real {
        const _ = root.revision
        const factory = root.virtual(row) ? undefined : IrisOptions.factory(row.spec)
        return factory === undefined || factory === null || !Number.isFinite(Number(factory)) ? NaN : Number(factory)
    }
    function stored(row: var, value: var): var { return row.spec?.invert && row.kind === "switch" ? !Boolean(value) : value }
    function write(row: var, value: var): void {
        if (row.path === "settingsDesign") { root.wearSettings(String(value)); return }
        if (row.kind === "action") { row.spec.run?.(); return }
        IrisOptions.commit(row.spec, root.stored(row, value))
    }
    // A drag shows its value on the desktop without writing it; release writes once, as one change.
    function preview(row: var, value: var): void {
        if (row.virtual || !row.spec.path || row.spec.comp || row.spec.widget || row.spec.bundle) return
        IrisOptions.hold(row.spec)
        Config.previewNestedValue(row.spec.path, root.stored(row, value))
    }
    // Another design takes Prism's place at once, open on Home, where its own Settings window group leads back here.
    function wearSettings(design: string): void {
        if (design === "prism") {
            Config.setNestedValues({ "iris.appearance.settingsPanel": "prism", "iris.appearance.settingsOriginal": false })
            return
        }
        const updates = { "iris.appearance.settingsPanel": "classic", "iris.appearance.settingsOriginal": design === "original" }
        if (design !== "original") updates["iris.appearance.settingsLayout"] = design
        Config.setNestedValues(updates)
        Qt.callLater(() => GlobalStates.openSettingsAt("iris", "general"))
    }

    function same(a: var, b: var): bool { return IrisOptions.same(a, b) }
    // Changed: the row left its factory value. Restorable: Restore defaults may put it back (iRiS's own keys).
    function changed(row: var): bool { const _ = root.revision; return !root.virtual(row) && IrisOptions.changed(row.spec) }
    function restorable(row: var): bool { const _ = root.revision; return !root.virtual(row) && IrisOptions.modified(row.spec) }
    function changedOf(id: string): var { return root.pageRows(id).filter(row => root.changed(row)) }
    // What Restore defaults would put back on a page (iRiS's own keys; shared ones stay as the person set them).
    function restorableOf(id: string): int { return root.pageRows(id).filter(row => root.restorable(row)).length }
    // What differs from the factory, for the rail and the Changes page. Reading it walks every row (~12 ms over 1695),
    // so it is read only while Prism is on screen and once a burst of writes settles: as a binding it ran on every write
    // anywhere in the shell, Prism closed or not, and on every wheel notch (11-07).
    property bool watching: false
    // Only rows this machine shows: read here once, not by each list that draws them (a binding that walked them all kept
    // some 20,000 property records for every list, live while Settings was).
    property var changes: []
    function refreshChanges(): void {
        const next = root.rows.filter(row => root.changed(row) && root.shown(row))
        const previous = root.changes
        // Rows are replaced when their registry changes. Compare references,
        // not keys: an updated row must reach its consumers even at the same path.
        if (next.length === previous.length && next.every((row, i) => row === previous[i])) return
        root.changes = next
    }
    // Each visit reads the compositor's own settings again (windows, input, screens): they change outside the shell.
    onWatchingChanged: {
        if (root.watching) { CompositorConfig.ensure(); root.refreshChanges() }
        else changesLater.stop()
    }
    onRowsChanged: if (root.watching) changesLater.restart()
    Connections {
        target: Config
        enabled: root.worn && root.watching
        function onRevisionChanged() { changesLater.restart() }
    }
    Timer { id: changesLater; interval: 150; onTriggered: if (root.watching && root.worn) root.refreshChanges() }
    function restore(id: string): void { IrisOptions.restore(root.pageRows(id).filter(row => !root.virtual(row)).map(row => row.spec)) }
    function restoreRow(row: var): void { IrisOptions.restore([row.spec]) }

    function say(row: var, value: var): string {
        if (row.virtual) return Translation.tr((row.choices.find(choice => choice.value === value) ?? {}).label ?? "")
        if (row.kind === "switch") return Boolean(value) ? Translation.tr("On") : Translation.tr("Off")
        return IrisOptions.say(row.spec, root.stored(row, value))
    }
    function sayNow(row: var): string { return root.say(row, root.read(row)) }
    // The picture a group's module wears among its rows: the drawn keyboard where a row of the group is drawn by it,
    // else null. Prism shows no scene.
    function figureOf(id: string, group: string): var {
        const keyRow = root.pageRows(id).find(row => row.onStage && row.section === group && root.shown(row))
        return keyRow ? { keys: true, row: keyRow } : null
    }
    // Which group of a page wears the keyboard: the first one it belongs to.
    function figuresOf(id: string, titles: var): var {
        const out = ({})
        let worn = false
        for (const title of titles) {
            const found = worn ? null : root.figureOf(id, title)
            out[title] = found
            if (found) worn = true
        }
        return out
    }
    // What a group holds now in one line: its own chip (the keyboard's layout), else the first value it chooses, with
    // that value's name beside it; a group of only actions or lists names what it holds.
    function glanceOf(entry: var): var {
        const _ = root.revision
        const rows = Array.from(entry?.rows ?? [])
        const chipRow = rows.find(row => typeof row.spec?.chip === "function")
        const chip = chipRow ? String(chipRow.spec.chip() ?? "") : ""
        if (chip.length > 0) return { say: chip, label: "", row: chipRow, chip: true }
        for (const row of rows) {
            if (!["choice", "switch", "range"].includes(String(row.kind))) continue
            const said = String(root.sayNow(row) ?? "")
            // A row named like its group says only its value: "On Notch" under Notch said the name twice.
            if (said.length > 0) return { say: said, label: row.label === entry.title ? "" : Translation.tr(row.label), row: row }
        }
        // Nothing chosen to say: what it holds, by name, for a list to show; a folder or a tab says nothing rather
        // than "One setting".
        return { say: "", label: "", names: rows.map(row => Translation.tr(String(row.label ?? ""))).filter(name => name.length > 0).join(" · ") }
    }
    // How a row lays out beside another: a switch, a field (a range, hue, text or a short choice: name over the control
    // when two share a line or a narrow column), or "" (it needs its own line).
    function shapeOf(row: var): string {
        // A delegate asks once more as its list shrinks under it, with no row left.
        if (!row) return ""
        const kind = String(row.kind ?? "")
        if (kind === "switch") return "switch"
        if (kind === "range" || kind === "hue" || kind === "text") return "field"
        if (kind === "choice" && !row.spec?.cards && !row.spec?.flags) {
            const choices = root.choicesOf(row)
            if (choices.length >= 2 && choices.length <= 4 && !choices.some(choice => choice.swatch !== undefined && choice.swatch !== null)) return "field"
        }
        return ""
    }
    function figure(row: var, value: var): string { return IrisOptions.rangeText(row.spec, value) }

    // Pins: the rows the person keeps at hand, Home's list in every Settings.
    function pinnable(row: var): bool { return !row.virtual && IrisOptions.pinValue(row.spec).length > 0 }
    function pinned(row: var): bool { const _ = root.revision; return !row.virtual && IrisOptions.onHome(row.spec) }
    function togglePin(row: var): void { if (root.pinnable(row)) IrisOptions.togglePin(row.spec) }
    // Each row Home can hold, by its pin: built when the rows change, never on a write.
    readonly property var pinIndex: {
        const out = {}
        for (const row of root.rows) {
            const pin = row.virtual ? "" : IrisOptions.pinValue(row.spec)
            if (pin.length > 0 && !(pin in out)) out[pin] = row
        }
        return out
    }
    function pinnedRows(): var {
        const _ = root.revision
        return IrisOptions.homeList().map(id => root.pinIndex[id]).filter(Boolean)
    }

    // Search reads an index made once per set of rows and language: every row's words lowered, in the person's language
    // and in English, and its page's name. Translating 1695 rows five times on every key cost 35-60 ms a key (11-07).
    // The cache is a plain object so a search binding never depends on the cache it fills.
    readonly property var lookup: ({})
    function searchIndex(): var {
        const key = Translation.languageCode
        const catalogue = Translation.translations
        const kept = root.lookup.index
        if (kept && kept.rows === root.rows && kept.pages === root.pages && kept.key === key && kept.catalogue === catalogue) return kept
        const both = text => (Translation.tr(text) + " " + text).toLowerCase()
        const pageNames = {}
        const pages = root.pages.map(page => {
            pageNames[page.pageId] = both(String(page.name ?? ""))
            return { page: page, name: [pageNames[page.pageId]].concat(page.known ?? []).join(" ") }
        })
        const groups = []
        const groupAt = {}
        const entries = root.rows.map((row, order) => {
            const where = row.page + "|" + row.section
            if (row.section.length > 0) {
                if (!(where in groupAt)) { groupAt[where] = groups.length; groups.push({ page: row.page, section: row.section, title: both(row.section), rows: [] }) }
                groups[groupAt[where]].rows.push(row)
            }
            return {
                row: row,
                order: order,
                name: both(String(row.label ?? "")),
                group: both(String(row.section ?? "")),
                known: Array.from(row.keywords ?? []).join(" ").toLowerCase(),
                detail: both(String(row.detail ?? "")),
                page: pageNames[row.page] ?? "",
                offers: Array.from(row.choices ?? []).map(choice => both(String(choice.label ?? ""))).join(" ")
            }
        })
        root.lookup.index = { rows: root.rows, pages: root.pages, key: key, catalogue: catalogue, entries: entries, pageNames: pages, groups: groups }
        return root.lookup.index
    }
    function wordsOf(query: string): var { return String(query ?? "").toLowerCase().trim().split(/\s+/).filter(word => word.length > 0) }

    // Rows by how close the words come to what the row is: its name first, then its group, the words it is known by,
    // what it says it does, its page, and last a choice it offers (a "Glass" choice of a widget's face came before the
    // Glass group's own rows, 11-07). Every word must land somewhere. Only the best hits ask whether they are shown.
    function search(query: string): var {
        const words = root.wordsOf(query)
        if (words.length === 0) return []
        const starts = (text, word) => text.startsWith(word) || text.includes(" " + word)
        const hits = []
        for (const entry of root.searchIndex().entries) {
            let score = 0
            for (const word of words) {
                if (entry.name.startsWith(word)) score += 10
                else if (starts(entry.name, word)) score += 8
                else if (entry.name.includes(word)) score += 5
                else if (starts(entry.group, word)) score += 4
                else if (entry.known.includes(word)) score += 3
                else if (starts(entry.detail, word)) score += 2
                else if (entry.page.includes(word) || entry.group.includes(word) || entry.detail.includes(word)) score += 1
                else if (entry.offers.includes(word)) score += 0.5
                else { score = -1; break }
            }
            if (score > 0) hits.push({ row: entry.row, score: score, order: entry.order })
        }
        hits.sort((a, b) => b.score - a.score || a.order - b.order)
        const out = []
        for (const hit of hits) {
            if (!root.shown(hit.row)) continue
            out.push(hit.row)
            if (out.length >= 40) break
        }
        return out
    }

    // Places a search reaches whole: a page or a group whose name holds every word, the page first. A hit opens it.
    function places(query: string): var {
        const words = root.wordsOf(query)
        if (words.length === 0) return []
        const holds = text => words.every(word => text.includes(word))
        const lookup = root.searchIndex()
        const out = []
        for (const entry of lookup.pageNames) {
            const page = entry.page
            if (holds(entry.name)) out.push({ page: page.pageId, group: "", name: page.name, glyph: page.glyph, tint: page.tint })
        }
        for (const group of lookup.groups) {
            if (out.length >= 8) break
            if (!holds(group.title) || !group.rows.some(row => root.shown(row))) continue
            const page = root.page(group.page)
            out.push({ page: group.page, group: group.section, name: group.section, glyph: String(IrisOptions.groupGlyphs[group.section] ?? page.glyph), tint: page.tint })
        }
        return out.slice(0, 8)
    }

    // The wallpaper as people call it: a name they gave it reads as one; a site's dump (ids, hashes, a row of tags)
    // says its folder instead, else just "Wallpaper".
    function wallpaperName(path: string): string {
        const file = String(path ?? "").split("/").pop() ?? ""
        const words = file.replace(/\.[^.]+$/, "").replace(/^(motionbgs|wallhaven|wallpaperflare|unsplash)[-_]/i, "")
            .split(/[-_\s]+/).filter(word => word.length > 0)
        const machine = words.length === 0 || words.length > 5 || words.some(word => /\d{4,}|^[0-9a-f]{12,}$/i.test(word))
            || (words.length === 1 && /\d/.test(words[0]) && /^[a-z0-9]{4,}$/i.test(words[0]))
        const title = list => list.map(word => word.charAt(0).toUpperCase() + word.slice(1)).join(" ")
        if (!machine) return title(words)
        const parts = String(path ?? "").split("/")
        const folder = parts.length > 1 ? parts[parts.length - 2] : ""
        const generic = ["", "pictures", "wallpapers", "wallpaper", "walls", "downloads", "images", "backgrounds", "imágenes", "descargas"]
        return generic.includes(folder.toLowerCase()) || /\d{4,}/.test(folder) ? Translation.tr("Your wallpaper") : title(folder.split(/[-_\s]+/).filter(word => word.length > 0))
    }
    function wallpaperKind(path: string): string {
        const lower = String(path ?? "").toLowerCase()
        return Wallpapers.isVideoFile(lower) ? Translation.tr("Live") : lower.endsWith(".gif") ? Translation.tr("Animated") : Translation.tr("Picture")
    }
    // The wallpapers to go back to in one press: the last ones set, then the folder's own, never the one worn.
    function wallpaperChoices(most: int): var {
        const worn = String(Wallpapers.effectiveWallpaperPath ?? "")
        const folder = Array.from(Wallpapers.wallpapers ?? []).map(String)
        const out = []
        for (const path of Array.from(Wallpapers.recentWallpapers ?? []).map(String).concat(folder)) {
            if (out.length >= most) break
            if (path.length > 0 && path !== worn && !out.includes(path)) out.push(path)
        }
        return out
    }
    function wearWallpaper(path: string): void {
        Wallpapers.applySelectionTarget(path, Wallpapers.familyTarget(), Appearance.m3colors.darkmode, "")
    }
    // The gallery is a surface of its own: Settings steps aside for it.
    function openWallpaperGallery(): void {
        GlobalStates.wallpaperSelectorTargetMonitor = NiriService.currentOutput ?? ""
        GlobalStates.settingsOverlayOpen = false
        GlobalStates.wallpaperSelectorOpen = true
    }

    function runShow(page: var): void {
        if (!page?.show) return
        GlobalStates.settingsOverlayOpen = false
        ShellExec.ipc(String(page.show.target), String(page.show.fn))
    }
}
