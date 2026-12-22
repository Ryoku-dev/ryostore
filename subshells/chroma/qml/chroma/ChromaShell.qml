pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import shell.services as Ryoku
import Ryoku.Ui.Singletons as Ui

// CHROMA's shell root (upstream shell.qml at aethctl/chroma-shell ac23177b) as
// the state object every CHROMA surface reads through its `shell` property.
// Upstream's ShellRoot built every surface itself; on Ryoku each part (bar,
// launcher, clipboard, control centre, OSD, notification card, desktop
// widgets, settings window) is its own entry and creates one ChromaShell.
//
// What changed against upstream:
// - Theme roles come from Ryoku's palette. While a CHROMA theme preset is the
//   look Ryoku applied last, the roles are that theme's own (StateStore), so the
//   bar looks exactly as upstream; otherwise they are read from Ryoku's Theme.
// - Settings live in ~/.config/ryoku/subshells/chroma/settings.json
//   (SettingsStore), shared by every part and followed live.
// - MPRIS, workspaces, the active window, Do Not Disturb and the spectrum come
//   from Ryoku's services (Media, Wm, Notifs, AudioBars).
// - The open flags of surfaces Ryoku routes (launcher, clipboard, control
//   centre, settings) ask Ryoku for the selected surface instead of opening an
//   embedded copy; `local` names the flags this part draws itself.
Scope {
    id: root

    // The surfaces this part draws itself; every other open flag is routed.
    property var local: []
    // The output the part is on, for routed surfaces.
    property string monitor: ""
    // How far `tick` steps and how often (upstream: 1 per 110 ms; the clock
    // and launcher accents read tick / 22 and tick / 18, so each part steps
    // straight to its next colour instead of waking nine times a second).
    property int tickStep: 22
    property bool tickWanted: false

    property date now: new Date()
    property int tick: 0
    property bool drawerOpen: false
    property bool launcherOpen: false
    property bool clipboardOpen: false
    property bool controlCenterOpen: false
    property bool notificationCenterOpen: false
    property bool themePanelOpen: false
    property bool settingsOpen: false
    // CHROMA's desktop widget store and their stats feed belong to the
    // desktop widget part; the settings window hands its own in.
    property var widgetManager: null
    property var systemStats: null
    readonly property var settingsStore: settingsStore
    readonly property var stateStore: stateStore

    // Do Not Disturb is Ryoku's (Flags.dnd, which Notifs follows).
    property bool doNotDisturb: Ryoku.Flags.dnd
    onDoNotDisturbChanged: {
        if (Ryoku.Flags.dnd !== root.doNotDisturb)
            Ryoku.Flags.dnd = root.doNotDisturb
    }
    Connections {
        target: Ryoku.Flags
        function onDndChanged() { root.doNotDisturb = Ryoku.Flags.dnd }
    }

    readonly property string themeName: stateStore.activeIndex >= 0
        ? stateStore.themes[stateStore.activeIndex].name
        : (Ryoku.Theme.matchWallpaper ? "WALLPAPER" : "RYOKU")
    readonly property int themeIndex: stateStore.activeIndex

    readonly property int notificationCount: Ryoku.Notifs.history.length

    readonly property int themeCount: stateStore.themes.length

    readonly property bool showWorkspaces: settingsStore.showWorkspaces
    readonly property bool showMedia: settingsStore.showMedia
    readonly property bool showAlbumArt: settingsStore.showAlbumArt
    readonly property bool showSpectrum: settingsStore.showSpectrum
    readonly property bool showNotifications: settingsStore.showNotifications
    readonly property bool showThemes: settingsStore.showThemes
    readonly property bool showControl: settingsStore.showControl
    readonly property bool showClock: settingsStore.showClock
    readonly property bool showDate: settingsStore.showDate
    readonly property bool showOsd: settingsStore.showOsd
    readonly property bool showNotificationToasts: settingsStore.showNotificationToasts

    readonly property int workspaceCount: settingsStore.workspaceCount
    readonly property string density: settingsStore.density
    readonly property string barMonitor: settingsStore.barMonitor
    readonly property string barPosition: settingsStore.barPosition
    readonly property bool barAutoHide: settingsStore.barAutoHide
    readonly property string animationSpeed: settingsStore.animationSpeed
    readonly property string clockFormat: settingsStore.clockFormat
    readonly property string dateFormat: settingsStore.dateFormat

    readonly property int spectrumBars: settingsStore.spectrumBars
    readonly property real spectrumSensitivity: settingsStore.spectrumSensitivity
    readonly property real spectrumSmoothing: settingsStore.spectrumSmoothing
    readonly property string spectrumMode: settingsStore.spectrumMode

    readonly property int notificationTimeout: settingsStore.notificationTimeout
    readonly property int launcherResults: settingsStore.launcherResults
    readonly property string osdPosition: settingsStore.osdPosition
    readonly property real osdDuration: settingsStore.osdDuration
    readonly property var favoriteApplications: settingsStore.favoriteApplications
    readonly property var hiddenApplications: settingsStore.hiddenApplications

    readonly property string stylePreset: settingsStore.stylePreset
    readonly property string colorTreatment: settingsStore.colorTreatment
    readonly property string barBackgroundMode:
        settingsStore.barBackgroundMode
    readonly property string workspaceStyle: settingsStore.workspaceStyle

    // CHROMA's preset radii are its authored geometry; with Ryoku style chosen
    // they become the desktop style's cuts (Settings > Appearance > Style).
    function radius(authored, shared) {
        return Ryoku.Theme.designRadius(authored, authored >= 999 ? 999 : shared)
    }
    readonly property int borderWidth: styleTokens.borderWidth
    readonly property int panelRadius: radius(styleTokens.panelRadius, Ryoku.Theme.cuts.large)
    readonly property int windowRadius: radius(styleTokens.windowRadius, Ryoku.Theme.cuts.large)
    readonly property int cardRadius: radius(styleTokens.cardRadius, Ryoku.Theme.cuts.mid)
    readonly property int controlRadius: radius(styleTokens.controlRadius, Ryoku.Theme.cuts.small)
    readonly property int moduleRadius: radius(styleTokens.moduleRadius, Ryoku.Theme.cuts.mid)
    readonly property int workspaceRadius: radius(styleTokens.workspaceRadius, Ryoku.Theme.cuts.small)
    readonly property int microRadius: radius(styleTokens.microRadius, Ryoku.Theme.cuts.small)
    // CHROMA's face; Ryoku style uses the desktop's font.
    readonly property string fontFamily: Ryoku.Theme.designFont("JetBrainsMono Nerd Font")
    readonly property real fontScale: styleTokens.fontScale
    readonly property real iconScale: styleTokens.iconScale
    readonly property int panelPadding: styleTokens.panelPadding
    readonly property int identityWidth: styleTokens.identityWidth
    readonly property int identityHoverWidth: styleTokens.identityHoverWidth
    readonly property int identityHorizontalPadding:
        styleTokens.identityHorizontalPadding
    readonly property int workspaceGap: styleTokens.workspaceGap
    readonly property int workspaceRailPadding:
        styleTokens.workspaceRailPadding
    readonly property int workspaceButtonWidth:
        styleTokens.workspaceButtonWidth
    readonly property int workspaceHoverWidth:
        styleTokens.workspaceHoverWidth
    readonly property int workspaceActiveWidth:
        styleTokens.workspaceActiveWidth
    readonly property int workspaceButtonHeight:
        styleTokens.workspaceButtonHeight
    readonly property int workspaceActiveHeight:
        styleTokens.workspaceActiveHeight
    readonly property int workspaceSlotWidth:
        styleTokens.workspaceSlotWidth
    readonly property int mediaHorizontalPadding:
        styleTokens.mediaHorizontalPadding
    readonly property int mediaContentGap: styleTokens.mediaContentGap
    readonly property int albumArtSize: styleTokens.albumArtSize
    readonly property int spectrumWidth: styleTokens.spectrumWidth
    readonly property int spectrumHeight: styleTokens.spectrumHeight
    readonly property int spectrumGap: styleTokens.spectrumGap
    readonly property int mediaProgressHeight:
        styleTokens.mediaProgressHeight
    readonly property int mediaProgressHorizontalInset:
        styleTokens.mediaProgressHorizontalInset
    readonly property int mediaProgressBottomInset:
        styleTokens.mediaProgressBottomInset
    readonly property int mediaProgressRadius:
        styleTokens.mediaProgressRadius
    readonly property int utilityWidth: styleTokens.utilityWidth
    readonly property int utilityHoverWidth: styleTokens.utilityHoverWidth
    readonly property int clockWidth: styleTokens.clockWidth
    readonly property int clockHorizontalPadding:
        styleTokens.clockHorizontalPadding
    readonly property int clockSignalHeight:
        styleTokens.clockSignalHeight

    readonly property int animationDuration: Ryoku.Motion.reduce
        ? 0
        : animationSpeed === "FAST"
            ? 90
            : animationSpeed === "CINEMATIC"
                ? 240
                : 150

    readonly property int barHeight: settingsStore.barHeight

    readonly property int barOuterMargin: settingsStore.outerMargin

    readonly property int barGap: settingsStore.moduleGap

    readonly property int mediaWidth: settingsStore.mediaModuleWidth

    readonly property int workspaceRailWidth:
        workspaceCount <= 0
            ? 0
            : workspaceRailPadding * 2
                + workspaceSlotWidth * workspaceCount
                + workspaceGap * Math.max(0, workspaceCount - 1)

    readonly property var monitorNames: {
        var names = ["AUTO"]
        var screens = Quickshell.screens

        for (var index = 0; index < screens.length; index++) {
            names.push(screens[index].name)
        }

        return names
    }

    readonly property string resolvedBarMonitor: {
        var screens = Quickshell.screens

        if (barMonitor === "AUTO") {
            return screens.length > 0 ? screens[0].name : ""
        }

        for (var index = 0; index < screens.length; index++) {
            if (screens[index].name === barMonitor) {
                return barMonitor
            }
        }

        return screens.length > 0 ? screens[0].name : barMonitor
    }

    readonly property string datePattern:
        dateFormat === "ISO"
            ? "yyyy-MM-dd"
            : dateFormat === "VERBOSE"
                ? "dddd  dd MMMM"
                : "ddd  dd.MM.yy"

    readonly property var uiPalette:
        colorTreatment === "ACCENT ONLY"
            ? [palette[4], palette[4], warning, success, palette[4], palette[4], palette[4]]
            : colorTreatment === "DUOTONE"
                ? [palette[0], palette[4], palette[0], palette[4], palette[0], palette[4], palette[0]]
                : colorTreatment === "MONOCHROME"
                    ? [text, muted, dim, textStrong, borderStrong, muted, text]
                    : colorTreatment === "MUTED"
                        ? [muted, dim, warning, success, palette[4], palette[5], muted]
                        : palette

    readonly property var visualizerPalette:
        spectrumMode === "RAINBOW"
            ? [
                "#ff4f79", "#ff9f43", "#ffe66d", "#45f0a8",
                "#42c8ff", "#8f7cff", "#db5cff"
            ]
            : spectrumMode === "ACCENT"
                ? [uiPalette[4], uiPalette[4], uiPalette[5], uiPalette[4]]
                : spectrumMode === "DUOTONE"
                    ? [uiPalette[0], uiPalette[4], uiPalette[0], uiPalette[4]]
                    : spectrumMode === "MONOCHROME"
                        ? [muted, text, textStrong, muted]
                        : spectrumMode === "FREQUENCY"
                            ? [success, palette[4], palette[5], warning, error]
                            : spectrumPalette


    function themeAt(index) {
        return stateStore.themes[index]
    }

    function applyTheme(index) {
        stateStore.applyTheme(index, true)
    }

    function cycleTheme(step) {
        stateStore.cycleTheme(step)
    }

    function screenFor(name) {
        var screens = Quickshell.screens
        for (var index = 0; index < screens.length; index++) {
            if (screens[index].name === name) {
                return screens[index]
            }
        }
        return screens.length > 0 ? screens[0] : null
    }

    // Ryoku routes these surfaces to the part the user selected.
    readonly property var routes: ({
        launcherOpen: "launcher",
        clipboardOpen: "clipboard",
        controlCenterOpen: "sidebar-left",
        settingsOpen: "subshell-settings"
    })

    function route(flag) {
        if (root.local.indexOf(flag) >= 0 || !root[flag])
            return false
        root[flag] = false
        Ryoku.ShellState.requestSurfaceActive(root.routes[flag], root.monitor, null)
        return true
    }

    // Every routed surface Ryoku opens is on its own; a local one closes its siblings.
    function closeLocalExcept(flag) {
        var flags = ["launcherOpen", "clipboardOpen", "controlCenterOpen", "drawerOpen",
            "notificationCenterOpen", "themePanelOpen", "settingsOpen"]
        for (var i = 0; i < flags.length; i++)
            if (flags[i] !== flag && root.local.indexOf(flags[i]) >= 0)
                root[flags[i]] = false
    }

    onLauncherOpenChanged: {
        if (launcherOpen && !route("launcherOpen")) {
            clipboardOpen = false
            controlCenterOpen = false
            notificationCenterOpen = false
            themePanelOpen = false
            settingsOpen = false
        }
    }

    onClipboardOpenChanged: {
        if (clipboardOpen && !route("clipboardOpen")) {
            launcherOpen = false
            drawerOpen = false
            controlCenterOpen = false
            notificationCenterOpen = false
            themePanelOpen = false
            settingsOpen = false
        }
    }

    onControlCenterOpenChanged: {
        if (controlCenterOpen && !route("controlCenterOpen")) {
            launcherOpen = false
            clipboardOpen = false
            drawerOpen = false
            notificationCenterOpen = false
            themePanelOpen = false
            settingsOpen = false
        }
    }

    onDrawerOpenChanged: {
        if (drawerOpen) {
            clipboardOpen = false
            controlCenterOpen = false
            notificationCenterOpen = false
            themePanelOpen = false
            settingsOpen = false
        }
    }

    onNotificationCenterOpenChanged: {
        if (notificationCenterOpen) {
            launcherOpen = false
            clipboardOpen = false
            controlCenterOpen = false
            drawerOpen = false
            themePanelOpen = false
            settingsOpen = false
        }
    }

    onThemePanelOpenChanged: {
        if (themePanelOpen) {
            launcherOpen = false
            clipboardOpen = false
            controlCenterOpen = false
            drawerOpen = false
            notificationCenterOpen = false
            settingsOpen = false
        }
    }

    onSettingsOpenChanged: {
        if (settingsOpen && !route("settingsOpen")) {
            launcherOpen = false
            clipboardOpen = false
            controlCenterOpen = false
            drawerOpen = false
            notificationCenterOpen = false
            themePanelOpen = false
        }
    }

    // Theme roles. While a CHROMA theme is Ryoku's applied look they are that
    // theme's own; otherwise CHROMA's slots are read from Ryoku's palette.
    readonly property var activeTheme: stateStore.activeIndex >= 0
        ? stateStore.themes[stateStore.activeIndex] : null

    function tone(factor) {
        return factor >= 1.0
            ? Qt.lighter(Ryoku.Theme.primary, factor)
            : Qt.darker(Ryoku.Theme.primary, 1.0 / factor)
    }

    readonly property color ink: activeTheme ? activeTheme.ink : Ryoku.Theme.ink(Ryoku.Theme.primary, 4.5)
    readonly property color background: activeTheme ? activeTheme.background : Ryoku.Theme.surface
    readonly property color backgroundAlt: activeTheme ? activeTheme.backgroundAlt : Ryoku.Theme.surfaceContainerLow
    readonly property color surface: activeTheme ? activeTheme.surface : Ryoku.Theme.surfaceContainer
    readonly property color surfaceAlt: activeTheme ? activeTheme.surfaceAlt : Ryoku.Theme.surfaceContainerHigh
    readonly property color surfaceHover: activeTheme ? activeTheme.surfaceHover : Ryoku.Theme.surfaceContainerHighest
    readonly property color border: activeTheme ? activeTheme.border : Ryoku.Theme.outlineVariant
    readonly property color borderStrong: activeTheme ? activeTheme.borderStrong : Ryoku.Theme.outline
    readonly property color text: activeTheme ? activeTheme.text : Ryoku.Theme.onSurface
    readonly property color textStrong: activeTheme ? activeTheme.textStrong : Ryoku.Theme.onSurface
    readonly property color muted: activeTheme ? activeTheme.muted : Ryoku.Theme.onSurfaceVariant
    readonly property color dim: activeTheme ? activeTheme.dim : Ryoku.Theme.outline
    readonly property color success: activeTheme ? activeTheme.success : Ryoku.Theme.tertiary
    readonly property color warning: activeTheme ? activeTheme.warning : Ryoku.Theme.secondary
    readonly property color error: activeTheme ? activeTheme.error : Ryoku.Theme.error

    readonly property var palette: activeTheme
        ? activeTheme.colours.slice()
        : [Ryoku.Theme.error, Ryoku.Theme.tertiary, Ryoku.Theme.secondary, tone(1.12),
           Ryoku.Theme.primary, tone(0.82), Ryoku.Theme.primaryContainer]

    readonly property var spectrumPalette: activeTheme
        ? activeTheme.spectrum.slice()
        : [tone(1.22), tone(1.12), Ryoku.Theme.primary, tone(0.92), tone(0.82),
           Ryoku.Theme.secondary, Ryoku.Theme.tertiary]

    readonly property var player: Ryoku.Media.player

    property bool hasMedia:
        player !== null
        && (
            (player.trackTitle || "").length > 0
            || (player.identity || "").length > 0
        )

    property bool mediaPlaying:
        player !== null && player.isPlaying

    readonly property var focusedWindow: Ui.Wm.focusedWindow

    property string activeTitle:
        focusedWindow
        && (focusedWindow.title || "").length > 0
            ? focusedWindow.title
            : "DESKTOP // IDLE"

    property string contextTitle:
        hasMedia
            ? (player.trackTitle || "UNTITLED SIGNAL")
            : activeTitle

    property string contextSubtitle:
        hasMedia
            ? (
                player.trackArtist
                || player.trackAlbum
                || player.identity
                || "UNKNOWN ARTIST"
            )
            : "ACTIVE WINDOW CHANNEL"

    property color contextAccent:
        hasMedia
            ? uiPalette[6]
            : uiPalette[4]

    property real mediaProgress:
        player !== null
        && player.length > 0
            ? Math.max(
                0,
                Math.min(1, player.position / player.length)
            )
            : 0

    readonly property var spectrumValues:
        audioSpectrum.values

    readonly property bool spectrumAvailable:
        audioSpectrum.available

    // Whether the spectrum is drawn: the bar's media module, the drawer or
    // the CAVA widget sets it while it is on screen.
    property bool spectrumWanted: false

    function formatSeconds(seconds) {
        if (!seconds || seconds < 0) {
            return "00:00"
        }

        var total = Math.floor(seconds)
        var minutes = Math.floor(total / 60)
        var remaining = total % 60

        return (
            (minutes < 10 ? "0" : "")
            + minutes
            + ":"
            + (remaining < 10 ? "0" : "")
            + remaining
        )
    }

    // Workspaces through Ryoku's window-manager facade. CHROMA numbers its
    // slots 1..workspaceCount; a slot is the workspace with that number on the
    // bar's output (or anywhere, where workspaces are global).
    function workspaceNumber(ws) {
        if (ws.index !== undefined && ws.index !== null && ws.index !== "")
            return Number(ws.index)
        var n = parseInt(ws.name, 10)
        return isNaN(n) ? -1 : n
    }

    function workspaceFor(number) {
        var list = Ui.Wm.workspaces
        var fallback = null
        for (var index = 0; index < list.length; index++) {
            var ws = list[index]
            if (ws.special || root.workspaceNumber(ws) !== number)
                continue
            if (ws.output === "" || ws.output === root.resolvedBarMonitor)
                return ws
            if (!fallback)
                fallback = ws
        }
        return fallback
    }

    function workspaceActive(number) {
        var ws = root.workspaceFor(number)
        if (!ws)
            return false
        var focused = Ui.Wm.focusedWorkspace
        return ws.active && (ws.output === "" || !focused || focused.output === ws.output
            || ws.output === root.resolvedBarMonitor)
    }

    function workspaceOccupied(number) {
        var ws = root.workspaceFor(number)
        return ws !== null && ws.occupied
    }

    function focusWorkspace(number) {
        var ws = root.workspaceFor(number)
        Ui.Wm.focusWorkspace(ws ? ws.id : String(number))
    }

    // CHROMA's clock and launcher accents step through the palette.
    Timer {
        interval: 110 * root.tickStep
        running: root.tickWanted
        repeat: true
        onTriggered: root.tick = (root.tick + root.tickStep) % 100000
    }

    // The clock reads `now`; it ticks only while a part shows the time.
    property bool clockWanted: false
    Timer {
        interval: 1000
        running: root.clockWanted
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            root.now = new Date()

            if (
                root.player !== null
                && root.player.isPlaying
                && root.player.positionSupported
            ) {
                root.player.positionChanged()
            }
        }
    }

    AudioSpectrum {
        id: audioSpectrum
        enabled: root.spectrumWanted
        barCount: root.spectrumBars
        sensitivity: root.spectrumSensitivity
        smoothing: root.spectrumSmoothing
    }

    StateStore {
        id: stateStore
        shell: root
    }

    SettingsStore {
        id: settingsStore
        shell: root
    }

    StyleTokens {
        id: styleTokens
        settings: settingsStore
    }

    Connections {
        target: settingsStore

        function onShowMediaChanged() {
            if (!settingsStore.showMedia) {
                root.drawerOpen = false
            }
        }

        function onShowNotificationsChanged() {
            if (!settingsStore.showNotifications) {
                root.notificationCenterOpen = false
            }
        }

        function onShowThemesChanged() {
            if (!settingsStore.showThemes) {
                root.themePanelOpen = false
            }
        }

        function onShowControlChanged() {
            if (!settingsStore.showControl) {
                root.controlCenterOpen = false
            }
        }
    }
}
