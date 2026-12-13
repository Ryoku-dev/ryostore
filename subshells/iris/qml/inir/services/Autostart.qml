pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.modules.common

// What starts when the person signs in, in upstream's Autostart API. Upstream edited a marked section of niri's
// startup file itself; under Ryoku the list is Ryoku's own (Ryoku Settings › At sign-in), kept in the desktop store
// and written into whichever window manager runs (niri or Hyprland) by `ryoku-hub desktop save`, the writer
// Ryoku Settings uses. Nothing here touches a compositor file.
//
// Ryoku's entries are plain commands ({ command }). An app is added as its desktop entry's command, the way Ryoku
// Settings adds one, and an entry whose command is an installed app's reads back as that app. Ryoku has no paused
// state, so a paused piece leaves Ryoku's list and waits in this item's config (autostart.paused, with the place it
// held) until it is started again.
Singleton {
    id: root

    // Upstream's name for "this compositor can start apps at sign-in": Ryoku's desktop store says so for every
    // window manager it drives.
    property bool isNiri: false
    // The compositor's own startup file: Ryoku writes it, so there is none to open by hand.
    readonly property string startupFilePath: ""
    // Each entry: { type: "app"|"command", desktopId?: string, command: string, enabled: bool }
    property var entries: []
    // Upstream listed hand-written niri lines outside its section; Ryoku keeps no such lines beside its list.
    readonly property var externalLines: []
    property bool ready: false
    // "" | "missing" (Ryoku's store keeps no list for this window manager) | "read" | "write"
    property string status: "read"

    property var _desktop: null
    property var _running: []
    readonly property var _paused: Array.from(Config.options?.autostart?.paused ?? [])

    Component.onCompleted: root.reload()
    on_PausedChanged: root._compose()

    function reload(): void {
        if (!readProc.running) readProc.running = true
    }

    function _appFor(command: string): var {
        const wanted = String(command ?? "").trim()
        if (wanted.length === 0) return null
        return DesktopEntries.applications.values.find(app => Array.from(app.command ?? []).join(" ").trim() === wanted) ?? null
    }
    function _entryOf(command: string, enabled: bool): var {
        const app = root._appFor(command)
        return app ? { type: "app", desktopId: String(app.id), command: String(command), enabled: enabled }
            : { type: "command", command: String(command), enabled: enabled }
    }
    function _compose(): void {
        // While a save is on its way the list on screen is the one being written; the read after it composes again.
        if (root.status === "write") return
        const list = root._running.map(item => root._entryOf(String(item?.command ?? ""), true))
        for (const paused of root._paused) {
            const at = Math.max(0, Math.min(Number(paused?.at ?? list.length), list.length))
            list.splice(at, 0, root._entryOf(String(paused?.command ?? ""), false))
        }
        root.entries = list
    }

    function _write(entries: var): void {
        root.entries = entries
        const running = []
        const paused = []
        entries.forEach((entry, index) => {
            if (entry.enabled) running.push({ command: entry.command })
            else paused.push({ command: entry.command, at: index })
        })
        Config.setNestedValue("autostart.paused", paused)
        root._pendingRunning = running
        root.status = "write"
        // Read the store fresh, so a change Ryoku Settings saved meanwhile is kept, then save this list into it.
        if (!readProc.running) readProc.running = true
    }
    property var _pendingRunning: null

    function _commandOfApp(desktopId: string): string {
        const app = DesktopEntries.byId(String(desktopId ?? ""))
        return app ? Array.from(app.command ?? []).join(" ").trim() : ""
    }

    function addApp(desktopId): void {
        const id = String(desktopId ?? "").trim()
        const command = root._commandOfApp(id)
        if (command.length === 0) return
        const entries = root.entries.slice()
        const at = entries.findIndex(entry => entry.type === "app" && entry.desktopId === id)
        if (at >= 0) {
            if (entries[at].enabled) return
            entries[at] = Object.assign({}, entries[at], { enabled: true })
        } else {
            entries.push({ type: "app", desktopId: id, command: command, enabled: true })
        }
        root._write(entries)
    }
    function addCommand(command): void {
        const cmd = String(command ?? "").trim()
        if (cmd.length === 0) return
        root._write(root.entries.concat([root._entryOf(cmd, true)]))
    }
    function removeEntry(index): void {
        if (index < 0 || index >= root.entries.length) return
        const entries = root.entries.slice()
        entries.splice(index, 1)
        root._write(entries)
    }
    function setEntryEnabled(index, enabled): void {
        if (index < 0 || index >= root.entries.length) return
        const entries = root.entries.slice()
        entries[index] = Object.assign({}, entries[index], { enabled: enabled === true })
        root._write(entries)
    }
    function isAppEnabled(desktopId): bool {
        return root.entries.some(entry => entry.type === "app" && entry.desktopId === String(desktopId ?? "") && entry.enabled)
    }
    function isAppExternal(app): bool { return false }
    function isAppOn(app): bool { return !!app && root.isAppEnabled(app.id) }
    // "managed" (in the list) | "external" (never under Ryoku) | "none"
    function appEntrySource(app): string {
        if (!app) return "none"
        const id = String(app.id ?? "")
        return root.entries.some(entry => entry.type === "app" && entry.desktopId === id) ? "managed" : "none"
    }
    function setAppEnabled(desktopId, enabled): void {
        const id = String(desktopId ?? "")
        const at = root.entries.findIndex(entry => entry.type === "app" && entry.desktopId === id)
        if (at >= 0) root.setEntryEnabled(at, enabled)
        else if (enabled) root.addApp(id)
    }

    Process {
        id: readProc
        command: ["ryoku-hub", "desktop", "get"]
        stdout: StdioCollector {
            id: readOut
            onStreamFinished: {
                let store = null
                try { store = JSON.parse(readOut.text) } catch (e) { store = null }
                const list = store?.desktop?.autostart
                root.ready = true
                if (!store || !Array.isArray(list)) {
                    root.isNiri = false
                    root.status = "missing"
                    root._pendingRunning = null
                    return
                }
                root.isNiri = true
                root._desktop = store
                if (root._pendingRunning !== null) {
                    store.desktop.autostart = root._pendingRunning
                    root._pendingRunning = null
                    saveProc.command = ["ryoku-hub", "desktop", "save", JSON.stringify(store)]
                    saveProc.running = true
                    return
                }
                root._running = list.filter(item => item && typeof item === "object" && String(item.command ?? "").length > 0)
                root.status = "read"
                root._compose()
            }
        }
    }
    Process {
        id: saveProc
        stderr: StdioCollector { id: saveErr }
        onExited: code => {
            if (code !== 0)
                console.warn("[Autostart] Ryoku refused the sign-in list:", saveErr.text.trim())
            root.reload()
        }
    }

    /// What starts at sign-in, kept by Ryoku (Ryoku Settings › At sign-in) for niri and Hyprland alike.
    IpcHandler {
        target: "autostart"
        /// Return `<supported>|<managedCount>|<pausedCount>|<state>`
        function status(): string {
            return `${root.isNiri ? "ryoku" : "none"}|${root.entries.filter(e => e.enabled).length}|${root.entries.filter(e => !e.enabled).length}|${root.status}`
        }
        /// Add a command that starts at sign-in
        function addCommand(cmd: string): string {
            root.addCommand(cmd)
            return "ok"
        }
        /// Add an app by its desktop id
        function addApp(desktopId: string): string {
            root.addApp(desktopId)
            return "ok"
        }
        /// Remove the last entry
        function removeLast(): string {
            if (root.entries.length > 0) root.removeEntry(root.entries.length - 1)
            return "ok"
        }
        /// Read Ryoku's list again
        function reload(): string {
            root.reload()
            return "ok"
        }
    }
}
