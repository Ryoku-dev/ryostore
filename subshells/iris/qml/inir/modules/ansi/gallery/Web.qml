pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Window
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ansi.style

// The catalogs of the web: a wall of pictures under the same line, and beside it the marked one with its size, its
// colours and its tags, each a way to more like it. Only what anyone can have on screen shows (Wallhaven.safeImages).
Item {
    id: root
    property var shelf: null
    property bool open: false
    property int foot: 0
    property string hints: ""
    property int drawer: 0
    property string words: ""       // what is on the line
    readonly property int spare: pane.height
    readonly property url backdrop: ""
    readonly property bool noisy: false
    readonly property var blurs: [pane.region]
    signal pressed(string words)
    signal wrote(string text)       // words for the line

    property string provider: Wallhaven.pickedProviderIds[0] ?? "wallhaven"
    readonly property var sources: Array.from(Wallhaven.pickedProviderIds).concat(Wallhaven.pickedProviderIds.includes(root.provider) ? [] : [root.provider])
    readonly property bool moving: Wallhaven.isLive(root.provider)
    readonly property bool haven: root.provider === "wallhaven"
    readonly property var answers: Array.from(Wallhaven.responses ?? []).filter(answer => answer && answer.provider === root.provider)
    readonly property var images: Wallhaven.safeImages(root.provider, false)
    readonly property int page: root.answers.reduce((most, answer) => Math.max(most, Number(answer.page) || 1), 0)
    readonly property int lastPage: root.answers.reduce((most, answer) => Math.max(most, Number(answer.lastPage) || 0), 0)
    readonly property bool spent: root.lastPage > 0 && root.page >= root.lastPage || root.answers.some(answer => Number(answer.page) > 1 && (answer.images ?? []).length === 0)
    readonly property bool searching: Wallhaven.runningRequests > 0 || Wallhaven.pendingSearch !== null || delay.running
    readonly property string told: { const said = root.answers.filter(answer => answer.message); return said.length > 0 ? String(said[said.length - 1].message) : "" }
    readonly property var here: root.images[grid.currentIndex] ?? null
    readonly property var entry: root.here ? root.entryOf(root.here) : null
    readonly property string busy: root.shelf?.waiting ?? ""
    function entryOf(image: var): var {
        return { key: root.provider + ":" + String(image.id ?? ""), web: true, provider: root.provider, id: String(image.id ?? ""), title: String(image.title ?? ""), slug: String(image.slug ?? ""),
            preview: String(image.sample_url ?? image.preview_url ?? ""), file: String(image.file_url ?? ""), file4k: String(image.file_url_4k ?? ""), motion: String(image.motion_url ?? ""), page: String(image.page_url ?? image.source ?? ""),
            width: Number(image.width ?? 0), height: Number(image.height ?? 0), video: image.is_video === true, ext: String(image.file_ext ?? image.file_type ?? "").replace(/^image\//, "") }
    }

    // ── What to look for ────────────────────────────────────────────────
    // With nothing written, one of these; the first is what the catalog has on top.
    readonly property var ideas: root.provider === "desktophut" && Wallhaven.subjects ? Wallhaven.subjects(root.provider).map(one => [one.label, one.tags[0]])
        : root.moving ? [["Top"], ["Anime", "tag:anime"], ["Pixel art", "tag:pixel"], ["Cyberpunk", "tag:cyberpunk"], ["Rain", "tag:rain"], ["Night", "tag:night"], ["Sakura", "tag:sakura"], ["Lofi", "tag:lofi"]]
        : root.haven ? [["Top"], ["Anime", "", "010"], ["Landscape", "landscape"], ["Ricing", "linux"], ["Pixel art", "pixel art"], ["Cyberpunk", "cyberpunk"], ["Minimal", "minimal"], ["Dark", "dark"], ["Nature", "nature", "100"], ["Outer space", "space", "100"], ["Abstract", "abstract"]]
        : [["Top"], ["Landscape", "landscape"], ["Sky", "sky"], ["City", "city"], ["Night", "night"]]
    property int idea: 0
    property string colour: ""      // one of the marked picture's, asked for by itself
    readonly property var orders: root.haven ? [["top", "Top"], ["hot", "Trending"], ["newest", "Newest"], ["favorites", "Most liked"], ["random", "Random"]]
        : root.moving || root.provider === "commons" ? [] : [["top", "Top"], ["newest", "Newest"], ["random", "Random"]]
    readonly property string order: Tui.oneOf(Config.options?.ansi?.wallpapers?.webOrder ?? "top", root.orders.map(one => one[0]).concat(["top"]))
    readonly property string sorting: ({ top: "toplist:1M", hot: "hot", favorites: "favorites", random: "random" })[root.order] ?? "date_added"

    function search(page: int, fresh: bool): void {
        if (!Network.online) return
        const words = root.words.trim(), idea = root.ideas[root.idea] ?? root.ideas[0]
        const asked = words.length > 0 ? words : root.colour.length > 0 ? "" : idea[1] ?? ""
        const tags = asked.length === 0 ? [] : root.moving || words.length === 0 ? [asked] : asked.split(/\s+/)
        const wide = root.Window.window?.screen?.width ?? 1920, tall = root.Window.window?.screen?.height ?? 1080
        const fit = root.moving ? { mode: "any" } : { mode: "auto", width: wide, height: tall, ratioCode: "", aspect: wide / Math.max(1, tall) }
        if (root.colour.length > 0) fit.colors = root.colour
        if (fresh) { Wallhaven.beginSearch(); grid.currentIndex = 0; grid.positionViewAtBeginning() }
        Wallhaven.makeRequest(root.haven ? tags.concat(Wallhaven.wallhavenExclusions) : tags, false, root.moving ? 36 : Config.options?.wallhaven?.limit ?? 24, page,
            words.length === 0 && root.colour.length === 0 ? idea[2] ?? "111" : "111", undefined, root.provider, fit, root.moving ? undefined : root.sorting)
    }
    function again(): void { delay.stop(); root.search(1, true) }
    function more(): void { if (!root.searching && root.page > 0 && !root.spent) root.search(root.page + 1, false) }
    function turn(by: int): void { root.source(root.sources[(root.sources.indexOf(root.provider) + by + root.sources.length) % root.sources.length]) }
    function source(id: string): void { if (id === root.provider) return; root.idea = 0; root.colour = ""; root.provider = id; root.again() }
    function pick(at: int): void { root.colour = ""; root.idea = (at + root.ideas.length) % root.ideas.length; if (root.words.length > 0) root.wrote(""); else root.again() }
    function sort(id: string): void { Config.setNestedValue("ansi.wallpapers.webOrder", id); Qt.callLater(root.again) }
    function tint(hex: string): void { root.colour = hex.replace("#", "").toLowerCase(); if (root.words.length > 0) root.wrote(""); else root.again() }
    // Words still being written are searched; what was found is worn.
    function wear(stays: bool): void { if (delay.running) root.again(); else root.shelf.bring(root.entry, stays) }
    function heart(): void { if (root.entry) Wallpapers.toggleFavorite(root.entry) }
    // A wall that is not full yet asks for the next page by itself.
    Connections {
        target: Wallhaven
        function onResponseFinished(): void { if (root.images.length < grid.across * (grid.down + 1) && root.page < 6) Qt.callLater(root.more) }
    }
    onWordsChanged: { if (root.words.length > 0) root.colour = ""; delay.restart() }
    Timer { id: delay; interval: 450; onTriggered: root.search(1, true) }
    // Whoever opened it may say which catalog and what words first.
    Component.onCompleted: Qt.callLater(root.again)
    Component.onDestruction: Wallhaven.clearResponses()

    function key(event: var): bool {
        const ctrl = event.modifiers & Qt.ControlModifier
        if (event.key === Qt.Key_Backtab || event.key === Qt.Key_Tab) { root.pick(root.idea + (event.key === Qt.Key_Backtab || event.modifiers & Qt.ShiftModifier ? -1 : 1)); return true }
        if (ctrl && (event.key === Qt.Key_Left || event.key === Qt.Key_Right)) { root.turn(event.key === Qt.Key_Left ? -1 : 1); return true }
        if (ctrl && event.key === Qt.Key_O && root.orders.length > 0) { root.sort(root.orders[(root.orders.findIndex(one => one[0] === root.order) + 1) % root.orders.length][0]); return true }
        const step = { [Qt.Key_Left]: -1, [Qt.Key_Right]: 1, [Qt.Key_Up]: -grid.across, [Qt.Key_Down]: grid.across, [Qt.Key_PageUp]: -grid.across * grid.down, [Qt.Key_PageDown]: grid.across * grid.down }[event.key]
        if (step !== undefined) { grid.currentIndex = Tui.clamp(grid.currentIndex + step, 0, Math.max(0, grid.count - 1)); return true }
        if (event.key === Qt.Key_Home) { grid.currentIndex = 0; return true }
        if (event.key === Qt.Key_End) { grid.currentIndex = Math.max(0, grid.count - 1); return true }
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { root.wear((event.modifiers & Qt.ShiftModifier) !== 0); return true }
        return false
    }

    TReveal {
        id: pane
        open: root.open
        x: Tui.cw
        width: Tui.snapW(root.width) - Tui.cw * 2
        height: Tui.snapH(root.height - root.foot)
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onWheel: wheel => {} }
        TFrame {
            id: frame
            anchors.fill: parent
            ground: true
            focused: true
            title: Wallhaven.providerName(root.provider)
            raw: true
            status: root.searching ? "…" : root.images.length > 0 ? String(root.images.length) : ""
            pressable: true
            footer: root.hints
            onHinted: words => root.pressed(words)
            readonly property int side: Math.round(Tui.clamp(frame.cols * 0.36, 34, 84))

            TSegmented {
                id: catalogs
                visible: root.sources.length > 1
                width: implicitWidth
                focusable: false
                raw: true
                accessibleName: Translation.tr("Source")
                options: root.sources.map(id => ({ value: id, label: Wallhaven.providerName(id) }))
                current: root.provider
                onPicked: id => root.source(id)
            }
            TSegmented {
                x: grid.width - width
                visible: root.orders.length > 0 && catalogs.width + width + Tui.cw * 2 <= grid.width
                width: implicitWidth
                focusable: false
                accessibleName: Translation.tr("Order")
                options: root.orders.map(one => ({ value: one[0], label: Translation.tr(one[1]) }))
                current: root.order
                onPicked: id => root.sort(id)
            }
            TSegmented {
                id: kinds
                y: Tui.ch
                width: grid.width
                wraps: true
                focusable: false
                accessibleName: Translation.tr("Ideas")
                options: root.ideas.map((one, at) => ({ value: at, label: Translation.tr(one[0]) }))
                current: root.words.trim().length > 0 || root.colour.length > 0 ? -1 : root.idea
                onPicked: at => root.pick(at)
            }

            GridView {
                id: grid
                // As many across as leave each one wide enough to judge.
                readonly property int cols: frame.cols - frame.side - 2
                readonly property int across: Math.max(2, Math.floor(grid.cols / 28))
                readonly property int cellCols: Math.floor(grid.cols / grid.across)
                readonly property int down: Math.max(1, Math.floor(height / cellHeight))
                y: kinds.y + kinds.height + Tui.ch
                width: grid.cols * Tui.cw
                height: Math.max(1, Math.floor((frame.body.height - y) / cellHeight)) * cellHeight
                cellWidth: grid.cellCols * Tui.cw
                cellHeight: Math.max(3, Math.round((grid.cellCols - 2) * Tui.cw * 9 / 16 / Tui.ch)) * Tui.ch + Tui.ch
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                keyNavigationEnabled: false
                highlightFollowsCurrentItem: false
                cacheBuffer: cellHeight * 2
                model: ScriptModel { values: root.images; objectProp: "id" }
                onCurrentIndexChanged: { grid.positionViewAtIndex(grid.currentIndex, GridView.Contain); if (grid.count > 0 && grid.currentIndex >= grid.count - grid.across * 2) root.more() }
                onAtYEndChanged: if (grid.atYEnd && grid.count > 0) root.more()
                delegate: THand {
                    id: cell
                    required property var modelData
                    required property int index
                    readonly property bool on: grid.currentIndex === cell.index
                    readonly property string key: root.provider + ":" + String(cell.modelData.id ?? "")
                    readonly property bool landed: thumb.ready
                    width: grid.cellWidth
                    height: grid.cellHeight
                    Accessible.role: Accessible.Button
                    Accessible.name: String(cell.modelData.title || cell.modelData.slug || cell.modelData.id || "")
                    // One press marks it and shows it large; a second one, or two together, wears it.
                    onClicked: { if (cell.on) root.shelf.bring(root.entry, false); else grid.currentIndex = cell.index }
                    CatalogImageSource { id: small; remote: String(cell.modelData.preview_url ?? cell.modelData.sample_url ?? ""); status: thumb.failed ? Image.Error : Image.Null }
                    Rectangle { anchors.fill: thumb; anchors.margins: -3; visible: cell.on; color: Tui.accent }
                    Rectangle { anchors.fill: thumb; color: Tui.track }
                    // Written in cells while it lands, and then as it is: here one has to see what one takes.
                    TPicture {
                        id: thumb
                        x: Tui.cw
                        y: Math.round(Tui.ch / 2)
                        width: parent.width - Tui.cw * 2
                        height: parent.height - Tui.ch
                        source: small.resolved
                        most: 480
                        answers: false
                        clear: thumb.ready
                    }
                    Rectangle { x: thumb.x; y: thumb.y; width: Tui.cw * 3; height: Tui.ch; visible: Wallpapers.isFavorite(cell.key); color: Tui.bg; TText { x: Tui.cw; say: "♥"; color: Tui.red } }
                    TText { x: thumb.x + thumb.width - Tui.cw * 3; y: thumb.y; visible: cell.modelData.is_video === true; say: "|>"; color: Tui.accent; font.bold: true }
                    TGauge { visible: root.busy === cell.key; x: thumb.x; y: thumb.y + thumb.height - Tui.ch; width: Tui.snapW(thumb.width); value: Math.max(0.04, Wallhaven.fetchProgress) }
                }
            }
            TEmpty {
                x: 0
                y: grid.y + Tui.snapH((grid.height - height) / 2)
                cols: grid.cols
                visible: root.images.length === 0
                say: !Network.online ? Translation.tr("No connection") : root.searching ? Translation.tr("Searching…") : root.told.length > 0 ? root.told : Translation.tr("Nothing like that")
            }

            // ── The marked one ──────────────────────────────────────────
            Item {
                id: marked
                x: (frame.cols - frame.side) * Tui.cw
                width: frame.side * Tui.cw
                height: frame.body.height
                visible: root.here !== null
                readonly property int tall: Math.min(Math.round(width * 9 / 16 / Tui.ch), Tui.rows(height) - 12)
                CatalogImageSource { id: large; remote: rested.image ? String(rested.image.sample_url ?? rested.image.preview_url ?? "") : ""; status: shot.failed ? Image.Error : Image.Null }
                Timer { id: rested; property var image: null; interval: 120; onTriggered: { rested.image = root.here; settled.steady = false; settled.restart(); details.restart() } }
                Timer { id: settled; property bool steady: false; interval: 380; onTriggered: steady = true }
                // Its own page says its tags; asked for once the hand rests.
                Timer { id: details; interval: 500; onTriggered: if (root.haven && root.here) Wallhaven.ensureWallpaperTags(String(root.here.id)) }
                Connections { target: root; function onHereChanged(): void { rested.restart() } }
                Rectangle { anchors.fill: shot; color: Tui.track }
                TPicture { id: shot; width: parent.width; height: marked.tall * Tui.ch; source: large.resolved; answers: false; clear: settled.steady }
                Column {
                    y: (marked.tall + 1) * Tui.ch
                    width: parent.width
                    TText { width: parent.width; say: String(root.here?.title || root.here?.slug || root.here?.id || ""); font.bold: true }
                    TText {
                        width: parent.width
                        color: Tui.soft
                        say: [root.here?.width > 0 ? root.here.width + "x" + root.here.height : "", root.entry?.ext ?? "", root.here?.favorites > 0 ? "♥ " + root.here.favorites : ""].filter(part => part).join("  ")
                    }
                    Item { width: 1; height: Tui.ch }
                    Row {
                        spacing: Tui.cw
                        TButton { focusable: false; hot: "⏎"; enabled: root.busy.length === 0; label: root.busy.length > 0 ? Math.round(Wallhaven.fetchProgress * 100) + "%" : Translation.tr("Wear it"); onClicked: root.wear(false) }
                        TButton { focusable: false; hot: "^f"; on: Wallpapers.isFavorite(root.entry?.key ?? ""); label: "♥ " + Translation.tr("Keep"); onClicked: root.heart() }
                    }
                    Item { width: 1; height: Tui.ch }
                    // More of a colour: the catalog reads the ones of each picture.
                    Row {
                        id: hues
                        readonly property var list: root.haven ? Array.from(root.here?.colors ?? []).map(hex => String(hex)) : []
                        visible: hues.list.length > 0
                        Repeater {
                            model: hues.list
                            THand {
                                id: hue
                                required property string modelData
                                readonly property bool on: root.colour === hue.modelData.replace("#", "").toLowerCase()
                                width: Tui.cw * 5
                                height: Tui.ch
                                Accessible.role: Accessible.Button
                                Accessible.name: Translation.tr("More of this colour") + " " + hue.modelData
                                onClicked: root.tint(hue.modelData)
                                Rectangle { width: Tui.cw * 4; height: hue.on || hue.over ? Tui.ch : Math.round(Tui.ch * 0.6); anchors.verticalCenter: parent.verticalCenter; color: hue.modelData }
                            }
                        }
                    }
                    Item { width: 1; height: Tui.ch; visible: hues.visible }
                    Flow {
                        id: tags
                        width: parent.width
                        height: Math.max(0, Math.floor((marked.height - parent.y - y) / Tui.ch)) * Tui.ch
                        clip: true
                        readonly property var list: root.haven ? Array.from(Wallhaven.wallpaperDetails[String(root.here?.id ?? "")]?.tags ?? []).map(tag => String(tag.name ?? tag)) : root.moving ? [] : String(root.here?.tags ?? "").split(/\s+/).filter(tag => tag.length > 0)
                        Repeater {
                            model: tags.list.slice(0, 24)
                            TButton { required property string modelData; focusable: false; plain: true; raw: true; label: "#" + modelData; onClicked: root.wrote(modelData) }
                        }
                    }
                }
            }
        }
    }
}
