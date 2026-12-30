pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku

// Ryoku adapter for upstream services/IconResolver.qml. Upstream streams icon
// paths from dock_icon_watch.py; Ryoku's icon index already follows the theme,
// so this asks it and runs nothing.
QtObject {
    id: root

    readonly property var iconSources: ({})
    readonly property bool iconSourcesReady: true
    readonly property string error: ""
    readonly property bool watcherFailed: false

    function setBucket(key, icons) {}
    function clearBucket(key) {}
    function retryWatcher() {}

    function _direct(raw) {
        if (raw.startsWith("file://") || raw.startsWith("image://")) return raw
        return raw.startsWith("/") ? "file://" + raw : ""
    }
    function iconSource(icon) {
        var raw = String(icon || "")
        return _direct(raw) || Ryoku.Icons.path(raw || "application-x-executable", "application-x-executable")
    }
    function optionalIconSource(icon) {
        var raw = String(icon || "")
        return raw ? _direct(raw) || Quickshell.iconPath(raw, true) || "" : ""
    }
    // Tray items hand over an image URL or a bare theme name.
    function trayIconSource(icon) {
        var raw = String(icon || "")
        return raw ? _direct(raw) || "image://icon/" + raw : ""
    }
}
