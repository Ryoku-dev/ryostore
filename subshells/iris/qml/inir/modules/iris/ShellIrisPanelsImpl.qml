pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.cheatsheet
import inir.modules.ii.overlay
import inir.modules.iris.onScreenDisplay
import inir.modules.iris.style
import inir.modules.iris.equalizer
import inir.modules.iris.polkit
import inir.modules.iris.sidebar
import inir.modules.iris.lock
import inir.modules.iris.orbit
import inir.modules.iris.state
import inir.modules.iris.frame
import inir.modules.background.widgets
import inir.modules.livePins
import shell.services as Ryoku

Item {
    id: root
    property bool barPanels: false
    property bool extraPanels: false

    component PanelLoader: LazyLoader {
        required property string identifier
        property bool extraCondition: true
        readonly property bool enabledPanel: Config.ready
            && (Config.options?.enabledPanels ?? []).includes(identifier)
            && extraCondition
        loading: enabledPanel
        activeAsync: enabledPanel
    }

    component OnDemandPanelLoader: LazyLoader {
        id: loader
        required property string identifier
        required property bool open
        property bool extraCondition: true
        property bool requireEnabledPanel: true
        property int closeGraceMs: IrisStyle.revealDuration + 30
        // A panel is built when it opens and let go a while after it closes: reopened within `keepMs` it only shows
        // again. Each names its file by `source`, never an inline `component:`, so its types compile on first open
        // rather than with this file. Built at idle and kept for good (10-26), Settings, both sidebars and the overlay held ~16k objects and
        // ~160 MB from start on a shell that never opened them.
        property bool keep: false
        property int keepMs: 60000
        property bool resident: open
        property Timer closeGrace: Timer {
            interval: loader.keep && !MemoryPressureService.over ? Math.max(loader.closeGraceMs, loader.keepMs) : loader.closeGraceMs
            onTriggered: loader.resident = loader.open
        }
        readonly property bool enabledPanel: Config.ready
            && (!requireEnabledPanel || (Config.options?.enabledPanels ?? []).includes(identifier))
            && extraCondition

        onOpenChanged: {
            if (open) {
                closeGrace.stop()
                resident = true
            } else {
                // Also while a background load is still pending: dropping `resident` then and reopening started a
                // second load, and the first finished into a window nobody held, shown with every later open.
                closeGrace.restart()
            }
        }

        loading: enabledPanel && resident
        activeAsync: enabledPanel && GlobalStates.deferredPanelsReady && resident

        // A background load that completes after the panel was closed hands the loader a live window nobody will
        // close (a quick open and close stranded the lock rehearsal over the whole screen, holding the keyboard).
        // Whatever the loader holds once the panel is no longer wanted is let go. `active` is read, never `item`,
        // which would force a pending load to finish.
        property Timer strandGuard: Timer {
            interval: 0
            // Only a panel nobody wants any more: while a reload rebuilds Config and the gate, `enabledPanel` is false
            // for a moment, and releasing on it dropped an open Settings and left its reloaded copy behind it.
            onTriggered: if (loader.active && !loader.resident) loader.active = false
        }
        onItemChanged: loader.strandGuard.restart()
        onResidentChanged: if (!loader.resident) loader.strandGuard.restart()
    }

    IrisAppsSync {}

    // A Design that decides the widgets' design wears it over the person's pick; it counts only while iRiS is the active
    // family, so leaving iRiS gives theirs back with nothing written on the way out.
    Binding {
        target: DesktopWidgetDesign
        property: "worn"
        value: ({ family: "iris", design: IrisDesign.widgets })
        restoreMode: Binding.RestoreNone
    }

    // Orbit's hot corner: a few pixels in one screen corner, on Top, only while it is on and something can use it.
    LazyLoader {
        active: root.barPanels && IrisGate.official && (Config.options?.iris?.orbit?.enable ?? false) && (Config.options?.iris?.orbit?.hotCorner ?? true)
        component: IrisOrbitCorner {}
    }

    // The spectrum around the screens for a moment when something starts listening through the microphone.
    LazyLoader {
        id: edgeGlow
        property bool lit: false
        active: root.barPanels && IrisGate.official && edgeGlow.lit && !GameMode.active
        component: IrisEdgeGlow {}
        property Connections listens: Connections {
            target: Privacy
            function onMicActiveChanged(): void {
                if (!Privacy.micActive || Config.options?.iris?.bar?.activities?.micGlow !== true) return
                edgeGlow.lit = true
                edgeGlowHold.restart()
            }
        }
        property Timer hold: Timer { id: edgeGlowHold; interval: 3300; onTriggered: edgeGlow.lit = false }
    }

    LazyLoader {
        active: root.barPanels && IrisGate.official
        component: IrisSidebarEdge { side: "left" }
    }
    LazyLoader {
        active: root.barPanels && IrisGate.official
        component: IrisSidebarEdge { side: "right" }
    }

    // Ryoku: panels are built on open and let go shortly after they close (no resident keep), so a closed Shima
    // surface costs nothing.
    OnDemandPanelLoader {
        identifier: "irisSidebarLeft"
        requireEnabledPanel: false
        open: GlobalStates.sidebarLeftOpen
        extraCondition: root.barPanels && (Config.options?.iris?.sidebars?.left?.enable ?? true)
        closeGraceMs: IrisStyle.settleDuration + 80
        source: "./sidebar/IrisSidebarLeft.qml"
    }

    OnDemandPanelLoader {
        identifier: "irisSidebarRight"
        requireEnabledPanel: false
        open: GlobalStates.sidebarRightOpen
        extraCondition: root.barPanels && (Config.options?.iris?.sidebars?.right?.enable ?? true)
        closeGraceMs: IrisStyle.settleDuration + 80
        source: "./sidebar/IrisSidebarRight.qml"
    }

    OnDemandPanelLoader {
        identifier: "irisNotificationPopup"
        open: (Notifications.popupList?.length ?? 0) > 0
        closeGraceMs: IrisStyle.settleDuration * 2 + 160
        // Game mode's hold must reach the popup too, or a held game would still show
        // banners here while the island stays hidden.
        extraCondition: (Config.options?.iris?.modules?.notificationPopup ?? true)
            && !(GameMode.suppressNotifications && GameMode.active)
            && (!RyokuRuntime.barActive || !(Config.options?.enabledPanels ?? []).includes("irisBar")
                || (GameMode.hasFullscreenOnOutput(GlobalStates.focusedScreen?.name ?? "") && !CompositorService.overviewOpen
                    && (Config.options?.iris?.notifications?.fullscreen ?? true)))
        source: "./notificationPopup/IrisNotificationPopup.qml"
    }

    // The rest screen: the base says when (Idle), iRiS draws it. The welcome at startup is the plugin.json part
    // `greeting`: the base builds it first, before these.
    OnDemandPanelLoader {
        identifier: "irisRest"
        requireEnabledPanel: false
        open: GlobalStates.restOpen
        closeGraceMs: 260
        source: "./screens/IrisRest.qml"
    }

    OnDemandPanelLoader {
        identifier: "irisStudio"
        extraCondition: root.barPanels
        requireEnabledPanel: false
        open: IrisState.studioOpen
        closeGraceMs: IrisStyle.settleDuration + 120
        source: "./studio/IrisStudio.qml"
    }

    // Prism, iRiS's Settings since 11-06: every area of iRiS Settings is a page of it. Only the host in use is built.
    readonly property bool prismOn: (Config.options?.iris?.appearance?.settingsPanel ?? "prism") === "prism"
    readonly property bool settingsWindowed: (Config.options?.iris?.appearance?.settingsHost ?? "overlay") === "window"
    OnDemandPanelLoader {
        identifier: "irisPrism"
        requireEnabledPanel: false
        open: GlobalStates.settingsOverlayOpen
        extraCondition: root.barPanels && root.prismOn && !root.settingsWindowed
        closeGraceMs: IrisStyle.settleDuration + 120
        source: "./prism/PrismWindow.qml"
    }
    OnDemandPanelLoader {
        identifier: "irisPrismWindow"
        requireEnabledPanel: false
        open: GlobalStates.settingsOverlayOpen
        extraCondition: root.barPanels && root.prismOn && root.settingsWindowed
        closeGraceMs: IrisStyle.settleDuration + 120
        source: "./prism/PrismFloating.qml"
    }
    OnDemandPanelLoader {
        identifier: "irisSettings"
        requireEnabledPanel: false
        open: GlobalStates.settingsOverlayOpen
        extraCondition: root.barPanels && !root.prismOn && !root.settingsWindowed
        closeGraceMs: IrisStyle.settleDuration + 120
        component: IrisSettingsOverlay {}
    }
    OnDemandPanelLoader {
        identifier: "irisSettingsWindow"
        requireEnabledPanel: false
        open: GlobalStates.settingsOverlayOpen
        extraCondition: root.barPanels && !root.prismOn && root.settingsWindowed
        closeGraceMs: IrisStyle.settleDuration + 120
        source: "./settings/IrisSettingsWindow.qml"
    }

    OnDemandPanelLoader {
        identifier: "irisEqualizer"
        extraCondition: root.barPanels
        requireEnabledPanel: false
        open: GlobalStates.irisEqualizerOpen
        closeGraceMs: IrisStyle.settleDuration + 120
        component: IrisEqualizerPanel {
            open: GlobalStates.irisEqualizerOpen
            targetOutput: GlobalStates.irisEqualizerTargetOutput
            onCloseRequested: GlobalStates.closeIrisEqualizer()
        }
    }

    // Ryoku: the desktop (wallpaper, desktop widgets, the niri overview backdrop) is Ryoku's: the widgets are this
    // item's `desktopWidgets` part on Ryoku's stage and the backdrop is Ryogami's, so iNiR's Background and Backdrop
    // layers are not built here.

    PanelLoader {
        identifier: "irisOnScreenDisplay"
        extraCondition: (Config.options?.iris?.modules?.osd ?? true)
            && (!RyokuRuntime.barActive || !GlobalStates.barOpen
                || (GameMode.hasFullscreenOnOutput(GlobalStates.focusedScreen?.name ?? "") && !CompositorService.overviewOpen)
                || !(Config.options?.enabledPanels ?? []).includes("irisBar")
                || ((Config.options?.iris?.bar?.screenList ?? []).length > 0
                    && !(Config.options.iris.bar.screenList).includes(GlobalStates.focusedScreen?.name ?? "")))
        component: IrisOSD {}
    }

    OnDemandPanelLoader {
        identifier: "irisSessionScreen"
        open: GlobalStates.sessionOpen
        extraCondition: root.barPanels && (Config.options?.iris?.modules?.sessionScreen ?? true)
        source: "./session/IrisSessionScreen.qml"
    }

    // Ryoku: the session lock is Ryoku's (PAM, suspend protection); Shima's lock look is this item's `lockscreen`
    // part (qml/components/lockscreen/iris-lock), which Ryoku's lock process loads. The rehearsal below only previews
    // that look while it is edited; it never locks.
    OnDemandPanelLoader {
        identifier: "irisLockRehearsal"
        extraCondition: root.barPanels
        open: IrisState.lockEdit
        requireEnabledPanel: false
        component: IrisLockRehearsal {}
    }

    // The daemon is the single PolicyKit agent; this only presents its prompt in
    // the iRiS look (see IrisPolkit).
    LazyLoader {
        activeAsync: root.extraPanels && Config.ready && GlobalStates.deferredPanelsReady
            && (Config.options?.enabledPanels ?? []).includes("irisPolkit")
            && (Config.options?.iris?.modules?.polkit ?? true)
        component: IrisPolkit {}
    }

    OnDemandPanelLoader {
        identifier: "irisOverlay"
        extraCondition: root.extraPanels
        requireEnabledPanel: false
        open: OverlayContext.wanted ?? (GlobalStates.overlayOpen || OverlayContext.hasPinnedWidgets || OverlayContext.nativeDialogOpen)
        closeGraceMs: IrisStyle.settleDuration + 120
        component: Overlay {}
    }

    OnDemandPanelLoader {
        identifier: "irisCheatsheet"
        extraCondition: root.extraPanels
        requireEnabledPanel: false
        open: GlobalStates.cheatsheetOpen
        closeGraceMs: IrisStyle.settleDuration + 120
        component: Cheatsheet {}
    }

    OnDemandPanelLoader {
        identifier: "irisOnScreenKeyboard"
        extraCondition: root.barPanels
        open: GlobalStates.oskOpen
        requireEnabledPanel: false
        closeGraceMs: IrisStyle.settleDuration + 80
        source: "./osk/IrisOnScreenKeyboard.qml"
    }

    LazyLoader {
        activeAsync: root.barPanels && LivePins.pins.length > 0
        component: LivePinLayer {}
    }
    LazyLoader {
        activeAsync: root.barPanels && LivePins.framing
        component: LivePinFramer {}
    }

    // Ryoku: region capture is ryoshot's (FullPanels' RegionSelectorRouter forwards iNiR's `region` IPC), the
    // recording indicator is the Island's and Ryoku's `recording` surface, and iNiR's tiling picker belongs to its
    // Material family; none of those base panels is built here.

    // "Picker: Material" in Settings › Desktop names iNiR Material's galleries; on Ryoku that is the wallpaper picker
    // the person selected in Ryoku (Ryogami's own unless a store picker is chosen), so the request is handed over.
    readonly property bool materialPicker: String(Config.options?.iris?.wallpaper?.picker ?? "iris") === "material"
        && !RyokuRuntime.ownPicker
    readonly property bool galleryAsked: GlobalStates.wallpaperSelectorOpen || GlobalStates.wallpaperLauncherOpen
        || GlobalStates.coverflowSelectorOpen
    onGalleryAskedChanged: {
        if (!root.galleryAsked || !root.materialPicker) return
        GlobalStates.wallpaperSelectorOpen = false
        GlobalStates.wallpaperLauncherOpen = false
        GlobalStates.coverflowSelectorOpen = false
        Ryoku.ShellState.requestSurface("wallpaper-picker", GlobalStates.focusedScreen?.name ?? "")
    }
}
