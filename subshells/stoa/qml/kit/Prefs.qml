pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons

// The person's own choices. Settings writes the same file through data/settings/stoa-settings.json.
Singleton {
    id: root
    readonly property alias poster: a.poster
    readonly property alias board: a.board
    readonly property alias width: a.width
    readonly property alias series: a.series
    readonly property alias motion: a.motion
    readonly property alias size: a.size
    readonly property alias wear: a.wear
    readonly property alias bar: a.bar
    readonly property alias clock: a.clock
    readonly property alias seconds: a.seconds
    readonly property alias barTray: a.barTray
    readonly property alias barMedia: a.barMedia
    readonly property alias dock: a.dock
    readonly property alias dockSize: a.dockSize
    readonly property alias prints: a.prints
    readonly property alias web: a.web
    readonly property alias quotes: a.quotes
    property bool loaded: false
    readonly property bool half: clock === "auto" ? !TimeFormat.is24h : clock === "12"
    // Qt's own h only counts to twelve when AM or PM is printed too
    function hhmm(d) { return root.half ? (d.getHours() % 12 || 12) + Qt.formatTime(d, ":mm") : Qt.formatTime(d, "HH:mm") }
    function set(key, value) {
        if (a[key] === value) return;
        a[key] = value;
        file.writeAdapter();
    }
    FileView {
        id: file
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/ryoku/subshells/stoa/settings.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.loaded = true
        onLoadFailed: root.loaded = true
        adapter: JsonAdapter {
            id: a
            property bool poster: true            // the poster on the left keeps its own width
            property bool board: true             // the printed board behind the windows
            property string width: "normal"       // slim, normal, wide
            property string series: "each"        // each workspace its own poster, or one of them for all
            property string motion: "full"        // full, calm, still
            property real size: 1
            property real wear: 0.8               // how worn the big type is
            property string bar: "always"         // always, auto
            property string clock: "auto"         // auto, 24, 12
            property bool seconds: false
            property bool barTray: true
            property bool barMedia: true
            property string dock: "auto"          // auto, always, off
            property real dockSize: 1
            property string prints: "dots"         // dots, grain, colour: how app icons and covers are printed
            property string web: "duckduckgo"
            property bool quotes: true
        }
    }
}
