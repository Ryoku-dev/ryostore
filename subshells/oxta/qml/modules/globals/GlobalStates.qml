pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import shell.services as Ryoku
import Ryoku.Ui.Singletons as RyokuUi
import "../services"
import "../../config"

// Ryoku adapter for Ambxst's GlobalStates. The public state is upstream's;
// what it drove through the ambxst daemon now hands off to Ryoku:
// - tiling layouts are the focused workspace's layout through Wm;
// - the avatar picker opens Hub (Ryoku owns ~/.face.icon) instead of zenity;
// - the mirror tool flag starts Ryoku Camera; the recording flag starts Ryoku
//   Recorder unless 0xta's recording part is selected; the screenshot flag opens
//   Ambxst's own tool on 0xta's bar and starts Ryoku Capture only without it;
// - the assistant sidebar is upstream's, its chats run on Rashin (services/Ai.qml);
// - the theme, shell and compositor edit snapshots are upstream's, over Config's
//   seam (compositor values are Ryoku's desktop store, see CompositorConfig).
Singleton {
    id: root

    property var wallpaperManager: OxtaWallpapers
    property string avatarCacheBuster: ""

    // Broadcast to every BarContent instance: flip the pinned state.
    signal barPinToggled()

    function pickUserAvatar() {
        RyokuUi.Bus.run("hub open");
    }

    // ═══════════════════════════════════════════════════════════════
    // COMPOSITOR LAYOUT STATE (the focused workspace's layout, via Wm)
    // ═══════════════════════════════════════════════════════════════
    readonly property string compositorLayout: AxctlService.focusedWorkspace ? AxctlService.focusedWorkspace.layout : ""
    readonly property bool compositorLayoutReady: RyokuUi.Wm.ready
    readonly property var fallbackLayouts: ["dwindle", "master", "scrolling", "monocle"]
    // Only providers that switch tiling layouts per workspace offer a choice.
    readonly property var availableLayouts: RyokuUi.Wm.caps.tiledLayout === true
        ? root.fallbackLayouts
        : (root.compositorLayout ? [root.compositorLayout] : [])
    readonly property string mangoDefaultLayout: ""
    readonly property var mangoWorkspaceLayouts: ({})
    readonly property bool mangoLayoutStateReady: false

    function setCompositorLayout(layout) {
        if (!availableLayouts.includes(layout))
            return;
        const workspace = AxctlService.focusedWorkspace;
        if (!workspace) {
            console.warn("GlobalStates: no focused workspace for layout", layout);
            return;
        }
        RyokuUi.Wm.setWorkspaceLayout(workspace.identity, layout);
    }

    function cycleCompositorLayout() {
        if (availableLayouts.length === 0)
            return;
        const currentIndex = availableLayouts.indexOf(compositorLayout);
        setCompositorLayout(availableLayouts[(currentIndex + 1) % availableLayouts.length]);
    }

    // Persistent launcher state across monitors
    property string launcherSearchText: ""
    property int launcherSelectedIndex: -1
    property int launcherCurrentTab: 0

    function clearLauncherState() {
        launcherSearchText = "";
        launcherSelectedIndex = -1;
    }

    // Persistent dashboard state across monitors  
    property int dashboardCurrentTab: 0
    
    // Widgets tab internal state (for prefix-based tabs)
    // 0=launcher, 1=clipboard, 2=emoji, 3=tmux, 4=wallpapers
    property int widgetsTabCurrentIndex: 0

    // Persistent wallpaper navigation state
    property int wallpaperSelectedIndex: -1

    // Bumped to re-align video wallpapers across screens (seek to 0)
    property int videoSyncTick: 0

    // Per-screen Wallpaper instances (screen name -> instance)
    property var screenWallpapers: ({})

    function wallpaperForScreen(name) {
        return (screenWallpapers && screenWallpapers[name]) || wallpaperManager || null;
    }

    function clearWallpaperState() {
        wallpaperSelectedIndex = -1;
    }

    function getNotchOpen(screenName) {
        let visibilities = Visibilities.getForScreen(screenName);
        return visibilities.launcher || visibilities.dashboard || visibilities.overview || visibilities.presets;
    }

    function getActiveLauncher() {
        let active = Visibilities.getForActive();
        return active ? active.launcher : false;
    }

    function getActiveDashboard() {
        let active = Visibilities.getForActive();
        return active ? active.dashboard : false;
    }

    function getActiveOverview() {
        let active = Visibilities.getForActive();
        return active ? active.overview : false;
    }

    function getActivePresets() {
        let active = Visibilities.getForActive();
        return active ? active.presets : false;
    }

    function getActiveNotchOpen() {
        let active = Visibilities.getForActive();
        return active ? (active.launcher || active.dashboard || active.overview) : false;
    }

    // Legacy properties for backward compatibility - use active screen
    readonly property bool notchOpen: getActiveNotchOpen()
    readonly property bool overviewOpen: getActiveOverview()
    readonly property bool presetsOpen: getActivePresets()
    readonly property bool launcherOpen: getActiveLauncher()
    readonly property bool dashboardOpen: getActiveDashboard()

    // Lockscreen state
    property bool lockscreenVisible: false

    // OSD state
    property bool osdVisible: false
    property string osdIndicator: "volume" // volume, mic, brightness

    // Screenshot Tool state
    property bool screenshotToolVisible: false
    // property string screenshotToolMode: "normal" // DEPRECATED
    property string screenshotCaptureMode: "region" // region, window, screen
    
    // Global selection state for synchronization
    property int screenshotSelectionX: 0
    property int screenshotSelectionY: 0
    property int screenshotSelectionW: 0
    property int screenshotSelectionH: 0

    // Screen Record Tool state
    property bool screenRecordToolVisible: false

    // Mirror Tool state
    property bool mirrorWindowVisible: false

    // Settings Window state
    property bool settingsWindowVisible: false
    property int settingsTargetWorkspaceId: 0
    property string settingsTargetScreenName: ""


    // ═══════════════════════════════════════════════════════════════
    // TOOLS: Ambxst's own windows where 0xta hosts them, else Ryoku's
    // ═══════════════════════════════════════════════════════════════
    // 0xta's bar entry opens Ambxst's own screenshot tool for this flag; with
    // another bar active (no tool to open) Ryoku Capture takes the request.
    onScreenshotToolVisibleChanged: {
        if (!screenshotToolVisible || OxtaDesktop.mine("bar"))
            return;
        Screenshot.handOff(screenshotCaptureMode);
        screenshotToolVisible = false;
    }

    // With 0xta's recording part selected, the 0xta bar opens Ambxst's own
    // record tool for this flag; otherwise Ryoku Capture picks the target.
    onScreenRecordToolVisibleChanged: {
        if (!screenRecordToolVisible || OxtaDesktop.mine("recording"))
            return;
        ScreenRecorder.handOff();
        screenRecordToolVisible = false;
    }

    onMirrorWindowVisibleChanged: {
        if (mirrorWindowVisible !== Ryoku.Camera.active)
            Ryoku.Camera.toggle();
    }

    property Connections cameraWatcher: Connections {
        target: Ryoku.Camera
        function onActiveChanged() { root.mirrorWindowVisible = Ryoku.Camera.active; }
    }

    // ═══════════════════════════════════════════════════════════════
    // SETTINGS WINDOW EDITS (upstream's snapshots)
    // ═══════════════════════════════════════════════════════════════
    // The settings window edits Config live; the first edit snapshots the
    // domain and pauses Config's writes, Apply writes the domain through
    // Config's seam (shell.json under "oxta."), Discard restores the snapshot.
    property bool themeHasChanges: false
    property var themeSnapshot: null

    // Get SR variant names dynamically from Config.theme
    function _getSrVariantNames() {
        var names = [];
        for (var key in Config.theme) {
            if (key.startsWith("sr") && Config.theme[key] && typeof Config.theme[key] === "object")
                names.push(key);
        }
        return names;
    }

    // lightMode and oledMode are Ryoku's (Settings), so they are not snapshotted.
    readonly property var _simpleThemeProps: [
        "roundness", "font", "fontSize", "monoFont", "monoFontSize",
        "tintIcons", "enableCorners", "animDuration",
        "shadowOpacity", "shadowColor", "shadowXOffset", "shadowYOffset", "shadowBlur"
    ]
    readonly property var _srVariantProps: [
        "gradientType", "gradientAngle", "gradientCenterX", "gradientCenterY",
        "halftoneDotMin", "halftoneDotMax", "halftoneStart", "halftoneEnd",
        "halftoneDotColor", "halftoneBackgroundColor", "itemColor", "opacity"
    ]

    // Deep copy a single SR variant
    function _copySrVariant(src) {
        var copy = {};
        for (var i = 0; i < _srVariantProps.length; i++) {
            if (src[_srVariantProps[i]] !== undefined)
                copy[_srVariantProps[i]] = src[_srVariantProps[i]];
        }
        copy.gradient = src.gradient !== undefined ? JSON.parse(JSON.stringify(src.gradient)) : [];
        copy.border = src.border !== undefined ? JSON.parse(JSON.stringify(src.border)) : [];
        return copy;
    }

    // Restore a single SR variant from source to destination
    function _restoreSrVariant(src, dest) {
        for (var i = 0; i < _srVariantProps.length; i++) {
            if (src[_srVariantProps[i]] !== undefined)
                dest[_srVariantProps[i]] = src[_srVariantProps[i]];
        }
        if (src.gradient !== undefined)
            dest.gradient = JSON.parse(JSON.stringify(src.gradient));
        if (src.border !== undefined)
            dest.border = JSON.parse(JSON.stringify(src.border));
    }

    function createThemeSnapshot() {
        var snapshot = {};
        var theme = Config.theme;
        for (var i = 0; i < _simpleThemeProps.length; i++)
            snapshot[_simpleThemeProps[i]] = theme[_simpleThemeProps[i]];
        var srVariantNames = _getSrVariantNames();
        for (var j = 0; j < srVariantNames.length; j++)
            snapshot[srVariantNames[j]] = _copySrVariant(theme[srVariantNames[j]]);
        return snapshot;
    }

    function restoreThemeSnapshot(snapshot) {
        if (!snapshot)
            return;
        var theme = Config.theme;
        for (var i = 0; i < _simpleThemeProps.length; i++)
            theme[_simpleThemeProps[i]] = snapshot[_simpleThemeProps[i]];
        var srVariantNames = _getSrVariantNames();
        for (var j = 0; j < srVariantNames.length; j++) {
            if (snapshot[srVariantNames[j]])
                _restoreSrVariant(snapshot[srVariantNames[j]], theme[srVariantNames[j]]);
        }
    }

    function markThemeChanged() {
        // Take a snapshot before the first change
        if (!themeHasChanges) {
            themeSnapshot = createThemeSnapshot();
            Config.pauseAutoSave = true;
        }
        themeHasChanges = true;
    }

    function applyThemeChanges() {
        if (!themeHasChanges)
            return;
        Config.pauseAutoSave = false;
        Config.saveTheme();
        Config.pauseAutoSave = shellHasChanges;
        themeHasChanges = false;
        themeSnapshot = null;
    }

    function discardThemeChanges() {
        if (!themeHasChanges || !themeSnapshot)
            return;
        restoreThemeSnapshot(themeSnapshot);
        themeHasChanges = false;
        themeSnapshot = null;
        Config.pauseAutoSave = shellHasChanges;
    }

    property bool shellHasChanges: false
    property var shellSnapshot: null

    // Shell config sections and their properties (the desktop grid and
    // Ryoku-owned system keys are not carried)
    readonly property var _shellSections: {
        "bar": ["position", "launcherIcon", "launcherIconTint", "launcherIconFullTint", "launcherIconSize", "enableFirefoxPlayer", "screenList", "frameEnabled", "frameThickness", "pinnedOnStartup", "hoverToReveal", "hoverRegionHeight", "showPinButton", "availableOnFullscreen", "pillStyle", "use12hFormat", "containBar", "keepBarShadow", "keepBarBorder"],
        "notch": ["theme", "position", "hoverRegionHeight", "hoverToReveal", "keepHidden"],
        "workspaces": ["shown", "showAppIcons", "alwaysShowNumbers", "showNumbers", "dynamic"],
        "overview": ["rows", "columns", "scale", "workspaceSpacing"],
        "dock": ["enabled", "theme", "position", "height", "iconSize", "spacing", "margin", "hoverRegionHeight", "pinnedOnStartup", "hoverToReveal", "availableOnFullscreen", "showRunningIndicators", "showPinButton", "showOverviewButton", "screenList", "keepHidden"],
        "lockscreen": ["position"]
    }

    function createShellSnapshot() {
        var snapshot = {};
        for (var section in _shellSections) {
            var props = _shellSections[section];
            snapshot[section] = {};
            for (var j = 0; j < props.length; j++) {
                var val = Config[section][props[j]];
                snapshot[section][props[j]] = (typeof val === "object" && val !== null) ? JSON.parse(JSON.stringify(val)) : val;
            }
        }
        return snapshot;
    }

    function restoreShellSnapshot(snapshot) {
        if (!snapshot)
            return;
        for (var section in _shellSections) {
            var props = _shellSections[section];
            for (var j = 0; j < props.length; j++) {
                var val = snapshot[section][props[j]];
                Config[section][props[j]] = (typeof val === "object" && val !== null) ? JSON.parse(JSON.stringify(val)) : val;
            }
        }
    }

    function markShellChanged() {
        // Take a snapshot before the first change
        if (!shellHasChanges) {
            shellSnapshot = createShellSnapshot();
            Config.pauseAutoSave = true;
        }
        shellHasChanges = true;
    }

    function applyShellChanges() {
        if (!shellHasChanges)
            return;
        Config.pauseAutoSave = false;
        Config.saveBar();
        Config.saveNotch();
        Config.saveWorkspaces();
        Config.saveOverview();
        Config.saveDock();
        Config.saveLockscreen();
        Config.pauseAutoSave = themeHasChanges;
        shellHasChanges = false;
        shellSnapshot = null;
    }

    function discardShellChanges() {
        if (!shellHasChanges || !shellSnapshot)
            return;
        restoreShellSnapshot(shellSnapshot);
        shellHasChanges = false;
        shellSnapshot = null;
        Config.pauseAutoSave = themeHasChanges;
    }

    property bool compositorHasChanges: false
    property var compositorSnapshot: null
    // Ryoku: the keys CompositorPanel edits; each edit is saved live to the desktop
    // store by CompositorConfig, so a discard (restoring them) saves them back.
    readonly property var _compositorProps: ["syncBorderWidth", "borderSize", "syncRoundness", "rounding", "gapsIn", "gapsOut", "syncBorderColor", "activeBorderColor", "inactiveBorderColor", "shadowEnabled", "syncShadowColor", "syncShadowOpacity", "shadowRange", "shadowRenderPower", "shadowScale", "shadowOpacity", "shadowSharp", "shadowOffset", "blurEnabled", "blurSize", "blurPasses", "blurXray", "blurNewOptimizations", "blurIgnoreOpacity", "blurNoise", "blurContrast", "blurBrightness", "blurVibrancy"]
    function _copy(v) { return (typeof v === "object" && v !== null) ? JSON.parse(JSON.stringify(v)) : v; }
    function markCompositorChanged() {
        if (!compositorHasChanges) {
            const snap = {};
            for (const p of _compositorProps) snap[p] = _copy(Config.compositor[p]);
            compositorSnapshot = snap;
            Config.pauseAutoSave = true;
        }
        compositorHasChanges = true;
    }
    function applyCompositorChanges() {
        if (!compositorHasChanges) return;
        Config.pauseAutoSave = false;
        Config.saveCompositor();
        Config.pauseAutoSave = themeHasChanges || shellHasChanges;
        compositorHasChanges = false; compositorSnapshot = null;
    }
    function discardCompositorChanges() {
        if (!compositorHasChanges || !compositorSnapshot) return;
        for (const p in compositorSnapshot) Config.compositor[p] = _copy(compositorSnapshot[p]);
        compositorHasChanges = false; compositorSnapshot = null;
        Config.pauseAutoSave = themeHasChanges || shellHasChanges;
    }

    // ═══════════════════════════════════════════════════════════════
    // ASSISTANT SIDEBAR STATE (upstream's; the chat runs on Rashin, see
    // services/Ai.qml; GlobalShortcuts' `oxta run assistant` toggles it)
    // ═══════════════════════════════════════════════════════════════
    property bool assistantVisible: false
    property bool assistantPinned: Config.ai.sidebarPinnedOnStartup ?? false
    property int assistantWidth: Config.ai.sidebarWidth ?? 400
    property string assistantPosition: Config.ai.sidebarPosition ?? "right"
    property string assistantScreenName: ""
    // Ryoku: Ai connects to Rashin only while the sidebar is open.
    onAssistantVisibleChanged: Ai.sidebarOpen = assistantVisible

    signal assistantFocusRequested(bool wasAlreadyOpen)

    function toggleAssistant() {
        if (assistantVisible) {
            assistantFocusRequested(true);
        } else {
            assistantVisible = true;
            if (AxctlService.focusedMonitor && AxctlService.focusedMonitor.name) {
                assistantScreenName = AxctlService.focusedMonitor.name;
            } else if (Quickshell.screens.length > 0) {
                assistantScreenName = Quickshell.screens[0].name;
            }
            assistantFocusRequested(false);
        }
    }

    function hideAssistant() {
        assistantVisible = false;
    }

    property int settingsCurrentTab: 0
}
