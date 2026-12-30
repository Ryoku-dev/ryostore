pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import inir.modules.common
import "SettingsBridge.js" as Bridge

// Config's store on Ryoku: the `inir` subtree of the daemon's shell.json, and the Ryoku settings that shared options
// show. `person` is what the person changed and `shared` what Ryoku holds, both with our unconfirmed writes on top,
// so an older frame cannot undo a change on its way. `changed` fires only when one of them may have moved.
Scope {
    id: store

    readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")
    readonly property string path: store.configHome + "/ryoku/shell.json"
    readonly property string sockPath: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/ryoku-shell.sock"
    readonly property bool fahrenheit: Qt.locale().measurementSystem === Locale.ImperialUSSystem

    property var person: ({})
    property var shared: ({})
    property bool loaded: false
    property bool blocked: false
    property bool busy: false

    signal changed

    // shell.json as last seen, and the other sources by their map name ("daemon:record.fps", "hub:icon-theme").
    property var _file: ({})
    property var _other: ({})
    // Unconfirmed writes by target, oldest first; `_sent` are the calls on the wire, answered in order.
    property var _pending: new Map()
    property var _sent: []
    property var _purged: ({})
    property string _seen: ""

    function _clone(value) { return value === undefined ? undefined : JSON.parse(JSON.stringify(value)) }
    function _plainObject(value) { return value !== null && typeof value === "object" && !Array.isArray(value) }

    function get(tree, path) {
        let at = tree
        for (const key of path.split(".")) {
            if (!store._plainObject(at)) return undefined
            at = at[key]
        }
        return at
    }
    function set(tree, path, value) {
        const keys = path.split(".")
        let at = tree
        for (let i = 0; i < keys.length - 1; i++) {
            if (!store._plainObject(at[keys[i]])) at[keys[i]] = {}
            at = at[keys[i]]
        }
        if (value === undefined) delete at[keys[keys.length - 1]]
        else at[keys[keys.length - 1]] = value
    }

    // ---- what the person changes -------------------------------------------------------------------------------

    function put(path, value) {
        if (path in Bridge.shared) return
        const at = Bridge.moved[path] ?? path
        store.set(store.person, path, store._clone(value))
        store._queue("inir." + at, "settings.patch", { path: "inir." + at, value: value }, { inir: at, value: value })
    }
    function drop(path) {
        const at = Bridge.moved[path] ?? path
        if (store.get(store.person, path) === undefined && !store._pending.has("inir." + at)) return
        store.set(store.person, path, undefined)
        store._queue("inir." + at, "settings.reset", { path: "inir." + at }, { inir: at })
    }

    function putShared(option, value) {
        const [key, converter] = Bridge.shared[option]
        const out = Bridge.toRyoku(converter, value)
        store.shared[option] = Bridge.fromRyoku(converter, out, { fahrenheit: store.fahrenheit })
        const cut = key.indexOf(":")
        const source = cut < 0 ? "" : key.slice(0, cut), name = key.slice(cut + 1)
        // a daemon source keeps what it last said until the call is accepted, so a refusal has something to go back to
        if (cut >= 0 && source !== "daemon") store._other[key] = out
        if (source === "") {
            store._queue(key, "settings.patch", { path: key, value: out }, { key: key, value: out })
        } else if (source === "daemon") {
            const [topic, field] = name.split(".")
            if (topic === "nightlight") store._queue(key, "nightlight.set", { [field]: out }, { value: out })
            else store._queue(key, "record.settings", { settings: { [field]: out } }, { value: out })
        } else if (source === "hub") {
            if (name === "icon-theme") store._hub(["desktop", "icon-theme", "set", String(out)])
            else store._hub(["cpu", "set", "idle", name.slice(5), String(out / 60)])
        } else if (source === "state") {
            if (name === "flags.dnd") Ryoku.Flags.dnd = out
            else if (name === "perf.lowPower") Ryoku.Perf.setLowPower(out)
            else if (name === "dock.pinned") {
                store._queue(name, "settings.patch", { path: name, value: out }, { value: out })
                // from here an empty list is what the person chose
                store._queue("dock.pinnedConfigured", "settings.patch", { path: "dock.pinnedConfigured", value: true }, { value: true })
            }
        } else if (source === "nm") {
            store._hotspotWrites[name.slice(8)] = String(out)
            hotspotWait.restart()
        } else if (key === "file:ryogami.library") {
            const held = store._folder(store._folders.wallpaper), folder = store._folder(out)
            // An emptied field, or one that names no folder, leaves Ryogami's as it is and shows it again.
            store._other[key] = folder || held
            store._seen = ""
            Qt.callLater(store._refresh)
            if (folder && folder !== held) libraryWrite.exec(["ryogami", "settings", "set", "paths.wallpaper", folder])
        } else if (key === "file:ryoshot.saveDir") {
            let data = {}
            try { data = JSON.parse(ryoshot.text() || "{}") } catch (e) {}
            data.saveDir = out
            ryoshot.setText(JSON.stringify(data, null, 2) + "\n")
        }
    }

    function _queue(target, method, args, expect) {
        // what was last announced no longer stands: a frame that says it again (a refusal) is news
        store._seen = ""
        store._pending.delete(target)
        store._pending.set(target, Object.assign({ target: target, method: method, args: args, sent: false, acked: false }, expect))
        store.busy = true
    }

    // ---- the daemon --------------------------------------------------------------------------------------------

    function flush() {
        if (store.blocked) return
        const waiting = Array.from(store._pending.values()).filter(entry => !entry.sent)
        if (waiting.length === 0) return
        if (!calls.connected) {
            calls.connected = true
            return
        }
        for (const entry of waiting) {
            entry.sent = true
            store._sent.push(entry)
            calls.write("call " + entry.method + " " + JSON.stringify(entry.args) + "\n")
        }
        calls.flush()
    }

    function _read(method) {
        if (!calls.connected) return
        store._sent.push({ read: method })
        calls.write("call " + method + " {}\n")
        calls.flush()
    }

    function _reply(line) {
        const entry = store._sent.shift()
        let reply = null
        try { reply = JSON.parse(line) } catch (e) {}
        if (!entry || !reply) return
        if (entry.read) {
            if (reply.ok) store._source("daemon:record.", reply.result)
            return
        }
        if (store._pending.get(entry.target) !== entry) return
        if (!reply.ok) {
            console.warn(`[Config] ${entry.method} ${entry.target} refused: ${reply.error}`)
            store._pending.delete(entry.target)
            store._refresh()
            return
        }
        // A settings write is confirmed by its frame, which travels another socket; give it a moment.
        entry.acked = true
        if (entry.key === undefined && entry.inir === undefined) {
            store._pending.delete(entry.target)
            store._other[entry.target] = entry.value
            if (entry.method === "record.settings") store._read("record.settings")
            store._refresh()
        } else {
            settle.restart()
        }
    }

    Timer {
        id: settle
        interval: 1500
        onTriggered: {
            for (const entry of Array.from(store._pending.values()))
                if (entry.acked) store._pending.delete(entry.target)
            store._refresh()
        }
    }

    function _frame(text) {
        let frame = null
        try { frame = JSON.parse(text) } catch (e) { return }
        if (!store._plainObject(frame)) return
        store._file = frame
        if (!store.loaded) store._collect(frame.inir)
        store.loaded = true
        store._refresh()
    }

    function _source(prefix, values) {
        if (!store._plainObject(values)) return
        for (const name of Object.keys(values)) store._other[prefix + name] = values[name]
        store._refresh()
    }

    function _refresh() {
        const person = store._clone(store._plainObject(store._file.inir) ? store._file.inir : {})
        for (const entry of Array.from(store._pending.values())) {
            // a frame can only confirm what is on the wire: one not yet sent may be undoing a write that is
            if (entry.inir !== undefined) {
                if (entry.sent && JSON.stringify(store.get(person, entry.inir)) === JSON.stringify(entry.value)) store._pending.delete(entry.target)
                else store.set(person, entry.inir, store._clone(entry.value))
            } else if (entry.sent && entry.key !== undefined && JSON.stringify(store.get(store._file, entry.key)) === JSON.stringify(entry.value)) {
                store._pending.delete(entry.target)
            }
        }
        store.busy = store._pending.size > 0

        const shared = {}, stale = []
        for (const option of Object.keys(Bridge.shared)) {
            const [key, converter] = Bridge.shared[option]
            // An older Shima kept its own copy of what is now Ryoku's: Ryoku's value wins and the copy goes, once
            // what `_collect` picked is carried over.
            if (store.get(person, option) !== undefined) {
                store.set(person, option, undefined)
                if (!store._purged[option] && !(option in store._carrying)) {
                    store._purged[option] = true
                    stale.push(option)
                }
            }
            let value = store._pending.get(key)?.value
            if (value === undefined) value = key.includes(":") ? store._other[key] : store.get(store._file, key)
            if (value === undefined && !key.includes(":")) value = Bridge.defaults[key]
            if (value !== undefined) shared[option] = Bridge.fromRyoku(converter, value, { fahrenheit: store.fahrenheit })
        }
        for (const option of Object.keys(Bridge.moved)) {
            const at = Bridge.moved[option], value = store.get(person, at)
            if (store.get(person, option) !== undefined) {
                store.set(person, option, undefined)
                if (!store._purged[option]) {
                    store._purged[option] = true
                    stale.push(option)
                }
            }
            if (value === undefined) continue
            store.set(person, at, undefined)
            store.set(person, option, value)
        }
        for (const option of stale)
            store._queue("inir." + option, "settings.reset", { path: "inir." + option }, { inir: option })

        store.person = person
        store.shared = shared
        const seen = JSON.stringify([person, shared])
        if (seen !== store._seen) {
            store._seen = seen
            store.changed()
        }
        if (stale.length > 0) store.flush()
    }

    // Startup, and any time the daemon is away, reads the last file it wrote.
    FileView {
        id: file
        path: store.path
        watchChanges: true
        printErrors: false
        onLoaded: if (!store.loaded || !topic.connected) store._frame(text())
        onLoadFailed: if (!store.loaded) store._frame("{}")
        onFileChanged: reload()
    }

    Socket {
        id: topic
        path: store.sockPath
        parser: SplitParser { onRead: line => store._frame(line) }
        onConnectionStateChanged: {
            if (!connected) return
            write("subscribe settings\n")
            flush()
        }
    }

    Socket {
        id: night
        path: store.sockPath
        parser: SplitParser {
            onRead: line => {
                try { store._source("daemon:nightlight.", JSON.parse(line)) } catch (e) {}
            }
        }
        onConnectionStateChanged: {
            if (!connected) return
            write("subscribe nightlight\n")
            flush()
        }
    }

    Socket {
        id: calls
        path: store.sockPath
        parser: SplitParser { onRead: line => store._reply(line) }
        onConnectionStateChanged: {
            if (connected) {
                store._read("record.settings")
                store.flush()
                return
            }
            // What was on the wire and unanswered goes out again.
            for (const entry of store._sent)
                if (entry.target !== undefined) entry.sent = false
            store._sent = []
        }
    }

    Timer {
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: !topic.connected || !night.connected || !calls.connected
        onTriggered: {
            for (const socket of [topic, night, calls]) {
                if (socket.connected) continue
                socket.connected = false
                socket.connected = true
            }
        }
    }

    // ---- what an older Shima leaves to Ryoku --------------------------------------------------------------------

    // Before 4.0 these four worked from Shima's own copy, so an update must not make the desktop louder or livelier.
    // The copy stays until Ryoku is seen to hold the value; without a copy, as from the second start on, none of this runs.
    property var _carrying: ({})
    property int _carryTries: 0

    function _collect(inir) {
        const own = store._plainObject(inir) ? inir : {}
        const next = {}
        for (const option of ["notifications.silent", "performance.lowPower", "performance.reduceAnimations"])
            if (store.get(own, option) === true) next[option] = true
        // 3.x stored every default: its 0.5 is a choice only if one of the sounds it was for is on.
        const volume = store.get(own, "sounds.volume")
        if (typeof volume === "number"
            && (volume !== 0.5 || ["timer", "pomodoro", "battery"].some(name => store.get(own, "sounds." + name) === true)))
            next["sounds.volume"] = volume
        store._carrying = next
    }

    function _carried(option) {
        const [key, converter] = Bridge.shared[option]
        const saved = file => {
            file.reload()
            try { return JSON.parse(file.text()) } catch (e) { return {} }
        }
        if (option === "notifications.silent") return saved(flagsFile).dnd === true
        if (option === "performance.lowPower") return saved(performanceFile).lowPowerMode === true
        const held = store.get(store._file, key) ?? Bridge.defaults[key]
        return option === "sounds.volume" ? held <= Bridge.toRyoku(converter, store._carrying[option]) : held === true
    }

    Timer {
        interval: 1000
        repeat: true
        running: topic.connected && calls.connected && !store.blocked && Object.keys(store._carrying).length > 0
        onTriggered: {
            const left = {}
            for (const option of Object.keys(store._carrying)) {
                if (store._carried(option)) continue
                if (store._carryTries < 5) {
                    left[option] = store._carrying[option]
                    store.putShared(option, left[option])
                } else {
                    store._purged[option] = true
                    console.warn(`[Config] ${option} could not be carried over; Shima's old value stays in shell.json`)
                }
            }
            store._carryTries++
            store._carrying = left
            store._refresh()
            store.flush()
        }
    }
    FileView {
        id: flagsFile
        path: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/ryoku/flags.json"
        preload: false
        blockAllReads: true
        printErrors: false
    }
    FileView {
        id: performanceFile
        path: store.configHome + "/ryoku/performance.json"
        preload: false
        blockAllReads: true
        printErrors: false
    }

    // ---- what Ryoku keeps elsewhere ----------------------------------------------------------------------------

    function _hub(args) {
        hubWrites.push(args)
        store._nextHubWrite()
    }
    property var hubWrites: []
    function _nextHubWrite() {
        if (hubWrite.running || store.hubWrites.length === 0) return
        hubWrite.command = ["ryoku-hub"].concat(store.hubWrites.shift())
        hubWrite.running = true
    }
    Process {
        id: hubWrite
        onExited: {
            Qt.callLater(store._nextHubWrite)
            idleRead.running = true
            iconRead.running = true
        }
    }

    Process {
        id: idleRead
        running: true
        command: ["ryoku-hub", "cpu", "caps"]
        stdout: StdioCollector {
            onStreamFinished: {
                let idle = null
                try { idle = JSON.parse(text).idle } catch (e) { return }
                const values = {}
                for (const supply of ["ac", "battery"])
                    for (const name of Object.keys(idle?.[supply] ?? {})) values[supply + "." + name] = idle[supply][name]
                store._source("hub:idle.", values)
            }
        }
    }
    FileView {
        path: store.configHome + "/ryoku/power.json"
        watchChanges: true
        preload: false
        printErrors: false
        onFileChanged: idleRead.running = true
    }

    Process {
        id: iconRead
        running: true
        command: ["ryoku-hub", "desktop", "icon-theme"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { store._source("hub:", { "icon-theme": JSON.parse(text).theme }) } catch (e) {}
            }
        }
    }
    FileView {
        path: store.configHome + "/ryoku/icon-theme"
        watchChanges: true
        preload: false
        printErrors: false
        onFileChanged: iconRead.running = true
    }

    FileView {
        path: store.configHome + "/ryoku/recording.json"
        watchChanges: true
        preload: false
        printErrors: false
        onFileChanged: store._read("record.settings")
    }

    FileView {
        id: ryoshot
        path: store.configHome + "/ryoku/ryoshot.json"
        watchChanges: true
        blockAllReads: true
        atomicWrites: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try { store._source("file:ryoshot.", { saveDir: String(JSON.parse(text()).saveDir ?? "") }) } catch (e) {}
        }
    }

    // The apps Ryoku opens, Ryogami's folders, and the wallpaper of each screen that has its own.
    FileView {
        path: store.configHome + "/ryoku/desktop.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try { store._source("file:desktop.", { terminal: String(JSON.parse(text()).desktop?.apps?.terminal ?? "") }) } catch (e) {}
        }
    }
    property var _outputs: ({})
    property var _folders: ({})
    // A folder as a person writes it (~/Walls, file:///my%20walls, a slash at the end), as every reader needs it.
    function _folder(text) {
        let path = String(text ?? "").trim()
        if (/^file:\/\//.test(path)) {
            path = path.replace(/^file:\/\/(localhost(?=\/))?/, "")
            try { path = decodeURIComponent(path) } catch (e) {}
        }
        path = path.replace(/^~(?=\/|$)/, () => Quickshell.env("HOME"))
        return path.startsWith("/") ? path.replace(/\/+$/, "") || "/" : ""
    }
    Process {
        id: libraryWrite
        onExited: code => {
            if (code === 0) return
            console.warn("[Config] Ryogami refused the wallpaper folder")
            store._source("file:ryogami.", { library: store._folder(store._folders.wallpaper) })
        }
    }
    function _home(path) { return String(path ?? "").replace(/^~(?=\/)/, Quickshell.env("HOME")) }
    FileView {
        path: store.configHome + "/ryoku/ryogami.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try { store._folders = JSON.parse(text()).paths ?? {} } catch (e) { return }
            store._source("file:ryogami.", { library: store._folder(store._folders.wallpaper) })
        }
    }
    readonly property var _screens: Quickshell.screens
        .filter(screen => store._outputs[screen.name]?.path)
        .map(screen => ({ monitor: screen.name, path: store._home(store._outputs[screen.name].path) }))
    on_ScreensChanged: store._source("file:ryogami.", { screens: store._screens, perScreen: store._screens.length > 0 })
    FileView {
        path: (store._home(store._folders.cache) || (Quickshell.env("XDG_CACHE_HOME") || (Quickshell.env("HOME") + "/.cache")) + "/ryogami") + "/outputs.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try { store._outputs = JSON.parse(text()) ?? {} } catch (e) {}
        }
    }

    // Read when a hotspot switch is on screen: Ryoku's Wi-Fi page may have changed it since.
    function readHotspot() { if (!hotspotWait.running) hotspotRead.exec([Directories.inir, "hotspot", "show"]) }
    Process {
        id: hotspotRead
        stdout: StdioCollector {
            onStreamFinished: {
                try { store._source("nm:hotspot.", JSON.parse(text)) } catch (e) {}
            }
        }
    }
    // Written once typing stops: NetworkManager refuses a password that is still too short.
    property var _hotspotWrites: ({})
    Timer {
        id: hotspotWait
        interval: 800
        onTriggered: {
            for (const name of Object.keys(store._hotspotWrites))
                Quickshell.execDetached([Directories.inir, "hotspot", "set", name, store._hotspotWrites[name]])
            store._hotspotWrites = {}
        }
    }

    // Ryoku's starter apps until a person picks; as text, so a frame that changes nothing announces nothing.
    readonly property string _pins: {
        void DesktopEntries.applications.values.length
        return JSON.stringify(Ryoku.Dock.pinnedOrStarter())
    }
    readonly property var _live: ({
        "flags.dnd": Ryoku.Flags.dnd,
        "dock.pinned": JSON.parse(store._pins),
        "session.wallpaper": Ryoku.Session.wallpaper,
        "perf.lowPower": Ryoku.Perf.lowPower || Ryoku.Perf.saver
    })
    on_LiveChanged: store._source("state:", store._live)
    Component.onCompleted: store._source("state:", store._live)
}
