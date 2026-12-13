pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

/**
 * Ricelin's flags, persisted to two small JSON files and watched for external
 * change, so every Ricelin surface reads and writes the same values live.
 *
 *   state        ~/.local/state/ricelin/flags.json: Do-Not-Disturb, Keep-Awake,
 *                game mode and the bookkeeping behind them, which survive a
 *                restart but are not preferences
 *   preferences  ~/.config/ryoku/subshells/ricelin/settings.json: the item's
 *                settings file, which Ryoku Hub's Subshell settings page also
 *                edits (data/settings/ricelin-settings.json)
 *
 * Preferences used to live in flags.json. The first run without settings.json
 * copies flags.json there once (atomically, never over an existing file); the
 * state keys keep reading flags.json, which keeps its old preference values.
 */
Singleton {
    id: root

    property alias dnd: session.dnd
    property alias keepAwake: session.keepAwake
    property alias recordClearedBefore: session.recordClearedBefore
    property alias weatherMigrated: session.weatherMigrated
    property alias weatherCity: session.weatherCity
    property alias gameMode: session.gameMode
    property alias gamePrevDnd: session.gamePrevDnd
    property alias gamePrevViz: session.gamePrevViz
    property alias gamePrevAwake: session.gamePrevAwake
    property alias gamePrevProfile: session.gamePrevProfile

    property alias time12h: prefs.time12h
    property alias clockSeconds: prefs.clockSeconds
    property alias showGlyphs: prefs.showGlyphs
    property alias wallpaperDir: prefs.wallpaperDir
    property alias randomScope: prefs.randomScope
    property alias uiScale: prefs.uiScale
    property alias reduceMotion: prefs.reduceMotion
    property alias uiFont: prefs.uiFont
    property alias pillOpacity: prefs.pillOpacity
    property alias topGap: prefs.topGap
    property alias appGap: prefs.appGap
    property alias recordCountdown: prefs.recordCountdown
    property alias recordMic: prefs.recordMic
    property alias recordDesktop: prefs.recordDesktop
    property alias musicViz: prefs.musicViz
    property alias osdTime: prefs.osdTime
    property alias notifSecs: prefs.notifSecs
    property alias flashVolume: prefs.flashVolume
    property alias flashBrightness: prefs.flashBrightness
    property alias flashWorkspace: prefs.flashWorkspace
    property alias flashBattery: prefs.flashBattery
    property alias flashRecord: prefs.flashRecord
    property alias pillHeight: prefs.pillHeight
    property alias pillRounding: prefs.pillRounding
    property alias idleWidth: prefs.idleWidth
    property alias dateStyle: prefs.dateStyle
    property alias dateLang: prefs.dateLang
    property alias weekStart: prefs.weekStart
    property alias idleModules: prefs.idleModules
    property alias hoverModules: prefs.hoverModules
    property alias hoverActions: prefs.hoverActions
    property alias liveOrder: prefs.liveOrder
    property alias liveOff: prefs.liveOff
    property alias restGlyph: prefs.restGlyph
    property alias presetData: prefs.presetData
    property alias expandMode: prefs.expandMode
    property alias openDelay: prefs.openDelay
    property alias closeDelay: prefs.closeDelay

    readonly property string statePath: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/ricelin/flags.json"
    readonly property string settingsPath: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/ryoku/subshells/ricelin/settings.json"

    // true from the first missing settings.json until its one-time copy is done
    property bool migrating: false
    property bool migrationTried: false

    FileView {
        id: stateFile
        path: root.statePath
        blockLoading: true
        watchChanges: true
        printErrors: false

        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: function(error) {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: session
            property bool dnd: false
            property bool keepAwake: false
            property real recordClearedBefore: 0
            property bool weatherMigrated: false
            property string weatherCity: ""
            property bool gameMode: false
            property bool gamePrevDnd: false
            property bool gamePrevViz: false
            property bool gamePrevAwake: false
            property string gamePrevProfile: ""

            // The preferences as flags.json held them before settings.json:
            // read back and written unchanged, so a state write never drops
            // them (an older Ricelin still finds them) and the one-time copy
            // always has them. Nothing reads or edits them here.
            property bool time12h: false
            property bool clockSeconds: false
            property bool showGlyphs: true
            property string wallpaperDir: ""
            property string randomScope: "all"
            property real uiScale: 1.0
            property bool reduceMotion: false
            property string uiFont: ""
            property real pillOpacity: 1.0
            property real topGap: 1.0
            property real appGap: 1.0
            property int recordCountdown: 5
            property string recordDir: ""
            property int recordFps: 60
            property string recordQuality: "high"
            property bool recordCursor: true
            property bool recordMic: true
            property bool recordDesktop: true
            property bool musicViz: true
            property real osdTime: 1.0
            property int notifSecs: 4
            property bool flashVolume: true
            property bool flashBrightness: true
            property bool flashWorkspace: true
            property bool flashBattery: true
            property bool flashRecord: true
            property real pillHeight: 38
            property real pillRounding: 18
            property real idleWidth: 160
            property string dateStyle: "ddd d MMM"
            property string dateLang: "en"
            property string weekStart: "mon"
            property string restGlyph: "時"
            property string expandMode: "hover"
            property int openDelay: 0
            property int closeDelay: 300
        }
    }

    FileView {
        id: settingsFile
        path: root.settingsPath
        blockLoading: true
        watchChanges: true
        printErrors: false

        onFileChanged: reload()
        // an edit made while the old file is being copied over would create
        // settings.json first and stop the copy; it lands with the reload instead
        onAdapterUpdated: if (!root.migrating) settingsWrite.restart()
        onLoadFailed: function(error) {
            if (error !== FileViewError.FileNotFound)
                return;
            if (!root.migrationTried) {
                root.migrationTried = true;
                root.migrating = true;
                Qt.callLater(() => migrate.running = true);
                return;
            }
            writeAdapter();
        }

        JsonAdapter {
            id: prefs
            property bool time12h: false
            property bool clockSeconds: false
            property bool showGlyphs: true
            /** Explicit wallpaper folder override. Empty follows ryogami.json paths.wallpaper, then ~/Pictures/Wallpapers. Kept in user state across style updates. */
            property string wallpaperDir: ""
            /** Super+B random target: "all" repaints every monitor, "cursor" only the one under the pointer. */
            property string randomScope: "all"
            property real uiScale: 1.0
            property bool reduceMotion: false
            property string uiFont: ""
            property real pillOpacity: 1.0
            /** Top margin as a fraction of the shipped 8px. 0 sits the pill flush to the screen edge. */
            property real topGap: 1.0
            /** Pill-to-window band as a fraction of the shipped 12px. 0 tucks the windows flush under the pill. */
            property real appGap: 1.0
            property int recordCountdown: 5
            property bool recordMic: true
            property bool recordDesktop: true
            property bool musicViz: true
            property real osdTime: 1.0
            property int notifSecs: 4
            property bool flashVolume: true
            property bool flashBrightness: true
            property bool flashWorkspace: true
            property bool flashBattery: true
            property bool flashRecord: true
            property real pillHeight: 38
            property real pillRounding: 18
            property real idleWidth: 160
            property string dateStyle: "ddd d MMM"
            property string dateLang: "en"
            property string weekStart: "mon"
            property var idleModules: ["glyph", "clock", "div", "live"]
            property var hoverModules: ["workspaces", "div", "clockdate", "div", "weather", "minimized", "tray", "dnd", "wifi", "bt", "battery", "inbox", "mixer", "sysmon", "recorder", "settings", "power"]
            property var hoverActions: ({})
            property var liveOrder: ["timer", "recording", "message", "music"]
            property var liveOff: ["recording", "message", "music"]
            property string restGlyph: "時"
            property var presetData: ({active: "", user: []})
            property string expandMode: "hover"
            property int openDelay: 0
            property int closeDelay: 300
        }
    }

    Timer {
        id: settingsWrite
        interval: 30
        onTriggered: settingsFile.writeAdapter()
    }

    // Copies the old flags.json to settings.json only when settings.json is
    // absent: a hard link of a finished copy, so the new file appears whole or
    // not at all and an existing one is never replaced. flags.json stays.
    Process {
        id: migrate
        command: ["sh", "-c",
            "old=\"$1\"; new=\"$2\"; mkdir -p \"${new%/*}\" || exit 1; "
            + "[ -e \"$new\" ] && exit 0; [ -f \"$old\" ] || exit 0; tmp=\"$new.migrate.$$\"; "
            + "cp \"$old\" \"$tmp\" && ln \"$tmp\" \"$new\" 2>/dev/null; rm -f \"$tmp\"",
            "sh", root.statePath, root.settingsPath]
        onExited: {
            root.migrating = false;
            settingsFile.reload();
        }
    }
}
