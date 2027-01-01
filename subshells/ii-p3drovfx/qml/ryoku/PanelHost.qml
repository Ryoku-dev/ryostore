pragma Singleton

import QtQuick
import Quickshell
import "../services"
import "../modules/common"
import ".."

// Holds the upstream panels ii's components share. Upstream's panel family
// loads each panel once (Overview, the dock, the session screen...); here a
// panel is created when the first Ryoku component that needs it loads and
// destroyed when the last one unloads, so selecting the launcher and the
// clipboard together still gives one Overview, and nothing stays alive once
// no ii part is selected.
//
// It also keeps ii's buttons working in a mixed desktop: when ii's bar asks
// for a panel whose ii component is not selected (the session screen, the
// overview, the sidebar...), the request goes to Ryoku's route, which opens
// whichever part the user chose.
Singleton {
    id: root

    property var instances: ({})
    property var counts: ({})
    property bool booted: false
    // The ii sidebar component is the open control menu.
    property bool iiSidebarOpen: false

    // Upstream's shell.qml first paint: Appearance gets the palette before a panel draws.
    // That first touch also builds ii's singleton graph; `booted` flips after it, so
    // what waits on it (the notification card) never starts that build itself.
    property bool _booting: false
    function boot() {
        if (root.booted || root._booting)
            return;
        root._booting = true;
        // Upstream waits 5 s, retrying every 1.5 s, before it believes a missing
        // config.json, because there the file is a dotfiles checkout a git pull can
        // briefly remove. Here the item's settings.json lives in ~/.config/ryoku
        // and is never swapped out, so a missing file is a first run: defaults are
        // written on the first failed read. Until Config is ready ii's bar draws
        // empty. Set as Config is created, before its first read can fail.
        Config.missingFileGracePeriod = 0;
        MaterialThemeLoader.reapplyTheme();
        root.booted = true;
        root.syncRecorder();
        deferredPanels.start();
    }

    // A cold start compiles ii's QML for the first time (about 10 s of CPU for the
    // whole desktop), and every panel claimed at once compiled together, so the bar
    // stayed empty until all of them had. What the desktop shows at once is created
    // first; the panels that only draw when opened (overview, cheatsheet, session
    // screen, wallpaper selector, overlay, media controls, the policies sidebar,
    // polkit) are held but created once the bar is in. A claim counts as held from
    // the start, so an early open request waits for its panel instead of bouncing.
    readonly property var shownAtOnce: ["bar", "verticalBar", "wBar", "tabletBar", "dock", "dynamicIsland", "screenCorners", "standaloneApps", "phoneAiBridge"]
    property bool panelsReleased: false
    property var pending: ({})
    Timer {
        id: deferredPanels
        interval: 1500
        onTriggered: {
            root.panelsReleased = true;
            const pending = root.pending;
            root.pending = ({});
            for (const name in pending) {
                if (root.held(name) && !root.instances[name])
                    root.create(name, pending[name].path, pending[name].props);
            }
        }
    }

    // `path` is relative to the item's qml/ folder, as upstream's shellPath() was to its root.
    function acquire(name, path, props) {
        root.boot();
        const counts = Object.assign({}, root.counts);
        counts[name] = (counts[name] ?? 0) + 1;
        root.counts = counts;
        if (root.instances[name])
            return root.instances[name];
        if (!root.panelsReleased && root.shownAtOnce.indexOf(name) === -1) {
            const pending = Object.assign({}, root.pending);
            pending[name] = { "path": path, "props": props };
            root.pending = pending;
            return null;
        }
        return root.create(name, path, props);
    }

    function create(name, path, props) {
        const component = Qt.createComponent(Qt.resolvedUrl("../" + path));
        if (component.status !== Component.Ready) {
            console.warn("ii-p3drovfx: " + name + " did not load: " + component.errorString());
            return null;
        }
        const instance = component.createObject(root, props ?? {});
        const instances = Object.assign({}, root.instances);
        instances[name] = instance;
        root.instances = instances;
        return instance;
    }

    function release(name) {
        const counts = Object.assign({}, root.counts);
        counts[name] = Math.max(0, (counts[name] ?? 0) - 1);
        root.counts = counts;
        if (counts[name] > 0 || !root.instances[name])
            return;
        const instances = Object.assign({}, root.instances);
        const instance = instances[name];
        delete instances[name];
        root.instances = instances;
        Qt.callLater(() => instance.destroy());
    }

    function get(name) {
        return root.instances[name] ?? null;
    }

    function held(name) {
        return (root.counts[name] ?? 0) > 0;
    }

    // A panel counts as answering an open request when any of the panels that draw it
    // is held: ii's own, or the Waffle or Tablet family's (see qml/extras/*Family.qml).
    function anyHeld(names) {
        return names.some(name => root.held(name));
    }

    // ── The full desktop and the panels a mixed desktop opens on demand ─────────
    // extras/Main.qml (the complete subshell) holds every panel upstream's family
    // loads, so an open request there finds its panel. Without it (ii's bar, dock
    // or sidebar beside other parts), a request for one of ii's own windows creates
    // that panel for as long as it is open and releases it a moment after it closes;
    // a panel whose files the installed parts do not carry closes the request again.
    property bool desktop: false
    // The bar registers its own on-demand panels. Other independently installed
    // parts route requests to Ryoku rather than requiring the bar's files.
    property var onDemand: ({})
    // flag -> true while this host holds the panel for an open request
    property var onDemandHeld: ({})

    // Returns false when the request found no panel; the caller then closes it.
    function openOnDemand(flag) {
        const entry = root.onDemand[flag];
        if (root.desktop)
            return true;
        if (!entry)
            return false;
        if (root.held(entry.name))
            return true;
        const held = Object.assign({}, root.onDemandHeld);
        held[flag] = true;
        root.onDemandHeld = held;
        // a held panel made before the bar is in waits for deferredPanels; anything
        // else is made at once and either exists now or is not installed
        if (root.acquire(entry.name, entry.path) !== null || !root.panelsReleased)
            return true;
        root.closeOnDemand(flag);
        return false;
    }
    function closeOnDemand(flag) {
        if (!root.onDemandHeld[flag])
            return;
        const held = Object.assign({}, root.onDemandHeld);
        delete held[flag];
        root.onDemandHeld = held;
        root.release(root.onDemand[flag].name);
    }

    function clearOnDemand() {
        for (const flag in root.onDemandHeld)
            root.closeOnDemand(flag);
        root.onDemand = ({});
    }
    // Upstream's windows play their leave animation after the flag drops.
    Timer {
        id: onDemandRelease
        interval: 1500
        onTriggered: {
            for (const flag in root.onDemandHeld) {
                if (!GlobalStates[flag])
                    root.closeOnDemand(flag);
            }
        }
    }
    function flagChanged(flag, fallback) {
        if (GlobalStates[flag]) {
            if (!root.openOnDemand(flag)) {
                GlobalStates[flag] = false;
                if (fallback)
                    fallback();
            }
        } else if (root.onDemandHeld[flag]) {
            onDemandRelease.restart();
        }
    }

    // ── ii's settings window ────────────────────────────────────────────────
    // ii's Settings window belongs to Ryoku's Super+. route (qml/settings/Main.qml, loaded on
    // demand). While that controller is not loaded, an ii Settings/Welcome button goes
    // through the route; the deep-link fields (settingsPendingPageName/SubPage/Section) stay
    // set and the window consumes them when it opens.
    property var settingsController: null
    property bool welcomeRequested: false

    // ── Families ────────────────────────────────────────────────────────────
    // Set by the Waffle family's notification centre or the Tablet family's shade
    // while it is the open control menu, like iiSidebarOpen.
    property bool wSidebarOpen: false

    // ii's shell chooser (and the panelFamily IPC) switches the family as upstream
    // does, then applies the item's preset for it so the Ryoku parts follow: the
    // family's bar, launcher, overview and sidebars.
    function selectFamily(familyId) {
        if (!PanelFamily.entry(familyId))
            return;
        PanelFamily.select(familyId);
        RyokuPresets.apply(RyokuPresets.itemId + "-" + (familyId === "ii" ? "default" : familyId));
    }
    function cycleFamily() {
        const families = PanelFamily.available;
        const index = families.findIndex(family => family.id === PanelFamily.current);
        root.selectFamily(families[(index + 1) % families.length].id);
    }

    Connections {
        target: root.booted ? GlobalStates : null
        function onOverviewOpenChanged() {
            if (!GlobalStates.overviewOpen || root.anyHeld(["overview", "wTaskView"]))
                return;
            GlobalStates.overviewOpen = false;
            // A named search panel is a request for that tool, not for the overview.
            const panel = GlobalStates.consumePendingSearchPanel();
            const tools = { "ai": "ask", "clipboard": "clipboard", "keybinds": "cheatsheet", "settings": "subshell-settings" };
            RyokuHost.route([panel ? (tools[panel] ?? "launcher") : GlobalStates.searchOnlyMode ? "launcher" : "overview"]);
        }
        function onSearchOpenChanged() {
            if (!GlobalStates.searchOpen || root.held("wStartMenu"))
                return;
            GlobalStates.searchOpen = false;
            RyokuHost.route(["launcher"]);
        }
        function onRecentsOpenChanged() {
            if (!GlobalStates.recentsOpen || root.held("tabletRecents"))
                return;
            GlobalStates.recentsOpen = false;
            RyokuHost.route(["overview"]);
        }
        function onAppDrawerOpenChanged() {
            if (!GlobalStates.appDrawerOpen || root.held("appDrawer"))
                return;
            GlobalStates.appDrawerOpen = false;
            RyokuHost.route(["launcher"]);
        }
        function onSessionOpenChanged() {
            if (!GlobalStates.sessionOpen || root.anyHeld(["sessionScreen", "wSessionScreen"]))
                return;
            GlobalStates.sessionOpen = false;
            RyokuHost.route(["power"]);
        }
        function onCheatsheetOpenChanged() {
            if (!GlobalStates.cheatsheetOpen || root.held("cheatsheet"))
                return;
            GlobalStates.cheatsheetOpen = false;
            RyokuHost.route(["cheatsheet"]);
        }
        function onWallpaperSelectorOpenChanged() {
            if (!GlobalStates.wallpaperSelectorOpen || root.held("wallpaperSelector"))
                return;
            GlobalStates.wallpaperSelectorOpen = false;
            Quickshell.execDetached(["ryogami", "wallpaper", "ui"]);
        }
        function onSettingsOpenChanged() {
            if (!GlobalStates.settingsOpen || root.settingsController)
                return;
            GlobalStates.settingsOpen = false;
            RyokuHost.route(["subshell-settings"]);
        }
        function onWelcomeOpenChanged() {
            if (!GlobalStates.welcomeOpen || root.settingsController)
                return;
            GlobalStates.welcomeOpen = false;
            root.welcomeRequested = true;
            RyokuHost.route(["subshell-settings"]);
        }
        // ii's recording toolbar records through record.sh (Ryoku's Recorder). Where
        // the parts installed do not carry it, Ryoku's capture card (Super+S) is the
        // recording launcher.
        function onRecordingToolbarOpenChanged() {
            root.flagChanged("recordingToolbarOpen", () => {
                GlobalStates.recordingToolbarOptionsOpen = false;
                RyokuHost.route(["screenshot"]);
            });
        }
        // ii's region selector answers this itself; without it Ryoku's Recorder draws
        // its own selection.
        function onRecordRegionRequested(sound) {
            if (root.held("regionSelector"))
                return;
            Quickshell.execDetached([Directories.recordScriptPath, "--force-record", "--region"].concat(sound ? ["--sound"] : []));
        }
        function onRegionSelectorOpenChanged() {
            root.flagChanged("regionSelectorOpen", () => RyokuHost.route(["screenshot"]));
        }
        function onScreenshotOverlayOpenChanged() { root.flagChanged("screenshotOverlayOpen"); }
        function onScreenTranslatorOpenChanged() { root.flagChanged("screenTranslatorOpen"); }
        function onNotesAppOpenChanged() { root.flagChanged("notesAppOpen"); }
        function onEasyEffectsAppOpenChanged() { root.flagChanged("easyEffectsAppOpen"); }
        function onUsageOpenChanged() { root.flagChanged("usageOpen"); }
        function onModesOpenChanged() { root.flagChanged("modesOpen"); }
        function onHealthAppOpenChanged() { root.flagChanged("healthAppOpen"); }
        function onVitalsAppOpenChanged() { root.flagChanged("vitalsAppOpen"); }
        function onDesktopMenuOpenChanged() { root.flagChanged("desktopMenuOpen"); }
        function onShellSwitcherOpenChanged() { root.flagChanged("shellSwitcherOpen"); }
        function onColorPickerPopupOpenChanged() { root.flagChanged("colorPickerPopupOpen"); }
        function onDisplayModesPopupOpenChanged() { root.flagChanged("displayModesPopupOpen"); }
        function onLocalSendPopupOpenChanged() { root.flagChanged("localSendPopupOpen"); }
        function onPhoneFilePopupOpenChanged() { root.flagChanged("phoneFilePopupOpen"); }
        function onVideoEditorPopupOpenChanged() { root.flagChanged("videoEditorPopupOpen"); }
        function onVideoEditorOpenChanged() { root.flagChanged("videoEditorOpen"); }
        function onSidebarRightOpenChanged() {
            // The control menu is Ryoku's route; it opens the selected sidebar, ii's or another.
            // While ii's own (or a family's) is the open one, its component answers a close itself.
            if (!GlobalStates.sidebarRightOpen || root.iiSidebarOpen || root.wSidebarOpen
                    || root.anyHeld(["wNotificationCenter", "tabletShade"]))
                return;
            GlobalStates.sidebarRightOpen = false;
            RyokuHost.route(["quicksettings"]);
        }
        function onSidebarLeftOpenChanged() {
            if (!GlobalStates.sidebarLeftOpen || root.anyHeld(["sidebarPolicies", "wActionCenter"]))
                return;
            // ii's left sidebar is its AI chat first; Ryoku's is Ask.
            GlobalStates.sidebarLeftOpen = false;
            RyokuHost.route(["ask"]);
        }
    }

    // ii's recording toolbar and settings choose how a capture is encoded; Ryoku's
    // Recorder records it, so a change made there goes to Ryoku's recording settings
    // (`ryoku-shell record settings`, the Hub's Recording page). Values the Recorder
    // has no equivalent for (GIF, 720p and 480p) stay ii's own and record at Ryoku's.
    Connections {
        target: root.booted && Config.ready ? Config.options.screenRecord : null
        function onFramerateChanged() {
            root.recordSetting("fps", String(Config.options.screenRecord.framerate));
        }
        function onFrameSyncChanged() {
            root.recordSetting("framerateMode", Config.options.screenRecord.frameSync);
        }
        function onQualityChanged() {
            root.recordSetting("quality", ({ "low": "medium", "balanced": "high", "high": "very_high" })[Config.options.screenRecord.quality]);
        }
        function onFormatChanged() {
            const format = Config.options.screenRecord.format;
            root.recordSetting("container", ["mp4", "mkv", "webm"].includes(format) ? format : undefined);
        }
        function onCodecChanged() {
            const codec = Config.options.screenRecord.codec;
            root.recordSetting("codec", ["h264", "hevc", "av1"].includes(codec) ? codec : undefined);
        }
        function onUseGpuChanged() {
            root.recordSetting("encoder", Config.options.screenRecord.useGpu ? "gpu" : "cpu");
        }
        function onResolutionChanged() {
            const size = Config.options.screenRecord.resolution;
            root.recordSetting("maxResolution", ["native", "1080p", "1440p", "2160p"].includes(size) ? size : undefined);
        }
        function onSavePathChanged() {
            const dir = String(Config.options.screenRecord.savePath ?? "").replace(/^file:\/\//, "");
            root.recordSetting("directory", dir !== "" ? dir : undefined);
        }
    }
    function recordSetting(key, value) {
        if (value === undefined)
            return;
        Quickshell.execDetached(["ryoku-shell", "record", "settings", key, value]);
    }

    // ii's recording surfaces (the bar's record indicator, the island's recording face and
    // the record buttons) read upstream's screenRecord state, which upstream's record.sh
    // wrote. Ryoku's Recorder owns recording, so its state is mirrored there; the item's
    // record.sh adapter turns the buttons into `ryoku-shell record` calls.
    function syncRecorder() {
        if (!root.booted)
            return;
        const rec = RyokuHost.recorder;
        const state = Persistent.states.screenRecord;
        const loading = rec.phase === "starting" || rec.phase === "stopping";
        if (state.active !== rec.active)
            state.active = rec.active;
        if (state.loading !== loading)
            state.loading = loading;
        if (state.paused !== rec.paused)
            state.paused = rec.paused;
        if (state.seconds !== rec.elapsedSec)
            state.seconds = rec.elapsedSec;
    }
    Connections {
        target: root.booted ? RyokuHost.recorder : null
        function onActiveChanged() { root.syncRecorder(); }
        function onPhaseChanged() { root.syncRecorder(); }
        function onPausedChanged() { root.syncRecorder(); }
        function onElapsedSecChanged() { root.syncRecorder(); }
    }
    // a states.json read back from disk carries the last session's values
    Connections {
        target: root.booted ? Persistent : null
        function onReadyChanged() { root.syncRecorder(); }
    }
}
