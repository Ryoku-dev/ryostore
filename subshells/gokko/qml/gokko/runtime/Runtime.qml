pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import "../../macshell"
import "../../macshell/CaptureGate.js" as CaptureGate

// Gokko's stand-in for MacShell's shell.qml: the one shared hub MacBar, MacDock,
// ClockApp and AboutApp read through their `hub` property. It keeps upstream's
// member names and capture gating, but reads windows through the Wm-backed
// Hyprland facade, the wallpaper from Ryogami, notifications from Ryoku's
// server, and colours and light/dark from Ryoku Settings. Each part loads only
// while one of Gokko's entries uses it.
Singleton {
    // Not `hub`: inside `MacBar { hub: ... }` that name is MacBar's own property,
    // so `hub: hub` would hand every part null.
    id: runtime

    // ── who uses which part (entries count themselves in and out) ──
    property int barUsers: 0
    readonly property url enhancementSource: Qt.resolvedUrl("../enhanced/Enhanced.qml")
    readonly property url widgetMaterialUrl: Qt.resolvedUrl("../widgets/WidgetMaterial.qml")
    property bool restoreEnhancement: false
    readonly property bool supportsEnhancement: fullUsers > 0 && Ryoku.Dock.design === "gokko-dock"
        && !!String(enhancementSource)
    property int dockUsers: 0
    property int dockShown: 0
    property int launcherUsers: 0
    property int clipboardUsers: 0
    property int sidebarUsers: 0
    property int wallpaperUsers: 0
    property int switcherUsers: 0
    property int osdUsers: 0
    property int fullUsers: 0
    property bool settingsRequested: false

    readonly property bool spotlightWanted: launcherUsers > 0 || clipboardUsers > 0
    // Parts drawn on MacBar's per-screen windows that are not the bar itself.
    readonly property bool layerWanted: sidebarUsers > 0 || wallpaperUsers > 0 || switcherUsers > 0 || osdUsers > 0
    readonly property bool barWanted: barUsers > 0 || dockUsers > 0 || spotlightWanted || layerWanted || fullUsers > 0 || settingsRequested

    // ── the parts, under the names MacShell's files use ──
    readonly property var bar: barLoader.item
    readonly property var dock: dockLoader.item
    readonly property var clock: clockLoader.item
    readonly property var about: aboutLoader.item
    // Ryoku's desktop holds the Gokko faces; WidgetsHost lists them and hands
    // arranging to Ryoku's Stage Editor (see WidgetsHost.qml).
    readonly property var widgets: widgetsLoader.item
    readonly property var desktop: desktopLoader.item
    function openSettings(pane) {
        runtime.settingsRequested = true;
        if (runtime.dock)
            runtime.dock.openPrefs(pane);
    }

    FontLoader { id: uiFontLoader; source: Qt.resolvedUrl("../../macshell/assets/fonts/OpenRunde-Regular.otf") }
    FontLoader { id: uiBoldFontLoader; source: Qt.resolvedUrl("../../macshell/assets/fonts/OpenRunde-Semibold.otf") }
    readonly property string boldFontFamily: uiBoldFontLoader.status === FontLoader.Ready ? uiBoldFontLoader.name : "Open Runde Semibold"

    // ── the wallpaper the glass refracts: Ryogami's, resolved to a still image ──
    readonly property string wallpaperInput: String(Ryoku.Session.wallpaper || "")
    // This module loads through the store's module link, so a path relative to
    // it would leave the qml folder; bin/ is found from the item's own folder.
    readonly property var gokkoItem: Ryoku.Shells.item("gokko")
    readonly property string wallpaperResolver: runtime.gokkoItem && runtime.gokkoItem.dir
        ? runtime.gokkoItem.dir + "/bin/resolve-wallpaper.sh" : ""
    property string hostWallpaper: ""
    readonly property var wallpaperMap: runtime.hostWallpaper === "" ? ({}) : ({ "wallpaper.default": runtime.hostWallpaper })
    // MacShell asks for a fresh lookup; Ryogami's wallpaper is already followed live.
    function refreshWallpaper() {
    }
    function resolvePoster() {
        if (posterProc.running)
            posterProc.running = false;
        if (runtime.wallpaperInput === "" || runtime.wallpaperResolver === "") {
            runtime.hostWallpaper = "";
            return;
        }
        posterProc.command = ["sh", runtime.wallpaperResolver, runtime.wallpaperInput, Ryoku.Session.livePoster];
        posterProc.running = true;
    }
    onWallpaperInputChanged: runtime.resolvePoster()
    onWallpaperResolverChanged: runtime.resolvePoster()
    Component.onCompleted: {
        runtime.resolvePoster();
        Qt.callLater(() => runtime.created = true);
    }
    Process {
        id: posterProc
        stdout: StdioCollector {
            onStreamFinished: runtime.hostWallpaper = text.trim().split("\n")[0] || ""
        }
        stderr: StdioCollector {
            onStreamFinished: if (text.trim() !== "") console.warn("[gokko] wallpaper:", text.trim())
        }
    }

    // set by MacBar / MacDock (Binding elements) when their glass needs live data
    property bool barWantsGeo: false
    property bool dockWantsGeo: false
    property bool barWantsWallpaper: false
    property bool dockWantsWallpaper: false
    property bool widgetsWantWallpaper: false

    // ── screen recording / screen sharing: the window captures sit out (upstream shell.qml) ──
    property bool captureQuiet: false
    readonly property bool wantQuiet: runtime.bar ? (runtime.bar.recording || runtime.bar.privacy.share.length > 0) : false
    onWantQuietChanged: {
        if (wantQuiet) {
            quietRelease.stop();
            captureQuiet = true;
        } else {
            quietRelease.restart();
        }
    }
    Timer { id: quietRelease; interval: 1500; onTriggered: runtime.captureQuiet = false }

    readonly property bool gaming: runtime.bar ? runtime.bar.gaming : false
    readonly property bool windowCapture: runtime.dock ? runtime.dock.windowCapture : false
    property bool churn: false
    readonly property bool captureHold: churn || !windowCapture || gaming
    readonly property bool glassHold: (churn && Quickshell.env("MACSHELL_CHURNPAUSE") !== "0") || storm || preClose || gaming
    property bool captureCut: false
    property bool storm: false
    Timer {
        interval: 250
        repeat: true
        running: runtime.barWantsGeo || runtime.dockWantsGeo
        onTriggered: {
            if (CaptureGate.recentFails(2000) >= 5) {
                stormEnd.restart();
                if (!runtime.storm)
                    runtime.storm = true;
            }
        }
    }
    Timer { id: stormEnd; interval: 1200; onTriggered: runtime.storm = false }
    readonly property bool barHold: preClose || gaming || (churn && Quickshell.env("MACSHELL_CHURNPAUSE") === "1")
    readonly property bool previewHold: !windowCapture || storm || preClose || gaming
    property var closingWins: ({})
    onCaptureHoldChanged: {
        if (captureHold) {
            cutDelay.restart();
        } else {
            cutDelay.stop();
            captureCut = false;
        }
    }
    Timer { id: cutDelay; interval: 500; onTriggered: runtime.captureCut = true }
    Timer { id: closingForget; interval: 3000; onTriggered: runtime.closingWins = ({}) }
    Timer { id: churnRelease; interval: 350; onTriggered: runtime.churn = false }

    // ── closing on purpose: go quiet first, then close ──
    property bool preClose: false
    property var preCloseQueue: []
    Timer {
        id: preCloseT
        interval: 150
        onTriggered: {
            const queue = runtime.preCloseQueue;
            runtime.preCloseQueue = [];
            for (let i = 0; i < queue.length; i++) {
                try {
                    queue[i]();
                } catch (err) {
                    console.log("[macshell] close:", err);
                }
            }
            preCloseDone.restart();
        }
    }
    Timer { id: preCloseDone; interval: 250; onTriggered: if (runtime.preCloseQueue.length === 0) runtime.preClose = false }
    function closeQuietly(fn) {
        runtime.preClose = true;
        preCloseDone.stop();
        const queue = runtime.preCloseQueue.slice();
        queue.push(fn);
        runtime.preCloseQueue = queue;
        preCloseT.restart();
    }

    // ── window capture gate (shared by the Menu Bar and the Dock glass) ──
    property int tlTick: 0
    property var tlState: ({ "ready": {}, "last": 0, "next": 0 })
    Timer { id: tlYoung; onTriggered: { runtime.tlState.next = 0; runtime.tlTick++; } }
    Timer { id: tlDebounce; interval: 120; onTriggered: { runtime.tlPrune(); runtime.tlSeed(); runtime.tlTick++; } }
    function tlArm() {
        const d = runtime.tlState.next - Date.now();
        tlYoung.interval = Math.max(10, d) + 15;
        tlYoung.restart();
    }
    function tlPrune() {
        const ts = Hyprland.toplevels.values, live = {};
        for (let i = 0; i < ts.length; i++)
            live[ts[i].address] = true;
        for (const k in runtime.tlState.ready)
            if (!live[k])
                delete runtime.tlState.ready[k];
    }
    function tlSeed() {
        const ts = Hyprland.toplevels.values, st = runtime.tlState, now = Date.now();
        for (let i = 0; i < ts.length; i++) {
            const a = ts[i].address;
            if (st.ready[a] === undefined) {
                st.ready[a] = Math.max(now + 100, st.last + 70);
                st.last = st.ready[a];
            }
        }
    }
    function tlFor(addr) {
        const a = String(addr).replace(/^0x/, "");
        const ts = Hyprland.toplevels.values;
        for (let i = 0; i < ts.length; i++) {
            if (ts[i].address !== a)
                continue;
            const st = runtime.tlState, now = Date.now();
            if (st.ready[a] === undefined) {
                st.ready[a] = Math.max(now + 100, st.last + 70);
                st.last = st.ready[a];
            }
            if (st.ready[a] > now) {
                if (st.next === 0 || st.ready[a] < st.next) {
                    st.next = st.ready[a];
                    Qt.callLater(runtime.tlArm);
                }
                return null;
            }
            return ts[i].wayland;
        }
        return null;
    }

    // ── window + monitor geometry for the Liquid Glass backdrops ──
    // Wm streams its state, so the geometry is re-read when it changes instead
    // of being polled; the fingerprint keeps a retitled window from re-syncing
    // every backdrop.
    property var monData: []
    property var glassClients: []
    property string geoLast: ""
    property string lastActive: ""
    readonly property bool geoWanted: runtime.barWantsGeo || runtime.dockWantsGeo
    onGeoWantedChanged: if (geoWanted) runtime.kickGeo()
    function readGeometry() {
        if (!runtime.geoWanted)
            return;
        const ts = Hyprland.toplevels.values, ms = Hyprland.monitors.values, cl = [], mo = [];
        for (let i = 0; i < ts.length; i++) {
            const o = ts[i].lastIpcObject;
            if (o && o.address !== undefined)
                cl.push(o);
        }
        for (let i = 0; i < ms.length; i++) {
            const m = ms[i].lastIpcObject;
            if (m && m.name !== undefined)
                mo.push(m);
        }
        runtime.tlSeed();
        let key = "";
        for (const m of mo)
            key += m.name + "," + m.x + "," + m.y + "," + m.width + "," + m.height + "," + m.scale + ","
                + (m.activeWorkspace ? m.activeWorkspace.id : 0) + ";";
        key += "|";
        for (const c of cl)
            key += c.address + "," + c.at + "," + c.size + "," + (c.workspace ? c.workspace.id : 0) + ","
                + c.monitor + "," + (c.floating ? 1 : 0) + "," + c.fullscreen + ";";
        if (key === runtime.geoLast)
            return;
        runtime.geoLast = key;
        runtime.monData = mo;
        runtime.glassClients = cl;
    }
    function kickGeo() {
        runtime.geoLast = "";
        tlDebounce.restart();
        Qt.callLater(runtime.readGeometry);
    }
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            const en = event.name;
            if (en === "openwindow" || en === "closewindow") {
                runtime.churn = true;
                churnRelease.restart();
            }
            if (en === "closewindow") {
                const cw = {}, a = String(event.data).replace(/^0x/, "");
                for (const k in runtime.closingWins)
                    cw[k] = true;
                cw[a] = true;
                runtime.closingWins = cw;
                closingForget.restart();
            }
            if (en === "windowtitlev2")
                return;
            if (en === "activewindowv2") {
                if (event.data === runtime.lastActive)
                    return;
                runtime.lastActive = event.data;
            }
            tlDebounce.restart();
            Qt.callLater(runtime.readGeometry);
        }
    }

    // ── Ryoku drives these MacShell settings while Gokko is in use ──
    // `heldSettings` keeps each file's own values, so MacShell's save writes
    // them back instead of Ryoku's.
    property var heldSettings: ({})
    property var heldDockSettings: ({})
    readonly property var barDefaults: ({
        "barEnabled": true, "spotlightEnabled": true, "ccEnabled": true, "notificationsEnabled": true, "launcher": "",
        "accent": "#0a84ff", "darkMode": true, "appearanceMode": "dark", "wallpaperPath": "",
        "nightOn": false, "keepAwake": false, "dnd": false
    })
    readonly property var dockDefaults: ({
        "dockEnabled": true, "accent": "#0A84FF", "darkMode": true, "appearanceMode": "dark", "wallpaperPath": ""
    })
    function held(json, defaults) {
        const out = {};
        let saved = {};
        try {
            saved = JSON.parse(json) || {};
        } catch (e) {
            saved = {};
        }
        for (const k in defaults)
            out[k] = saved[k] !== undefined ? saved[k] : defaults[k];
        return out;
    }
    FileView {
        path: Quickshell.env("HOME") + "/.config/macbar/settings.json"
        blockLoading: true
        printErrors: false
        onLoaded: runtime.heldSettings = runtime.held(text(), runtime.barDefaults)
        onLoadFailed: runtime.heldSettings = runtime.held("{}", runtime.barDefaults)
    }
    FileView {
        path: Quickshell.env("HOME") + "/.config/macdock/settings.json"
        blockLoading: true
        printErrors: false
        onLoaded: {
            runtime.heldDockSettings = runtime.held(text(), runtime.dockDefaults);
            runtime.restoreEnhancement = runtime.held(text(), {enhancedCustomization:false}).enhancedCustomization === true;
        }
        onLoadFailed: runtime.heldDockSettings = runtime.held("{}", runtime.dockDefaults)
    }

    readonly property var barHolds: ({
        "barEnabled": runtime.barUsers > 0,
        "spotlightEnabled": runtime.spotlightWanted,
        "launcher": runtime.launcherUsers > 0 ? "" : "ryoku-shell launcher",
        "ccEnabled": runtime.barUsers > 0 || runtime.sidebarUsers > 0,
        "notificationsEnabled": runtime.barUsers > 0,
        "osdReady": runtime.osdUsers > 0,
        "accent": MacHost.appliedAccent || String(Ryoku.Theme.primary),
        "darkMode": Ryoku.Theme.dark,
        "appearanceMode": MacHost.autoAppearance ? "auto" : (Ryoku.Theme.dark ? "dark" : "light"),
        "wallpaperPath": runtime.hostWallpaper,
        "nightOn": Ryoku.Nightlight.on,
        "keepAwake": Ryoku.Flags.keepAwake,
        "dnd": Ryoku.Flags.dnd
    })
    readonly property var dockHolds: ({
        "dockEnabled": runtime.dockUsers > 0 && runtime.dockShown > 0,
        "accent": MacHost.appliedAccent || String(Ryoku.Theme.primary),
        "darkMode": Ryoku.Theme.dark,
        "appearanceMode": MacHost.autoAppearance ? "auto" : (Ryoku.Theme.dark ? "dark" : "light"),
        "wallpaperPath": runtime.hostWallpaper
    })
    onBarChanged: {
        if (!runtime.bar)
            runtime.barRequests = ({});
        runtime.hold(runtime.bar, runtime.barHolds);
    }
    onDockChanged: runtime.hold(runtime.dock, runtime.dockHolds)
    // Applied from creation on, so MacShell's own load is re-held key by key
    // and nothing it would have shown for a frame appears.
    function hold(target, holds) {
        if (!target)
            return;
        for (const k in holds) {
            if (k === "wallpaperPath" && holds[k] === "")
                continue;
            if (String(target[k]) !== String(holds[k]))
                target[k] = holds[k];
        }
    }
    function holdAll() {
        runtime.hold(runtime.bar, runtime.barHolds);
        runtime.hold(runtime.dock, runtime.dockHolds);
    }
    onBarHoldsChanged: runtime.hold(runtime.bar, runtime.barHolds)
    onDockHoldsChanged: runtime.hold(runtime.dock, runtime.dockHolds)

    // MacBar builds its per-output windows (Spotlight, the Control Center, the
    // switcher) only once its settings have loaded, and a request sent before
    // then reaches no window. Each entry's latest request waits here, keyed by
    // the entry, so a hide that follows a pending show replaces it.
    readonly property bool barReady: runtime.bar !== null && runtime.bar.settingsReady === true
    property var barRequests: ({})
    function withBar(key, fn) {
        if (runtime.barReady && Object.keys(runtime.barRequests).length === 0) {
            fn(runtime.bar);
            return;
        }
        const next = Object.assign({}, runtime.barRequests);
        next[key] = fn;
        runtime.barRequests = next;
        if (runtime.barReady)
            Qt.callLater(runtime.flushBarRequests);
    }
    function flushBarRequests() {
        if (!runtime.barReady)
            return;
        const pending = runtime.barRequests;
        runtime.barRequests = ({});
        for (const key in pending)
            pending[key](runtime.bar);
    }
    // after MacBar's windows for the new settings exist and the holds are back
    onBarReadyChanged: if (runtime.barReady) Qt.callLater(runtime.flushBarRequests)
    Connections {
        target: runtime.bar
        ignoreUnknownSignals: true
        function onSettingsReadyChanged() { runtime.holdAll(); }
        function onBarEnabledChanged() { runtime.holdAll(); }
        function onSpotlightEnabledChanged() { runtime.holdAll(); }
        function onLauncherChanged() { runtime.holdAll(); }
        function onCcEnabledChanged() { runtime.holdAll(); }
        function onNotificationsEnabledChanged() { runtime.holdAll(); }
        function onOsdReadyChanged() { runtime.holdAll(); }
        function onAccentChanged() { runtime.holdAll(); }
        function onDarkModeChanged() { runtime.holdAll(); }
        function onAppearanceModeChanged() { runtime.holdAll(); }
        function onWallpaperPathChanged() { runtime.holdAll(); }
        function onNightOnChanged() { runtime.holdAll(); }
        function onKeepAwakeChanged() { runtime.holdAll(); }
        function onDndChanged() { runtime.holdAll(); }
    }
    Connections {
        target: runtime.dock
        ignoreUnknownSignals: true
        function onSettingsReadyChanged() { runtime.holdAll(); }
        function onDockEnabledChanged() { runtime.holdAll(); }
        function onAccentChanged() { runtime.holdAll(); }
        function onDarkModeChanged() { runtime.holdAll(); }
        function onAppearanceModeChanged() { runtime.holdAll(); }
        function onWallpaperPathChanged() { runtime.holdAll(); }
    }

    // ── Game Mode: Ryoku's, so a switch made in Ryoku shows in MacShell ──
    Connections {
        target: Ryoku.Flags
        function onGameModeChanged() {
            if (!runtime.bar || runtime.bar.gaming === Ryoku.Flags.gameMode)
                return;
            runtime.bar.gamingMode = Ryoku.Flags.gameMode;
            if (!Ryoku.Flags.gameMode)
                runtime.bar.gamingAutoActive = false;
        }
    }

    // ── notifications: Ryoku keeps the server; the bar draws what arrives ──
    property var bridgedNotifications: ({})
    readonly property double bridgeStartedAt: Date.now()
    function syncNotifications() {
        if (!runtime.bar || runtime.barUsers === 0 || !runtime.bar.notificationsEnabled)
            return;
        const tracked = Ryoku.Notifs.tracked || [];
        for (const n of tracked) {
            const key = String(n.id);
            if (runtime.bridgedNotifications[key])
                continue;
            runtime.bridgedNotifications[key] = true;
            if (Number(Ryoku.Notifs.arrivalMs[n.id] || 0) >= runtime.bridgeStartedAt)
                runtime.bar.notifReceive(n);
        }
    }
    Connections {
        target: Ryoku.Notifs
        function onTrackedChanged() { runtime.syncNotifications(); }
    }

    // ── the parts ──
    Loader {
        id: barLoader
        active: runtime.barWanted
        sourceComponent: MacBar { hub: runtime }
    }
    Loader {
        id: dockLoader
        active: runtime.dockUsers > 0 || runtime.settingsRequested || (runtime.supportsEnhancement && runtime.restoreEnhancement)
        sourceComponent: MacDock { hub: runtime; bar: runtime.bar }
    }
    Loader {
        id: clockLoader
        active: runtime.barUsers > 0 && runtime.bar !== null
        sourceComponent: ClockApp {
            id: clockApp
            hub: runtime
            appEnabled: clockApp.manualOverride ? clockApp.manualVal : runtime.bar.clockAppEnabled
        }
    }
    // Made once this singleton exists: WidgetsHost is a FaceHost, which reads Runtime.
    property bool created: false
    Loader {
        id: widgetsLoader
        active: runtime.created
        sourceComponent: WidgetsHost {}
    }
    // MacShell's desktop icons (files, folders and app shortcuts in the XDG
    // Desktop folder): part of the complete desktop, while Dock Preferences ›
    // Desktop & Dock › Desktop Icons is on.
    Loader {
        id: desktopLoader
        active: runtime.fullUsers > 0 && runtime.dock !== null && runtime.dock.desktopIcons === true
        sourceComponent: Desktop { hub: runtime }
    }
    Loader {
        id: aboutLoader
        active: runtime.barUsers > 0
        sourceComponent: AboutApp { hub: runtime }
    }

    // ── upstream shell.qml's IPC, prefixed so it never meets another item's ──
    IpcHandler {
        target: "macshell-settings"
        function open(): void { runtime.openSettings("general"); }
        function toggle(): void {
            runtime.settingsRequested = true;
            if (runtime.dock)
                runtime.dock.togglePrefs("general");
        }
        function pane(id: string): void { runtime.openSettings(id); }
    }
    IpcHandler {
        target: "macshell-clock"
        function open(): void { if (runtime.clock) runtime.clock.open(); }
        function tab(name: string): void { if (runtime.clock) runtime.clock.open(name); }
        function stop(): void { if (runtime.clock) runtime.clock.stopRing(); }
        function snooze(): void { if (runtime.clock) runtime.clock.snooze(); }
    }
    IpcHandler {
        target: "macshell-about"
        function open(): void { if (runtime.about) runtime.about.open(); }
        function close(): void { if (runtime.about) runtime.about.close(); }
        function toggle(): void { if (runtime.about) runtime.about.toggle(); }
    }
    IpcHandler {
        target: "macshell-notifications"
        function open(): void { if (runtime.bar) runtime.bar.notifPopRequest(true); }
        function close(): void { if (runtime.bar) runtime.bar.notifPopRequest(false); }
        function clear(): void { if (runtime.bar) runtime.bar.notifClearAnimated(); }
        function dismiss(id: int): void {
            if (!runtime.bar)
                return;
            runtime.bar.notifDelete(id);
            runtime.bar.notifUnread = Math.max(0, runtime.bar.notifUnread - 1);
        }
    }
    IpcHandler {
        target: "macshell-gaming"
        function toggle(): void { if (runtime.bar) runtime.bar.gamingMode = !runtime.bar.gaming; }
        function on(): void { if (runtime.bar) runtime.bar.gamingMode = true; }
        function off(): void {
            if (!runtime.bar)
                return;
            runtime.bar.gamingMode = false;
            runtime.bar.gamingAutoActive = false;
        }
    }
    IpcHandler {
        target: "macshell-glass"
        function captures(on: bool): void { if (runtime.dock) runtime.dock.windowCapture = on; }
    }

    // The dock window MacDock made for one output, for the dock contract's `surface`.
    function dockSurfaceFor(name) {
        if (runtime.dock?.enhancement)
            return runtime.dock.enhancement.surfaceFor(name)
        const windows = runtime.dock ? runtime.dock.dockWindows || [] : [];
        for (let i = 0; i < windows.length; i++) {
            const w = windows[i];
            if (w && w.screen && w.screen.name === name)
                return w;
        }
        return null;
    }
}
