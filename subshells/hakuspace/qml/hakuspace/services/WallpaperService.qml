pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import "."

// Ryoku adapter for upstream services/WallpaperService.qml. Upstream renders
// every wallpaper itself (image and mpv video surfaces, proxies, a cache and a
// commit handshake through wallpaper_ctl.py). In Ryoku, Ryogami owns every
// wallpaper, its transitions and video playback, so this keeps upstream's
// public face for the picker only:
// - `current` is the wallpaper Ryogami shows, from its outputs.json;
// - `select()` hands the path to Ryogami through WallpaperApply, on every
//   output as upstream did;
// - `command(["inspect", path])` has no backend: Ryoku keeps no media
//   inspector, so it answers empty and the hover card reads "Metadata
//   unavailable". Indexed files already carry their size from Ryogami's index.
QtObject {
    id: root

    property var current: ({})
    property string requestedPath: ""
    property string requestedProfile: "screen"
    property string error: ""
    readonly property bool busy: false
    readonly property var preferences: WallpaperSettingsStore.savedValues
    readonly property string playbackState: current.kind === "video" ? "PLAYING" : "STOPPED"

    readonly property string cacheRoot: (Quickshell.env("XDG_CACHE_HOME") || (Env.home + "/.cache")) + "/ryogami"

    function expand(path) {
        var value = String(path || "")
        if (value === "~") return Env.home
        return value.indexOf("~/") === 0 ? Env.home + value.slice(1) : value
    }

    // Nothing to stop: no renderer runs in the item.
    function shutdown() {}
    function command(args) {
        return ["true"]
    }
    // Encode fragments and non-ASCII paths once for local previews and video URLs.
    function fileUrl(path) { return path ? "file://" + path.split("/").map(encodeURIComponent).join("/") : "" }
    // Ryogami picks the playback quality for its own video surfaces.
    function select(path, profile, build) {
        if (!path) return false
        requestedPath = path
        requestedProfile = profile || preferences.playback.profile
        error = ""
        Ryoku.WallpaperApply.apply(path, "")
        return true
    }
    // Ryogami prepares videos itself when one is applied.
    function warm(records) {}

    // outputs.json: {"*": {path, type}} for every output, or one row per output.
    function readOutputs(text) {
        var data = {}
        try { data = JSON.parse(text || "{}") } catch (failure) { data = {} }
        var record = data["*"] || data[Object.keys(data)[0]]
        root.current = record && record.path
            ? {path: root.expand(record.path), kind: record.type === "video" ? "video" : "static"} : ({})
    }

    property FileView outputs: FileView {
        path: root.cacheRoot + "/outputs.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.readOutputs(text())
        onLoadFailed: root.current = ({})
    }
    // the video cache is Ryogami's own
    function refreshCache() {}
}
