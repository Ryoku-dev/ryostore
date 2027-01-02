pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import shell.services as Ryoku
import shell.modules.desktop.Singletons as Desktop
import "kit"
import "layout.js" as Layout

// The set: everything about the drawers, once for the whole shell (qml/set).
// Ryoku makes a tile on every monitor (Widget.qml), and the tiles say where the
// drawers are wanted; the windows belong here, so hiding or moving a tile does
// nothing to them. The tile's settings pane and the drawers read and change this.
// The settings are DrawerSettings.qml.
DrawerSettings {
    id: svc

    // ── when it draws ──
    // - A tile that exists is not one in use: Ryoku's widget list loads a real
    //   one as a preview. A monitor counts only if Ryoku has the tile on there.
    // - An update loads from a folder of its own, so it is a second set beside
    //   this one. The one whose folder is no longer in use stops at once, and the
    //   new one starts a turn later.
    // - Quickshell refuses a second IPC handler of a name and never tries again,
    //   so the old one's is switched off, not left to be destroyed later.
    readonly property string prefix: "edgeDrawers"       // the tile's, in roster.json
    property var tiles: []
    function join(tile) { svc.tiles = svc.tiles.concat([tile]); }
    function leave(tile) { svc.tiles = svc.tiles.filter(t => t !== tile); }
    function tileOn(monitor) { return Desktop.Config.get(svc.prefix + "Enabled", monitor) === true; }
    readonly property string folder: Qt.resolvedUrl("../..").toString().replace(/\/*$/, "/")
    readonly property bool current: Ryoku.Shells.contributions("desktopWidgets").some(c => c.itemId === "edge-drawers" && String(c.widgetUrl).startsWith(svc.folder))
    readonly property var wanted: svc.tiles.map(t => t.monitor).filter((m, i, all) => m !== "" && all.indexOf(m) === i && svc.tileOn(m))
    // nothing before the settings are known, or the strips would jump at login
    readonly property bool asked: svc.wanted.length > 0 && svc.current && svc.known
    property bool drawing: false
    property var monitors: []            // where they are drawn, kept while waiting
    readonly property var screens: Quickshell.screens.filter(s => svc.monitors.includes(s.name))
    onWantedChanged: if (svc.wanted.length > 0) svc.monitors = svc.wanted
    onAskedChanged: {
        if (svc.asked) { linger.stop(); Qt.callLater(svc.start); return; }
        if (!svc.drawing || !svc.current) return;
        // a monitor that sleeps or is plugged in again takes its tile along for a
        // moment; one the user turned off is not waited for
        if (svc.monitors.some(svc.tileOn)) linger.restart(); else svc.stop();
    }
    onCurrentChanged: if (!svc.current) svc.stop()
    Timer { id: linger; interval: 5000; onTriggered: if (!svc.asked) svc.stop() }
    function start() {
        if (!svc.asked || svc.drawing) return;
        keeper.active = true;
        svc.keep = keeper.item;
        windows.active = true;
        svc.drawing = true;
        svc.askReserved();
    }
    function stop() {
        linger.stop();
        if (!svc.drawing) return;
        svc.unpeek();
        if (svc.arrangeScreen !== "") svc.endArrange(); else svc.commit();
        svc.keep.flush();                // another version may read them next
        svc.drawing = false;
        windows.active = false;          // before what the drawers show
        keeper.active = false;
    }
    // ── drawers ──
    // To add a drawer: a DrawerCtl here and its defaults below. It starts off;
    // the user places it in the Arrange view.
    DrawerCtl {
        id: todoCtl
        svc: svc
        drawerId: "todo"
        name: "TODO"
        file: "TodoBody.qml"
        given: () => ({ ctl: todoCtl, todos: svc.keep.tasks })
    }
    DrawerCtl {
        id: systemCtl
        svc: svc
        drawerId: "system"
        name: "SYSTEM"
        file: "SystemBody.qml"
        given: () => ({ ctl: systemCtl })
    }
    DrawerCtl {
        id: calendarCtl
        svc: svc
        drawerId: "calendar"
        name: "CALENDAR"
        face: calendarCtl.cfg.stripShows === "time" ? dateFace : null
        file: "CalendarBody.qml"
        given: () => ({ ctl: calendarCtl, events: svc.keep.events, now: Qt.binding(() => clock.date) })
    }
    DrawerCtl {
        id: notesCtl
        svc: svc
        drawerId: "notes"
        name: "NOTES"
        file: "NotesBody.qml"
        given: () => ({ ctl: notesCtl, store: svc.keep.notes })
    }
    DrawerCtl {
        id: trayCtl
        svc: svc
        drawerId: "tray"
        name: "TRAY"
        // no more icons than rows, so that many apps don't take the whole edge
        readonly property var icons: svc.tray.item && trayCtl.cfg.stripShows === "icons" ? svc.tray.item.shown.slice(0, trayCtl.cfg.maxRows) : []
        face: trayCtl.icons.length > 0 ? trayFace : null
        file: "TrayBody.qml"
        given: () => ({ ctl: trayCtl, tray: Qt.binding(() => svc.tray.item), missing: Qt.binding(() => svc.tray.status === Loader.Error) })
    }
    Component { id: dateFace; DateFace { now: clock.date; timeFormat: calendarCtl.cfg.timeFormat; stacked: calendarCtl.cfg.stripLines === "stacked" } }
    Component { id: trayFace; TrayFace { apps: trayCtl.icons } }
    readonly property var drawers: [systemCtl, todoCtl, calendarCtl, notesCtl, trayCtl]

    // ── settings ──
    // Ryoku's own switch for a widget, Ryoku or Original, the same on every monitor
    style: Desktop.Config.get(svc.prefix + "Style", "") === "ryoku" ? "ryoku" : "cyber"
    lead: svc.current
    held: svc.arrangeScreen !== ""
    Binding { target: Theme; property: "style"; value: svc.style; restoreMode: Binding.RestoreNone }
    onProblemChanged: if (svc.problem !== "" && svc.drawing) svc.tell("Edge drawers", svc.problem)

    // a notification, for what would otherwise only show in the pane
    function tell(title, text) { Quickshell.execDetached(["notify-send", "-a", "Edge drawers", title, text]); }

    // ── the tile ──
    // a click on it: a drawer by its id, "arrange", "settings", "command" or "none"
    function tileClicked(monitor) {
        const what = svc.cfg.tile.click, d = svc.drawer(what);
        if (d) { if (svc.drawing) d.toggle(monitor); }
        else if (what === "arrange") svc.arrange();
        else if (what === "settings") svc.openPane();
        // what the user typed, as a keybind would run it
        else if (what === "command" && svc.cfg.tile.command !== "") Quickshell.execDetached(["sh", "-c", svc.cfg.tile.command]);
    }

    // ── layout ──
    readonly property var layout: Layout.normalize(svc.cfg.layout, svc.drawers.map(d => d.drawerId))
    function edgeOf(id) { return Layout.edgeOf(svc.layout, id); }
    function setLayout(l) { svc.set("layout", l); }
    // on goes back to the edge it was last on, if there is room
    function turn(id, on) {
        const all = svc.screens.length > 0 ? svc.screens : Quickshell.screens;
        if (!on) svc.unpeek();
        svc.setLayout(Layout.turn(svc.layout, id, on, svc.fit(Math.min(...all.map(s => s.width)), Math.min(...all.map(s => s.height)))));
        svc.commit();
        if (on) svc.peek(id);
    }
    // ── showing a drawer that was turned on ──
    // It slides out for a moment. Its window is made first, hence the wait. Other
    // settings open nothing: a drawer coming out at each change was confusing.
    property var peeking: null
    function peek(id) {
        const d = svc.drawer(id);
        if (!svc.drawing || svc.arrangeScreen !== "" || !d || !d.isOn || d.isOpen) return;
        if (svc.peeking !== d) svc.unpeek();
        svc.peeking = d;
        if (d.peek === "") peekStart.restart(); else peekEnd.restart();
    }
    function unpeek() { peekStart.stop(); peekEnd.stop(); if (svc.peeking) svc.peeking.peek = ""; svc.peeking = null; }
    Timer { id: peekStart; interval: 200; onTriggered: { svc.peeking.peek = svc.focusedScreenName(); peekEnd.restart(); } }
    Timer { id: peekEnd; interval: 1700; onTriggered: svc.unpeek() }

    // where each drawer's strip is on `edge`, `length` px long
    function segmentsOn(edge, length) {
        const e = svc.layout[edge];
        return Layout.segments(e, e.items.map(id => svc.drawer(id).stripLength), length);
    }
    // how far edits may go on a screen of the given size (see layout.js)
    function fit(w, h) {
        const f = { length: {}, sizes: {} };
        for (const e of Layout.EDGES) {
            f.length[e] = Layout.vertical(e) ? h : w;
            f.sizes[e] = {};
            for (const d of svc.drawers) f.sizes[e][d.drawerId] = d.stripLength;
        }
        return f;
    }

    // ── the frame's rim ──
    // how far a drawer on `edge` reaches over reserved space (layout.js). Only
    // Hyprland tells what is reserved; on other compositors this is 0.
    function rimOn(screen, edge) {
        const rails = Ryoku.Config.normalizedFrameBars ? Ryoku.Config.normalizedFrameBars.rails : null;
        return Layout.rim(svc.reservedOn(screen), edge, rails ? rails[edge] : null);
    }
    // px on the left, top, right and bottom, or null
    function reservedOn(screen) {
        const m = Hyprland.monitorFor(screen);
        return m && m.lastIpcObject && m.lastIpcObject.reserved || null;
    }
    // Hyprland doesn't say when reserved space changes, so it is asked after
    // anything that may have: a layer opened or closed, the bars were edited,
    // or a drawer's edge changed length (Drawer.qml). Ryoku slides the change
    // in over 250 ms, hence the wait.
    function askReserved() { askTimer.restart(); }
    Timer { id: askTimer; interval: 500; onTriggered: Hyprland.refreshMonitors() }
    Connections {
        target: Ryoku.Config
        function onNormalizedFrameBarsChanged() { svc.askReserved(); }
    }
    // counts the times the frame's window opened: on a new monitor, or when
    // the bar style changes. It then lies above the drawers (Drawer.qml).
    property int frameOpened: 0
    Connections {
        target: Hyprland
        enabled: svc.drawing
        function onRawEvent(event) {
            if (["openlayer", "closelayer", "configreloaded"].indexOf(event.name) < 0) return;
            svc.askReserved();
            if (event.name === "openlayer" && event.data === "ryoku-frame") svc.frameOpened++;
        }
    }

    // ── the Arrange view ──
    // shown on one screen; leaving it saves
    property string arrangeScreen: ""
    function arrange() {
        if (!svc.drawing) return;        // there is nothing to show it on
        svc.unpeek();
        for (const d of svc.drawers) d.close();
        svc.arrangeScreen = svc.focusedScreenName();
    }
    function endArrange() {
        svc.arrangeScreen = "";
        svc.commit();
    }

    // the tile's settings pane, which opens though the tile is hidden
    function openPane() { Ryoku.ShellState.requestWidgetCustomize(svc.focusedScreenName(), svc.prefix); }

    // ── what the drawers keep ──
    // read when the drawers are first drawn and let go when they stop, so a set
    // that comes back can't hold notes or tasks from before
    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/ryoku/subshells/edge-drawers"
    property var keep: null
    readonly property var tray: svc.keep ? svc.keep.tray : ({ item: null, status: Loader.Null })
    Loader {
        id: keeper
        active: false
        sourceComponent: Component {
            Item {
                readonly property alias tasks: tasks
                readonly property alias events: calendarEvents
                readonly property alias notes: notes
                readonly property alias tray: trayItems
                function flush() { if (notes.ready) { notes.writeDrafts(); noteFiles.finish(); } }
                TaskStore { id: tasks; on: todoCtl.isOn; stateDir: svc.stateDir; home: Quickshell.env("HOME"); chosen: todoCtl.cfg.folder }
                EventStore { id: calendarEvents; on: calendarCtl.isOn; dir: svc.stateDir }
                NoteFiles { id: noteFiles }
                NoteStore {
                    id: notes
                    on: notesCtl.isOn
                    files: noteFiles
                    home: Quickshell.env("HOME")
                    stateDir: svc.stateDir
                    chosen: notesCtl.cfg.folder
                }
                // by file name, so that a Quickshell without a tray breaks only this drawer
                Loader {
                    id: trayItems
                    readonly property bool on: trayCtl.isOn
                    onOnChanged: trayItems.fill()
                    onStatusChanged: if (trayItems.status === Loader.Error) trayCtl.failed = true
                    Component.onCompleted: trayItems.fill()
                    function fill() { if (trayItems.on) trayItems.setSource("TrayItems.qml", { dir: svc.stateDir }); else trayItems.source = ""; }
                }
            }
        }
    }
    SystemClock { id: clock; precision: SystemClock.Minutes; enabled: svc.drawing && calendarCtl.isOn }

    // ── open state ──
    property int turns: 0                // how often a drawer came to the front
    function drawer(name) { return svc.drawers.find(d => d.drawerId === name) || null; }
    function closeKeyed(except) {
        for (const d of svc.drawers) if (d.drawerId !== except && d.mode === "key") d.close();
    }
    function closeInUse(except) {
        for (const d of svc.drawers) if (d.drawerId !== except && d.inUse) d.close();
    }
    function focusedScreenName() {
        const m = Hyprland.focusedMonitor, shown = svc.screens.map(s => s.name);
        // a monitor without the tile has no drawers to open
        if (m && m.name && (shown.length === 0 || shown.includes(m.name))) return m.name;
        return shown[0] || (Quickshell.screens.length > 0 ? Quickshell.screens[0].name : "");
    }

    Loader {
        id: windows
        active: false
        sourceComponent: Component {
            Item {
                // every drawer, loaded while it is on an edge; a layout edit
                // moves a drawer's windows, it does not rebuild them
                Repeater {
                    model: svc.drawers
                    delegate: Loader {
                        id: slot
                        required property var modelData
                        active: slot.modelData.isOn
                        sourceComponent: Component {
                            Variants {
                                model: svc.screens
                                Drawer {
                                    ctl: slot.modelData
                                    svc: svc
                                }
                            }
                        }
                    }
                }
                Variants {
                    model: Quickshell.screens.filter(s => s.name === svc.arrangeScreen)
                    ArrangeView { svc: svc }
                }
            }
        }
    }
    IpcHandler {
        enabled: svc.drawing
        target: "edgeDrawers"
        function toggle(name: string): void { const d = svc.drawer(name); if (d) d.toggle(); }
        function open(name: string): void { const d = svc.drawer(name); if (d) d.open(svc.focusedScreenName(), "key"); }
        function close(name: string): void { const d = svc.drawer(name); if (d) d.close(); }
        function settings(name: string): void { const d = svc.drawer(name); if (d) d.openSettings(); }
        function state(name: string): string { const d = svc.drawer(name); return !d ? "unknown" : d.mode === "" ? "closed" : d.mode; }
        function arrange(): void { if (svc.arrangeScreen) svc.endArrange(); else svc.arrange(); }
    }
}
