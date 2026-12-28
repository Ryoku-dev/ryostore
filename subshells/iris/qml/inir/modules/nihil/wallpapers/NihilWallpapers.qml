pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.nihil.style
import inir.modules.nihil.state

// The wallpapers: the marked one large, moving if it moves, with light or dark for the colours taken from it, over the
// folder in a panel of its own and beside it in the dashboard. The shelf holds the folder's own folders, then its
// wallpapers; over it the folder's bar goes up, opens the places and pins the folder, and a path typed in the search
// opens that folder. The arrows or a click mark a wallpaper; Enter, a double click or the key wears it. A click or Enter
// opens a folder.
FocusScope {
    id: root

    property var screen: null
    property bool open: false
    property bool slim: false

    readonly property bool narrow: root.slim || root.width - root.webSpace < NihilStyle.s(640)
    readonly property int columns: root.narrow ? 3 : 2
    readonly property real idealWidth: NihilStyle.s(520) + (root.webShown ? NihilStyle.s(440) + NihilStyle.s(14) : 0)
    readonly property real idealHeight: sheet.inset * 2 + NihilStyle.s(140) + NihilStyle.s(10) + NihilStyle.s(34) + NihilStyle.s(14)
        + shelf.head + Math.round(Math.floor((NihilStyle.s(520) - sheet.inset * 2) / 3) * 10 / 16) * 3

    property string query: ""
    property bool dark: NihilStyle.dark
    property bool placesShown: false
    // The web opens beside the folder (WallpaperWeb), and the panel grows to hold it.
    readonly property bool webOffered: Config.options?.wallhaven?.enable ?? true
    property bool webShown: false
    readonly property real webWidth: root.webShown ? Math.round(Math.min(NihilStyle.s(440), (root.width - sheet.inset * 2) * 0.5)) : 0
    readonly property real webSpace: root.webShown ? root.webWidth + NihilStyle.s(14) : 0

    readonly property string folderPath: String(Wallpapers.effectiveDirectory ?? "").replace(/\/+$/, "") || "/"
    readonly property var folderPlace: Wallpapers.places.find(place => place.path === root.folderPath) ?? null
    readonly property string folderName: root.folderPlace?.label ?? (root.folderPath === Wallpapers.wallpapersHome
        ? Translation.tr("Wallpapers") : FileUtils.fileNameForPath(root.folderPath) || "/")
    readonly property bool pinned: Wallpapers.folderPinned(root.folderPath)
    readonly property bool pathMode: /^[~\/]/.test(root.query)

    readonly property string words: root.pathMode ? "" : root.query.trim().toLowerCase()
    function matches(path: string): bool {
        return root.words.length === 0 || FileUtils.fileNameForPath(path).toLowerCase().includes(root.words)
    }
    readonly property var shownFolders: (Wallpapers.folders ?? []).filter(path => root.matches(path))
    readonly property var shownFiles: (Wallpapers.wallpapers ?? []).filter(path => root.matches(path))
    readonly property var items: root.shownFolders.concat(root.shownFiles)

    // What is marked is a path, never a place in the list: the list grows as the folder is read and shrinks as the search
    // narrows, and the mark stays on what it was. Until a person marks one, the mark lands on what was aimed at: the
    // wallpaper in use, the folder just left, or the first wallpaper.
    property string marked: ""
    property string aim: ""
    property bool landing: true
    readonly property bool markedFolder: root.shownFolders.includes(root.marked)

    // A wallpaper that moves plays here as it plays on the desktop, and stops with it: animations off, on battery, in a
    // game, behind the lock.
    readonly property bool motion: root.open && (Config.options?.background?.enableAnimation ?? true)
        && !GlobalStates.screenLocked && !Appearance._gameModeActive && !Wallpapers.batteryPauseActive

    function settle(): void {
        const items = root.items
        let at = items.indexOf(root.marked)
        if (at < 0 || root.landing) {
            const aimed = [root.aim, Wallpapers.effectiveWallpaperPath].map(path => items.indexOf(path)).find(index => index >= 0) ?? -1
            at = aimed >= 0 ? aimed : root.shownFiles.length > 0 ? root.shownFolders.length : items.length > 0 ? 0 : -1
            // A search or folder change can move the mark without user input.
            // Drop the previous preview and leave the new result unarmed.
            if (!root.landing) root.clearPreview()
            root.marked = at >= 0 ? items[at] : ""
        }
        Qt.callLater(root.reveal)
    }
    onItemsChanged: root.settle()
    function reveal(): void {
        const at = root.items.indexOf(root.marked)
        if (at >= 0 && grid.count > at)
            grid.positionViewAtIndex(at, GridView.Contain)
    }

    readonly property bool livePreview: NihilStyle.opt("livePreview", true)
    readonly property string targetMonitor: (Config.options?.background?.multiMonitor?.enable ?? false)
        ? (GlobalStates.wallpaperSelectorTargetMonitor || root.screen?.name || "") : ""
    property string previewPath: ""

    function clearPreview(): void {
        previewDelay.stop()
        if (root.previewPath && Wallpapers.internalPreviewPath === root.previewPath)
            Wallpapers.cancelWallpaperPreview()
        root.previewPath = ""
    }
    onLivePreviewChanged: if (!root.livePreview) root.clearPreview()
    onTargetMonitorChanged: root.clearPreview()
    Component.onDestruction: if (root.previewPath) root.clearPreview()

    Timer {
        id: previewDelay
        interval: Wallpapers.pickerDelayFor(path)
        property string path: ""
        onTriggered: {
            if (!root.open || !root.livePreview || root.landing || root.marked !== path || !root.shownFiles.includes(path)
                    || Wallpapers.currentSelectionTarget() === "backdrop" || Wallpapers.isCurrentWallpaperPath(path, "main", root.targetMonitor)) {
                root.clearPreview()
                return
            }
            root.previewPath = path
            Wallpapers.previewWallpaper(path, root.targetMonitor)
        }
    }

    function mark(path: string): void {
        root.landing = false
        root.marked = path
        if (root.livePreview && root.open && !root.webShown && !root.markedFolder) {
            previewDelay.path = path
            previewDelay.restart()
        } else root.clearPreview()
        root.reveal()
    }
    function move(by: int): void {
        if (root.items.length === 0)
            return
        NihilState.keysChose()
        const at = root.items.indexOf(root.marked)
        root.mark(root.items[Math.max(0, Math.min(root.items.length - 1, at < 0 ? 0 : at + by))])
    }

    onOpenChanged: {
        if (!root.open) {
            root.clearPreview()
            chooser.close()
            return
        }
        NihilState.forgetPointer()
        root.query = ""
        root.dark = NihilStyle.dark
        root.placesShown = false
        root.webShown = false
        root.aim = ""
        root.landing = true
        search.clear()
        search.take()
        Wallpapers.generateThumbnail("large")
        Wallpapers.checkPlaces()
        Wallpapers.scanFolders()
        root.settle()
        root.takeRequest()
    }
    onFolderPathChanged: {
        if (!root.open)
            return
        root.clearPreview()
        Wallpapers.scanFolders()
        root.landing = true
        Wallpapers.generateThumbnail("large")
        grid.positionViewAtBeginning()
    }

    // Ctrl+F: the search, with what is written chosen.
    function find(): void {
        root.placesShown = false
        search.take()
    }
    function close(): void {
        GlobalStates.wallpaperSelectorOpen = false
        GlobalStates.wallpaperLauncherOpen = false
        GlobalStates.coverflowSelectorOpen = false
    }

    function pick(path: string): void {
        if (path.length === 0)
            return
        root.previewPath = ""
        Wallpapers.select(path, root.dark, root.targetMonitor)
        root.close()
    }
    function openFolder(path: string): void {
        root.placesShown = false
        root.query = ""
        search.clear()
        search.take()
        if (!path || path === root.folderPath)
            return
        root.aim = ""
        Wallpapers.setDirectory(path)
    }
    function walkHistory(by: int): void {
        root.placesShown = false
        root.aim = root.folderPath
        if (by < 0)
            Wallpapers.navigateBack()
        else
            Wallpapers.navigateForward()
    }
    function goUp(): void {
        if (root.folderPath === "/")
            return
        root.placesShown = false
        root.aim = root.folderPath
        Wallpapers.navigateUp()
    }
    function jumpTo(text: string): void {
        root.openFolder(text.replace(/^~(?=\/|$)/, Directories.homePath.replace(/\/+$/, "")).replace(/\/+$/, "") || "/")
    }
    function enter(): void {
        if (root.pathMode)
            root.jumpTo(root.query.trim())
        else if (root.markedFolder)
            root.openFolder(root.marked)
        else
            root.pick(root.marked)
    }
    function showWeb(shown: bool): void {
        if (shown && !root.webOffered)
            return
        root.placesShown = false
        if (shown && root.webShown) {
            web.item?.focusField()
            return
        }
        web.seed = root.pathMode ? "" : root.query.trim()
        web.ask = ""
        if (shown) root.clearPreview()
        root.webShown = shown
        if (!shown)
            search.take()
    }
    // `inir wallpaperSelector browse <source> <search>` opens the web beside the folder on that source.
    function takeRequest(): void {
        const requested = GlobalStates.wallpaperSelectorSource
        if (requested.length === 0 || !root.webOffered)
            return
        const id = requested === "live" ? "motionbgs" : requested
        if (!Wallhaven.wallpaperProviderIds.includes(id))
            return
        const text = GlobalStates.wallpaperSelectorQuery
        GlobalStates.wallpaperSelectorSource = ""
        GlobalStates.wallpaperSelectorQuery = ""
        root.placesShown = false
        root.clearPreview()
        web.ask = id
        web.seed = text
        if (root.webShown && web.item)
            web.item.browse(id, text)
        root.webShown = true
    }
    Connections {
        target: GlobalStates
        enabled: root.open
        function onWallpaperSelectorSourceChanged() { root.takeRequest() }
    }
    function showPlaces(shown: bool): void {
        root.placesShown = shown
        if (shown)
            places.positionViewAtBeginning()
        else
            search.take()
    }

    Keys.onEscapePressed: event => {
        event.accepted = root.placesShown
        if (root.placesShown)
            root.showPlaces(false)
    }
    Shortcut { sequence: "Alt+Up"; enabled: root.open && root.folderPath !== "/"; onActivated: root.goUp() }
    Shortcut { sequence: "Alt+Left"; enabled: root.open && Wallpapers.canGoBack; onActivated: root.walkHistory(-1) }
    Shortcut { sequence: "Alt+Right"; enabled: root.open && Wallpapers.canGoForward; onActivated: root.walkHistory(1) }

    FilePickerDialog {
        id: chooser
        title: Translation.tr("Choose a folder")
        selectFolder: true
        onAccepted: root.openFolder(FileUtils.trimFileProtocol(String(chooser.selectedFolder)).replace(/\/+$/, "") || "/")
    }

    Item {
        id: sheet

        readonly property real inset: NihilStyle.s(16)

        x: sheet.inset
        y: sheet.inset
        width: root.width - sheet.inset * 2 - root.webSpace
        height: root.height - sheet.inset * 2

        // The marked wallpaper or folder, large, with what the key will do.
        Item {
            id: hero

            width: root.narrow ? sheet.width : Math.round(sheet.width * 0.56)
            height: root.narrow ? NihilStyle.s(140) + NihilStyle.s(10) + foot.height : sheet.height

            WallpaperHero {
                id: picture
                width: hero.width
                height: Math.round(hero.height - foot.height - NihilStyle.s(root.narrow ? 10 : 14))
                path: root.marked
                folder: root.markedFolder
                info: root.markedFolder ? (Wallpapers.folderInfo[root.marked] ?? null) : null
                live: root.open
                motion: root.motion
                large: !root.narrow
            }

            Column {
                id: foot
                anchors.bottom: parent.bottom
                width: hero.width

                Item {
                    width: parent.width
                    height: NihilStyle.s(34)

                    NSegmented {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(NihilStyle.s(180), parent.width - keys.width - NihilStyle.s(8))
                        height: NihilStyle.s(34)
                        options: [
                            { value: true, label: Translation.tr("Dark") },
                            { value: false, label: Translation.tr("Light") }
                        ]
                        current: root.dark
                        onPicked: value => {
                            root.dark = value
                            MaterialThemeLoader.setDarkMode(value)
                        }
                    }
                    Row {
                        id: keys
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: NihilStyle.s(6)

                        NButton {
                            width: NihilStyle.s(34)
                            height: NihilStyle.s(34)
                            icon: "shuffle"
                            enabled: Wallpapers.wallpapers.length > 0
                            Accessible.name: Translation.tr("Random")
                            onClicked: {
                                Wallpapers.randomFromCurrentFolder(root.dark)
                                root.close()
                            }
                        }
                        NButton {
                            height: NihilStyle.s(34)
                            icon: root.markedFolder ? "folder" : "check"
                            label: root.markedFolder ? Translation.tr("Open folder") : Translation.tr("Apply wallpaper")
                            highlighted: true
                            enabled: root.marked.length > 0
                            onClicked: root.enter()
                        }
                    }
                }
            }
        }

        Item {
            id: shelf

            readonly property real head: NihilStyle.s(40) + NihilStyle.s(6) + NihilStyle.s(34) + NihilStyle.s(6)

            x: root.narrow ? 0 : hero.width + NihilStyle.s(14)
            y: root.narrow ? hero.height + NihilStyle.s(14) : 0
            width: sheet.width - x
            height: sheet.height - y

            NField {
                id: search
                width: Math.max(0, shelf.width - glyphToggle.width - NihilStyle.s(6))
                height: NihilStyle.s(40)
                glyph: root.pathMode ? "folder" : "search"
                placeholder: Translation.tr("Search in %1, or type a path").arg(root.folderName)
                clearable: true
                onEdited: text => {
                    if (text === root.query)
                        return
                    NihilState.keysChose()
                    root.query = text
                    root.aim = root.marked
                    root.landing = true
                    root.settle()
                }
                onStepped: by => {
                    if (root.placesShown)
                        places.take(by > 0 ? 0 : places.count - 1)
                    else
                        root.move(by * root.columns)
                }
                onWalked: by => root.move(by)
                onEntered: root.enter()
                Keys.onTabPressed: root.showWeb(true)
            }

            NButton {
                id: glyphToggle
                anchors.right: parent.right
                anchors.verticalCenter: search.verticalCenter
                width: NihilStyle.s(40)
                height: NihilStyle.s(40)
                icon: "grid"
                highlighted: Wallpapers.glyphs
                Accessible.name: Translation.tr("Draw the wallpaper as glyphs")
                Accessible.checkable: true
                Accessible.checked: Wallpapers.glyphs
                onClicked: Config.setNestedValue("background.effects.glyphs.enable", !Wallpapers.glyphs)
            }

            // The folder's bar: up, the folder itself (its places open from it), and its pin.
            Row {
                id: bar
                y: search.height + NihilStyle.s(6)
                width: shelf.width
                height: NihilStyle.s(34)
                spacing: NihilStyle.s(6)

                NButton {
                    width: NihilStyle.s(34)
                    height: NihilStyle.s(34)
                    icon: "arrow_upward"
                    enabled: root.folderPath !== "/"
                    Accessible.name: Translation.tr("Go up")
                    onClicked: root.goUp()
                }
                NButton {
                    id: crumb
                    width: bar.width - (NihilStyle.s(34) + bar.spacing) * (root.webOffered ? 3 : 2)
                    height: NihilStyle.s(34)
                    tone: root.placesShown ? NihilStyle.fillHover : NihilStyle.fill
                    Accessible.name: Translation.tr("Places")
                    Accessible.description: root.folderPath
                    onClicked: root.showPlaces(!root.placesShown)

                    NIcon {
                        id: crumbMark
                        x: NihilStyle.s(12)
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.folderPlace?.glyph ?? "folder"
                        size: NihilStyle.s(16)
                        color: NihilStyle.text
                    }
                    NText {
                        anchors.left: crumbMark.right
                        anchors.leftMargin: NihilStyle.s(8)
                        anchors.right: crumbFold.left
                        anchors.rightMargin: NihilStyle.s(8)
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.folderName
                        font.weight: Font.Medium
                    }
                    NIcon {
                        id: crumbFold
                        anchors.right: parent.right
                        anchors.rightMargin: NihilStyle.s(10)
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.placesShown ? "expand_less" : "expand_more"
                        size: NihilStyle.s(16)
                        color: NihilStyle.textSecondary
                    }
                }
                NButton {
                    width: NihilStyle.s(34)
                    height: NihilStyle.s(34)
                    icon: "pin"
                    highlighted: root.pinned
                    Accessible.name: root.pinned ? Translation.tr("Unpin this folder") : Translation.tr("Pin this folder")
                    Accessible.checkable: true
                    Accessible.checked: root.pinned
                    onClicked: Wallpapers.togglePinnedFolder(root.folderPath)
                }
                NButton {
                    visible: root.webOffered
                    width: NihilStyle.s(34)
                    height: NihilStyle.s(34)
                    icon: "travel_explore"
                    highlighted: root.webShown
                    Accessible.name: Translation.tr("Search the web")
                    Accessible.checkable: true
                    Accessible.checked: root.webShown
                    onClicked: root.showWeb(!root.webShown)
                }
            }

            Item {
                id: body
                y: shelf.head
                width: shelf.width
                height: shelf.height - y

                GridView {
                    id: grid

                    anchors.fill: parent
                    clip: true
                    visible: !root.placesShown && !root.pathMode
                    boundsBehavior: Flickable.StopAtBounds
                    snapMode: GridView.SnapToRow
                    cellWidth: Math.floor(width / root.columns)
                    cellHeight: Math.floor(height / Math.max(1, Math.round(height / (cellWidth * 10 / 16))))
                    model: root.items
                    highlightFollowsCurrentItem: false
                    reuseItems: true

                    delegate: WallpaperThumb {
                        id: thumb
                        required property string modelData
                        required property int index
                        width: grid.cellWidth
                        height: grid.cellHeight
                        path: thumb.modelData
                        folder: thumb.index < root.shownFolders.length
                        info: thumb.folder ? (Wallpapers.folderInfo[thumb.modelData] ?? null) : null
                        current: !thumb.folder && thumb.modelData === Wallpapers.effectiveWallpaperPath
                        focused: thumb.modelData === root.marked
                        live: root.open && grid.visible
                        motion: root.motion
                        onMarked: root.mark(thumb.modelData)
                        onPicked: root.pick(thumb.modelData)
                        onOpened: root.openFolder(thumb.modelData)
                    }
                }

                NEmpty {
                    anchors.centerIn: parent
                    width: Math.min(parent.width, NihilStyle.s(340))
                    visible: grid.visible && grid.count === 0
                    icon: root.query.length > 0 ? "search_off" : "image"
                    title: root.query.length > 0 ? Translation.tr("Nothing by that name") : Translation.tr("No wallpapers in this folder")
                    note: root.query.length > 0 ? Translation.tr("Try another word") : root.folderPath
                }
                NEmpty {
                    anchors.centerIn: parent
                    width: Math.min(parent.width, NihilStyle.s(340))
                    visible: root.pathMode && !root.placesShown
                    icon: "folder"
                    title: Translation.tr("Press Enter to open %1").arg(root.query.trim())
                }

                // Where wallpapers usually are, the folders pinned, and any other folder through the chooser.
                ListView {
                    id: places

                    function take(at: int): void {
                        const row = places.itemAtIndex(Math.max(0, Math.min(places.count - 1, at)))
                        if (row)
                            row.line.forceActiveFocus()
                    }

                    readonly property real ring: NihilStyle.s(4)

                    anchors.fill: parent
                    anchors.margins: -places.ring
                    leftMargin: places.ring
                    rightMargin: places.ring
                    topMargin: places.ring
                    bottomMargin: places.ring
                    visible: root.placesShown
                    clip: true
                    spacing: NihilStyle.s(4)
                    boundsBehavior: Flickable.StopAtBounds
                    model: Wallpapers.places.concat([{ path: "", label: Translation.tr("Choose a folder"), glyph: "open", pinned: false }])

                    delegate: Item {
                        id: place

                        required property var modelData
                        required property int index
                        readonly property Item line: placeLine

                        width: places.width - places.ring * 2
                        height: NihilStyle.s(42)

                        NLine {
                            id: placeLine
                            anchors.fill: parent
                            glyph: place.modelData.glyph
                            name: place.modelData.label
                            note: place.modelData.pinned ? Directories.shortHomePath(FileUtils.parentDirectory(place.modelData.path)) : ""
                            current: place.modelData.path === root.folderPath
                            onTapped: {
                                if (place.modelData.path.length > 0) {
                                    root.openFolder(place.modelData.path)
                                    return
                                }
                                root.placesShown = false
                                chooser.currentFolder = FileUtils.fileUrl(root.folderPath)
                                chooser.open()
                            }
                            onWalked: by => {
                                if (by === 0)
                                    places.positionViewAtIndex(place.index, ListView.Contain)
                                else if (place.index + by < 0)
                                    search.take()
                                else
                                    places.take(place.index + by)
                            }
                        }
                    }
                }
            }
        }
    }

    Loader {
        id: web

        property string seed: ""
        property string ask: ""

        x: sheet.x + sheet.width + NihilStyle.s(14)
        y: sheet.y
        width: root.webWidth
        height: sheet.height
        active: root.open && root.webShown
        focus: active
        sourceComponent: WallpaperWeb {
            open: true
            screen: root.screen
            dark: root.dark
            seed: web.seed
            ask: web.ask
            onClosed: root.showWeb(false)
            onWorn: root.close()
        }
    }
}
