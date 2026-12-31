import QtQuick
import Quickshell

// Ryoku's current wallpaper on `screen` as a still picture (a video wallpaper
// gives its poster), from the feed Ryoku's own lock screen reads. For the lock
// screens: their process has no wallpaper window behind an opaque surface.
Loader {
    id: feed
    property var screen: null
    readonly property string url: item?.wallpaperUrl ?? ""
    Component.onCompleted: setSource("file://" + (Quickshell.env("RYOKU_SHELL_DIR")
            || (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"))
        + "/quickshell/shell/modules/wallpaper/Wallpaper.qml", { screen: feed.screen })
}
