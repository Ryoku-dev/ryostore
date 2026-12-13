pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."

// Ryoku adapter for upstream services/WallpaperSettingsStore.qml. Upstream reads
// and writes its preferences through hikai_wallpaper_settings_ctl.py. Here the
// same document (schema, defaults and validation are upstream's) lives in
// ~/.config/ryoku/subshells/hakuspace/wallpaper.json. Only the browser section
// (media filter, sort) changes anything: Ryogami plays and caches videos, so the
// playback and proxy sections are kept for the document's shape alone and the
// workspace toolbar does not offer them.
QtObject {
    id: root
    // Draft preferences stay separate from the confirmed snapshot.
    property var values: defaults()
    property var savedValues: defaults()
    property bool ready: false
    property bool loading: false
    property bool saving: false
    property string error: ""
    property string statusMessage: ""
    readonly property bool dirty: JSON.stringify(values) !== JSON.stringify(savedValues)
    readonly property bool valid: validate(values)
    readonly property string path: Env.configDir + "/wallpaper.json"
    signal applied()

    // Upstream's schema.
    function defaults() {
        return {version: 1, playback: {profile: "screen", hardwareDecode: "auto", pauseWhenFullscreen: true,
            unloadWhenHidden: true, unloadDelaySec: 20, loop: true}, proxy: {buildPolicy: "on-select", maxCacheMiB: 4096},
            browser: {filter: "static", sort: "name", showMetadata: true, motionPreview: false}}
    }
    function validate(draft) {
        var schema = defaults()
        if (!draft || draft.version !== 1 || Object.keys(draft).length !== 4) return false
        var enums = {profile: ["low-memory", "screen", "original"], hardwareDecode: ["auto", "prefer", "software"],
            buildPolicy: ["on-select", "background", "manual"], filter: ["static", "video"], sort: ["name", "name-desc", "newest"]}
        for (var section of ["playback", "proxy", "browser"]) {
            if (!draft[section] || Object.keys(draft[section]).length !== Object.keys(schema[section]).length) return false
            for (var key in schema[section]) {
                var value = draft[section][key]
                if (enums[key]) { if (!enums[key].includes(value)) return false }
                else if (key === "maxCacheMiB") { if (!Number.isInteger(value) || value < 64 || value > 65536) return false }
                else if (key === "unloadDelaySec") { if (!Number.isInteger(value) || value < 1 || value > 600) return false }
                else if (typeof value !== "boolean" || (key === "motionPreview" && value)) return false
            }
        }
        return true
    }
    // Keep each valid stored value; anything else falls back to the default.
    function normalized(document) {
        var result = defaults()
        for (var section of ["playback", "proxy", "browser"]) {
            var stored = document && document[section]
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
    function setValue(section, key, value) {
        if (!ready || loading) return
        var next = JSON.parse(JSON.stringify(values))
        if (!next[section] || !Object.prototype.hasOwnProperty.call(next[section], key)) return
        next[section][key] = value
        if (validate(next)) { values = next; error = ""; statusMessage = "" }
    }
    function discard() { if (!loading && !saving) { values = JSON.parse(JSON.stringify(savedValues)); error = "" } }
    function reset() { if (ready && !loading && !saving) values = defaults() }
    function reload() {
        if (saving) return
        loading = true
        var keepDraft = ready && dirty
        try {
            var text = file.text()
            savedValues = normalized(text && text.trim() ? JSON.parse(text) : {})
            if (!keepDraft) values = JSON.parse(JSON.stringify(savedValues))
            error = ""
        } catch (e) {
            error = "Could not read " + root.path + ": " + e.message
        }
        loading = false
        ready = true
    }
    function apply(keys) {
        if (!ready || (!dirty && !(keys && keys.length)) || !valid || loading || saving) return
        var next = JSON.parse(JSON.stringify(savedValues))
        for (var section of ["playback", "proxy", "browser"]) {
            for (var key in values[section]) {
                if (keys ? keys.includes(section + "." + key) : values[section][key] !== savedValues[section][key])
                    next[section][key] = values[section][key]
            }
        }
        saving = true
        pendingText = JSON.stringify(next, null, 2) + "\n"
        if (file.loaded) commitPending()
        else directory.running = true
    }
    property string pendingText: ""
    function commitPending() {
        file.setText(pendingText)
        pendingText = ""
        saving = false
        statusMessage = "Wallpaper settings saved"
        reload()
        applied()
    }

    property FileView file: FileView {
        path: root.path
        blockLoading: true
        watchChanges: true
        atomicWrites: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.reload()
        onLoadFailed: root.reload()
    }
    // The first write may come before Hub created the item's folder.
    property Process directory: Process {
        command: ["mkdir", "-p", "--", Env.configDir]
        onExited: root.commitPending()
    }
}
