pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.modules.common
import shell.services as Ryoku

// The clipboard history belongs to Ryoku. Dropped text and links are kept in
// Shima's state; file links continue to refer to the original files.
Singleton {
    id: root

    property string filter: "all"
    property var dropped: []
    property var hidden: []
    property bool loaded: false
    readonly property int limit: Math.max(6, Math.min(96, Number(Config.options?.shelf?.length ?? 24)))
    readonly property var items: {
        const dismissed = new Set(root.hidden)
        const clips = Array.from(Ryoku.Clipboard.entries ?? []).filter(entry => !dismissed.has(String(entry.id)))
            .filter(entry => entry.kind === "text" || entry.kind === "image")
            .map(entry => ({ key: "clip:" + entry.id, kind: entry.kind, origin: "copied",
                preview: String(entry.preview ?? ""), path: String(entry.thumb ?? ""),
                at: Number(entry.at ?? 0), pinned: Boolean(entry.starred), entry: entry }))
        const all = root.dropped.concat(clips).sort((a, b) => Number(b.pinned) - Number(a.pinned) || b.at - a.at)
        let count = 0
        return all.filter(item => item.pinned || count++ < root.limit)
    }

    function itemsFor(kind: string): var {
        return root.items.filter(item => kind === "all" || (kind === "copied" && item.origin === "copied")
            || (kind === "files" && item.origin === "dropped"))
    }
    function thumbOf(item: var): string {
        const path = String(item?.path ?? "")
        return path.startsWith("/") ? "file://" + path : path
    }
    function copy(item: var): void {
        if (!item) return
        if (item.entry) Ryoku.Clipboard.copy(Number(item.entry.id))
        else if (item.kind === "text") Quickshell.clipboardText = String(item.text ?? "")
        else Quickshell.execDetached(["sh", "-c", "printf '%s\\r\\n' \"$1\" | wl-copy --type text/uri-list", "sh", String(item.url ?? "")])
    }
    function remove(item: var): void {
        if (!root.loaded || !item) return
        if (item.entry) root.hidden = root.hidden.concat([String(item.entry.id)]).slice(-1000)
        else root.dropped = root.dropped.filter(entry => entry.key !== item.key)
        root.save()
    }
    function togglePin(item: var): void {
        if (!item) return
        if (item.entry) Ryoku.Clipboard.star(Number(item.entry.id), !item.pinned)
        else {
            if (!root.loaded) return
            root.dropped = root.dropped.map(entry => entry.key === item.key ? Object.assign({}, entry, { pinned: !entry.pinned }) : entry)
            root.save()
        }
    }
    function clear(): void {
        if (!root.loaded) return
        root.hidden = Array.from(new Set(root.hidden.concat(root.items.filter(item => item.entry && !item.pinned)
            .map(item => String(item.entry.id))))).slice(-1000)
        root.dropped = root.dropped.filter(item => item.pinned)
        root.save()
    }
    function keepText(text: string): bool {
        const value = String(text ?? "")
        if (!root.loaded || !value.trim()) return false
        const at = Date.now()
        root.dropped = [{ key: "drop:" + at + ":" + Math.random().toString(36).slice(2),
            kind: "text", origin: "dropped", text: value, preview: value.slice(0, 240), at: at, pinned: false }].concat(root.dropped)
        root.save()
        return true
    }
    function keepUrls(urls: var): int {
        const at = Date.now()
        if (!root.loaded) return 0
        const next = []
        for (const url of Array.from(urls ?? [])) {
            const value = String(url)
            if (!value.startsWith("file://")) continue
            let path
            try { path = decodeURIComponent(value.slice(7)) } catch (error) { continue }
            if (!path.startsWith("/") || path.endsWith("/")) continue
            const name = path.slice(path.lastIndexOf("/") + 1)
            const image = /\.(png|jpe?g|webp|gif|bmp|avif)$/i.test(name)
            next.push({ key: "drop:" + at + ":" + Math.random().toString(36).slice(2), kind: image ? "image" : "file",
                origin: "dropped", url: value, path: image ? path : "", name: name, at: at + next.length, pinned: false })
        }
        if (next.length) {
            root.dropped = next.reverse().concat(root.dropped)
            root.save()
        }
        return next.length
    }
    function save(): void { if (root.loaded) saveTimer.restart() }
    Timer { id: saveTimer; interval: 400; onTriggered: stateFile.setText(JSON.stringify({ dropped: root.dropped, hidden: root.hidden })) }
    Process {
        id: prepare
        running: Directories.ready
        command: ["mkdir", "-p", "--", Directories.stateUserPath]
        onExited: (code, status) => { if (code === 0) stateFile.path = Directories.stateUserPath + "/shelf.json" }
    }
    FileView {
        id: stateFile
        atomicWrites: true
        printErrors: false
        onLoaded: {
            try {
                const state = JSON.parse(stateFile.text())
                root.dropped = Array.isArray(state.dropped) ? state.dropped : []
                root.hidden = Array.isArray(state.hidden) ? state.hidden : []
                root.loaded = true
            } catch (error) { console.warn("[Shima Shelf] Could not read shelf state:", error) }
        }
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) root.loaded = true
            else console.warn("[Shima Shelf] Could not load shelf state:", error)
        }
    }
}
