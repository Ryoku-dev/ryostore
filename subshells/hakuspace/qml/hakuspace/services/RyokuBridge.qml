pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import Ryoku.Ui.Singletons as RyokuUi
import "."

// Ryoku adapter, not upstream code. Actions HakuSpace's shell scripts ran
// (record_ctl.sh, nightlight_toggle.sh, quick_actions_ctl.py, the launcher and
// picker facades) go through Ryoku's services and routes, so a part the user did
// not select from this item opens the one they did select.
QtObject {
    id: root

    // Ask Ryoku to open one of its routed parts (launcher, clipboard, power,
    // wallpaper-picker, sidebar-left, overview) on an output.
    function route(id, screenName) {
        Ryoku.ShellState.requestSurface(id, screenName || "")
    }

    // The contribution id the user selected for a component kind; "" is
    // Ryoku's own. The launcher is chosen in launcher.json, every other kind in
    // shell.json through Ryoku's Shells service.
    function selectedId(kind) {
        if (kind === "launcher")
            return root.launcherVariant
        var selected = Ryoku.Shells.selected(kind)
        return selected ? String(selected.id || "") : ""
    }
    function selects(kind, id) {
        return root.selectedId(kind) === id
    }
    // UiState calls this before opening one of the item's parts: when the user
    // took that kind from elsewhere, Ryoku's route opens their choice instead
    // and the caller stops.
    function routeUnless(kind, id, routeId, screenName) {
        if (root.selects(kind, id))
            return false
        root.route(routeId, screenName)
        return true
    }

    // Read on first use, not later: the first Super+Space builds the bridge and
    // asks routeUnless at once, so the variant binds to text(), which
    // blockLoading makes wait for the file the first time it is read.
    readonly property string launcherVariant: {
        try {
            var value = JSON.parse(launcherConfig.text() || "{}")
            return value && typeof value.variant === "string" ? value.variant : ""
        } catch (error) {
            return ""
        }
    }
    property FileView launcherConfig: FileView {
        path: (Quickshell.env("XDG_CONFIG_HOME") || (Env.home + "/.config")) + "/ryoku/launcher.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
    }

    // HakuSpace's floating utilities (temp note, task manager, tray and app
    // menus, notification centre) are opened from the bar, the dashboard and
    // HakuMenu. Each of those entries offers to host them; the first one loaded
    // does, so a full desktop draws them once.
    property var utilityHosts: []
    readonly property var utilityOwner: utilityHosts.length ? utilityHosts[0] : null
    function claimUtilities(host) {
        if (root.utilityHosts.indexOf(host) < 0)
            root.utilityHosts = root.utilityHosts.concat([host])
    }
    function releaseUtilities(host) {
        root.utilityHosts = root.utilityHosts.filter(function(entry) { return entry !== host })
    }

    // The output with keyboard focus, for verbs that name no screen.
    function focusedScreen() {
        var name = String(RyokuUi.Wm.focusedOutput || "")
        return Quickshell.screens.some(s => s.name === name) ? name : (Quickshell.screens.length ? Quickshell.screens[0].name : "")
    }

    // Launch a desktop entry the way every Ryoku launcher does.
    function launch(entry) {
        Ryoku.AppLaunch.run(entry)
    }

    // Upstream recording modes (UiCatalog.actionMenuRecordModes).
    function recordArgs(modeId) {
        switch (modeId) {
        case "system-audio": return ["--with-desktop-audio"]
        case "mic-system": return ["--with-desktop-audio", "--with-microphone-audio"]
        default: return []
        }
    }
    function recordStart(modeId) {
        Ryoku.Recorder.start(root.recordArgs(modeId))
    }
    readonly property bool recording: Ryoku.Recorder.active
    // record.sh: stop an active recording, otherwise offer the recording modes.
    function recordToggle(screenName) {
        if (Ryoku.Recorder.active) {
            Ryoku.Recorder.stop()
            return
        }
        UiState.openActionMenu(screenName || (Quickshell.screens.length ? Quickshell.screens[0].name : ""), "record")
    }

    readonly property bool nightLight: Ryoku.Nightlight.on
    function toggleNightLight() { Ryoku.Nightlight.toggle() }

    // quick_actions_ctl.py status: {key: {available, enabled}} for the control
    // centre's toggles, from Ryoku's own services. The Cava underbar and desktop
    // icons are not ported, so they stay unavailable; the Dockbar is the
    // hakuspace-dock contribution and is switched where docks are chosen.
    readonly property var quickActionStates: ({
        wifi: {available: Ryoku.Network.wifiPresent, enabled: Ryoku.Toggles.wifiOn},
        bluetooth: {available: Ryoku.BluetoothPower.available && !Ryoku.BluetoothPower.hardBlocked, enabled: Ryoku.Toggles.btOn},
        idleInhibit: {available: true, enabled: Ryoku.Toggles.keepAwake},
        nightLight: {available: true, enabled: Ryoku.Toggles.nightOn},
        dockbar: {available: false, enabled: AppState.dockbarManualState},
        desktopIcons: {available: false, enabled: false},
        cava: {available: false, enabled: false}
    })
    function toggleQuickAction(key) {
        switch (key) {
        case "wifi": Ryoku.Toggles.toggleWifi(); return true
        case "bluetooth": Ryoku.Toggles.toggleBt(); return true
        case "idleInhibit": Ryoku.Toggles.toggleCaffeine(); return true
        case "nightLight": Ryoku.Toggles.toggleNight(); return true
        }
        return false
    }
}
