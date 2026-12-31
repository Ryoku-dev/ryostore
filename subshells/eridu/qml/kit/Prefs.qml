pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons

// The person's own choices. Hub writes the same file through data/settings/eridu-settings.json.
Singleton {
    id: root

    readonly property alias agent: a.agent
    readonly property alias stage: a.stage
    readonly property alias width: a.width
    readonly property alias pose: a.pose
    readonly property alias inside: a.inside
    readonly property alias motion: a.motion
    readonly property alias spin: a.spin
    readonly property alias gaze: a.gaze
    readonly property alias talk: a.talk
    readonly property alias fps: a.fps
    readonly property alias crawl: a.crawl
    readonly property alias dock: a.dock
    readonly property alias size: a.size
    readonly property alias seconds: a.seconds
    readonly property alias met: a.met
    readonly property alias aside: a.aside
    readonly property alias terminal: a.terminal
    readonly property alias bar: a.bar
    readonly property alias clock: a.clock
    readonly property alias barMedia: a.barMedia
    readonly property alias barLoad: a.barLoad
    readonly property alias barSound: a.barSound
    readonly property alias barTray: a.barTray
    readonly property alias dockSize: a.dockSize
    readonly property alias dockNames: a.dockNames
    readonly property alias dockAgent: a.dockAgent
    readonly property alias columns: a.columns
    readonly property alias lean: a.lean
    readonly property alias web: a.web
    property bool loaded: false
    readonly property bool half: clock === "auto" ? !TimeFormat.is24h : clock === "12"
    // Qt's own h only counts to twelve when AM or PM is printed too
    function hhmm(d) { return root.half ? (d.getHours() % 12 || 12) + Qt.formatTime(d, ":mm") : Qt.formatTime(d, "HH:mm") }

    function set(key, value) {
        if (a[key] === value) return;
        a[key] = value;
        file.writeAdapter();
    }

    // the desktop's own: the space around windows, and whether niri puts a lone column in the middle
    property real gap: 12
    property bool centred: true
    FileView {
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/ryoku/desktop.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const d = JSON.parse(text());
                root.gap = d.desktop?.appearance?.gapsOut ?? 12;
                root.centred = d.wm?.niri?.alwaysCenterSingleColumn ?? true;
            } catch (e) {}
        }
    }
    FileView {
        id: file
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/ryoku/subshells/eridu/settings.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.loaded = true
        onLoadFailed: root.loaded = true
        adapter: JsonAdapter {
            id: a
            property string agent: "jane"
            property string stage: "left"         // left, off
            property string width: "normal"       // slim, normal, wide
            property string pose: "full"          // full, close
            property bool inside: false           // the agent stays off the windows
            property string motion: "full"        // full, calm, still
            property bool spin: true
            property bool gaze: true
            property bool talk: true
            property int fps: 60
            property bool crawl: true
            property string dock: "auto"          // auto, always, off
            property real size: 1
            property bool seconds: false
            property bool terminal: false                 // Eridu's fastfetch greeting
            property string bar: "always"                 // always, auto
            property string clock: "auto"                 // auto, 24, 12
            property bool barMedia: true
            property bool barLoad: true
            property bool barSound: true
            property bool barTray: true
            property real dockSize: 1
            property bool dockNames: true
            property bool dockAgent: true                 // the agent's own key at the end of the dock
            property int columns: 0                       // launcher, 0 fits the screen
            property bool lean: true                      // the launcher's wall of tiles leans
            property string web: "duckduckgo"             // where ? searches
            property bool met: false              // the first agent was offered once
            property list<string> aside: []       // Ryoku's widgets that Eridu's took the place of
        }
    }
}
