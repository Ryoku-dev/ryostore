pragma Singleton

import QtQuick
import Quickshell
import inir.modules.common
import inir.services
import "Modules.js" as Modules

// The modules on offer: ANSi's own and the person's commands (`ansi.commands`), under one set of names.
Singleton {
    id: root
    readonly property var commands: Array.from(Config.options?.ansi?.commands ?? [])
        .filter(item => item && String(item.id ?? "").length > 0)
        .map(item => ({ id: "cmd:" + item.id, title: String(item.title || item.id), own: true, file: "CommandPane.qml", cols: 72, rows: 20,
            command: String(item.command ?? ""), interval: Math.max(1, Number(item.interval) || 30) }))
    readonly property var all: Modules.list.concat(root.commands)
    readonly property var home: Modules.home.concat(root.all)
    readonly property var parts: Modules.parts.concat(root.commands.map(item => ({ id: item.id, label: item.title, own: true, opens: item.id })))
    function find(id: string): var { return root.home.find(item => item.id === id) ?? null }
    function has(id: string): bool { return root.all.some(item => item.id === id) }
    function title(id: string): string {
        const item = root.find(id)
        return !item ? id : item.own ? item.title : Translation.tr(item.title)
    }
    function part(id: string): var { return root.parts.find(item => item.id === id) ?? null }
    function partLabel(id: string): string {
        const item = root.part(id)
        return !item ? id : item.own ? item.label : Translation.tr(item.label)
    }
}
