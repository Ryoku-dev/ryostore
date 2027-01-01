pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.nihil.style
import inir.modules.nihil.state

// The web beside the folder: pictures (Wallhaven, Commons, Konachan, yande.re) or live wallpapers (MotionBGs, MoeWalls,
// LiveWallpapers4Free), found by words or, with none, each catalog's best or newest.
// Only what anyone can have on screen shows (Wallhaven.safeImages). The field keeps the keys: the arrows mark, Enter or a
// double click brings the marked one into the wallpapers folder and wears it, Tab and Shift+Tab change the source, and
// Esc folds the web away. Near the end of what came, the next page comes.
FocusScope {
    id: root

    property bool open: false
    property var screen: null
    property bool dark: true
    property string seed: ""
    readonly property int columns: 2

    signal closed()
    signal worn()

    // Two kinds, each with the catalogs picked in Settings (`wallhaven.sources`, plus one `browse` asked for): the kind
    // is the first choice, the catalog the second. A kind with no catalog leaves; a kind of one shows no catalog row.
    function offered(ids: var): var {
        return ids.filter(id => Wallhaven.pickedProviderIds.includes(id) || id === root.provider)
            .map(id => ({ value: id, label: Wallhaven.providerName(id) }))
    }
    readonly property var pictureSources: root.offered(Wallhaven.pictureProviderIds)
    readonly property var liveSources: root.offered(Wallhaven.liveProviderIds)
    readonly property var kinds: [
        { value: "pictures", label: Translation.tr("Pictures"), count: root.pictureSources.length },
        { value: "live", label: Translation.tr("Live"), count: root.liveSources.length }
    ].filter(kind => kind.count > 0)
    readonly property var sources: root.pictureSources.concat(root.liveSources)
    property string provider: "wallhaven"
    property string lastPictures: "wallhaven"
    property string lastLive: "motionbgs"
    property string query: ""
    readonly property bool live: Wallhaven.isLive(root.provider)
    function pickKind(kind: string): void {
        const list = kind === "live" ? root.liveSources : root.pictureSources
        const last = kind === "live" ? root.lastLive : root.lastPictures
        root.provider = list.some(source => source.value === last) ? last : (list[0]?.value ?? root.provider)
    }
    readonly property var responses: (Wallhaven.responses ?? []).filter(response => response && response.provider === root.provider)
    readonly property var images: Wallhaven.safeImages(root.provider, false)
    readonly property int page: root.responses.reduce((top, response) => Math.max(top, Number(response.page) || 1), 0)
    readonly property int lastPage: root.responses.reduce((top, response) => Math.max(top, Number(response.lastPage) || 0), 0)
    readonly property bool exhausted: (root.lastPage > 0 && root.page >= root.lastPage)
        || root.responses.some(response => Number(response.page) > 1 && (response.images ?? []).length === 0)
    readonly property bool searching: Wallhaven.runningRequests > 0
    readonly property var said: {
        const told = root.responses.filter(response => response.message)
        return told.length > 0 ? told[told.length - 1] : null
    }
    readonly property bool failed: root.said?.failed === true

    property int marked: 0
    readonly property var markedImage: root.images[root.marked] ?? null
    readonly property string busyKey: Wallhaven.fetchingKey
    property var waiting: null

    function keyOf(image: var): string { return root.provider + ":" + String(image?.id ?? "") }
    function entryOf(image: var): var {
        return {
            key: root.keyOf(image), provider: root.provider, id: String(image.id ?? ""), video: image.is_video === true,
            ext: String(image.file_ext ?? image.file_type ?? "").replace(/^image\//, ""), slug: String(image.slug ?? ""),
            file: String(image.file_url ?? ""), file4k: String(image.file_url_4k ?? "")
        }
    }

    // Subjects to look at with nothing typed; the first is what the catalog has on top.
    readonly property var subjects: root.provider === "desktophut" && Wallhaven.subjects ? Wallhaven.subjects(root.provider)
        : [{ label: Translation.tr("Top"), tags: [] }].concat(Wallhaven.subjects ? Wallhaven.subjects(root.provider) : [])
    property int subject: 0
    function look(at: int): void {
        root.subject = at
        root.query = ""
        delay.stop()
        root.search(1, true)
        field.resume()
    }

    function search(page: int, replace: bool): void {
        if (!root.open || !Network.online)
            return
        const live = root.live
        const words = root.query.trim()
        const tags = words.length === 0 ? (root.subjects[root.subject]?.tags ?? []) : live ? [words] : words.split(/\s+/)
        const asked = root.provider === "wallhaven" ? tags.concat(Wallhaven.wallhavenExclusions) : tags
        if (replace) {
            Wallhaven.beginSearch()
            root.marked = 0
            grid.positionViewAtBeginning()
        }
        const screen = root.screen
        const fit = live ? { mode: "any" } : { mode: "auto", width: screen?.width ?? 1920, height: screen?.height ?? 1080,
            ratioCode: "", aspect: (screen?.width ?? 16) / Math.max(1, screen?.height ?? 9) }
        Wallhaven.makeRequest(asked, false, live ? 36 : (Config.options?.wallhaven?.limit ?? 24), page, "111", undefined,
            root.provider, fit, live ? undefined : "toplist:1M")
    }
    function more(): void {
        if (!root.searching && root.page > 0 && !root.exhausted)
            root.search(root.page + 1, false)
    }
    function move(by: int): void {
        if (root.images.length === 0)
            return
        NihilState.keysChose()
        root.marked = Math.max(0, Math.min(root.images.length - 1, root.marked + by))
        grid.positionViewAtIndex(root.marked, GridView.Contain)
        if (root.marked >= root.images.length - root.columns * 2)
            root.more()
    }
    function turn(by: int): void {
        NihilState.keysChose()
        const at = root.sources.findIndex(source => source.value === root.provider)
        root.provider = root.sources[(at + by + root.sources.length) % root.sources.length].value
    }
    function take(index: int): void {
        const image = root.images[index]
        if (!image || root.busyKey.length > 0)
            return
        root.marked = index
        root.waiting = root.entryOf(image)
        Wallhaven.fetch(root.waiting, true)
    }
    function focusField(): void { field.resume() }

    // A source someone asked for by name (`inir wallpaperSelector browse moewalls rain`), with its search.
    property string ask: ""
    function browse(id: string, text: string): void {
        root.query = text
        if (id.length > 0 && id !== root.provider)
            root.provider = id
        else
            root.search(1, true)
        field.resume()
    }
    function begin(): void {
        const picked = Wallhaven.pickedProviderIds
        root.browse(root.ask.length > 0 ? root.ask : (picked.includes(root.provider) ? root.provider : (picked[0] ?? root.provider)), root.seed)
        arrive.restart()
    }
    onProviderChanged: {
        if (root.live) root.lastLive = root.provider
        else root.lastPictures = root.provider
        root.subject = 0
        root.search(1, true)
    }
    onOpenChanged: {
        if (root.open)
            root.begin()
        else
            delay.stop()
    }
    Component.onCompleted: if (root.open) root.begin()

    opacity: 0
    transform: Translate { id: slide; x: -NihilStyle.s(16) }
    ParallelAnimation {
        id: arrive
        NumberAnimation { target: root; property: "opacity"; from: 0; to: 1; duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic }
        NumberAnimation { target: slide; property: "x"; from: -NihilStyle.s(16); to: 0; duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic }
    }
    Timer { id: delay; interval: 450; onTriggered: root.search(1, true) }
    Connections {
        target: Network
        function onOnlineChanged(): void {
            if (Network.online && root.open && root.images.length === 0) root.search(1, true)
        }
    }
    // A short page, or one the filter thinned, leaves nothing to scroll: the next one comes by itself.
    Connections {
        target: Wallhaven
        enabled: root.open
        function onResponseFinished(): void { if (root.images.length < 30 && root.page < 6) Qt.callLater(root.more) }
    }
    Connections {
        target: Wallhaven
        enabled: root.waiting !== null
        function onFetched(key: string, path: string): void {
            if (key !== root.waiting?.key) return
            root.waiting = null
            if (!root.open) return
            Wallpapers.select(path, root.dark)
            root.worn()
        }
        function onFetchFailed(key: string): void { if (key === root.waiting?.key) root.waiting = null }
    }

    Keys.onTabPressed: root.turn(1)
    Keys.onBacktabPressed: root.turn(-1)
    Keys.onEscapePressed: root.closed()
    Keys.onPressed: event => {
        if (event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp) {
            root.move((event.key === Qt.Key_PageDown ? 1 : -1) * root.columns * 3)
            event.accepted = true
        }
    }

    Row {
        id: top
        width: root.width
        height: NihilStyle.s(34)
        spacing: NihilStyle.s(6)

        NSegmented {
            width: top.width - fold.width - wider.width - 2 * top.spacing
            height: NihilStyle.s(34)
            options: root.kinds
            current: root.live ? "live" : "pictures"
            accessibleName: Translation.tr("Kind")
            onPicked: value => {
                root.pickKind(String(value))
                field.resume()
            }
        }
        // The wider gallery: every catalog, a larger grid and a preview.
        NButton {
            id: wider
            width: NihilStyle.s(34)
            height: NihilStyle.s(34)
            icon: "travel_explore"
            Accessible.name: Translation.tr("Online wallpapers")
            onClicked: Wallhaven.openBrowser(root.provider, "")
        }
        NButton {
            id: fold
            width: NihilStyle.s(34)
            height: NihilStyle.s(34)
            icon: "close"
            Accessible.name: Translation.tr("Close")
            onClicked: root.closed()
        }
    }

    NSegmented {
        id: catalog
        y: top.height + NihilStyle.s(6)
        width: root.width
        height: visible ? NihilStyle.s(30) : -NihilStyle.s(6)
        visible: options.length > 1
        options: root.live ? root.liveSources : root.pictureSources
        current: root.provider
        accessibleName: Translation.tr("Source")
        onPicked: value => {
            root.provider = String(value)
            field.resume()
        }
    }

    NField {
        id: field
        y: catalog.y + catalog.height + NihilStyle.s(6)
        width: root.width
        height: NihilStyle.s(40)
        glyph: "travel_explore"
        value: root.query
        clearable: true
        placeholder: Translation.tr("Search %1").arg(Wallhaven.providerName(root.provider))
        onEdited: text => {
            NihilState.keysChose()
            root.query = text
            delay.restart()
        }
        onStepped: by => root.move(by * root.columns)
        onWalked: by => root.move(by)
        onEntered: {
            if (delay.running) {
                delay.stop()
                root.search(1, true)
            } else {
                root.take(root.marked)
            }
        }
    }

    ListView {
        id: subjectRow
        y: field.y + field.height + NihilStyle.s(6)
        width: root.width
        height: NihilStyle.s(28)
        orientation: ListView.Horizontal
        spacing: NihilStyle.s(4)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: root.subjects
        delegate: NButton {
            required property var modelData
            required property int index
            height: subjectRow.height
            label: modelData.label
            tone: "transparent"
            highlighted: root.query.trim().length === 0 && root.subject === index
            onClicked: root.look(index)
        }
    }

    Item {
        id: body
        y: subjectRow.y + subjectRow.height + NihilStyle.s(6)
        width: root.width
        height: root.height - y - foot.height - NihilStyle.s(6)

        GridView {
            id: grid
            anchors.fill: parent
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            cellWidth: Math.floor(width / root.columns)
            cellHeight: Math.round(cellWidth * 10 / 16)
            model: ScriptModel { values: root.images; objectProp: "id" }
            reuseItems: true
            onAtYEndChanged: if (grid.atYEnd && grid.count > 0) root.more()

            delegate: Item {
                id: tile
                required property var modelData
                required property int index
                readonly property bool busy: root.busyKey === root.keyOf(tile.modelData)
                width: grid.cellWidth
                height: grid.cellHeight
                Accessible.role: Accessible.Button
                Accessible.name: String(tile.modelData.title ?? tile.modelData.slug ?? tile.modelData.id ?? "")

                ClippingRectangle {
                    anchors.fill: parent
                    anchors.margins: NihilStyle.s(4)
                    radius: NihilStyle.radiusSmall
                    color: NihilStyle.fill

                    Image {
                        id: thumb
                        anchors.fill: parent
                        CatalogImageSource { id: catalogThumb; remote: String(tile.modelData.preview_url ?? tile.modelData.sample_url ?? ""); status: thumb.status }
                        source: catalogThumb.resolved
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        sourceSize.width: 320
                        opacity: status === Image.Ready ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: NihilStyle.durationShort } }
                    }
                    Rectangle {
                        visible: tile.modelData.is_video === true
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: NihilStyle.s(6)
                        width: NihilStyle.s(22)
                        height: width
                        radius: height / 2
                        color: Qt.alpha(NihilStyle.pictureShade, 0.58)
                        NIcon {
                            anchors.centerIn: parent
                            text: "play"
                            size: NihilStyle.s(13)
                            color: NihilStyle.pictureInk
                        }
                    }
                    Rectangle {
                        visible: tile.busy
                        anchors.bottom: parent.bottom
                        width: parent.width * Math.max(0.04, Wallhaven.fetchProgress)
                        height: NihilStyle.s(4)
                        color: NihilStyle.accent
                    }
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: NihilStyle.s(1)
                    radius: NihilStyle.radiusSmall + NihilStyle.s(3)
                    color: "transparent"
                    border.width: NihilStyle.s(2)
                    border.color: NihilStyle.accent
                    opacity: root.marked === tile.index ? 1 : hand.containsMouse && NihilState.pointerArmed ? 0.4 : 0
                    Behavior on opacity { NumberAnimation { duration: NihilStyle.durationShort } }
                }
                MouseArea {
                    id: hand
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: NihilState.pointerArmed ? Qt.PointingHandCursor : Qt.BlankCursor
                    onPositionChanged: mouse => NihilState.pointerMoved(hand, mouse.x, mouse.y)
                    onClicked: {
                        root.marked = tile.index
                        field.resume()
                    }
                    onDoubleClicked: root.take(tile.index)
                }
            }
        }

        NEmpty {
            anchors.centerIn: parent
            width: Math.min(parent.width, NihilStyle.s(320))
            visible: grid.count === 0
            icon: !Network.online ? "wifi_off" : root.searching ? "travel_explore" : root.failed ? "error" : "search_off"
            title: !Network.online ? Translation.tr("Offline")
                : root.searching ? Translation.tr("Looking for wallpapers…")
                : root.failed ? Translation.tr("Couldn't reach it")
                : Translation.tr("Nothing by that name")
            note: !Network.online ? "" : root.searching ? "" : root.failed ? String(root.said.message) : Translation.tr("Try another word")
        }
    }

    Item {
        id: foot
        anchors.bottom: parent.bottom
        width: root.width
        height: NihilStyle.s(34)

        NText {
            anchors.left: parent.left
            anchors.right: apply.left
            anchors.rightMargin: NihilStyle.s(8)
            anchors.verticalCenter: parent.verticalCenter
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            font.pixelSize: NihilStyle.textSmall
            color: NihilStyle.textSecondary
            text: root.busyKey.length > 0
                ? (Wallhaven.fetchProgress > 0 ? Translation.tr("Downloading… %1%").arg(Math.round(Wallhaven.fetchProgress * 100)) : Translation.tr("Downloading…"))
                : root.markedImage ? (root.live ? Translation.tr("Apply saves it and plays it on your desktop") : Translation.tr("Apply saves it to your wallpapers"))
                : ""
        }
        NButton {
            id: apply
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            height: NihilStyle.s(34)
            icon: "check"
            label: Translation.tr("Apply wallpaper")
            highlighted: true
            enabled: root.markedImage !== null && root.busyKey.length === 0
            onClicked: root.take(root.marked)
        }
    }
}
