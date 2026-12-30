pragma Singleton
import QtQuick
import "."

// Ryoku adapter for upstream services/SettingsCoordinator.qml. Upstream routes
// every setting to its scripts; HakuMenu's theme cards only need the bar layout,
// which is the item's own setting. Accent and light/dark are HakuThemes'.
QtObject {
    readonly property bool busy: false
    readonly property string runtimeError: ""
    function read(key) { return undefined }
    function set(key, value) {
        if (key === "layout") ShellSettingsStore.setLayout(value)
    }
}
