pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import stage as Stage
import shell.modules.stage.Singletons as StageCfg
import "../../../services"
import "Host.js" as Host

// Tansu's desktop widgets as one Ryoku `desktopWidgets` contribution. Ryoku's Desktop makes one
// of these per roster record (qml/components/desktopWidgets/tansu-widgets/roster.json) inside a WidgetSlot, which owns
// placement, drag, lock, scale and backing. This root loads upstream's face for `faceId`: each
// face is upstream's widget with its layer-shell window turned into an Item that is the size of
// its card, the card at (0, 0). Upstream's own placement, Edit Desktop and clone machinery stay
// in the faces but are inert here (EditMode is never active, and the room a card may be placed
// in is the card itself). What Ryoku hands over and the faces do not read themselves is applied
// here: the screen, the slot's scale, the roster size (a design / size / style of the face's
// service), and the keyboard while a face's text field is being typed into.
Item {
    id: adapter

    property string faceId: ""
    property string kind: "face"
    property string prefix: ""
    property var screen: null
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property real radiusCfg: -1
    property string sizeCfg: ""
    property string inkColorA: ""
    property bool ryokuStyle: false
    property var optionOverrides: ({})

    readonly property real k: adapter.scaleCfg > 0 ? adapter.scaleCfg : 1
    implicitWidth: face.item ? face.item.implicitWidth * adapter.k : 0
    implicitHeight: face.item ? face.item.implicitHeight * adapter.k : 0
    width: implicitWidth
    height: implicitHeight

    // Each face's file, relative to this one, so the store's part build follows every face.
    readonly property var faceFiles: ({
        clock: "../../../modules/tansu/desktopWidgets/ClockWidget.qml",
        todo: "../../../modules/tansu/desktopWidgets/TodoWidget.qml",
        notes: "../../../modules/tansu/desktopWidgets/StickyNotesWidget.qml",
        image: "../../../modules/tansu/desktopWidgets/ImageWidget.qml",
        weather: "../../../modules/tansu/desktopWidgets/WeatherCardWidget.qml",
        calendar: "../../../modules/tansu/desktopWidgets/CalendarCardWidget.qml",
        user: "../../../modules/tansu/desktopWidgets/UserCardWidget.qml",
        palette: "../../../modules/tansu/desktopWidgets/PaletteWidget.qml",
        lyrics: "../../../modules/tansu/desktopWidgets/LyricsWidget.qml",
        visualizer: "../../../modules/tansu/visualizer/VisualizerWidget.qml",
        plugins: "../../../modules/tansu/desktopWidgets/PluginWidgets.qml"
    })

    // The service whose saved state the face draws (its `loaded` gates the setup below).
    readonly property var service: ({
        clock: ClockService,
        todo: TodoService,
        notes: NotesService,
        image: ImageService,
        weather: WeatherCardService,
        calendar: CalendarCardService,
        user: UserCardService,
        palette: PaletteService,
        lyrics: LyricsService,
        visualizer: VisualizerService
    })[adapter.faceId] ?? null

    // Desktop Focus Mode hides the face (its FocusGate); Ryoku's desktop then fades the
    // whole slot with it, plate included, instead of leaving an empty plate.
    readonly property bool slotHidden: FocusService.hiddenOn(adapter.screenName)

    readonly property string screenName: adapter.screen ? adapter.screen.name : ""

    // ===== the face =====
    // A Custom Image face shows one picture: the one named in the options, else the first on
    // this monitor, else the first at all. With none yet, an empty frame is made (a drop target).
    readonly property string imageId: {
        if (adapter.faceId !== "image" || !ImageService.loaded)
            return ""
        const wanted = adapter.optionOverrides && typeof adapter.optionOverrides.imageId === "string"
            ? adapter.optionOverrides.imageId : ""
        if (wanted !== "" && ImageService.byId[wanted])
            return wanted
        const items = ImageService.items
        for (let i = 0; i < items.length; i++) {
            if (items[i].screen === adapter.screenName)
                return items[i].id
        }
        return ImageService.ids.length > 0 ? ImageService.ids[0] : ""
    }

    readonly property string faceUrl: {
        const file = adapter.faceFiles[adapter.faceId]
        if (!file || (adapter.faceId === "image" && adapter.imageId === ""))
            return ""
        return Qt.resolvedUrl(file)
    }

    // Ryoku binds faceId, screen and the rest right after this root is made: load a turn later.
    readonly property string faceKey: adapter.faceUrl + "|" + adapter.imageId
    onFaceKeyChanged: Qt.callLater(adapter.loadFace)
    onFaceIdChanged: Qt.callLater(adapter.prepare)
    Component.onCompleted: {
        Qt.callLater(adapter.loadFace)
        Qt.callLater(adapter.prepare)
    }

    property string loadedKey: ""

    function loadFace() {
        if (adapter.loadedKey === adapter.faceKey)
            return
        adapter.loadedKey = adapter.faceKey
        if (adapter.faceUrl === "") {
            face.source = ""
            return
        }
        const props = {}
        if (adapter.screen)
            props.screen = adapter.screen
        if (adapter.faceId === "image")
            props.modelData = adapter.imageId
        face.setSource(adapter.faceUrl, props)
    }

    Item {
        id: holder
        // While Ryoku's Stage Editor composes this monitor, the face takes no pointer input at
        // all, so its own mouse areas never stand between the edit frame and the slot's drag.
        enabled: !StageCfg.StageSession.onMonitor(adapter.screenName)
        scale: adapter.k
        transformOrigin: Item.TopLeft
        width: face.item ? face.item.implicitWidth : 0
        height: face.item ? face.item.implicitHeight : 0

        Loader {
            id: face
        }
    }

    Binding {
        target: face.item
        property: "screen"
        value: adapter.screen
        when: face.item !== null && adapter.screen !== null
    }

    // ===== Ryoku's switches onto the face's service =====
    // The roster's `sizes` are the face's own designs / sizes / styles, kept by its service.
    readonly property var clockDesigns: ["keys", "tower", "sticker", "stack"]

    function applySize() {
        const s = adapter.sizeCfg
        if (s === "" || !adapter.service || !adapter.service.loaded)
            return
        switch (adapter.faceId) {
        case "clock": {
            const i = adapter.clockDesigns.indexOf(s)
            if (i >= 0 && ClockService.design !== i)
                ClockService.setDesign(i)
            break
        }
        case "todo":
            if ((s === "full" || s === "2x2") && TodoService.size !== s)
                TodoService.setSize(s)
            break
        case "calendar":
            if ((s === "full" || s === "2x2") && CalendarCardService.size !== s)
                CalendarCardService.setSize(s)
            break
        case "palette":
            if ((s === "full" || s === "2x2") && PaletteService.size !== s)
                PaletteService.setSize(s)
            break
        case "weather":
            if (s === "classic" || s === "minimal")
                WeatherCardService.setStyle(s)
            break
        case "visualizer": {
            // "keycaps" is the roster's name for upstream's own keycap card style.
            const v = s === "keycaps" ? "sekai" : s
            if (VisualizerService.styles.indexOf(v) >= 0 && VisualizerService.style !== v)
                VisualizerService.setStyle(v)
            break
        }
        }
    }

    // The sticky notes face is their extent from the top-left corner of their space, so the
    // notes are kept up against that corner (Ryoku places the whole set). Done when they are
    // read back and when a note comes or goes, never while one is being moved.
    function normalizeNotes() {
        if (!NotesService.loaded || NotesService.interacting || NotesService.items.count === 0)
            return
        let x0 = Infinity
        let y0 = Infinity
        for (let i = 0; i < NotesService.items.count; i++) {
            const n = NotesService.items.get(i)
            x0 = Math.min(x0, n.nx)
            y0 = Math.min(y0, n.ny)
        }
        if (x0 < 1 && y0 < 1)
            return
        const rows = []
        for (let i = 0; i < NotesService.items.count; i++) {
            const n = NotesService.items.get(i)
            rows.push({ id: n.nid, x: n.nx - x0, y: n.ny - y0, w: n.nw, h: n.nh })
        }
        for (const r of rows)
            NotesService.setGeometry(r.id, r.x, r.y, r.w, r.h)
        NotesService.commit()
    }

    function prepare() {
        if (!adapter.service || !adapter.service.loaded)
            return
        adapter.applySize()
        if (adapter.faceId === "notes") {
            // Ryoku's switch is the notes' switch: on means at least one note to write on.
            if (!NotesService.shown)
                NotesService.setShown(true)
            adapter.normalizeNotes()
        } else if (adapter.faceId === "image" && ImageService.count === 0) {
            ImageService.addEmpty(adapter.screenName)
        }
    }

    onSizeCfgChanged: adapter.applySize()

    Connections {
        target: adapter.service
        ignoreUnknownSignals: true
        function onLoadedChanged() { adapter.prepare() }
    }

    Connections {
        target: NotesService
        enabled: adapter.faceId === "notes"
        function onShownChanged() {
            if (NotesService.loaded && !NotesService.shown)
                Qt.callLater(adapter.prepare)
        }
        function onCountChanged() { Qt.callLater(adapter.normalizeNotes) }
    }

    Connections {
        target: ImageService
        enabled: adapter.faceId === "image"
        function onItemsChanged() {
            if (ImageService.loaded && ImageService.count === 0)
                Qt.callLater(adapter.prepare)
        }
    }

    // ===== the keyboard =====
    // Ryoku's desktop layer takes no keyboard until a hosted widget says it is typing
    // (GlobalStates.widgetTypingOwner, per monitor). A face says so while one of its text fields
    // has the focus; the pointer leaving the face ends it, so the keyboard is never kept away
    // from the windows (upstream's KeysOnPoint: keys only under the pointer).
    readonly property Item focusItem: adapter.Window.activeFocusItem
    readonly property string typingOwner: adapter.screenName + "|" + adapter.prefix

    function ownsEditor(item) {
        if (!item || typeof item.cursorPosition !== "number" || typeof item.readOnly !== "boolean")
            return false
        for (let p = item; p; p = p.parent) {
            if (p === adapter)
                return true
        }
        return false
    }

    readonly property bool typing: adapter.ownsEditor(adapter.focusItem)

    onTypingChanged: {
        if (adapter.typing)
            Stage.GlobalStates.widgetTypingOwner = adapter.typingOwner
        else if (Stage.GlobalStates.widgetTypingOwner === adapter.typingOwner)
            Stage.GlobalStates.widgetTypingOwner = ""
    }

    Component.onDestruction: {
        if (Stage.GlobalStates.widgetTypingOwner === adapter.typingOwner)
            Stage.GlobalStates.widgetTypingOwner = ""
        Host.releaseLyrics(adapter)
    }

    HoverHandler {
        id: hover
        onHoveredChanged: {
            if (!hover.hovered && adapter.typing && adapter.focusItem)
                adapter.focusItem.focus = false
        }
    }

    // ===== the lyrics source picker =====
    // Upstream's shell.qml made it; here one lyrics face hosts it (Host.js), only while open.
    // The face asks for it at its card's spot in its own design pixels, with the card at
    // (0, 0); moved to where Ryoku put the slot on the screen.
    Connections {
        target: LyricsService
        enabled: adapter.faceId === "lyrics"
        function onPickerOpenChanged() {
            if (!LyricsService.pickerOpen || LyricsService.pickerScreen !== adapter.screenName
                    || LyricsService.pickerX < 0)
                return
            const ui = ShellScale.forScreen(adapter.screen)
            if (!(ui > 0))
                return
            LyricsService.pickerX = (adapter.hostX + LyricsService.pickerX * ui * adapter.k) / ui
            LyricsService.pickerY = (adapter.hostY + LyricsService.pickerY * ui * adapter.k) / ui
        }
    }

    LazyLoader {
        active: adapter.faceId === "lyrics" && LyricsService.pickerOpen && Host.claimLyrics(adapter)
        source: Qt.resolvedUrl("../../../modules/tansu/desktopWidgets/LyricsSources.qml")
    }
}
