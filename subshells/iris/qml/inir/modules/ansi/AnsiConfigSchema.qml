import QtQuick
import Quickshell.Io

// ANSi's part of the shell config (`ansi.*`). `look` is how everything is drawn; the rest is what stands where.
JsonObject {
    // The preset last worn; "" once something was changed by hand.
    property string preset: "box"
    // Looks the person kept: [{ name, values }], with the keys of a preset (Presets.js).
    property var saved: []
    property JsonObject look: JsonObject {
        // "auto" follows the shell, or "dark" and "light".
        property string scheme: "auto"
        // "terminal" (the sixteen colours of the terminals), "mono" (one ink and the accent), one light ("amber", "green",
        // "ice", "night"), sixteen of its own ("vga", "cga", "paper") or "own" (`ground` and `ink`, "#rrggbb").
        property string palette: "terminal"
        property string ground: ""
        property string ink: ""
        // "wallpaper", "red", "green", "yellow", "blue", "magenta", "cyan", "ink" or "own" (`accentOwn`, "#rrggbb").
        property string accent: "wallpaper"
        property string accentOwn: ""
        // Colours of the person's over the palette's ("#rrggbb": the ground, the ink and the six hues) and over what each
        // thing is written in (one of the look's by its name, or "#rrggbb"). Empty is how the look has it.
        property JsonObject tones: JsonObject {
            property string ground: ""
            property string ink: ""
            property string red: ""
            property string green: ""
            property string yellow: ""
            property string blue: ""
            property string magenta: ""
            property string cyan: ""
            property string line: ""
            property string focus: ""
            property string title: ""
            property string quiet: ""
            property string figures: ""
            property string gauge: ""
            property string graph: ""
            property string row: ""
            property string calm: ""
            property string warm: ""
            property string hot: ""
        }
        property string font: "JetBrains Mono"
        property int fontSize: 13
        // How tall a row is, in lines of the font.
        property real leading: 1.1
        // The shell's own words: "lower", "upper" or "asis".
        property string letterCase: "lower"
        // "round", "light", "heavy", "double", "dashed", "ascii", "block" or "none".
        property string frame: "round"
        // Pixels across a line, 0 for what goes with the letters.
        property int stroke: 0
        // How a title sits in the line: "line", "tab", "bracket", "inverse" or "plain".
        property string title: "line"
        property string titleAlign: "left"
        // Cells between the panes of the board.
        property int gap: 0
        // "blocks", "line", "dots", "bricks", "shades" or "ascii".
        property string gauge: "blocks"
        // "braille", "blocks", "line" or "bars".
        property string graph: "braille"
        // Levels turn yellow and red as they rise.
        property bool heat: true
        // "block", "outline", "dots", "shade" or "thin".
        property string digits: "block"
        // How the clock tells the time: "digits", "binary" or "bars".
        property string clock: "digits"
        property bool clockSeconds: false
        // What pictures are written in: "halves", "braille", "letters", "shades", or the "picture" itself.
        property string pictures: "halves"
        // "own", "sixteen" or "ink".
        property string pictureColours: "own"
        // What the desktop's wallpaper is written in: "look" (as `pictures`), one of its values, or "picture" as it is.
        property string wallpaper: "look"
        // Its cells, against the grid's own.
        property real wallpaperGrain: 0.75
        // What moves in its cells: "none", "rain", "swell", "stars" or "sound", from faint to 1.
        property string motion: "none"
        property real motionStrength: 0.8
        // The real picture shows under the pointer on the desktop.
        property bool lens: false
        // The apps and the terminals wear the palette, the ground and the accent too.
        property bool forApps: true
        // "icon" or "letters".
        property string appIcons: "icon"
        property real opacity: 0.9
        property bool blur: true
        // The dark lines of a tube over every surface, 0 for none.
        property real scanlines: 0
        // "block", "bar" or "underline".
        property string cursor: "block"
        property bool blink: true
        // How a surface comes: "draw", "dissolve", "fade" or "none".
        property string opening: "draw"
        property real speed: 1
    }
    // What the sound draws on the wallpaper while `look.motion` is "sound".
    property JsonObject sound: JsonObject {
        // "columns", "wave", "ring", "ripples", "tear" or "mosaic".
        property string form: "columns"
        // What they are made of: "light", "solid", "shades", "dots", "letters" or "line".
        property string fill: "light"
        // Where they come from: "bottom", "top", "left", "right", "both" (top and bottom) or "middle".
        property string edge: "bottom"
        // "picture", "accent", "ink", "heat", "hues" or "own" (from `low` to `high`).
        property string tint: "picture"
        property string low: ""
        property string high: ""
        // Where the bass stands: "middle", "first", "last" or "ends".
        property string bass: "middle"
        property real reach: 0.62
        // Cells of a column, and of the room after it.
        property int wide: 1
        property int space: 0
        property bool peaks: false
        // How slowly it falls, how much it hears, and how much the bass lights the whole picture.
        property real fall: 0.3
        property real gain: 1
        property real beat: 0
        // Steps a second.
        property int rate: 15
        // In silence: a slow swell instead of nothing.
        property bool breathes: false
    }
    // What a surface wears instead of the look: its frame, the colour of its line, of its title, of the line and title in
    // use and of its ground (as in `look.tones`), and how solid that ground is, -1 for the look's.
    property JsonObject dress: JsonObject {
        property JsonObject bar: JsonObject { property string frame: ""; property string line: ""; property string title: ""; property string accent: ""; property string ground: ""; property real opacity: -1 }
        property JsonObject dock: JsonObject { property string frame: ""; property string line: ""; property string title: ""; property string accent: ""; property string ground: ""; property real opacity: -1 }
        property JsonObject board: JsonObject { property string frame: ""; property string line: ""; property string title: ""; property string accent: ""; property string ground: ""; property real opacity: -1 }
        property JsonObject panes: JsonObject { property string frame: ""; property string line: ""; property string title: ""; property string accent: ""; property string ground: ""; property real opacity: -1 }
        property JsonObject launcher: JsonObject { property string frame: ""; property string line: ""; property string title: ""; property string accent: ""; property string ground: ""; property real opacity: -1 }
        property JsonObject menus: JsonObject { property string frame: ""; property string line: ""; property string title: ""; property string accent: ""; property string ground: ""; property real opacity: -1 }
        property JsonObject switcher: JsonObject { property string frame: ""; property string line: ""; property string title: ""; property string accent: ""; property string ground: ""; property real opacity: -1 }
        property JsonObject notices: JsonObject { property string frame: ""; property string line: ""; property string title: ""; property string accent: ""; property string ground: ""; property real opacity: -1 }
        property JsonObject osd: JsonObject { property string frame: ""; property string line: ""; property string title: ""; property string accent: ""; property string ground: ""; property real opacity: -1 }
        property JsonObject power: JsonObject { property string frame: ""; property string line: ""; property string title: ""; property string accent: ""; property string ground: ""; property real opacity: -1 }
        property JsonObject widgets: JsonObject { property string frame: ""; property string line: ""; property string title: ""; property string accent: ""; property string ground: "" }
    }
    // Two status lines, each with what it holds from its start, its centre and its end (Modules.js names them).
    property JsonObject bar: JsonObject {
        // "strip" runs the whole side, "float" stands clear of it in a frame, "blocks" gives each part its own.
        property string style: "strip"
        // "always" keeps its room, "desktop" is there on an empty workspace, "hover" while the pointer is at the edge.
        property string visibility: "always"
        // Between parts: "space", "pipe", "slash", "dot", "bracket" or "arrow" (segments that point at each other).
        property string separator: "pipe"
        // How a part says what it is: "word" or "none".
        property string names: "word"
        property bool gauges: true
        // Pixels from the screen's edge for "float" and "blocks".
        property int margin: 8
        // Pixels added above and below the row.
        property int padding: 4
        property list<string> screenList: []
        property JsonObject top: JsonObject {
            property bool enable: true
            property list<string> start: ["logo", "workspaces", "title"]
            property list<string> center: ["clock"]
            property list<string> end: ["media", "tray", "network", "volume", "battery", "release", "notices", "power"]
        }
        property JsonObject bottom: JsonObject {
            property bool enable: false
            property list<string> start: ["windows"]
            property list<string> center: []
            property list<string> end: ["cpu", "memory", "temperature", "weather", "uptime"]
        }
        // "names", "numbers" or "dots".
        property string workspaceStyle: "numbers"
        property int titleLength: 48
        // Tray icons: how many, how tall against a letter, and drawn as the dock's ("own"), as they come ("clear") or in "ink".
        property int trayMax: 8
        property real traySize: 1.15
        property string trayLook: "own"
        // Cells of a gauge.
        property int gaugeWidth: 5
        // What plays: the cells its words may take, what the wheel over it changes ("songs", "players" or "volume").
        property JsonObject media: JsonObject {
            property bool artist: true
            property int length: 40
            property string wheel: "songs"
            property bool keys: false
            property bool progress: true
        }
        property bool date: true
        // The colour of a part, by its name: { clock: "yellow", cpu: "#88c0d0" }.
        property var tones: ({})
        // What the board key says; empty for "iNiR".
        property string mark: ""
    }
    // The tiled board. Each page is a tree: { name, root }, a node { dir: "h" or "v", sizes: [], kids: [] } or a
    // { module }. Empty means the pages ANSi ships (Layouts.js).
    property JsonObject board: JsonObject {
        property var pages: []
        property int page: 0
        // Shares of the screen.
        property real width: 0.78
        property real height: 0.74
        // "center", "drop" (hangs from the status line) or "full".
        property string place: "center"
        // How much the desktop darkens behind what is open.
        property real veil: 0.3
        property bool hints: true
    }
    // Where Settings opens: what stands over it, and its panes.
    property JsonObject home: JsonObject {
        // "tall", "low" or "none".
        property string head: "tall"
        // "you" (the picture of the account), "none", or a drawing of Sprites.js.
        property string face: "you"
        // What is written tall: "name", "time", "host" or "words" of the person's own.
        property string big: "name"
        property string words: ""
        // The line under it: one of the shell's a "day", "own" or "none".
        property string line: "day"
        property string lineOwn: ""
        property bool wallpaper: true
        property bool families: true
        // The options at hand (Pins.qml), and the panes as the board keeps them; none is how it came.
        property var options: ["ansi.look.scheme", "ansi.look.fontSize", "ansi.look.opacity", "ansi.dock.enable", "do.nextWallpaper"]
        property var tree: ({})
        // Arrangements the person kept: [{ root }]. Each is called after what it holds.
        property var kept: []
    }
    // Modules of the person's own: [{ id, title, command, interval }]. What the command prints is the pane.
    property var commands: []
    property JsonObject launcher: JsonObject {
        // "center", "top" or "bottom".
        property string place: "center"
        property int width: 96
        property int rows: 14
        property bool preview: true
        // What it lists before a word is written: "recent" or "windows".
        property string home: "recent"
        // Times opened, from before every launcher shared one count: AppSearch takes it over.
        property var usage: ({})
    }
    property JsonObject wallpapers: JsonObject {
        // "list", "slats", "map" (all of them at once) or "tuner" (a set with a channel for each).
        property string look: "slats"
        // The map goes by "colour" or as the "folder" has them.
        property string order: "colour"
        // The web's go by "top" (of the month), "hot", "newest", "favorites" or "random", where the catalog can.
        property string webOrder: "top"
    }
    // Alt+Tab, when the shell and not the compositor answers it.
    property JsonObject switcher: JsonObject {
        // "panes", "reel", "stack", "icons", "list", "tree", "line" (the status line turns into them) or "none" (nothing drawn).
        property string look: "panes"
        property real size: 1
        // The windows in "cells" or as the "picture" they are.
        property string pictures: "cells"
        // How much it dims behind, -1 for what the board does.
        property real veil: -1
        // "all" the windows, or the ones of this "workspace".
        property string scope: "all"
    }
    property JsonObject notifications: JsonObject {
        // "topLeft", "top", "topRight", "bottomLeft", "bottom", "bottomRight" or "off".
        property string position: "topRight"
        property int maxVisible: 4
        property int width: 48
        // Rows of what it says, its picture and its time.
        property int lines: 3
        property bool pictures: true
        property bool time: true
    }
    property JsonObject dock: JsonObject {
        property bool enable: true
        // "bottom", "left" or "right"; along it "start", "center" or "end", this many pixels from the edge.
        property string edge: "bottom"
        property string align: "center"
        property int margin: 6
        // "desktop" (on an empty workspace), "always" (keeps its room) or "hover".
        property string visibility: "desktop"
        // "frame", "bare" (its ground alone) or "none" (the apps on the wallpaper).
        property string ground: "frame"
        // "icons" written in cells, "clear" as they are, "letters" (two) or "names".
        property string style: "icons"
        // Cells across an icon, 2 to 8, and between two.
        property int iconSize: 4
        property int gap: 1
        // The cells of an icon: "fine", "medium" or "coarse"; in the colours of the "look", its "own" or one "ink".
        property string grain: "fine"
        property string colours: "look"
        // Open windows: "line", "dots", "fill" (reverse) or "none".
        property string marks: "line"
        // "all", "kept" or "open".
        property string show: "all"
        // The name of the app under the pointer, and a key to the launcher.
        property bool names: true
        property bool launcher: false
        // A click on the app in front puts its window away.
        property bool clickMinimizes: true
        // The windows of the app under the pointer: of any "open" one, of one with "several", or "none"; how many cells
        // across, in "cells" or as the "picture" they are.
        property string previews: "open"
        property int previewWidth: 30
        property string previewPictures: "picture"
        property list<string> screenList: []
    }
    property JsonObject osd: JsonObject {
        // "off", "top", "center", "bottom" or "line" (the status line tells it).
        property string position: "bottom"
        property int holdMs: 1300
        property int width: 44
    }
    property JsonObject power: JsonObject {
        // "list" or "row" (the drawings side by side).
        property string look: "list"
        property bool drawing: true
        property real veil: 0.55
    }
    property JsonObject lock: JsonObject {
        // What the wallpaper is written in behind it: as `look.pictures`, or "look" to follow it.
        property string picture: "letters"
        property real dim: 0.45
        property bool facts: true
        // What moves behind it: "none" (the wallpaper) or a scene (Tui.scenes). The rest screen has its own.
        property string scene: "none"
        property string rest: "none"
    }
    property JsonObject scene: JsonObject {
        // The one the Scene pane shows.
        property string name: "globe"
    }
    property JsonObject characters: JsonObject {
        // The last signs copied from the character map.
        property var recent: []
    }
    property JsonObject calculator: JsonObject {
        // [{ of, is }]
        property var tape: []
    }
    property JsonObject snake: JsonObject {
        property int best: 0
    }
    property JsonObject processes: JsonObject {
        // "cpu" or "memory".
        property string sort: "cpu"
    }
    property JsonObject widgets: JsonObject {
        property string design: "ansi"
        // The ground under a desktop pane, 0 to 1; never less than its words need to be read.
        property real opacity: 0.9
    }
    property JsonObject settings: JsonObject {
        // Settings opens over the desktop, inside the shell, instead of in its own window.
        property bool overlay: true
    }
}
