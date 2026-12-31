pragma Singleton
import QtQuick
import Quickshell

// Serpantinum's path contract, retargeted into Ryoku's storage: the vendored
// payload (scripts, watchers, fonts, sounds, translations) ships beside this
// module, and all per-widget state lands under the ryoku namespaces instead of
// the upstream ones.
QtObject {
    id: root

    // The vendored payload: the module root two levels above singletons/system,
    // where Frame's Loader loads this scene from. resolvedUrl hands back a URL
    // object on this Qt, so stringify before trimming.
    readonly property string payloadDir: {
        let u = Qt.resolvedUrl("../..").toString();
        if (u.indexOf("file://") === 0) u = u.substring(7);
        if (u.endsWith("/")) u = u.substring(0, u.length - 1);
        return u;
    }

    // The equalizer's EasyEffects follows python in and out of use (media/equalizer.sh).
    Component.onCompleted: Quickshell.execDetached([payloadDir + "/media/equalizer.sh", "resume"])

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string xdgRuntimeDir: Quickshell.env("XDG_RUNTIME_DIR") || ""
    readonly property string xdgConfigHome: Quickshell.env("XDG_CONFIG_HOME") || (home + "/.config")
    readonly property string xdgDataHome: Quickshell.env("XDG_DATA_HOME") || (home + "/.local/share")
    readonly property string xdgStateHome: Quickshell.env("XDG_STATE_HOME") || (home + "/.local/state")
    readonly property string xdgCacheHome: Quickshell.env("XDG_CACHE_HOME") || (home + "/.cache")
    readonly property string xdgPicturesDir: Quickshell.env("XDG_PICTURES_DIR") || (home + "/Pictures")
    readonly property string xdgVideosDir: Quickshell.env("XDG_VIDEOS_DIR") || (home + "/Videos")

    // Persistent data on disk
    readonly property string configDir: xdgConfigHome + "/ryoku/python"
    readonly property string dataDir: xdgDataHome + "/ryoku/python"
    readonly property string stateDir: xdgStateHome + "/ryoku/python"
    readonly property string cacheDir: xdgCacheHome + "/ryoku/python"

    // Ephemeral data in RAM (tmpfs); ryoku's compositor name replaces the
    // upstream's, so a stray "serpantinum" run-dir never shadows this one.
    readonly property string runDir: (xdgRuntimeDir !== "" ? xdgRuntimeDir : "/tmp") + "/ryoku-python"
    readonly property string logDir: runDir + "/logs"

    readonly property string assetsPath: payloadDir + "/assets"
    readonly property string scriptsPath: payloadDir + "/scripts"
    readonly property string watchersPath: payloadDir + "/watchers"

    // Upstream's names for the same tree, so its new files need no edit.
    readonly property string serpantinumDir: payloadDir
    readonly property string qsDir: payloadDir

    // Plugins and everything they keep live in one folder that goes with python.
    readonly property string partsDir: xdgDataHome + "/ryoku/community-parts/python"
    readonly property string pluginsDir: partsDir + "/plugins"
    readonly property string pluginsLock: partsDir + "/plugins.lock.json"
    readonly property string pluginPlaces: partsDir + "/plugin-places.json"
    readonly property string pluginWidgetPlaces: partsDir + "/plugin-widget-places.json"
    readonly property string pluginsNixLock: partsDir + "/plugins.nix.json"
    readonly property string pluginsStaging: partsDir + "/staging"
    readonly property string pluginDataRoot: partsDir + "/data"
    readonly property string pluginCacheRoot: partsDir + "/cache"
    readonly property string pluginRegistryCache: partsDir + "/registry"
    readonly property string pluginRunRoot: runDir + "/plugins"
    readonly property string coreBinary: scriptsPath + "/plugin_core.py"

    function fileUrl(path) {
        let p = String(path || "");
        if (p === "" || /^[a-z]+:/.test(p)) return p;
        return "file://" + p.split("/").map(encodeURIComponent).join("/");
    }

    // Each directory is created once per session, not on every lookup.
    property var _ensuredDirs: ({})

    function _ensureDir(dirPath) {
        if (!dirPath || _ensuredDirs[dirPath]) return;
        _ensuredDirs[dirPath] = true;
        Quickshell.execDetached(["mkdir", "-p", dirPath]);
    }

    function _ensureSubdir(base, sub) {
        if (!sub || sub === "serpantinum" || base.endsWith("/" + sub)) {
            _ensureDir(base);
            return base;
        }
        let finalPath = base + "/" + sub;
        _ensureDir(finalPath);
        return finalPath;
    }

    function getConfigDir(widgetName) {
        return _ensureSubdir(configDir, widgetName);
    }

    function getDataDir(widgetName) {
        return _ensureSubdir(dataDir, widgetName);
    }

    function getCacheDir(widgetName) {
        return _ensureSubdir(cacheDir, widgetName);
    }

    function getStateDir(widgetName) {
        return _ensureSubdir(stateDir, widgetName);
    }

    function getRunDir(widgetName) {
        return _ensureSubdir(runDir, widgetName);
    }

    function getLogDir(widgetName) {
        return _ensureSubdir(logDir, widgetName);
    }
}
