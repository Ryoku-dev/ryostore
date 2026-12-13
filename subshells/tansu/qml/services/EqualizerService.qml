pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku

// Ryoku owns the live filter. Custom curves are stored locally and applied as
// one ordered graph update; preamp, EasyEffects chains and Last.fm remain
// unavailable because Ryoku's filter has no corresponding controls.
Singleton {
    id: root

    // ===== the curve =====
    readonly property var bandLabels: Ryoku.Equalizer.bandLabels
    readonly property real bandRange: Ryoku.Equalizer.range
    readonly property real preampRange: 12

    readonly property var bands: Ryoku.Equalizer.gains
    readonly property real preamp: 0
    readonly property bool curvesSupported: typeof Ryoku.Equalizer.setCurve === "function"
    property string chosenCustom: ""
    readonly property string presetName: root.chosenCustom && root.matchesCustom(root.chosenCustom)
        ? root.chosenCustom : Ryoku.Equalizer.preset
    readonly property bool pending: false
    readonly property bool needsManualSave: false

    readonly property var presetNames: Ryoku.Equalizer.presets

    property var customPresets: ({})
    readonly property var customNames: Object.keys(root.customPresets).sort()
    readonly property string customPath: (Quickshell.env("XDG_STATE_HOME")
        || Quickshell.env("HOME") + "/.local/state") + "/ryoku/subshells/tansu/eq-curves.json"
    property bool customDirty: false

    function matchesCustom(name) {
        var saved = root.customPresets[name]
        if (!saved || saved.length !== root.bands.length) return false
        for (var i = 0; i < saved.length; i++)
            if (Number(saved[i]) !== Number(root.bands[i])) return false
        return true
    }
    function copyCustom() {
        var copy = Object.create(null)
        for (var name of Object.keys(root.customPresets)) copy[name] = root.customPresets[name]
        return copy
    }
    function flushCustom() {
        if (customWriter.running || !root.customDirty) return
        root.customDirty = false
        customWriter.command = ["sh", "-c",
            "mkdir -p \"$(dirname \"$1\")\" || exit 1; t=$(mktemp \"$1.XXXXXX\") || exit 1; trap 'rm -f \"$t\"' EXIT; printf '%s\\n' \"$2\" > \"$t\" && mv -f \"$t\" \"$1\"",
            "tansu-eq-curves", root.customPath, JSON.stringify(root.customPresets)]
        customWriter.running = true
    }
    Process {
        id: customWriter
        onExited: (code, status) => {
            if (code !== 0)
                Quickshell.execDetached(["notify-send", "Tansu equalizer", "Could not save custom curves"])
            if (root.customDirty) root.flushCustom()
            else if (code === 0) customFile.reload()
        }
    }
    FileView {
        id: customFile
        path: root.customPath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            if (customWriter.running || root.customDirty) return
            try {
                var stored = JSON.parse(text())
                var clean = Object.create(null)
                if (stored && typeof stored === "object") {
                    for (var name of Object.keys(stored)) {
                        var curve = stored[name]
                        if (!name || name.length > 60 || root.presetNames.indexOf(name) >= 0
                            || !Array.isArray(curve) || curve.length !== root.bandLabels.length) continue
                        var values = []
                        for (var i = 0; i < curve.length; i++) {
                            var value = Number(curve[i])
                            if (!isFinite(value) || value < -root.bandRange || value > root.bandRange) break
                            values.push(Math.round(value))
                        }
                        if (values.length === root.bandLabels.length) clean[name] = values
                    }
                }
                root.customPresets = clean
            } catch (e) {
                console.warn("Tansu equalizer: invalid custom curves")
            }
        }
    }

    readonly property string activePreset: ""
    readonly property var availablePresets: []

    readonly property string lastfmKey: ""
    readonly property bool autoEnabled: false

    signal openRequested()

    function refresh() {
        Ryoku.Equalizer.refresh()
    }

    // ===== changing it =====
    function setBand(index, value) {
        const v = Math.max(-root.bandRange, Math.min(root.bandRange, Math.round(value)))
        if (root.bands[index] === v)
            return
        Ryoku.Equalizer.setBand(index, v)
    }

    function resetBand(index) {
        root.setBand(index, 0)
    }

    function setPreamp(value) {
    }

    function save() {
    }

    function revert() {
    }

    function discardIfPending() {
    }

    function applyPreset(name) {
        if (root.presetNames.indexOf(name) >= 0) {
            root.chosenCustom = ""
            Ryoku.Equalizer.applyPreset(name)
        }
    }

    function applyAny(name) {
        if (Object.prototype.hasOwnProperty.call(root.customPresets, name)) {
            if (root.curvesSupported && Ryoku.Equalizer.setCurve(root.customPresets[name]))
                root.chosenCustom = name
        } else {
            root.applyPreset(name)
        }
    }

    function saveCustom(name) {
        name = String(name || "").trim()
        if (!root.curvesSupported || !name || name.length > 60 || root.presetNames.indexOf(name) >= 0)
            return
        var next = root.copyCustom()
        next[name] = Array.from(root.bands)
        root.customPresets = next
        root.chosenCustom = name
        root.customDirty = true
        root.flushCustom()
    }

    function deleteCustom(name) {
        if (!Object.prototype.hasOwnProperty.call(root.customPresets, name)) return
        var next = root.copyCustom()
        delete next[name]
        root.customPresets = next
        if (root.chosenCustom === name) root.chosenCustom = ""
        root.customDirty = true
        root.flushCustom()
    }

    function setActivePreset(name) {
    }

    function createActivePreset(name) {
    }

    function setLastfmKey(key) {
    }

    function toggleAuto() {
    }

    function setAuto(on) {
    }

    // ===== ipc =====
    IpcHandler {
        target: "tansu-eq"

        // Open (or put away) the equalizer card on the focused monitor.
        function open(): void {
            root.openRequested()
        }

        function preset(name: string): void {
            root.applyAny(name)
        }

        function get(): string {
            return JSON.stringify({
                bands: root.bands,
                preset: root.presetName,
                on: Ryoku.Equalizer.on
            })
        }
    }
}
