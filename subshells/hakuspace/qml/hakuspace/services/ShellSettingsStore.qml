pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."
import "../config/Defaults.js" as Defaults

// Ryoku adapter for upstream services/ShellSettingsStore.qml. Upstream reads and
// writes ~/hakucfg/hikai/hikai-shell.json through hikai_settings_ctl.py; here the
// same document lives in ~/.config/ryoku/subshells/hakuspace/settings.json, the
// file Ryoku Hub edits through data/settings/hakuspace-settings.json. The shape,
// defaults, validation and draft/apply/discard flow are upstream's. Choices
// upstream kept in separate state files (Taskbar layout, launcher pin, font)
// sit beside them in the same file. Ryoku owns light/dark, so colorMode is kept
// only for compatibility; the mode toggle applies a HakuSpace theme (HakuThemes).
//
// Moving over: while settings.json does not exist yet, upstream's document
// (Env.legacySettingsFile) is copied in once. The copy goes to a temporary file
// in the same folder and is renamed with `mv -n`, so it is atomic, never
// replaces a settings.json Hub or the user wrote meanwhile, and leaves the old
// file where it is. normalized() then keeps every value upstream's schema
// accepts. Inside Ryoku's lock process (LockState.locked) nothing is copied.
QtObject {
    id: root
    property bool ready: false
    property bool loading: false
    property bool saving: false
    property bool migrationPending: false
    property string error: ""
    property string statusMessage: ""
    property var values: defaults()
    property var savedValues: defaults()
    property var writingSnapshot: defaults()
    readonly property bool dirty: JSON.stringify(values) !== JSON.stringify(savedValues)
    readonly property bool valid: validate(values)
    // Status edge remains independent from the legacy Taskbar request.
    readonly property string statusEdge: values.chrome.statusEdge
    readonly property string notificationPopupPosition: values.chrome.notificationPopupPosition
    readonly property string actionLayerAnimation: (values.chrome && values.chrome.actionLayerAnimation) ? values.chrome.actionLayerAnimation : "scale"
    readonly property string hakuMenuHoverScale: (values.chrome && values.chrome.hakuMenuHoverScale) ? values.chrome.hakuMenuHoverScale : "1.05"
    readonly property real hakuMenuHoverScaleDelta: hakuMenuHoverScale === "1.00" ? 0 : hakuMenuHoverScale === "1.10" ? 0.1 : 0.05
    readonly property string hakuMenuTabStyle: (values.chrome && values.chrome.hakuMenuTabStyle === "pill") ? "pill" : "underline"
    readonly property string navigationOpenTrigger: (values.chrome && values.chrome.navigationOpenTrigger === "click") ? "click" : "hover"
    readonly property string hakuMenuOpenTrigger: (values.chrome && values.chrome.hakuMenuOpenTrigger === "click") ? "click" : "hover"
    readonly property int baseRadius: values.appearance.baseRadius
    // Hikai mode previews with the appearance draft.
    readonly property string colorMode: values.appearance.colorMode
    readonly property string surfaceTone: values.appearance.surfaceTone
    readonly property int roundedScreenRadius: values.roundedScreen.radius
    readonly property int roundedScreenBorderThickness: values.roundedScreen.borderThickness
    readonly property bool showWorkspaces: values.topbar.workspaces
    readonly property bool showWindowTitle: values.topbar.windowTitle
    readonly property bool showCenter: values.topbar.center
    readonly property bool showCava: values.topbar.cava
    readonly property string cavaStyle: (values.topbar && values.topbar.cavaStyle) ? values.topbar.cavaStyle : "box"
    readonly property bool showTray: values.topbar.tray
    readonly property bool showQuickControls: values.topbar.quickControls
    readonly property bool showDrawerOptions: values.topbar.drawerOptions
    readonly property bool showClock: values.topbar.clock
    readonly property bool showNotifications: values.topbar.notifications
    readonly property bool centerPromptEnabled: values.topbar.centerPromptEnabled !== false
    readonly property int centerPromptInterval: Number(values.topbar.centerPromptInterval) || 300
    readonly property int centerPromptDuration: Number(values.topbar.centerPromptDuration) || 10
    readonly property var centerPromptList: Array.isArray(values.topbar.centerPromptList) ? values.topbar.centerPromptList : []
    // Compact Dockbar behavior remains independent from Taskbar topology.
    readonly property string dockVisibilityMode: values.dock.visibilityMode
    readonly property bool dockExclusiveSpace: values.dock.exclusiveSpace
    readonly property int dockIconSize: values.dock.iconSize
    readonly property int dockHoverLift: values.dock.hoverLift
    readonly property int dockHoverScale: values.dock.hoverScale
    readonly property bool dockShowTrash: values.dock.showTrash
    readonly property bool dockShowDevices: values.dock.showDevices
    // Idle consumes only saved policy; editing a timeout cannot suspend during preview.
    readonly property bool idleEnabled: savedValues.idle.enabled

    // Choices upstream kept in state files; Hub writes them in the same file.
    property var extras: extraDefaults()
    readonly property bool taskbar: extras.desktop.taskbar === true
    // Where the launcher ("menu") pin sits among the Dock's pinned apps; -1 hides it.
    readonly property int menuPinIndex: Number.isInteger(extras.desktop.menuPinIndex) ? extras.desktop.menuPinIndex : 0
    readonly property string fontFamily: typeof extras.font.family === "string" && extras.font.family.trim() ? extras.font.family : "monospace"
    readonly property int fontSize: Number.isInteger(extras.font.size) && extras.font.size >= 8 && extras.font.size <= 32 ? extras.font.size : 14

    // Produce independent snapshots so Discard never shares mutable nested objects.
    function defaults() {
        return Defaults.shellDefaults()
    }
    function extraDefaults() {
        return {desktop: {taskbar: false, menuPinIndex: 0}, font: {family: "monospace", size: 14}}
    }
    // Mirror the backend contract before applying or accepting a response.
    function validate(draft) {
        var schema = defaults()
        if (!draft || draft.version !== Defaults.shellSchemaVersion || Object.keys(draft).length !== 7) return false
        for (var section of ["appearance", "roundedScreen", "topbar", "dock", "idle", "chrome"]) {
            if (!draft[section] || Object.keys(draft[section]).length !== Object.keys(schema[section]).length) return false
            for (var key in schema[section]) {
                var value = draft[section][key]
                if (section === "idle") {
                    if (typeof schema.idle[key] === "boolean") { if (typeof value !== "boolean") return false }
                    else if (!Number.isInteger(value) || value < (key === "dimPercent" ? 1 : 10) || value > (key === "dimPercent" ? 100 : 86400) || (key.endsWith("Timeout") && value % 10 !== 0)) return false
                }
                if (section === "chrome") {
                    var chromeAllowed = key === "statusEdge" ? ["top", "left"]
                        : key === "notificationPopupPosition" ? ["center", "anchor"]
                        : key === "hakuMenuHoverScale" ? ["1.00", "1.05", "1.10"]
                        : key === "hakuMenuTabStyle" ? ["underline", "pill"]
                        : (key === "navigationOpenTrigger" || key === "hakuMenuOpenTrigger") ? ["hover", "click"]
                        : ["scale", "fade", "unfold", "blur", "slide"]
                    if (chromeAllowed.indexOf(value) < 0) return false
                }
                if (section === "topbar") {
                    if (key === "cavaStyle") { if (["box", "pill", "fluid"].indexOf(value) < 0) return false }
                    else if (key === "centerPromptInterval") { if (!Number.isInteger(value) || value < 10 || value > 86400) return false }
                    else if (key === "centerPromptDuration") { if (!Number.isInteger(value) || value < 3 || value > 120) return false }
                    else if (key === "centerPromptList") { if (!Array.isArray(value) || value.some(function(v) { return typeof v !== "string" || !v.trim() || /[\r\n\0]/.test(v) }) || new Set(value).size !== value.length) return false }
                    else if (typeof value !== "boolean") return false
                }
                if (key === "visibilityMode" && ["autohide", "always"].indexOf(value) < 0) return false
                if (["exclusiveSpace", "showTrash", "showDevices"].indexOf(key) >= 0 && typeof value !== "boolean") return false
                if (key === "iconSize" && (!Number.isInteger(value) || value < 24 || value > 72 || value % 4 !== 0)) return false
                if (key === "hoverLift" && (!Number.isInteger(value) || value < 0 || value > 48)) return false
                if (key === "hoverScale" && (!Number.isInteger(value) || value < 0 || value > 100)) return false
                if (section === "roundedScreen" && (!Number.isInteger(value) || value < 0 || value > (key === "radius" ? 24 : 6))) return false
                if (key === "baseRadius" && (!Number.isInteger(value) || value < 0 || value > 24)) return false
                if (key === "colorMode" && ["dark", "light"].indexOf(value) < 0) return false
                if (key === "surfaceTone" && ["ink", "dark", "soft"].indexOf(value) < 0) return false
            }
        }
        return true
    }
    // Keep every valid stored value and fall back to upstream's default per key.
    function normalized(document) {
        var result = defaults()
        if (!document || typeof document !== "object") return result
        for (var section of ["appearance", "roundedScreen", "topbar", "dock", "idle", "chrome"]) {
            var stored = document[section]
            if (!stored || typeof stored !== "object") continue
            for (var key in result[section]) {
                if (!Object.prototype.hasOwnProperty.call(stored, key)) continue
                var draft = JSON.parse(JSON.stringify(result))
                draft[section][key] = stored[key]
                if (validate(draft)) result[section][key] = stored[key]
            }
        }
        return result
    }
    function normalizedExtras(document) {
        var result = extraDefaults()
        for (var section in result) {
            var stored = document && document[section]
            if (!stored || typeof stored !== "object") continue
            for (var key in result[section])
                if (Object.prototype.hasOwnProperty.call(stored, key) && typeof stored[key] === typeof result[section][key])
                    result[section][key] = stored[key]
        }
        return result
    }
    function parsed() {
        var text = settingsFile.text()
        if (!text || !text.trim()) return {}
        var document = JSON.parse(text)
        return document && typeof document === "object" && !Array.isArray(document) ? document : {}
    }
    // Update a validated draft atomically so Theme and every output react together.
    function setValue(section, key, value) {
        if (!ready || loading) return
        var draft = JSON.parse(JSON.stringify(values))
        if (!draft[section] || !Object.prototype.hasOwnProperty.call(draft[section], key)) return
        draft[section][key] = value
        if (!validate(draft)) { error = section === "idle" ? "Use increasing timeouts for enabled stages: dim, lock, display off, suspend (10–86400 seconds)." : "Invalid shell preference"; return }
        values = draft
        error = ""
        statusMessage = ""
    }
    // Restore the confirmed snapshot immediately without writing to disk.
    function discard() {
        if (saving || loading) return
        values = JSON.parse(JSON.stringify(savedValues))
        error = ""
        statusMessage = ""
    }
    // Reset is a preview; users still choose Apply or Discard.
    function reset() {
        if (!ready || saving || loading) return
        values = defaults()
        error = ""
        statusMessage = ""
    }
    // Replace the draft from the file; a malformed file keeps the last good values.
    function reload() {
        if (saving) return
        loading = true
        var keepDraft = ready && dirty
        try {
            var document = parsed()
            savedValues = normalized(document)
            extras = normalizedExtras(document)
            if (!keepDraft) values = JSON.parse(JSON.stringify(savedValues))
            error = ""
        } catch (e) {
            error = "Could not read " + Env.settingsFile + ": " + e.message
        }
        loading = false
        ready = true
    }
    function sameValue(a, b) {
        return a === b || JSON.stringify(a) === JSON.stringify(b)
    }
    // Write changed fields over the file so unrelated keys (Hub's and the extras) survive.
    function apply(keys) {
        if (!ready || (!dirty && !(keys && keys.length)) || !valid || loading || saving) return
        var document
        try { document = parsed() } catch (e) { error = "Could not read shell settings"; return }
        for (var section of ["appearance", "roundedScreen", "topbar", "dock", "idle", "chrome"]) {
            for (var key in values[section]) {
                if (keys ? !keys.includes(section + "." + key) : sameValue(values[section][key], savedValues[section][key])) continue
                if (!document[section] || typeof document[section] !== "object") document[section] = {}
                document[section][key] = values[section][key]
            }
        }
        write(document)
    }
    // Write one extra preference (desktop, font) the item's own controls change.
    function setExtra(section, key, value) {
        var document
        try { document = parsed() } catch (e) { error = "Could not read shell settings"; return }
        if (!document[section] || typeof document[section] !== "object") document[section] = {}
        document[section][key] = value
        write(document)
    }
    // Light/dark belongs to Ryoku: open Settings > Appearance > Style.
    // The Theme tab's Dark / Light switch applies the HakuSpace theme of the accent in use in that mode.
    function applyColorMode(mode) {
        HakuThemes.applyMode(mode)
    }
    function write(document) {
        saving = true
        error = ""
        pendingText = JSON.stringify(document, null, 2) + "\n"
        if (settingsFile.loaded) commitPending()
        else directory.running = true
    }
    property string pendingText: ""
    function commitPending() {
        settingsFile.setText(pendingText)
        pendingText = ""
        saving = false
        statusMessage = "Shell preferences saved."
        reload()
    }
    // Confirm only the topology preference after a successful controller transaction.
    function confirmStatusEdge(edge) {
        if (["top", "left"].indexOf(edge) < 0 || values.chrome.statusEdge === edge && savedValues.chrome.statusEdge === edge) return
        var draft = JSON.parse(JSON.stringify(values)), saved = JSON.parse(JSON.stringify(savedValues))
        draft.chrome.statusEdge = edge
        saved.chrome.statusEdge = edge
        savedValues = saved
        values = draft
    }

    property FileView settingsFile: FileView {
        path: Env.settingsFile
        blockLoading: true
        watchChanges: true
        atomicWrites: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.reload()
        onLoadFailed: {
            root.reload()
            // After the current creation pass, so a lock entry has handed over its lock first.
            Qt.callLater(root.moveLegacySettings)
        }
    }
    // The first write may come before Hub created the item's folder.
    property Process directory: Process {
        command: ["mkdir", "-p", "--", Env.configDir]
        onExited: root.commitPending()
    }
    property bool legacyChecked: false
    function moveLegacySettings() {
        if (legacyChecked || LockState.locked || settingsFile.loaded) return
        legacyChecked = true
        legacyMove.running = true
    }
    property Process legacyMove: Process {
        command: ["sh", "-c",
            "[ -f \"$1\" ] && [ ! -e \"$2/settings.json\" ] || exit 0; "
            + "mkdir -p -- \"$2\" && tmp=$(mktemp \"$2/.settings.json.XXXXXX\") || exit 1; "
            + "cp -- \"$1\" \"$tmp\" && mv -n -- \"$tmp\" \"$2/settings.json\"; rm -f -- \"$tmp\"",
            "hakuspace-settings-move", Env.legacySettingsFile, Env.configDir]
        onExited: root.settingsFile.reload()
    }
}
