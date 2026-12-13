import Quickshell
import Quickshell.Io
import QtQuick
import shell.services as Ryoku
import Ryoku.Ui.Singletons
import "../modules/common/functions/Extras.js" as X
import "../modules/common/functions/ClipPins.js" as Pins
import "."
import "../modules/common"

// Ryoku adapter (clipboard part only): the clipboard history is Ryoku's (Ryoku.Clipboard,
// kept by the Ryoku daemon), so the Clipboard card lists, copies, deletes and pins (stars)
// Ryoku's entries; no cliphist and no clipboard watcher run here. Everything else in this
// file is upstream's.
//
// The system side of the launcher extras -- what AppSource.qml is to apps.
// Overview.qml stays UI; it hands this file the search box's text and reads
// back what the box is asking for (`mode`) plus everything the cards show.
//
//   mode "calc"    calculator     (CalculatorCard.qml, all maths in Calc.js)
//   mode "clip"    clipboard      (ClipboardCard.qml, needs cliphist + wl-clipboard)
//   mode "color"   colour         (ColorCard.qml, `hyprpicker` for the eyedropper)
//   mode "emoji"   emoji picker   (EmojiCard.qml, data in Emoji.js)
//   mode "web"     browser-style web search (WebCard.qml, opens with xdg-open)
//   mode "shell"   a command to run (a row in the results list)
//   mode ""        nothing special -- apps (and any matching actions) as usual
//
// Everything degrades quietly: a missing tool just leaves its card saying so.
Scope {
    id: root

    // The search box's text; Overview.qml binds this.
    property string query: ""

    // Only poll / fetch while the launcher is open.
    property bool active: false

    // Send what you type to DuckDuckGo's autocomplete while the web card is
    // showing (a real request per pause in typing). false = no suggestions
    // and no network use until you press Enter.
    property bool webSuggestions: SettingsService.flag("launcher.webSuggestions")


    // ===== what the box asks for =====
    readonly property var routed: X.route(root.query)
    readonly property string mode: routed.mode
    readonly property string arg: routed.arg
    readonly property string prefix: routed.prefix
    readonly property bool terminalCommand: routed.terminal

    // The web card's engine: what the trigger picked, unless you changed it
    // with Tab / a chip. Typing a different trigger resets it.
    property int engineOverride: -1
    readonly property int engine: engineOverride >= 0 ? engineOverride : routed.engine
    onModeChanged: engineOverride = -1
    readonly property var engines: X.ENGINES

    function cycleEngine(step) {
        engineOverride = (engine + step + X.ENGINES.length) % X.ENGINES.length
    }

    // ===== system actions + shell commands =====
    readonly property var listEntries: {
        const out = []
        if (root.mode === "shell") {
            const cmd = root.arg.trim()
            out.push({
                isAction: true, id: "shell", kind: "shell",
                title: cmd === "" ? (root.terminalCommand ? "Run in a terminal" : "Run a command") : cmd,
                sub: cmd === ""
                    ? "Type a command \u2014 > runs in the background, $ opens a terminal"
                    : (root.terminalCommand ? "Runs in a terminal that stays open" : "Runs in the background; output comes back as a notification"),
                glyph: root.terminalCommand ? "terminal" : "play_arrow",
                command: cmd, terminal: root.terminalCommand, confirm: false
            })
        }
        return out
    }

    // Actions that match the text, when it isn't a special mode.
    readonly property var actionMatches: root.mode === "" ? X.matchActions(root.query) : []

    function actionEntry(a) {
        return {
            isAction: true, id: a.id, kind: "action",
            title: a.title, sub: a.sub, glyph: a.glyph,
            confirm: a.confirm === true, def: a
        }
    }

    // Runs an action or command. `delay` waits for the launcher to leave the
    // screen first, so screenshots don't capture it and IPC calls land on
    // the window that has focus again.
    function run(entry) {
        if (!entry)
            return
        if (entry.kind === "shell") {
            if (entry.command === "")
                return
            root.spawn(entry.terminal ? X.terminalArgv(entry.command) : X.backgroundArgv(entry.command), 0.2)
            return
        }
        const a = entry.def
        if (!a)
            return
        if (a.ipc) {
            root.spawn(["qs", "-c", X.qsConfig, "ipc", "call"].concat(a.ipc), a.delay ?? 0.25)
        } else if (a.argv) {
            root.spawn(a.argv, a.delay ?? 0.25)
        }
    }

    function spawn(argv, delaySeconds) {
        Quickshell.execDetached(["sh", "-c", "sleep \"$1\"; shift; exec \"$@\"", "sh", String(delaySeconds)].concat(argv))
    }

    function copyText(text) {
        // wl-copy reads stdin; passing it as an argument would break on
        // text that starts with "-" or is very long.
        Quickshell.execDetached(["sh", "-c", "printf %s \"$1\" | wl-copy", "sh", text])
    }

    function openUrl(url) {
        Quickshell.execDetached(["xdg-open", url])
    }

    function typeText(text) {
        // wtype (optional) types into whatever window has focus once the
        // launcher has left; the copy already happened either way.
        Quickshell.execDetached(["sh", "-c", "sleep 0.35; command -v wtype >/dev/null && wtype -- \"$1\"", "sh", text])
    }

    // ===== web suggestions =====
    property var suggestions: []
    property string suggestionsFor: ""

    readonly property string webQuery: root.mode === "web" ? root.arg.trim() : ""

    Timer {
        id: suggestDebounce
        interval: 220
        onTriggered: {
            if (root.webQuery === "" || X.looksLikeUrl(root.webQuery)) {
                root.suggestions = []
                return
            }
            suggestProc.wanted = root.webQuery
            suggestProc.running = false
            suggestProc.running = true
        }
    }

    onWebQueryChanged: {
        if (!root.webSuggestions || root.webQuery === "") {
            root.suggestions = []
            suggestDebounce.stop()
            return
        }
        suggestDebounce.restart()
    }

    Process {
        id: suggestProc
        property string wanted: ""
        command: ["curl", "-s", "--max-time", "3", "-G", "https://duckduckgo.com/ac/",
                  "--data-urlencode", "q=" + wanted, "--data-urlencode", "type=list"]
        stdout: StdioCollector {
            onStreamFinished: {
                // The answer can arrive after you've typed on; only keep it if
                // it is still for what's in the box.
                if (suggestProc.wanted !== root.webQuery)
                    return
                try {
                    const json = JSON.parse(text)
                    root.suggestions = (json[1] || []).slice(0, 6)
                    root.suggestionsFor = suggestProc.wanted
                } catch (e) {
                    root.suggestions = []
                }
            }
        }
    }

    // ===== clipboard history =====
    // Ryoku adapter: the entries come from Ryoku.Clipboard (newest first). A starred entry
    // is what upstream called a pin: it is listed first and outlives a clear. Each entry
    // is shaped like upstream's ({ id, preview, image, pinned, pin }) so the card is
    // unchanged; a picture's preview reads like cliphist's ("[[ binary data 1.2 MiB png
    // 1920x1080 ]]") so the card's label for it still works.
    readonly property bool clipAvailable: Bus.connected
    readonly property var clipRyoku: Ryoku.Clipboard.entries.map(e => root.clipEntryOf(e))
    readonly property var clipHistory: root.clipRyoku.filter(e => !e.pinned)
    readonly property var clipPins: root.clipRyoku.filter(e => e.pinned)
    readonly property var clipEntries: Pins.merge(root.clipPins, root.clipHistory)
    property string clipFull: ""          // the text of clipSelectedId (Ryoku's preview of it)
    property string clipImage: ""         // file:// path of the picked picture's thumbnail
    property string clipSelectedId: ""

    // Collect history from startup: Ryoku does, for the whole session.
    readonly property bool clipWatching: ClipboardWatcher.watching

    function clipSize(bytes) {
        const n = Number(bytes) || 0
        if (n >= 1048576)
            return (n / 1048576).toFixed(1) + " MiB"
        if (n >= 1024)
            return Math.round(n / 1024) + " KiB"
        return n + " B"
    }

    function clipEntryOf(e) {
        const image = e.kind === "image"
        const mime = String(e.mime || "")
        let preview = String(e.preview || "")
        if (image) {
            const kind = mime.indexOf("/") >= 0 ? mime.slice(mime.indexOf("/") + 1) : mime
            const dims = e.w > 0 && e.h > 0 ? " " + e.w + "x" + e.h : ""
            preview = "[[ binary data " + root.clipSize(e.size) + " " + kind + dims + " ]]"
        } else if (e.kind !== "text") {
            preview = mime + " \u00b7 " + root.clipSize(e.size)
        }
        return {
            id: String(e.id), rid: e.id, preview: preview, image: image,
            pinned: e.starred === true, pin: String(e.id), thumb: String(e.thumb || "")
        }
    }

    // Ryoku streams every change, so there is nothing to ask for.
    function refreshClip() {
    }

    // The picked entry's contents. Ryoku hands QML a text entry's preview (its first 200
    // characters) and a picture's thumbnail, never the raw bytes, so those are what the
    // card shows; both are there at once, nothing loads.
    property string clipLoadedId: ""
    property bool clipFailed: false
    property string clipError: ""
    readonly property bool clipLoading: false

    function selectClip(entry) {
        root.clipFull = ""
        root.clipImage = ""
        root.clipError = ""
        root.clipFailed = false
        if (!entry) {
            root.clipSelectedId = ""
            root.clipLoadedId = ""
            return
        }
        root.clipSelectedId = entry.id
        root.clipLoadedId = entry.id
        if (!entry.image) {
            root.clipFull = entry.preview
        } else if (entry.thumb !== "") {
            root.clipImage = "file://" + entry.thumb
        } else {
            root.clipFailed = true
            root.clipError = "Ryoku keeps no preview of this picture"
        }
    }

    // Copy puts the entry back on the clipboard (Ryoku re-sets the selection).
    function copyClip(entry) {
        if (!entry)
            return
        Ryoku.Clipboard.copy(entry.rid)
    }

    // On a pin, Delete forgets the pin (the same as unpinning it): the card's
    // Delete always means "take this off the list".
    function deleteClip(entry) {
        if (!entry)
            return
        if (entry.pinned) {
            root.unpinClip(entry)
            return
        }
        Ryoku.Clipboard.del(entry.rid)
    }

    function pinClip(entry) {
        if (!entry || entry.pinned)
            return
        Ryoku.Clipboard.star(entry.rid, true)
    }

    function unpinClip(entry) {
        if (!entry || !entry.pinned)
            return
        Ryoku.Clipboard.star(entry.rid, false)
    }

    function togglePin(entry) {
        if (!entry)
            return
        if (entry.pinned)
            root.unpinClip(entry)
        else
            root.pinClip(entry)
    }

    // ===== recent emoji =====
    property var recentEmoji: []

    readonly property string stateScript: Directories.script("state/extras-state.sh")

    Process {
        running: true
        command: ["sh", root.stateScript, "load-emoji"]
        stdout: StdioCollector {
            onStreamFinished: root.recentEmoji = text.split("\n").filter(l => l.length > 0).slice(0, 32)
        }
    }

    function rememberEmoji(ch) {
        const next = [ch].concat(root.recentEmoji.filter(e => e !== ch)).slice(0, 32)
        root.recentEmoji = next
        Quickshell.execDetached(["sh", root.stateScript, "save-emoji"].concat(next))
    }

    // ===== eyedropper =====
    signal colorPicked(string hex)

    function pickColor() {
        picker.running = false
        picker.running = true
    }

    Process {
        id: picker
        command: ["sh", "-c", "sleep 0.4; exec hyprpicker --format=hex"]
        stdout: StdioCollector {
            onStreamFinished: {
                const hex = text.trim()
                if (/^#[0-9a-fA-F]{6}$/.test(hex))
                    root.colorPicked(hex)
            }
        }
    }
}
