pragma Singleton
import QtQuick
import Quickshell

// Ryoku adapter for upstream services/Env.qml. Upstream reads and writes state
// files its scripts keep under ~/.local/state/hakuspace and ~/.local/bin; inside
// Ryoku the item keeps its state in the XDG roots Ryoku gives store items and
// ships no scripts, so every path below is the item's own.
QtObject {
    id: root

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME") || (root.home + "/.config")) + "/ryoku/subshells/hakuspace"
    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (root.home + "/.local/state")) + "/ryoku/subshells/hakuspace"
    readonly property string dataDir: (Quickshell.env("XDG_DATA_HOME") || (root.home + "/.local/share")) + "/ryoku/subshells/hakuspace"
    readonly property string cacheDir: (Quickshell.env("XDG_CACHE_HOME") || (root.home + "/.cache")) + "/ryoku/subshells/hakuspace"
    // Hub writes the item's settings descriptor (data/settings/hakuspace-settings.json) here.
    readonly property string settingsFile: root.configDir + "/settings.json"
    // Upstream's own settings document; ShellSettingsStore copies it once into settingsFile.
    readonly property string legacySettingsFile: Quickshell.env("HAKUSPACE_HIKAI_SETTINGS_FILE") || (root.home + "/hakucfg/hikai/hikai-shell.json")

    readonly property string stateWallpaperCurrent: root.stateDir + "/wallpaper.current.json"
    readonly property string themeDir: root.stateDir + "/theme"
    readonly property string stateDesktopIconsEnabled: root.stateDir + "/desktop.icons.enabled"
    readonly property string stateDesktopWidgetsLayout: root.stateDir + "/desktop.widgets.layout.json"
    // Upstream's script folder: only the scripts carried as adapters are in it.
    readonly property string binDir: Qt.resolvedUrl("../scripts").toString().replace("file://", "")
}
