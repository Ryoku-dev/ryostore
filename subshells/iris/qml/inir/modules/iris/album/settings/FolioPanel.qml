import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.settings
import inir.modules.iris.style
import inir.modules.iris.state
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.controls
import inir.modules.iris.prism.parts

// Prism's body: the sidebar and the page beside it. A page is its name, then (only where a picture decides: Home,
// Wallpaper, Colour, Type, Lock, the keyboard) the person's own thing drawn as it is now, then its groups, ruled on the page itself.
// Lays itself out from the room it is given; the window around it only places it.
Item {
    id: root
    property bool active: true
    property string flashPath: ""
    // Hosted as a window: square corners (the compositor rounds a window), the keys act on the window.
    property bool windowed: false
    visible: root.active || (!root.windowed && root.opacity > 0)
    // Under Glass the overlay lends the blurred wallpaper and where the panel lies on it.
    property Item backdrop: null
    property point screenAt: Qt.point(0, 0)
    signal closeRequested()
    // In a window: the window goes to the dock as any app's would.
    signal minimizeRequested()
    // In a window: its column takes the screen.
    signal growRequested()

    // The other host opens on the page this one stands on.
    function switchHost(): void {
        GlobalStates.settingsOverlayRequestedKey = PrismState.page
        Config.setNestedValue("iris.appearance.settingsHost", root.windowed ? "overlay" : "window")
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            if (aside.item?.arranging) aside.item.arranging = false
            else if (sidebar.peeking) { sidebar.peeking = false; PrismState.query = "" }
            else if (PrismState.query.length > 0) PrismState.query = ""
            else root.closeRequested()
            event.accepted = true
        } else if (event.key === Qt.Key_F && (event.modifiers & Qt.ControlModifier)) {
            root.focusSearch()
            event.accepted = true
        } else if (event.key === Qt.Key_Left && (event.modifiers & Qt.AltModifier)) {
            PrismState.goBack()
            event.accepted = true
        } else if (event.key === Qt.Key_Right && (event.modifiers & Qt.AltModifier)) {
            PrismState.goForward()
            event.accepted = true
        } else if (event.text.length === 1 && event.text > " " && event.text !== "\u007f" && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
            // Typing anywhere looks for it.
            root.focusSearch()
            PrismState.query += event.text
            event.accepted = true
        }
    }
    // Every change made here is iRiS Settings' own: the same history, the island under the page tells it and takes it back.
    Shortcut { sequences: ["Ctrl+Z"]; enabled: root.active && IrisOptions.canUndo; onActivated: IrisOptions.undo() }
    Shortcut { sequences: ["Ctrl+Shift+Z", "Ctrl+Y"]; enabled: root.active && IrisOptions.canRedo; onActivated: IrisOptions.redo() }

    readonly property var retained: ({ page: { pageId: "", name: "" }, sections: [] })
    readonly property var page: {
        if (root.active) root.retained.page = PrismModel.page(PrismState.page)
        return root.retained.page
    }
    readonly property string pageId: String(root.page.pageId ?? "")
    // Navigation acknowledges the new page with a short fade. Controls already occupy their final
    // coordinates, so quick navigation never puts a moving target under the pointer or keyboard.
    property real enter: 1
    NumberAnimation { id: pageIn; target: root; property: "enter"; from: 0; to: 1; duration: PrismTheme.ms(180); easing.type: Easing.OutCubic }
    // Start after layout; reduced motion keeps the first frame fully visible.
    onPageIdChanged: {
        root.turning = root.chapter.length > 0 && root.chapter === root.chapterWas
        root.chapterWas = root.chapter
        if (!root.watching || PrismState.searching) return
        pageIn.stop()
        pageReady.stop()
        root.enter = PrismTheme.motion ? 0 : 1
        if (PrismTheme.motion) pageReady.restart()
    }
    Timer {
        id: pageReady
        interval: 0
        onTriggered: {
            if (root.watching && !PrismState.searching) pageIn.restart()
            else root.enter = 1
        }
    }
    readonly property bool home: !PrismState.searching && root.pageId === "general"
    // A page iRiS draws as a view of its own (Community Hub, Keyboard shortcuts, About) scrolls its own column.
    readonly property bool hosted: !PrismState.searching && String(root.page.view ?? "").length > 0
    // What a page shows live before its groups (FolioLead): the mixer, the charge, a scene, a switch of the moment. A group
    // it stands for whole goes; every setting stays in its own group, said once.
    readonly property var lead: {
        const lead = PrismModel.leads[root.pageId]
        return lead && (lead.live || lead.scene || Array.from(lead.tiles ?? []).some(tile => tile[0].startsWith("live:"))) ? lead : null
    }
    readonly property var sections: root.active ? root.sectionsForPage() : root.retained.sections
    function sectionsForPage(): var {
        const all = PrismState.searching || root.hosted ? [] : PrismModel.sectionsOf(root.pageId)
        const shared = all.length > 0 ? PrismModel.essentialsOf(root.pageId) : []
        if (shared.length > 0) all.splice(all.findIndex(group => group.title === PrismModel.essentials[root.pageId].after) + 1, 0, ...shared)
        const gone = Array.from(root.lead?.groups ?? [])
        const next = all.filter(group => !gone.includes(group.title) && group.rows.length > 0)
        const previous = root.retained.sections
        if (next.length === previous.length && next.every((group, i) => group.title === previous[i].title
            && group.glyph === previous[i].glyph && group.lead === previous[i].lead
            && group.rows.length === previous[i].rows.length && group.rows.every((row, j) => row === previous[i].rows[j]))) return previous
        root.retained.sections = next
        return next
    }
    // The keyboard page draws the keyboard itself, live, where the compositor says which one it is.
    readonly property bool keyboardShown: root.pageId === "keyboard" && CompositorConfig.has("input", "keyboard.layout")
    // Displays draws the screen it changes, wherever the compositor names one.
    readonly property bool displayShown: root.pageId === "display" && CompositorConfig.output !== null
    readonly property bool deskShown: ["layout", "windows", "glass"].includes(root.pageId) && CompositorConfig.available && CompositorConfig.output !== null
    // What a page shows before its groups: the person's own thing, as it is now.
    // Ryoku: no lock or login picture, their editors would change nothing: Ryoku draws both screens.
    readonly property Component hero: PrismState.searching ? null
        : (({ general: homeHero, appearance: studioHero, wallpaper: wallpaperHero, colour: colourHero, typeIcons: typeHero })[root.pageId]
            ?? (root.keyboardShown ? keyboardHero : root.displayShown ? displayHero : root.deskShown ? deskHero : root.lead ? leadHero : null))
    // The section on screen, whose cover, name and pages the head shows whichever of them is open.
    readonly property string chapter: root.home || PrismState.searching ? "" : String(root.page.chapter ?? "")
    readonly property string pageName: Translation.tr(String(root.page.name ?? ""))
    readonly property var chapterPages: PrismModel.chapterPages(root.chapter)
    // A section of several pages keeps its own name over them; the words under it say which is open.
    readonly property string headName: root.chapterPages.length > 1 ? Translation.tr(PrismModel.captionOf(PrismModel.chapterById(root.chapter))) : root.pageName
    property string chapterWas: ""
    // A page of the section already open: the head stays, only what is under it comes in.
    property bool turning: false
    // What acts on the page's own thing, at the head: arrange the Control Center, send a notice, take the screen.
    readonly property var pageActions: ({
        general: [{ id: "wallpaper", text: "Wallpaper" }, { id: "nextWallpaper", text: "Next wallpaper" }],
        controlCenter: [{ id: "arrange", glyph: "dashboard_customize", text: "Arrange it" }],
        notifications: [{ id: "test", glyph: "notifications_active", text: "Send a test" }],
        capture: [{ id: "shot", glyph: "screenshot_region", text: "Screenshot" }, { id: "ocr", glyph: "document_scanner", text: "Read text" },
            { id: "record", glyph: "screen_record", text: "Record" }]
    })[root.pageId] ?? []
    // Home is the person's: their name, and the machine they sit at (never a greeting).
    readonly property string person: String(SystemInfo.displayName || SystemInfo.username || "")
    readonly property string machine: [String(SystemInfo.username ?? ""), String(SystemInfo.hostname ?? "")].filter(part => part.length > 0).join("@")
        + (["", "Unknown"].includes(String(SystemInfo.distroName ?? "")) ? "" : "  ·  " + SystemInfo.distroName)
    readonly property var fact: { const facts = PrismModel.leadOf(root.page); return facts.length > 0 ? facts[0] : null }
    // The screen tools start once Settings has left the screen, so it is never in the picture.
    Timer { id: afterClose; property var run: null; interval: 320; onTriggered: if (afterClose.run) afterClose.run() }
    function act(id: string): void {
        if (id === "wallpaper") { PrismState.go("wallpaper"); return }
        if (id === "nextWallpaper") { Wallpapers.nextWallpaper(Appearance.m3colors.darkmode, NiriService.currentOutput); return }
        if (id === "test") { Notifications.sendTestNotifications(); return }
        if (id === "shot" || id === "ocr" || id === "record") {
            root.closeRequested()
            afterClose.run = id === "shot" ? () => GlobalStates.openRegionScreenshot() : () => ShellExec.ipc("region", id)
            afterClose.restart()
            return
        }
        if (id === "lockEdit") { root.closeRequested(); IrisState.lockEdit = true; return }
        if (id === "lockNow") { root.closeRequested(); Session.lock(); return }
        if (id === "arrange") {
            root.closeRequested()
            IrisState.morphOwner = ""
            GlobalStates.controlPanelOpen = true
            IrisState.controlEdit = true
        }
    }

    // Home comes back where it was left: the place on it, and the keys.
    Connections {
        target: PrismState
        function onLeaving(next: string, back: bool): void {
            if (root.home) PrismState.homeAt = centre.contentY
            if (next === "general" && back) homeLater.restart()
        }
    }
    Timer { id: homeLater; interval: 16; onTriggered: if (root.home) centre.contentY = Math.max(0, Math.min(centre.contentHeight - centre.height, PrismState.homeAt)) }

    // The group a page last showed, or the one a request named.
    readonly property string group: {
        const chosen = String(PrismState.groupOf[root.pageId] ?? "")
        return root.sections.some(section => section.title === chosen) ? chosen : ""
    }
    // Until when a change of layout aims again at what was asked for (rows are still being built under it).
    property real aimUntil: 0
    property string aimed: ""
    // A group asked for glides to its card's top, clear of the blurred edge.
    // A group asked for by name (the page's index, a search's place): it is marked as read, glides into view and its folder
    // warms with the accent a moment, so the eye lands on it.
    function markGroup(title: string): void {
        root.held = title
        root.land(shelf.boxOf(title))
        root.showGroup(title)
        shelf.boxOf(title)?.flash()
        readLater.restart()
    }
    function showGroup(title: string): void {
        root.aimed = title
        root.aimUntil = Date.now() + 700
        const box = shelf.boxOf(title)
        if (box) root.glide(shelf.y + box.y + content.y - root.clear)
    }
    function glide(y: real): void {
        const to = Math.max(0, Math.min(centre.contentHeight - centre.height, y))
        root.heldY = to
        if (glider.running && Math.abs(glider.to - to) < 2) return
        if (!glider.running && Math.abs(centre.contentY - to) < 2) return
        glider.stop()
        glider.to = to
        glider.start()
    }
    NumberAnimation { id: glider; target: centre; property: "contentY"; duration: PrismTheme.ms(360); easing.type: Easing.OutCubic }
    readonly property Item keyed: root.Window.activeFocusItem
    onKeyedChanged: {
        root.reveal(root.keyed)
        focusLater.restart()
    }
    Timer { id: focusLater; interval: 0; onTriggered: root.holdKeys() }
    // A control that leaves with its page drops the focus on the window: the panel takes it, so Escape and typing go on.
    function holdKeys(): void {
        const at = root.Window.activeFocusItem
        if (root.active && (!at || at === root.Window.contentItem)) root.forceActiveFocus()
    }
    function reveal(item: Item): void {
        if (!item || !centre.visible || centre.moving) return
        let up = item
        while (up && up !== content) up = up.parent
        if (!up) return
        const y = item.mapToItem(content, 0, 0).y + content.y
        const pad = PrismTheme.dp(24)
        if (y - pad < centre.contentY + root.clear) root.glide(y - pad - root.clear)
        else if (y + item.height + pad > centre.contentY + centre.height) root.glide(y + item.height + pad - centre.height)
    }
    function cancelAim(): void {
        glider.stop()
        aimLater.stop()
        root.aimed = ""
        root.aimUntil = 0
    }
    Connections {
        target: Config
        function onRevisionChanged(): void { root.cancelAim() }
    }
    Connections {
        target: CompositorConfig
        function onRevisionChanged(): void { root.cancelAim() }
    }
    // The page under a group asked for is still growing (cards are placed over a few frames): aim again once it rests.
    Timer {
        id: aimLater
        interval: 50
        onTriggered: {
            if (Date.now() > root.aimUntil) return
            if (root.flashPath.length > 0) { root.placeRow(); return }
            if (root.aimed.length > 0) root.showGroup(root.aimed)
        }
    }

    // A new picture for the person (the side column's or Home's own face): the shell's picker, then the account's.
    function chooseAvatar(): void { avatarPicker.open() }
    FilePickerDialog {
        id: avatarPicker
        title: Translation.tr("Profile picture")
        nameFilters: [Translation.tr("Images") + " (*.png *.jpg *.jpeg *.webp *.bmp *.avif)"]
        onAccepted: {
            setAvatar.command = [Directories.inir, "__set-avatar", FileUtils.trimFileProtocol(String(avatarPicker.selectedFile))]
            setAvatar.running = true
        }
    }
    Process {
        id: setAvatar
        onExited: exitCode => { if (exitCode === 0) Directories.userAvatarRevision++ }
    }

    function focusSearch(): void {
        if (sidebar.compact) sidebar.peeking = true
        sidebar.search.input.forceActiveFocus()
    }
    // A place a search found: its page, and its group when it names one.
    function openPlace(place: var): void {
        PrismState.query = ""
        PrismState.go(place.page)
        if (String(place.group ?? "").length > 0) PrismState.pickGroup(place.page, place.group)
    }
    // Enter in the search: the first place, else the first row.
    function takeFirstHit(): void {
        if (PrismState.query.trim().length === 0) return
        const places = PrismModel.places(PrismState.query)
        root.keyLand = places.length === 0 || String(places[0].group ?? "").length > 0
        if (places.length > 0) { root.openPlace(places[0]); return }
        const hits = PrismModel.search(PrismState.query)
        if (hits.length > 0) root.reach(hits[0])
    }
    property bool keyLand: false
    function land(item: Item): void {
        if (!root.keyLand) return
        root.keyLand = false
        if (!item) return
        const next = item.nextItemInFocusChain(true)
        let up = next
        while (up && up !== item) up = up.parent
        if (up) next.forceActiveFocus(Qt.TabFocusReason)
    }
    // Reach a row: its page, the row scrolled into view and lit once.
    function reach(row: var): void {
        if (!row) return
        PrismState.query = ""
        PrismState.go(row.page)
        root.aimUntil = Date.now() + 700
        root.flashPath = row.path
        reachLater.restart()
    }
    function placeRow(): void {
        const item = root.findRow(content, root.flashPath)
        if (!item) return
        const y = item.mapToItem(content, 0, 0).y
        centre.contentY = Math.max(0, Math.min(centre.contentHeight - centre.height, y + content.y - centre.height * 0.35))
    }
    // The page lays out first; then the row is found where it landed.
    Timer {
        id: reachLater
        interval: 60
        onTriggered: {
            root.placeRow()
            root.land(root.findRow(content, root.flashPath))
            flashOff.restart()
        }
    }
    function findRow(item: Item, path: string): var {
        for (const child of item.children) {
            if (child.row !== undefined && child.row?.path === path && child.flash !== undefined) return child
            const found = root.findRow(child, path)
            if (found) return found
        }
        return null
    }
    Timer { id: flashOff; interval: 1400; onTriggered: root.flashPath = "" }

    Connections {
        target: PrismState
        function onPageChanged() { glider.stop(); root.aimed = ""; root.held = ""; centre.contentY = 0; IrisOptions.settle() }
        // A search reads from its top: the best hits and the places they name come first.
        function onQueryChanged() { glider.stop(); root.aimed = ""; centre.contentY = 0 }
        // A group asked for (a search place, a request "section/group") comes into sight once the page is laid out.
        function onGroupAskChanged() { groupLater.restart() }
    }
    Timer {
        id: groupLater
        interval: 40
        onTriggered: {
            if (root.flashPath.length === 0 && root.group.length > 0) root.markGroup(root.group)
            root.keyLand = false
        }
    }

    readonly property bool watching: root.active && root.visible
    onWatchingChanged: {
        PrismModel.watching = root.watching
        if (!root.watching) {
            pageIn.stop()
            pageReady.stop()
            focusLater.stop()
            root.enter = 1
            root.cancelAim()
            readLater.stop()
            groupLater.stop()
            reachLater.stop()
            flashOff.stop()
            root.flashPath = ""
            root.keyLand = false
        }
    }
    Component.onCompleted: PrismModel.watching = root.watching
    Component.onDestruction: PrismModel.watching = false

    // Narrow room keeps the sidebar to a column of chapter marks; the whole map opens over the page from it.
    readonly property bool sideCompact: root.width < PrismTheme.room(840)
    readonly property real sideWidth: root.sideCompact ? sidebar.thinWidth : sidebar.fullWidth
    // Keep the resting measure. Expanding either host gives the page itself more room, up to a readable line length.
    readonly property real measure: Math.min(centre.width - 2 * PrismTheme.dp(32),
        Math.max(PrismTheme.dp(940), Math.min(Math.round(centre.width * 0.8), PrismTheme.dp(1160))))

    // The right column (FolioAside): open where the page keeps a comfortable measure beside it; the person may open or
    // close it (iris.appearance.settingsRail: auto | open | closed). A page iRiS draws itself takes the whole room.
    readonly property string asideMode: String(Config.options?.iris?.appearance?.settingsRail ?? "auto")
    readonly property real asideBase: PrismTheme.dp(300)
    readonly property real asideRoom: root.width - root.sideWidth - root.asideBase
    readonly property bool asideFits: !root.hosted && root.asideRoom >= PrismTheme.dp(620)
    readonly property bool asideAuto: root.asideRoom >= PrismTheme.dp(1180)
    readonly property bool asideOpen: root.asideFits && (root.asideMode === "open" || root.asideMode !== "closed" && root.asideAuto)
    readonly property real asideWidth: root.asideOpen ? root.asideBase : 0
    function toggleAside(): void {
        const next = !root.asideOpen
        Config.setNestedValue("iris.appearance.settingsRail", next === root.asideAuto ? "auto" : next ? "open" : "closed")
    }

    // The open page's parts for its index, and those on screen now (a line of cards holds one or two).
    readonly property var subsections: root.home || PrismState.searching || root.hosted ? [] : root.sections.map(section => String(section.title))
    property var reading: []
    // The page's index (FolioIndex): a part per group, or per band where the page's groups are gathered in bands.
    readonly property var parts: {
        if (root.subsections.length < 3) return []
        // Bands stand for their groups only on a page too long to name them all, and only where they cover it whole.
        const banded = root.subsections.length > 14 && root.subsections.every(title => shelf.bandOf(title) !== null)
        if (!banded) return root.subsections.map(title => ({ title: title, groups: [title] }))
        return shelf.bands.map(band => ({ title: band.title, groups: root.subsections.filter(title => shelf.bandOf(title) === band) }))
            .filter(part => part.groups.length > 0)
    }
    readonly property bool indexed: root.parts.length > 1 && shelf.visible
    // At rest the page starts on its own first group; the index comes to its top once the groups pass under it.
    readonly property bool indexDue: root.indexed && centre.contentY > content.y + shelf.y - index.rest
    // What stands over the page's top once it scrolls: a part asked for stops under it.
    readonly property real clear: root.indexed ? index.rest + index.height + PrismTheme.dp(6) : centreEdge.reach + PrismTheme.dp(8)
    // A group pressed in the index is the one read while the page rests where it glided to; a scroll away lets the
    // page say again what is on screen (a short card used to hand the mark to its neighbour under the reading line).
    property string held: ""
    property real heldY: -1
    function readNow(): void {
        if (!root.watching) return
        if (root.subsections.length < 2 || !shelf.visible) { if (root.reading.length > 0) root.reading = []; return }
        if (root.held.length > 0) {
            if (glider.running || Math.abs(centre.contentY - root.heldY) < PrismTheme.dp(24)) {
                if (root.reading.join("|") !== root.held) root.reading = [root.held]
                return
            }
            root.held = ""
        }
        const top = centre.contentY + centre.height * 0.32
        const atEnd = centre.contentY >= centre.contentHeight - centre.height - 2
        let best = null
        let last = null
        for (const title of root.subsections) {
            const box = shelf.boxOf(title)
            if (!box || box === last) continue
            last = box
            if (best === null || content.y + shelf.y + box.y <= top) best = box
        }
        if (atEnd && last) best = last
        const next = best ? Array.from(best.titles ?? []).map(String) : []
        if (next.join("|") !== root.reading.join("|")) root.reading = next
    }
    Timer { id: readLater; interval: 60; onTriggered: root.readNow() }
    onSubsectionsChanged: readLater.restart()

    // The panel wears the shell's glass (his 11-20: "tiene que respetar la shell"): under Glass the wallpaper, blurred,
    // where the panel lies on it, cut by the body's own round (a fill: a clip is square); under Blur nothing, the
    // compositor blurs behind. Over either, the body is the canvas at the veil's share.
    Loader {
        anchors.fill: parent
        active: PrismTheme.glassWallpaper && !PrismTheme.liquid && root.backdrop !== null
        sourceComponent: Item {
            id: glass
            // The cut fills only once the picture's layer stands (a fill that is no texture yet warns, draws nothing).
            property bool built: false
            Component.onCompleted: glass.built = true
            // The screen's blurred wallpaper, moved so the panel's part of it lies under the panel: a texture of the
            // panel's own size, redrawn only when the picture changes.
            Item {
                id: picture
                width: glass.width
                height: glass.height
                visible: false
                clip: true
                layer.enabled: true
                ShaderEffect {
                    x: -root.screenAt.x
                    y: -root.screenAt.y
                    width: root.backdrop?.width ?? 0
                    height: root.backdrop?.height ?? 0
                    property variant source: root.backdrop
                }
            }
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillItem: glass.built ? picture : null
                    strokeColor: "transparent"
                    strokeWidth: -1
                    PathRectangle { width: glass.width; height: glass.height; radius: body.radius }
                }
            }
        }
    }
    Loader {
        anchors.fill: parent
        active: PrismTheme.liquid && root.backdrop !== null
        sourceComponent: LiquidGlass {
            radius: body.radius
            backdrop: root.backdrop
            // The shell's copy is blurred already.
            blur: 0
            screenX: root.screenAt.x
            screenY: root.screenAt.y
            screenWidth: root.backdrop?.width ?? 1
            screenHeight: root.backdrop?.height ?? 1
            light: PrismTheme.light
            tint: PrismTheme.canvas
            tintOpacity: PrismTheme.veil
        }
    }
    Rectangle {
        id: body
        anchors.fill: parent
        radius: root.windowed ? 0 : PrismTheme.corner
        // Until wallpaper glass has a texture there is no blur to separate text from the desktop.
        color: PrismTheme.liquid && root.backdrop !== null ? "transparent"
            : PrismTheme.glassBlur || (PrismTheme.glassWallpaper && root.backdrop !== null)
                ? ColorUtils.applyAlpha(PrismTheme.canvas, PrismTheme.veil) : PrismTheme.canvas
        clip: true

        // The page's cover: the picture the colours come from, across the whole panel and melting into it. It stays where
        // it is and leaves as the page scrolls.
        ClippingRectangle {
            id: cover
            readonly property real scrolled: Number((hostedLoader.item ?? centre)?.contentY ?? 0)
            readonly property bool wide: root.home
            width: parent.width
            height: Math.min(parent.height, PrismTheme.dp(cover.wide ? 420 : 250))
            Behavior on height { NumberAnimation { duration: PrismTheme.ms(360); easing.type: Easing.OutCubic } }
            color: "transparent"
            topLeftRadius: body.radius
            topRightRadius: body.radius
            visible: opacity > 0
            opacity: PrismState.searching ? 0 : 1 - Math.max(0, Math.min(1, cover.scrolled / PrismTheme.dp(18)))
            IrisMelt {
                width: parent.width
                height: PrismTheme.dp(420)
                y: 0
                art: root.active ? IrisTone.art : ""
                open: PrismTheme.glass
                far: PrismTheme.glass ? (root.asideBase + PrismTheme.dp(120)) / Math.max(1, width) * aside.opacity : 0
                from: 0
                to: Math.min(0.96, cover.height / height * 0.94)
                least: PrismTheme.dp(cover.wide ? 2 : 26)
                most: PrismTheme.dp(64)
                mute: IrisTone.light ? 0.2 : 0.28 // iris-literal: Edit Mode's own cover
                wash: cover.wide ? (IrisTone.light ? 0.3 : 0.12) : IrisTone.light ? 0.7 : 0.54 // iris-literal: a page's cover is its air, Home's is the picture
                Behavior on wash { NumberAnimation { duration: PrismTheme.ms(360); easing.type: Easing.OutCubic } }
                side: 0.24
                keep: Image.AlignTop
            }
            // The side column reads on the page itself: the picture is gone before it.
            Rectangle {
                x: parent.width - root.asideBase - PrismTheme.dp(120)
                width: parent.width - x
                height: parent.height
                opacity: aside.opacity
                visible: opacity > 0 && !PrismTheme.glass
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Qt.alpha(PrismTheme.canvas, 0) }
                    GradientStop { position: 0.36; color: Qt.alpha(PrismTheme.canvas, 0.9) }
                    GradientStop { position: 0.5; color: PrismTheme.canvas }
                }
            }
        }

        // The room the sidebar keeps beside the page; opened over the page, the sidebar is wider than its room.
        Item {
            id: sideRoom
            width: root.sideWidth
            height: parent.height
        }
        // A press beside the map opened over the page closes it.
        MouseArea {
            anchors.fill: parent
            z: 1
            visible: sidebar.peeking
            onClicked: sidebar.peeking = false
        }
        FolioSidebar {
            id: sidebar
            z: 2
            compact: root.sideCompact
            width: sidebar.peeking ? sidebar.fullWidth : root.sideWidth
            height: parent.height
            corner: body.radius
            onReach: row => root.reach(row)
            onSearchEntered: root.takeFirstHit()
        }

        Loader {
            id: aside
            x: body.width - root.asideBase
            width: root.asideBase
            height: parent.height
            visible: opacity > 0
            opacity: root.asideOpen ? 1 : 0
            active: root.asideOpen || opacity > 0
            Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(200); easing.type: Easing.OutCubic } }
            transform: Translate { x: Math.round((1 - aside.opacity) * PrismTheme.dp(18)) }
            sourceComponent: FolioAside {
                active: root.active && root.asideOpen
                pageId: root.pageId
                everywhere: root.home || PrismState.searching
                onReach: row => root.reach(row)
                onPictureAsked: root.chooseAvatar()
            }
        }

        Flickable {
            id: centre
            visible: !root.hosted
            anchors.left: sideRoom.right
            anchors.right: parent.right
            anchors.rightMargin: root.asideWidth
            height: parent.height
            contentHeight: content.y + content.implicitHeight + PrismTheme.dp(96)
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            onMovingChanged: {
                if (centre.moving) root.cancelAim()
                else if (root.watching) readLater.restart()
            }
            onContentHeightChanged: {
                if (Date.now() < root.aimUntil) aimLater.restart()
                else if (!glider.running && centre.contentHeight > 0) {
                    const maxScroll = Math.max(0, centre.contentHeight - centre.height)
                    if (centre.contentY > maxScroll) centre.contentY = maxScroll
                }
                readLater.restart()
            }
            onContentYChanged: if (root.watching && root.subsections.length > 1) readLater.restart()
            // Over glass the rows fade out through a mask, as the sidebar's do: a band of the fill would stand darker
            // than the glass, and rows cut square at the edge read as a fault (his 11-21).
            layer.enabled: visible && PrismTheme.glass && centreEdge.active
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: centreEdge.mask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
            }

            Column {
                id: content
                x: Math.round((centre.width - width) / 2)
                y: PrismTheme.dp(18)
                width: root.measure
                spacing: 0

                FolioPageHead {
                    id: pageHead
                    width: content.width
                    opacity: root.turning ? 1 : root.enter
                    plain: root.hosted || PrismState.searching
                    person: root.home
                    eyebrow: root.home ? root.machine : ""
                    pages: root.chapterPages
                    page: root.pageId
                    onPageAsked: page => PrismState.go(page)
                    // Battery's lead says the charge itself: the head does not say it again.
                    fact: root.home || root.pageId === "battery" ? null : root.fact
                    title: PrismState.searching ? "“" + PrismState.asked.trim() + "”"
                        : root.home ? (root.person.length > 0 ? root.person : Translation.tr("Home")) : root.headName
                    line: PrismState.searching ? Translation.tr("Pages and settings that match")
                        : Translation.tr(String(root.page.subtitle ?? ""))
                    actions: PrismState.searching ? [] : root.pageActions
                    onAction: id => root.act(id)
                    onPictureAsked: root.chooseAvatar()
                }
                Item { width: 1; height: PrismTheme.dp(18) }
                Loader {
                    id: heroBox
                    active: root.hero !== null
                    visible: active
                    width: content.width
                    opacity: root.enter
                    sourceComponent: root.hero
                }
                Item { visible: heroBox.active && shelf.visible; width: 1; height: PrismTheme.dp(14) }
                FolioShelf {
                    id: shelf
                    visible: !PrismState.searching && shelf.groups.length > 0
                    opacity: root.enter
                    width: content.width
                    page: root.pageId
                    led: heroBox.active
                    groups: root.sections
                    flashPath: root.flashPath
                }
                // The page's way back to iNiR's, whole, where the page ends.
                Item {
                    id: pageFoot
                    visible: shelf.visible && restorable
                    readonly property bool restorable: {
                        if (root.active) root.retained.restorable = PrismModel.restorableOf(root.pageId) > 0
                        return root.retained.restorable ?? false
                    }
                    width: content.width
                    height: PrismTheme.dp(34) + restore.height
                    PrismPill {
                        id: restore
                        x: content.width >= PrismTheme.dp(680) ? PrismTheme.groupMargin : 0
                        y: PrismTheme.dp(34)
                        tone: "bare"
                        text: Translation.tr("Restore defaults")
                        onClicked: PrismModel.restore(root.pageId)
                    }
                }

                Loader {
                    active: PrismState.searching
                    visible: active
                    width: content.width
                    sourceComponent: FolioFound {
                        width: content.width
                        asked: PrismState.asked
                        onOpen: place => root.openPlace(place)
                        onReach: row => root.reach(row)
                        onCleared: {
                            PrismState.query = ""
                            Qt.callLater(root.focusSearch)
                        }
                    }
                }
            }
        }

        // Hosted views own their Flickable. Give them the same heading as a first row, so it
        // scrolls away with their content and the full viewport is available to the catalogue.
        Loader {
            id: hostedLoader
            active: root.hosted
            visible: active
            opacity: root.enter
            anchors.fill: centre
            source: root.hosted ? root.page.view : ""
            onLoaded: {
                item.pageHeading = hostedHeading
                item.measure = Qt.binding(() => root.measure)
                if (item.markDelegate !== undefined) item.markDelegate = hostedMark
                if (item.plainMarks !== undefined) item.plainMarks = true
                if (item.bare !== undefined) item.bare = true
            }
            layer.enabled: visible && PrismTheme.glass && centreEdge.active
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: centreEdge.mask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
            }
        }
        Component {
            id: hostedHeading
            FolioPageHead {
                id: hostedHead
                pages: root.chapterPages
                page: root.pageId
                onPageAsked: page => PrismState.go(page)
                eyebrow: root.pageId === "system" ? Translation.tr("Made by people who use Shima") : ""
                title: root.headName
                line: Translation.tr(String(root.page.subtitle ?? ""))
            }
        }
        Component {
            id: hostedMark
            PrismGlyph {
                text: parent ? String(parent.glyph ?? "") : ""
                iconSize: PrismTheme.dp(18)
                color: PrismTheme.ink2
            }
        }

        // Rows leaving the top fade into the page, and so does the foot while rows wait past it: into the fill over a
        // solid body, through the page's mask over glass (a band drawn again would darken the glass).
        IrisScrollEdge {
            id: centreEdge
            flick: hostedLoader.item ?? centre
            anchors.fill: centre
            reach: Math.max(PrismTheme.dp(36), 2 * bottomRightRadius)
            // Rows that run under the window's keys are gone before they reach them.
            headInset: index.stuck ? index.y + index.height : root.asideOpen ? 0 : chrome.y + chrome.height
            headReach: Math.max(2 * topRightRadius, headInset + PrismTheme.dp(36))
            veil: PrismTheme.glass ? "transparent" : PrismTheme.canvas
            // The veil alone: a blurred band read the page into a texture on every scrolled frame (11-11).
            blurs: false
            topRightRadius: root.asideOpen ? 0 : body.radius
            bottomRightRadius: root.asideOpen ? 0 : body.radius
        }

        // The index stands at the page's top once it scrolls, on one line with the window's keys.
        FolioIndex {
            id: index
            readonly property real rest: PrismTheme.dp(13)
            readonly property bool stuck: root.indexDue
            // Under the map opened over the page from the narrow column.
            z: 1
            enabled: !sidebar.peeking && index.stuck
            visible: !root.hosted && index.opacity > 0
            opacity: index.stuck ? root.enter : 0
            Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
            // Its names start on the page's edge and clear the way back and the window's keys, on the same line.
            readonly property real side: Math.max(content.x - PrismTheme.dp(12), PrismTheme.dp(50))
            readonly property real farSide: root.asideOpen ? content.x - PrismTheme.dp(12) : centre.x + centre.width - chrome.x + PrismTheme.dp(12)
            x: centre.x + index.side
            y: index.rest
            width: centre.width - index.side - index.farSide
            parts: root.indexed ? root.parts : []
            reading: root.reading
            onPicked: group => root.markGroup(group)
        }

        // The way back, where a reader looks for it: the page before, or Home.
        PrismRound {
            visible: !root.home && !PrismState.searching
            ghost: true
            x: centre.x + PrismTheme.dp(14)
            y: PrismTheme.dp(14)
            z: 5
            glyph: "chevron_left"
            glyphSize: PrismTheme.dp(24)
            Accessible.name: Translation.tr("Back")
            onClicked: PrismState.canBack ? PrismState.goBack() : PrismState.go("general")
        }

        // The heading and the scroll fade leave the keys on the canvas in every scheme.
        Row {
            id: chrome
            anchors.right: parent.right
            anchors.rightMargin: PrismTheme.dp(14)
            y: PrismTheme.dp(14)
            z: 5
            spacing: PrismTheme.dp(2)
            PrismRound {
                visible: root.asideFits
                ghost: true
                glyph: root.asideOpen ? "right_panel_close" : "right_panel_open"
                glyphSize: PrismTheme.dp(17)
                Accessible.role: Accessible.Button
                Accessible.name: root.asideOpen ? Translation.tr("Hide the side column") : Translation.tr("Show the side column")
                onClicked: root.toggleAside()
            }
            PrismRound {
                ghost: true
                glyph: root.windowed ? "picture_in_picture_center" : "open_in_new"
                glyphSize: PrismTheme.dp(17)
                Accessible.role: Accessible.Button
                Accessible.name: root.windowed ? Translation.tr("Over the desktop") : Translation.tr("As a window")
                onClicked: root.switchHost()
            }
            PrismRound {
                visible: root.windowed
                ghost: true
                glyph: "remove"
                glyphSize: PrismTheme.dp(17)
                Accessible.role: Accessible.Button
                Accessible.name: Translation.tr("Minimize")
                onClicked: root.minimizeRequested()
            }
            PrismRound {
                ghost: true
                glyph: root.windowed || !PrismState.wide ? "open_in_full" : "close_fullscreen"
                glyphSize: PrismTheme.dp(16)
                Accessible.role: Accessible.Button
                Accessible.name: Translation.tr("Use the whole screen")
                onClicked: root.windowed ? root.growRequested() : (PrismState.wide = !PrismState.wide)
            }
            PrismRound {
                ghost: true
                glyph: "close"
                glyphSize: PrismTheme.dp(18)
                Accessible.role: Accessible.Button
                Accessible.name: Translation.tr("Close")
                onClicked: root.closeRequested()
            }
        }

        IrisSettingsIsland {
            d: IrisStyle.settingsDensity
            room: centre.width
            allowed: root.active && !IrisOptions.homeEditing
            x: Math.round(centre.x + (centre.width - width) / 2)
            y: Math.round(body.height - height - PrismTheme.dp(22))
            z: 20
        }
    }

    Component {
        id: homeHero
        FolioHomeHero { onReach: row => root.reach(row) }
    }
    Component { id: studioHero; PrismStudio { active: root.active; onCloseAsked: root.closeRequested() } }
    Component { id: wallpaperHero; PrismWallpaperHero {} }
    Component { id: colourHero; PrismColourHero { onPickGroup: title => root.showGroup(title) } }
    Component { id: typeHero; PrismTypeHero { onPickGroup: title => root.showGroup(title) } }
    Component { id: leadHero; FolioLead { page: root.pageId } }
    Component { id: lockHero; PrismLockHero { onAction: id => root.act(id); onPickGroup: title => root.showGroup(title) } }
    Component { id: loginHero; PrismLoginHero {} }
    // Displays: the screen itself, live, then the page's own switches.
    Component {
        id: displayHero
        Column {
            spacing: PrismTheme.dp(14)
            PrismDisplayHero { width: parent.width }
            FolioLead { width: parent.width; page: root.pageId }
        }
    }
    // Layout, Windows and Glass: the windows themselves, live, then the page's own switches where it has them.
    Component {
        id: deskHero
        Column {
            spacing: PrismTheme.dp(14)
            PrismDeskHero { width: parent.width; page: root.pageId }
            FolioLead { width: parent.width; page: root.pageId; visible: root.lead !== null }
        }
    }
    // Keyboard: the keyboard itself, live; Super, Ctrl, Alt or Shift held shows what each key does.
    Component {
        id: keyboardHero
        // The keys stand on the page, nothing boxed round them.
        Item {
            implicitHeight: map.implicitHeight
            IrisKeyboardMap {
                id: map
                width: parent.width
                bare: true
            }
        }
    }
}
