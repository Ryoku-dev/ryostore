pragma Singleton

import QtQuick
import Quickshell
import "../utils"

// Upstream's Caelestia.Config LibConfig, what it moved to its library's own file. The saved
// `paths.wallpaperDir` of earlier versions still decides. Smart mode and flavour are Ryoku's matugen.
Singleton {
    readonly property string wallpapersDir: Quickshell.env("CAELESTIA_WALLPAPERS_DIR") || Paths.absolutePath(GlobalConfig._v(["paths", "wallpaperDir"], `${Paths.pictures}/Wallpapers`))
    readonly property string recordingsDir: Quickshell.env("CAELESTIA_RECORDINGS_DIR") || `${Quickshell.env("XDG_VIDEOS_DIR") || `${Paths.home}/Videos`}/Recordings`
}
