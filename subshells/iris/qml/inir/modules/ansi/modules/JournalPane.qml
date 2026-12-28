pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import inir.services
import inir.modules.ansi.style

// What the computer writes down, as it happens: all of it, what went wrong, or the shell's own.
Pane {
    id: root
    readonly property bool wanted: root.live && root.visible
    property string from: "all"
    readonly property var froms: ["all", "wrong", "shell"]
    property var lines: []
    property var waiting: []
    property bool follows: true
    readonly property string words: find.text.trim().toLowerCase()
    readonly property var shown: root.words.length === 0 ? root.lines : root.lines.filter(line => (line.who + " " + line.said).toLowerCase().includes(root.words))
    readonly property bool wide: root.cols >= 56
    readonly property var here: root.shown[list.currentIndex] ?? null
    status: root.follows ? "" : Translation.tr("Paused")
    hints: "←→ " + Translation.tr("Source") + "  / " + Translation.tr("Search")
    drawing: "ghost"
    empty: root.shown.length === 0 && !settle.running ? Translation.tr("Nothing here yet") : ""
    onFromChanged: root.read()
    onWantedChanged: root.wanted ? root.read() : run.running = false
    Component.onCompleted: if (root.wanted) root.read()
    // Another source is another process, once this one is gone.
    function read(): void { run.running = false; root.lines = []; root.waiting = []; root.follows = true; settle.restart() }
    Timer { id: settle; interval: 160; onTriggered: if (root.wanted) run.running = true }
    Process {
        id: run
        command: ["journalctl", "--no-pager", "-f", "-n", "200", "-o", "json", "--output-fields=PRIORITY,SYSLOG_IDENTIFIER,_COMM,MESSAGE"]
            .concat(root.from === "wrong" ? ["-b", "-p", "warning"] : root.from === "shell" ? ["--user", "-u", "inir"] : [])
        stdout: SplitParser {
            onRead: text => {
                try {
                    const line = JSON.parse(text)
                    const said = (typeof line.MESSAGE === "string" ? line.MESSAGE : "").replace(/\u001b\[[0-9;]*m/g, "").replace(/\s+/g, " ").trim()
                        .replace(/^\S+ \S+\[\d+\]: /, "")
                    if (said.length === 0) return
                    const at = new Date(Number(line.__REALTIME_TIMESTAMP) / 1000)
                    const level = /^(WARN|ERROR|CRIT)/.exec(said)
                    root.waiting.push({ at: Qt.formatTime(at, "hh:mm:ss"), who: String(line.SYSLOG_IDENTIFIER ?? line._COMM ?? ""), said: said,
                        level: level ? (level[1] === "WARN" ? 4 : 3) : Number(line.PRIORITY ?? 6) })
                    if (!pour.running) pour.start()
                } catch (error) {}
            }
        }
    }
    // A flood is one step of the list, five a second.
    Timer {
        id: pour
        interval: 200
        onTriggered: {
            const kept = root.lines.concat(root.waiting)
            const dropped = Math.max(0, kept.length - 600)
            const at = list.currentIndex
            root.waiting = []
            root.lines = kept.slice(dropped)
            if (root.follows) { list.currentIndex = Math.max(0, root.shown.length - 1); list.positionViewAtEnd() }
            else list.currentIndex = Math.max(0, at - dropped)
        }
    }
    function step(by: int): void { root.from = root.froms[(root.froms.indexOf(root.from) + by + 3) % 3] }
    function key(event: var): bool {
        if (find.input.activeFocus) return false
        if (event.text === "/") { find.input.forceActiveFocus(); return true }
        if (event.key === Qt.Key_Left || event.key === Qt.Key_H) { root.step(-1); return true }
        if (event.key === Qt.Key_Right || event.key === Qt.Key_L) { root.step(1); return true }
        const took = list.key(event)
        if (took) root.follows = list.currentIndex >= root.shown.length - 1
        return took
    }
    TSegmented {
        id: tabs
        width: Math.min(implicitWidth, root.width)
        activeFocusOnTab: false
        accessibleName: Translation.tr("Source")
        current: root.from
        options: [{ value: "all", label: Translation.tr("All") }, { value: "wrong", label: Translation.tr("Warnings") }, { value: "shell", label: "Shima" }]
        onPicked: value => root.from = value
    }
    TField {
        id: find
        visible: x + Tui.cw * 14 < root.width
        x: tabs.width + Tui.cw * 2
        width: Math.max(0, root.width - x)
        prompt: "/ "
        placeholder: Translation.tr("Search")
        onStepped: by => { root.letGo(); list.step(by) }
        onEntered: root.letGo()
        Keys.onEscapePressed: event => { if (find.text.length > 0) find.clear(); else event.accepted = false; root.letGo() }
    }
    TList {
        id: list
        y: Tui.ch * 2
        width: root.width
        height: parent.height - y - (said.visible ? said.height + Tui.ch : 0)
        active: root.active && !find.input.activeFocus
        total: root.shown.length
        onMovementEnded: root.follows = list.atYEnd
        delegate: TRow {
            id: row
            readonly property var line: root.shown[index] ?? ({ at: "", who: "", said: "", level: 6 })
            readonly property int before: (root.wide ? 10 + 16 : 0) + 1
            TText { parent: row; visible: root.wide; x: Tui.cw; say: row.line.at; color: Tui.dim }
            TText { parent: row; visible: root.wide; x: Tui.cw * 10; width: Tui.cw * 15; say: row.line.who; color: Tui.hues[Array.from(row.line.who).reduce((sum, c) => sum + c.charCodeAt(0), 0) % 6] }
            TText {
                parent: row
                x: row.before * Tui.cw
                width: Math.max(0, row.width - x - Tui.cw)
                say: row.line.said
                color: row.line.level <= 3 ? Tui.red : row.line.level === 4 ? Tui.yellow : row.lit ? Tui.fg : Tui.soft
            }
        }
    }
    // The line in hand, whole.
    TText {
        id: said
        visible: !root.follows && root.rows >= 14 && root.here !== null
        y: parent.height - height
        width: root.width
        height: Tui.ch * 3
        wrapMode: Text.Wrap
        maximumLineCount: 3
        say: root.here?.said ?? ""
    }
}
