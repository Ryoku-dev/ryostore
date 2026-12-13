pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../modules/common"

// Ryoku adapter: Ryoku's Stage Editor arranges the desktop, so upstream's Edit Desktop
// mode (the desktop shrinking into a card above a shelf of widgets) never starts here:
// `active` is always false, nothing is being edited on any monitor, and every window's
// transform (scaleFor / xFor / yFor) is the plain desktop. open() and toggle() open
// Ryoku's Stage Editor on its widgets section instead.
//
// What stays live, because the widgets read it on the normal desktop too:
//   - which monitor a widget lives on (homeScreen / homeOf) and taking a widget off a
//     monitor (removeFrom), as upstream does them;
//   - "Lock all" (widgetsLocked, saved by scripts/state/edit-state.sh): whether widgets can
//     be dragged on the normal desktop;
//   - the compact-windows switch (perf.lowEnd).
Singleton {
    id: root

    // ===== state =====
    readonly property bool active: false
    readonly property string screenName: ""
    readonly property real progress: 0
    readonly property bool menuOpen: false
    readonly property var sharedScreens: []

    // The shelf's sizes (the card arithmetic below still reads them).
    readonly property real trayHeight: 220
    readonly property real frameWidth: 14
    readonly property real cardRadius: 22
    readonly property real gap: 22

    function editing(name) {
        return false
    }

    // ===== the shelf's tab =====
    property string requestedTab: "widgets"
    property int tabSerial: 0
    readonly property string currentTab: "widgets"

    function showTab(tab) {
        root.requestedTab = tab
        root.tabSerial = root.tabSerial + 1
    }

    // ===== the selected widget =====
    readonly property string editTarget: ""

    function select(id) {
    }

    // A one-shot "look here": the widget with this id flashes its outline.
    property string pingId: ""
    property int pingSerial: 0

    function ping(id) {
        root.pingId = id
        root.pingSerial = root.pingSerial + 1
    }

    // ===== what each widget looks like =====
    property var previewUrls: ({})
    property var previewSizes: ({})

    function setPreview(id, url, w, h) {
        const u = Object.assign({}, root.previewUrls)
        const z = Object.assign({}, root.previewSizes)
        if (url === "") {
            delete u[id]
            delete z[id]
        } else {
            u[id] = url
            z[id] = { w: w, h: h }
        }
        root.previewUrls = u
        root.previewSizes = z
    }

    // ===== the widgets =====
    // The monitor a widget really lives on: the one it was last dropped on, or
    // the first one if that is not plugged in (or it never was dropped).
    function homeScreen(saved) {
        for (const s of Quickshell.screens) {
            if (s.name === saved)
                return saved
        }
        // (the monitor chosen as the default one, else the first: DesktopMonitors.qml)
        return DesktopMonitors.fallbackName
    }

    readonly property var cloneIds: ["clock", "usercard", "weathercard", "calendarcard", "palettecard", "lyrics"]

    function cloneable(id) {
        return root.cloneIds.indexOf(id) >= 0
    }

    function svcOf(id) {
        if (id === "clock")
            return ClockService
        if (id === "usercard")
            return UserCardService
        if (id === "weathercard")
            return WeatherCardService
        if (id === "calendarcard")
            return CalendarCardService
        if (id === "palettecard")
            return PaletteService
        if (id === "lyrics")
            return LyricsService
        return null
    }

    // The monitor the main copy is on.
    function homeOf(id) {
        const s = root.svcOf(id)
        return s ? root.homeScreen(s.screenName) : ""
    }

    // Take the widget off monitor `here`. The last monitor it is on switches it off. When it
    // is the main copy that goes and there are copies, one of them becomes the main copy (it
    // keeps its spot).
    function removeFrom(id, here) {
        const svc = root.svcOf(id)
        if (!svc)
            return
        if (root.homeOf(id) !== here) {
            WidgetClones.remove(id, here)
            return
        }
        // (a copy saved for the monitor the main copy is on is a leftover)
        WidgetClones.remove(id, here)
        const others = WidgetClones.screens[id] || []
        if (others.length === 0) {
            svc.setShown(false)
            return
        }
        const to = others[0]
        const p = WidgetClones.spot(id, to)
        WidgetClones.remove(id, to)
        svc.setPosition(p ? p.x : -1, p ? p.y : -1, to, p ? p.scale : 0)
        WidgetClones.rebuild()
    }

    // On the card being edited right now: nothing ever is.
    function widgetOn(id) {
        return false
    }

    // ===== Lock all =====
    property bool widgetsLocked: true
    property bool lockLoaded: false
    readonly property bool desktopDragAllowed: !root.widgetsLocked && root.screenName === ""

    function setWidgetsLocked(value) {
        root.widgetsLocked = value
        if (root.lockLoaded)
            lockSaver.save(JSON.stringify({ widgetsLocked: root.widgetsLocked }))
    }

    function toggleWidgetsLocked() {
        root.setWidgetsLocked(!root.widgetsLocked)
    }

    readonly property string lockScript: Directories.script("state/edit-state.sh")

    function restoreLock(text) {
        try {
            const s = JSON.parse(text)
            if (typeof s.widgetsLocked === "boolean")
                root.widgetsLocked = s.widgetsLocked
        } catch (e) {
            // No file yet (first run) or an unreadable one: stay locked.
        }
        root.lockLoaded = true
    }

    // Runs once, at startup.
    Process {
        running: true
        command: ["sh", root.lockScript, "load"]
        stdout: StdioCollector {
            onStreamFinished: root.restoreLock(text)
        }
    }

    // Fire-and-forget save that never drops the last state (same as the
    // widgets' services).
    Process {
        id: lockSaver

        property var pending: null

        function save(json) {
            if (lockSaver.running) {
                lockSaver.pending = json
                return
            }
            lockSaver.pending = null
            lockSaver.exec(["sh", root.lockScript, "save", json])
        }

        onExited: {
            if (lockSaver.pending !== null) {
                const json = lockSaver.pending
                lockSaver.pending = null
                lockSaver.exec(["sh", root.lockScript, "save", json])
            }
        }
    }

    // ===== the transform each window applies (the plain desktop) =====
    function progressFor(name) {
        return root.editing(name) ? root.progress : 0
    }

    function cardRect(w, h, ui) {
        const pad = (root.gap + root.frameWidth) * ui
        let l = pad
        let t = pad
        let r = w - pad
        let b = h - pad
        b -= root.trayHeight * ui
        const vw = Math.max(1, r - l)
        const vh = Math.max(1, b - t)
        const s = Math.max(0.05, Math.min(vw / Math.max(1, w), vh / Math.max(1, h)))
        return { x: l + (vw - w * s) / 2, y: t + (vh - h * s) / 2, s: s }
    }

    function scaleFor(name, w, h, ui) {
        const p = root.progressFor(name)
        return 1 + (root.cardRect(w, h, ui).s - 1) * p
    }

    function xFor(name, w, h, ui) {
        return root.cardRect(w, h, ui).x * root.progressFor(name)
    }

    function yFor(name, w, h, ui) {
        return root.cardRect(w, h, ui).y * root.progressFor(name)
    }

    // ===== opening and closing: Ryoku's Stage Editor =====
    function open(screen, tab) {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "widgets"])
    }

    function toggle() {
        root.open("", "")
    }

    function close() {
    }

    function openMenu(screen, x, y) {
    }

    function closeMenu() {
    }

    // The compact-windows switch: Low-end mode (Settings -> Desktop -> Low-end mode,
    // `perf.lowEnd`) turns it on; the ipc call overrides it until the next reload.
    property var compactOverride: undefined
    readonly property bool compactWindows: root.compactOverride !== undefined
        ? !!root.compactOverride : SettingsService.flag("perf.lowEnd")

    // ===== ipc =====
    IpcHandler {
        target: "tansu-desktopedit"

        function compactwindows(on: bool): void {
            root.compactOverride = on;
        }

        function toggle(): void {
            root.toggle();
        }

        function open(): void {
            root.open("", "");
        }

        function close(): void {
            root.close();
        }
    }
}
