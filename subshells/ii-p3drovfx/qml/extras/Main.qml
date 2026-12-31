import QtQuick
import Quickshell
import Quickshell.Io
import stage as Stage
import "../ryoku"
import "../modules/common"
import "../services"
import ".."
import "../modules/ii/dynamicIsland/core"
import "../services/typeToSearch"
import "../services/gmailCalendar"
import "../services/googleDrive"
import "../services/dictationService"
import "../services/iiIconPack"
import "../services/outlookCalendarImport"
import "../services/outlookIcsImport"
import "../services/remindersSync"
import "../services/tabletButtons"
import "../services/videoColorSampler"
import "../services/calendarImports"
import "../services/healthService"
import "../services/touchGestureService"
import "../services/bedtimeService"
import "../services/calendarNotifier"
import "../services/screenTimeLimits"
import "../services/upscayl"

// The complete ii desktop: every panel upstream's family (panelFamilies/
// IllogicalImpulseFamily.qml) and shell.qml load, with upstream's own conditions,
// that is not its own Ryoku part (see item.toml). Each claim is held only while
// its condition needs the panel. A panel whose Scope is a keybind or an IPC
// target (the apps, live draw, the region selector...) stays held, as upstream
// keeps it loaded, and builds its window only when opened. The Waffle and Tablet
// families bring their own panels (WaffleFamily.qml, TabletFamily.qml).
Scope {
    id: root

    property var modelData: null

    // Which family runs. The Waffle and Tablet families borrow many of ii's panels;
    // those claims carry each family's upstream condition.
    readonly property bool ii: PanelHost.booted && PanelFamily.isIi
    readonly property bool waffle: PanelHost.booted && PanelFamily.isWaffle
    readonly property bool tablet: PanelHost.booted && PanelFamily.isTablet
    readonly property bool any: PanelHost.booted
    readonly property bool phone: PanelHost.booted && (Config.options?.policies?.phone ?? 0) !== 0

    Component.onCompleted: PanelHost.desktop = true
    Component.onDestruction: PanelHost.desktop = false

    PanelClaim {
        name: "standaloneApps"
        path: "ryoku/StandaloneApps.qml"
    }
    PanelClaim {
        name: "phoneAiBridge"
        path: "ryoku/PhoneAiBridge.qml"
    }

    // ── Bar-attached and always-drawn surfaces ──────────────────────────────
    PanelClaim {
        name: "dynamicIsland"
        path: "modules/ii/dynamicIsland/DynamicIsland.qml"
        active: root.ii && IslandPolicy.enabled
    }
    PanelClaim {
        name: "screenCorners"
        path: "modules/ii/screenCorners/ScreenCorners.qml"
        active: root.ii && (Config.options.appearance.fakeScreenRounding !== 0 || Config.options.sidebar.cornerOpen.enable)
    }
    PanelClaim {
        // The bar drawn into a frame round the screen (fake screen rounding 3).
        name: "wrappedFrame"
        path: "modules/ii/wrappedFrame/WrappedFrame.qml"
        active: root.ii && GlobalStates.barEnabled && Config.options.appearance.fakeScreenRounding === 3
    }
    PanelClaim {
        // Carries the bar in connect mode.
        name: "topLayer"
        path: "modules/ii/topLayer/TopLayer.qml"
        active: root.ii && GlobalStates.connectModeActive
    }
    PanelClaim {
        name: "sidebarPolicies"
        path: "modules/ii/sidebarPolicies/SidebarPolicies.qml"
        active: root.ii && GlobalStates.policiesEnabled && (!GlobalStates.connectModeActive || GlobalStates.connectSidebarsSeparate)
    }
    PanelClaim {
        // The dashboard as a floating card by the bar's dashboard button (Default mode).
        name: "controlCenter"
        path: "modules/ii/sidebarDashboard/ControlCenter.qml"
        active: root.ii && GlobalStates.controlCenterActive
    }
    PanelClaim {
        name: "mediaControls"
        path: "modules/ii/mediaControls/MediaControls.qml"
        active: root.ii || root.tablet
    }
    PanelClaim {
        name: "overlay"
        path: "modules/ii/overlay/Overlay.qml"
        active: root.ii || root.waffle
    }
    // Edit Mode's chrome, which upstream's family mounts beside the background.
    // Held only while the mode is on or on its way out: the chrome and its
    // surface (~40 files) are created on `editMode open` (or the editModeToggle
    // shortcut) and destroyed once the exit has finished.
    PanelClaim {
        name: "editModeChrome"
        path: "modules/ii/editMode/EditModeChrome.qml"
        active: (root.ii || root.tablet) && (GlobalStates.editMode || GlobalStates.editProgress > 0)
    }
    PanelClaim {
        // The right-click menu of the desktop, the bar and the dock.
        name: "desktopMenu"
        path: "modules/ii/background/desktopMenu/DesktopMenu.qml"
        active: root.ii || root.tablet
    }

    // ── Apps: a keybind and an IPC target, the window built while open ──────
    PanelClaim {
        name: "notes"
        path: "modules/ii/notes/NotesApp.qml"
        active: root.ii && (Config.options.notes.enable ?? true)
    }
    PanelClaim {
        // Its keybinds and IPC switch presets with the app off too.
        name: "easyEffectsApp"
        path: "modules/ii/easyEffects/EasyEffectsApp.qml"
        active: root.any
    }
    PanelClaim {
        name: "usageApp"
        path: "modules/ii/usage/UsageApp.qml"
        active: (root.ii || root.waffle) && Config.options.appStats.overlayEnabled
    }
    PanelClaim {
        name: "modesApp"
        path: "modules/ii/modes/ModesApp.qml"
        active: (root.ii || root.waffle) && Config.options.modes.overlayEnabled
    }
    PanelClaim {
        name: "healthApp"
        path: "modules/ii/health/HealthApp.qml"
        active: root.ii && (Config.options.health?.enable ?? true)
    }
    PanelClaim {
        // Switched off, the window is where it is turned on.
        name: "vitalsApp"
        path: "modules/ii/vitals/VitalsApp.qml"
        active: root.ii
    }

    // ── Popups, built only while one shows ──────────────────────────────────
    PanelClaim {
        // The mode start/end banner; the island draws it when a notch is on.
        name: "modeFlashPopup"
        path: "modules/ii/modeFlashPopup/ModeFlashPopup.qml"
        active: (root.ii && (Config.options?.modes?.enable ?? false) && !IslandPolicy.ownsModeFlash)
            || (root.waffle && Config.ready)
    }
    PanelClaim {
        // Its Scope listens for the connection; the window is built on it.
        name: "bluetoothConnectionPopup"
        path: "modules/ii/bluetoothConnectionPopup/BluetoothConnectionPopup.qml"
        active: (root.ii && !IslandPolicy.ownsBluetoothPopup) || (root.tablet && Config.ready)
    }
    PanelClaim {
        // A call on the phone, when the island is not the one showing it.
        name: "phoneCallPopup"
        path: "modules/ii/phoneCallPopup/PhoneCallPopup.qml"
        active: root.ii && root.phone && !IslandPolicy.ownsPhoneCall
    }
    PanelClaim {
        name: "keyboardLayoutTransitionPopup"
        path: "modules/ii/keyboardLayoutTransitionPopup/KeyboardLayoutTransitionPopup.qml"
        active: root.ii && !IslandPolicy.ownsKeyboardPopup
    }
    PanelClaim {
        name: "localSendPopup"
        path: "modules/ii/localSendPopup/LocalSendPopup.qml"
        active: ((root.ii && !IslandPolicy.ownsLocalSendPopup) || (root.tablet && Config.ready)) && GlobalStates.localSendPopupOpen
    }
    PanelClaim {
        // A file from the ii tools app.
        name: "phoneFilePopup"
        path: "modules/ii/phoneFilePopup/PhoneFilePopup.qml"
        active: root.ii && GlobalStates.phoneFilePopupOpen
    }
    PanelClaim {
        // Wallpaper upscaling card.
        name: "upscaylPopup"
        path: "modules/ii/upscaylPopup/UpscaylPopup.qml"
        active: root.ii && Upscayl.popupVisible
    }
    PanelClaim {
        name: "colorPickerPopup"
        path: "modules/ii/colorPickerPopup/ColorPickerPopup.qml"
        active: root.ii
    }
    PanelClaim {
        name: "displayModesPopup"
        path: "modules/ii/displayModesPopup/DisplayModesPopup.qml"
        active: root.ii
    }
    PanelClaim {
        name: "alarmRingingPopup"
        path: "modules/ii/alarmRingingPopup/AlarmRingingPopup.qml"
        active: (root.ii || root.tablet) && AlarmService.ringingAlarmIndex !== -1 && Config.options.time.alarms.useFullscreenPopup
    }
    PanelClaim {
        // A Medium or Strong reminder taking the screen.
        name: "reminderAlertPopup"
        path: "modules/ii/reminderAlertPopup/ReminderAlertPopup.qml"
        active: ((root.ii || root.tablet) && RemindersService.ringingId.length > 0 && !GlobalStates.islandOwnsReminder)
            || (root.waffle && RemindersService.ringingId.length > 0)
    }
    PanelClaim {
        // The daily-limits block screen; mode blocks show with daily limits off too.
        name: "screenTimeOverlay"
        path: "modules/ii/screenTimeOverlay/ScreenTimeOverlay.qml"
        active: root.ii && (Config.options?.appStats?.enable ?? false) && ScreenTimeLimits.activeBlock !== null
            && ((Config.options.screenTime?.enable ?? true) || ScreenTimeLimits.activeBlock.ruleId.startsWith("m:"))
    }
    PanelClaim {
        // Intrusive bedtime: the modal past the target, snoozes, then the countdown.
        name: "bedtimeOverlay"
        path: "modules/ii/bedtimeOverlay/BedtimeOverlay.qml"
        active: root.ii && BedtimeService.intrusiveDue
    }
    PanelClaim {
        // Pomodoro phase change or a finished timer.
        name: "timerAlertPopup"
        path: "modules/ii/timerAlertPopup/TimerAlertPopup.qml"
        active: root.ii && TimerService.alert !== null
    }
    PanelClaim {
        name: "screenshotOverlay"
        path: "modules/ii/screenshotOverlay/ScreenshotOverlay.qml"
        active: (root.ii || root.tablet) && GlobalStates.screenshotOverlayOpen
    }
    PanelClaim {
        name: "videoEditorPopup"
        path: "modules/ii/videoEditor/VideoEditorPopup.qml"
        active: root.ii && GlobalStates.videoEditorPopupOpen
    }
    PanelClaim {
        name: "videoEditor"
        path: "modules/ii/videoEditor/VideoEditor.qml"
        active: (root.ii || root.tablet) && GlobalStates.videoEditorOpen
    }
    PanelClaim {
        // The phone mirror's floating controls.
        name: "phoneControls"
        path: "modules/ii/phoneControls/PhoneFloatingWindowControls.qml"
        active: root.ii && root.phone && (PhoneScrcpyService.mirrorRunning || PhoneScrcpyService.mirrorLaunching || KdeConnectService.scrcpyRunning)
    }

    // ── Tools: an IPC target and keybinds, surfaces built on use ────────────
    PanelClaim {
        // Empty and invisible until a recording or the quick toggle asks for them.
        name: "keypressDisplay"
        path: "modules/ii/keypressDisplay/KeypressDisplay.qml"
        active: (root.ii || root.waffle) && Config.ready
    }
    PanelClaim {
        name: "liveDraw"
        path: "modules/ii/liveDraw/LiveDrawOverlay.qml"
        active: root.ii
    }
    PanelClaim {
        // The phone's laser pointer; its surface maps only while the dot shows.
        name: "presenter"
        path: "modules/ii/presenter/PresenterLaser.qml"
        active: root.ii
    }
    PanelClaim {
        name: "onScreenKeyboard"
        path: "modules/common/onScreenKeyboard/OnScreenKeyboard.qml"
        active: root.any
    }
    PanelClaim {
        name: "oledSaver"
        path: "modules/ii/oledSaver/OledSaver.qml"
        active: root.any
    }
    PanelClaim {
        // Snips, OCR, lens and region recording, through Ryoku's capture tools.
        name: "regionSelector"
        path: "modules/ii/regionSelector/RegionSelector.qml"
        active: root.ii || root.tablet
    }
    PanelClaim {
        // Records through record.sh, which is Ryoku's Recorder.
        name: "recordingToolbar"
        path: "modules/ii/recordingToolbar/RecordingToolbar.qml"
        active: root.ii
    }
    PanelClaim {
        name: "screenTranslator"
        path: "modules/ii/screenTranslator/ScreenTranslator.qml"
        active: root.any
    }
    PanelClaim {
        name: "scratchpadOverlay"
        path: "modules/ii/scratchpadOverlay/ScratchpadOverlay.qml"
        active: root.ii || root.tablet
    }
    PanelClaim {
        name: "tilingOverlay"
        path: "modules/ii/tilingAssistant/TilingOverlay.qml"
        active: root.ii && Config.options.tiling.enable
    }
    PanelClaim {
        name: "tilingLayoutHint"
        path: "modules/ii/tilingAssistant/LayoutHint.qml"
        active: root.ii && Config.options.tiling.enable
    }
    PanelClaim {
        name: "tilingStackBadges"
        path: "modules/ii/tilingAssistant/TilingStackBadges.qml"
        active: root.ii && Config.options.tiling.enable && Config.options.tiling.overlay.stackIndicator
    }
    PanelClaim {
        name: "touchGestures"
        path: "modules/ii/touchGestures/TouchGestures.qml"
        active: (root.ii || root.tablet) && Config.ready && Boolean(Config.options?.interactions?.touchGestures?.enable)
    }
    PanelClaim {
        // Alt+Tab; held always: it is what takes the switcher's binds away again.
        name: "windowSwitcherPanel"
        path: "modules/common/panels/windowSwitcher/WindowSwitcherPanel.qml"
        active: root.any
    }
    PanelClaim {
        name: "windowSwitcherPeek"
        path: "modules/common/panels/windowSwitcher/WindowSwitcherPeek.qml"
        active: root.any
    }
    PanelClaim {
        // Optional primary overview surface: the Tablet family's drawer, shared with
        // the tablet drawer part (its tablet-only actions stay off outside that family).
        name: "appDrawer"
        path: "components/launcher/ii-p3drovfx-tdrawer/AppDrawerHost.qml"
        active: root.ii && Config.options.overview.useAppDrawer
    }
    PanelClaim {
        // GNOME-like window scale-out while ii's Overview opens.
        name: "overviewWindowTransition"
        path: "modules/ii/overview/OverviewWindowTransition.qml"
        active: root.ii && PanelHost.held("overview") && !GlobalStates.overviewUsesAppDrawer
            && (Config.options?.background?.zoomOutEnabled ?? false)
            && (Config.options?.background?.windowZoomOnOverview ?? false)
    }

    // ── What every family loads (upstream's shell.qml) ──────────────────────
    PanelClaim {
        // The chooser between ii, Waffle and Tablet; a choice applies the family's preset.
        name: "shellSwitcher"
        path: "modules/common/panels/shellSwitcher/ShellSwitcher.qml"
    }
    PanelClaim {
        // The 120 s idle scrim over every output.
        name: "idleDim"
        path: "modules/common/idleDim/IdleDim.qml"
    }
    PanelClaim {
        // The bar popups' IPC (barClockPopup, barMediaPopup...).
        name: "barPopupService"
        path: "services/BarPopupService.qml"
    }

    Loader {
        active: PanelHost.booted && PanelFamily.isWaffle
        source: Qt.resolvedUrl("WaffleFamily.qml")
    }
    Loader {
        active: PanelHost.booted && PanelFamily.isTablet
        source: Qt.resolvedUrl("TabletFamily.qml")
    }

    // Upstream's shell.qml "panelFamily" IPC (cycle, pick, set, list).
    IpcHandler {
        target: "panelFamily"

        function cycle(): void {
            PanelHost.cycleFamily();
        }
        function pick(): void {
            GlobalStates.shellSwitcherOpen = true;
        }
        function set(familyId: string): void {
            PanelHost.selectFamily(familyId);
        }
        function list(): string {
            return PanelFamily.available.map(family => family.id).join("\n");
        }
    }

    // Upstream's shell.qml starts these 3 s after the first paint, each only when its
    // feature is on: alarms, reminders, bedtime, timers, health, notes, modes and the
    // rest keep running whether or not a window of theirs is open. Left out because
    // Ryoku owns them: night light and colour filters (Ryoku's Nightlight), clipboard
    // history (Ryoku's Clipboard), system and shell updates, missing-package probes and
    // the Qt rebuild hook (Ryoku's updater and store), automatic dark mode (Ryoku's
    // Theme), Steam/MangoHud wiring and OpenRGB colours (they rewrite other programs'
    // configuration).
    Timer {
        interval: 3000
        running: PanelHost.booted && Config.ready
        onTriggered: root.startServices()
    }
    function startServices() {
        const o = Config.options;
        if (o?.sounds?.enable)
            SoundService.indexReady;
        if (o?.background?.mediaMode?.musicVideo?.enable)
            VideoColorSampler.active;
        if (o?.waterReminder?.enable)
            WaterReminderService.enabled;
        if (o?.calendar?.timetable?.notifications?.enable)
            CalendarNotifier.enabled;
        Todo.list;
        AlarmService.alarms;
        BedtimeService.enabled;
        RemindersService.loaded;
        if (o?.clockApp?.reminders?.todoSync?.enable ?? false)
            RemindersSync.enabled;
        if (o?.clockApp?.phoneAlarm?.enable ?? true)
            PhoneAlarmService.enabled;
        if (o?.health?.enable ?? true)
            HealthService.enabled;
        if (o?.iiTools?.enable ?? true)
            IiLinkService.enabled;
        const timetable = o?.calendar?.timetable;
        if ((timetable?.imports?.enable ?? false) || ((timetable?.subscriptions ?? []).length > 0))
            CalendarSubscriptions.enabled;
        if (timetable?.imports?.enable) {
            if (timetable?.imports?.gmailIcs?.enable)
                GmailCalendarImport.enabled;
            if (timetable?.imports?.outlook?.enable)
                OutlookCalendarImport.enabled;
            if (timetable?.imports?.outlook?.icsAttachments?.enable)
                OutlookIcsImport.enabled;
        }
        if (timetable?.birthdays?.enable)
            BirthdaysService.enabled;
        if (o?.googleDrive?.enabled)
            GoogleDriveService.configured;
        if (o?.appStats?.enable ?? false)
            AppStats.stateDir;
        if ((o?.appStats?.enable ?? false) && (o?.screenTime?.enable ?? true))
            ScreenTimeLimits.enabled;
        if (o?.notes?.enable ?? true)
            NotesService.ready;
        if (o?.modes?.enable ?? false)
            Modes.ready;
        if (o?.tiling?.enable)
            TilingAssistant.enabled;
        if (o?.launcher?.typeToSearch?.enable ?? false)
            TypeToSearch.armed;
        StaleFocusRelease.active;
        ClosedWindows.count;
        if (o?.interactions?.touchGestures?.enable ?? true)
            TouchGestureService.enabled;
        TabletButtons.enabled;
        TouchpadGestures.enabled;
        if (o?.bar?.workspaces?.arranger?.autoCloseGaps ?? false)
            WorkspaceArranger.enabled;
        IiIconPack.busy;
        if (o?.dictation?.enabled)
            DictationService.installed;
        if (o?.budsLink?.enabled)
            BudsLinkService.serviceAvailable;
        if ((o?.policies?.phone ?? 0) !== 0) {
            KdeConnectService.available;
            PhoneContactsService.available;
            PhoneScrcpyService.available;
        }
        // Countdowns the widget kept in the settings move to their own file.
        if ((o?.background?.widgets?.people_countdowns?.events?.length ?? 0) > 0)
            SpecialDates.ready;
        // Answers the calendar app's wellbeing page and keeps the break widget's session.
        if ((o?.calendarApp?.enable ?? true) || (o?.background?.widgets?.wellbeing_break?.enable ?? false))
            WellbeingService.sessionStart;
        if (o?.calendar?.dashboard?.automations ?? true)
            StudyAutomations.enabled;
        if (o?.localMedia?.enabled) {
            LocalMediaService.hasSession;
            LocalMediaSelection.lastSelectionDescription;
        }
    }

    // ii's Edit Mode and Ryoku's Stage Editor are two chromes framing the same
    // desktop: the one asked for last takes the screen and the other closes.
    Connections {
        target: PanelHost.booted ? GlobalStates : null
        function onEditModeOpening() {
            if (Stage.GlobalStates.editMode)
                Stage.GlobalStates.closeEditMode();
        }
    }
    Connections {
        target: PanelHost.booted ? Stage.GlobalStates : null
        function onEditModeChanged() {
            if (Stage.GlobalStates.editMode && GlobalStates.editMode)
                GlobalStates.closeEditMode();
        }
    }
}
