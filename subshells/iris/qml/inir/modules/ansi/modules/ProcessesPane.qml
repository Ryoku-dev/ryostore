pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import inir.services
import inir.modules.common
import inir.modules.ansi.style

// What runs, as `top` counts it; it only runs while someone looks.
Pane {
    id: root
    readonly property string sort: Tui.oneOf(Config.options?.ansi?.processes?.sort, ["cpu", "memory"])
    property var procs: []
    property var doomed: null
    status: root.doomed ? "" : "↓ " + (root.sort === "cpu" ? "cpu" : Translation.tr("Memory"))
    hints: "s " + Translation.tr("Sort") + "  x " + Translation.tr("End process")
    empty: root.procs.length === 0 ? Translation.tr("Reading…") : ""

    function flip(): void { Config.setNestedValue("ansi.processes.sort", root.sort === "cpu" ? "memory" : "cpu") }
    function finish(hard: bool): void {
        if (root.doomed) ender.exec(["kill", hard ? "-KILL" : "-TERM", String(root.doomed.pid)])
        root.doomed = null
    }
    function key(event: var): bool {
        if (root.doomed) {
            if (event.key === Qt.Key_Y || event.key === Qt.Key_Return) root.finish(false)
            else if (event.key === Qt.Key_K) root.finish(true)
            else root.doomed = null
            return true
        }
        if (event.key === Qt.Key_S) { root.flip(); return true }
        if ((event.key === Qt.Key_X || event.key === Qt.Key_Delete) && root.procs.length > 0) { root.doomed = root.procs[list.currentIndex]; return true }
        return list.key(event)
    }
    Process { id: ender }
    Process {
        id: top
        property var seat: ({})
        property var batch: []
        command: ["env", "LC_ALL=C", "top", "-b", "-d", "2", "-w", "256", "-o", root.sort === "cpu" ? "%CPU" : "%MEM"]
        running: root.live && root.visible
        onCommandChanged: if (running) { running = false; again.restart() }
        stdout: SplitParser {
            onRead: line => {
                if (line.startsWith("top - ")) { top.batch = []; top.seat = {}; return }
                if (top.seat.pid === undefined) {
                    if (!line.includes("PID") || !line.includes("COMMAND")) return
                    const names = line.trim().split(/\s+/)
                    top.seat = { pid: names.indexOf("PID"), user: names.indexOf("USER"), cpu: names.indexOf("%CPU"), mem: names.indexOf("%MEM"), res: names.indexOf("RES"), name: names.indexOf("COMMAND") }
                    return
                }
                if (top.batch.length >= 60) return
                const parts = line.trim().split(/\s+/)
                if (parts.length <= top.seat.name) return
                const name = parts.slice(top.seat.name).join(" ")
                if (name === "top") return
                const cpu = Number(parts[top.seat.cpu])
                const mem = Number(parts[top.seat.mem])
                if (cpu === 0 && mem === 0) return
                top.batch.push({ pid: Number(parts[top.seat.pid]), user: parts[top.seat.user], cpu, mem, name })
                settle.restart()
            }
        }
    }
    Timer { id: again; interval: 50; onTriggered: top.running = Qt.binding(() => root.live && root.visible) }
    Timer { id: settle; interval: 40; onTriggered: { const y = list.contentY; root.procs = top.batch.slice().sort((a, b) => root.sort === "cpu" ? b.cpu - a.cpu || b.mem - a.mem : b.mem - a.mem || b.cpu - a.cpu); list.contentY = Math.min(y, Math.max(0, list.contentHeight - list.height)) } }

    Item {
        id: head
        width: parent.width
        height: Tui.ch
        visible: root.procs.length > 0
        TText { x: Tui.cw; say: root.doomed ? "" : "pid"; color: Tui.dim }
        TText { x: Tui.cw * 9; label: true; say: root.doomed ? "" : Translation.tr("Command"); color: Tui.dim }
        TText { anchors.right: parent.right; anchors.rightMargin: Tui.cw; say: root.doomed ? "" : "cpu%   mem%"; color: Tui.dim }
        // Ending something is asked once, here.
        Row {
            visible: root.doomed !== null
            x: Tui.cw
            spacing: Tui.cw
            TText { say: Tui.say(Translation.tr("End %1?").arg(root.doomed?.name ?? "")); color: Tui.red; font.bold: true; width: Math.min(implicitWidth, root.width - Tui.cw * 26) }
            TButton { hot: "y"; label: Translation.tr("Yes"); danger: true; focusable: false; onClicked: root.finish(false) }
            TButton { hot: "n"; label: Translation.tr("No"); focusable: false; onClicked: root.doomed = null }
        }
    }
    TList {
        id: list
        y: Tui.ch
        width: parent.width
        height: parent.height - Tui.ch
        active: root.active
        total: root.procs.length
        delegate: TRow {
            id: row
            readonly property var entry: root.procs[index] ?? ({ pid: 0, name: "", cpu: 0, mem: 0 })
            words: Tui.padLeft(entry.pid, 7) + " " + entry.name
            tone: entry.cpu >= 1 || entry.mem >= 1 ? Tui.fg : Tui.soft
            Row {
                spacing: Tui.cw
                TText { width: Tui.cw * 5; horizontalAlignment: Text.AlignRight; say: row.entry.cpu.toFixed(1); color: row.entry.cpu < 0.1 ? Tui.dim : Tui.heatOf(row.entry.cpu / 100) }
                TText { width: Tui.cw * 6; horizontalAlignment: Text.AlignRight; say: row.entry.mem.toFixed(1); color: row.entry.mem < 0.1 ? Tui.dim : Tui.heatOf(row.entry.mem / 25) }
            }
        }
    }
}
