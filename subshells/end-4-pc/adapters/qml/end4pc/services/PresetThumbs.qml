pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../modules/common"

// Preset cards fall back to the wallpaper image itself when no thumbnail
// exists, so nothing is generated here.
Singleton {
    id: root

    readonly property string thumbsDir: `${Directories.cache}/presets_local_thumbs`

    function cleanPath(source) {
        const raw = String(source ?? "")
        if (raw === "") return ""
        return decodeURIComponent(raw.replace(/^file:\/\//, ""))
    }

    function keyFor(source) {
        return Qt.md5(root.cleanPath(source))
    }

    function thumbFor(source) {
        return ""
    }

    function request(source) {
    }
}
