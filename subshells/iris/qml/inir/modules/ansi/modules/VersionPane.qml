pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.ansi.style
import inir.modules.ansi.state

// The iNiR this desktop runs and the one that waits, as a page to read: what is new, what comes in and what a hand changed here.
Pane {
    id: root
    readonly property bool waits: ShellUpdates.hasUpdate
    readonly property bool can: root.waits && ShellUpdates.selfUpdateSupported && !ShellUpdates.isUpdating
    readonly property string here: ShellUpdates.localVersion
    readonly property string next: root.waits && ShellUpdates.remoteVersion !== root.here ? ShellUpdates.remoteVersion : ""
    readonly property string trouble: ShellUpdates.lastError || ShellUpdates.localModificationsError
        || (!ShellUpdates.available && ShellUpdates.initialAvailabilityChecked ? ShellUpdates.unavailableMessage + " " + ShellUpdates.unavailableHint : "")
        || (ShellUpdates.repoDiverged ? Translation.tr("Repository history changed upstream") : "")
    readonly property bool looking: ShellUpdates.isChecking || ShellUpdates.isFetchingDetails || !ShellUpdates.available && !ShellUpdates.initialAvailabilityChecked
    readonly property int wide: Math.max(20, root.cols - 4)
    status: root.waits ? "↑ " + Math.max(1, ShellUpdates.commitsBehind) : ""
    hints: (root.can ? "u " + Translation.tr("Update Now") + "  d " + Translation.tr("Dismiss") + "  " : "") + "c " + Translation.tr("Check for updates")

    // The figure comes and goes with the rows there are, so what it takes does not count here.
    wants: Math.max(9, Math.min(26, 7 + (note.visible ? 3 : 0) + root.lines.length))

    // What the incoming log says is read when somebody looks, not before.
    readonly property bool unread: root.live && root.waits && ShellUpdates.commitLog.length === 0
    onUnreadChanged: if (root.unread) ShellUpdates.fetchDetails()
    Component.onCompleted: if (root.unread) ShellUpdates.fetchDetails()

    function fold(text: string, width: int): var {
        const out = []
        let line = ""
        for (const word of text.split(/\s+/)) {
            if (line.length > 0 && line.length + 1 + word.length > width) { out.push(line); line = word }
            else line = line.length > 0 ? line + " " + word : word
        }
        return line.length > 0 ? out.concat([line]) : out
    }
    function commits(log: string): var {
        return log.split("\n").filter(line => line.length > 0).map(line => { const part = line.split("|"); return { hash: part[0], say: part[1] ?? "", end: part[2] ?? "" } })
    }
    // The changelog from the version that waits down to the one that runs, without its Markdown.
    readonly property var news: {
        const out = []
        if (!root.waits) return out
        const lines = ShellUpdates.remoteChangelog.split("\n")
        let reading = false
        for (const line of lines) {
            const version = /^## \[([^\]]+)\]\s*-?\s*(.*)$/.exec(line)
            if (version) {
                if (version[1] === root.here) break
                reading = true
                out.push({ gap: true }, { head: version[1], end: version[2] })
                continue
            }
            const say = line.replace(/\[([^\]]+)\]\([^)]*\)/g, "$1").replace(/[*`]/g, "").trim()
            if (!reading || say.length === 0) continue
            if (say.startsWith("#")) out.push({ say: say.replace(/^#+\s*/, ""), strong: true })
            else root.fold(say.replace(/^-\s*/, ""), root.wide - 2).forEach((part, i) => out.push({ say: (i === 0 && say.startsWith("-") ? "· " : "  ") + part }))
        }
        return out
    }
    readonly property var lines: {
        const out = []
        const add = (head, rows) => { if (rows.length > 0) out.push({ gap: true }, { head, end: String(rows.length) }, ...rows) }
        if (root.news.length > 0) out.push(...root.news)
        add(Translation.tr("Local modifications detected"), Array.from(ShellUpdates.localModifications ?? []).map(name => ({ say: String(name), mark: "M" })))
        if (root.waits && (ShellUpdates.localModifications ?? []).length > 0)
            out.push(...root.fold(Translation.tr("A full snapshot of your current config will be saved before updating."), root.wide).map(say => ({ say, quiet: true })))
        if (root.waits) add(Translation.tr("Incoming Commits"), root.commits(ShellUpdates.commitLog))
        add(Translation.tr("Recent History"), root.commits(ShellUpdates.recentLocalLog))
        return out.slice(1)
    }

    function key(event: var): bool {
        if (event.modifiers & Qt.ControlModifier) return false
        switch (event.key) {
        case Qt.Key_U: if (root.can) root.update(); return true
        case Qt.Key_D: if (root.waits) root.dismiss(); return true
        case Qt.Key_C: ShellUpdates.check(); return true
        case Qt.Key_Y: root.diagnose(); return true
        }
        return list.key(event)
    }
    function update(): void { ShellUpdates.performUpdate(); root.done() }
    function dismiss(): void { ShellUpdates.dismiss(); root.done() }
    function diagnose(): void {
        Quickshell.clipboardText = ShellUpdates.getDiagnostics()
        AnsiState.told("Shima", Translation.tr("Copied"))
    }

    TBig { id: figure; visible: root.rows >= 9 && figure.width + Tui.cw * 26 <= root.width; text: root.next || root.here || "Shima"; tone: root.trouble.length > 0 ? Tui.soft : Tui.accent }
    Column {
        id: facts
        x: figure.visible ? figure.width + Tui.cw * 3 : 0
        width: root.width - x
        TText {
            width: parent.width
            label: true
            say: ShellUpdates.isUpdating ? Translation.tr("Updating...") : root.waits ? Translation.tr("Update available") : root.looking ? Translation.tr("Checking…")
                : ShellUpdates.available ? Translation.tr("Up to date") : ShellUpdates.unavailableTitle
            color: root.trouble.length > 0 ? Tui.yellow : root.waits ? Tui.accent : root.looking ? Tui.soft : Tui.green
            font.bold: true
        }
        TText { width: parent.width; visible: text.length > 0; say: root.next.length > 0 && root.here.length > 0 ? root.here + " → " + root.next : figure.visible ? "" : root.here }
        TText { width: parent.width; visible: text.length > 0; say: [ShellUpdates.currentBranch, ShellUpdates.localCommit].filter(Boolean).join(" · "); color: ShellUpdates.isNonMainBranch ? Tui.yellow : Tui.soft }
        TText {
            width: parent.width
            visible: ShellUpdates.installedDate.length > 0 && !isNaN(new Date(ShellUpdates.installedDate).getTime())
            say: visible ? Translation.tr("Last updated") + " " + Translation.locale.toString(new Date(ShellUpdates.installedDate), "d MMM yyyy") : ""
            color: Tui.dim
        }
    }
    readonly property int over: Math.max(figure.visible ? 3 : 0, Tui.rows(facts.height)) + 1
    TText {
        id: note
        visible: root.trouble.length > 0
        y: root.over * Tui.ch
        width: root.width
        height: visible ? Math.min(4, lineCount) * Tui.ch : 0
        wrapMode: Text.WordWrap
        maximumLineCount: 4
        say: root.trouble
        color: ShellUpdates.lastError.length > 0 ? Tui.red : Tui.soft
    }
    TList {
        id: list
        y: root.over * Tui.ch + (note.visible ? note.height + Tui.ch : 0)
        width: root.width
        height: Math.max(0, Tui.snapH(parent.height - y - Tui.ch * 2))
        active: root.active
        total: root.lines.length
        passes: index => !root.lines[index] || root.lines[index].gap === true || root.lines[index].head !== undefined
        onCountChanged: list.currentIndex = Math.min(1, Math.max(0, list.count - 1))
        // A commit opens where it is written.
        onUsed: index => {
            const line = root.lines[index]
            if (line?.hash) { Qt.openUrlExternally("https://github.com/snowarch/iNiR/commit/" + line.hash); root.done() }
        }
        delegate: TRow {
            id: row
            readonly property var line: root.lines[index] ?? ({})
            enabled: !row.line.gap && row.line.head === undefined
            lead: row.line.hash ?? row.line.mark ?? ""
            leadTone: Tui.yellow
            words: row.line.head ?? row.line.say ?? ""
            label: row.line.head !== undefined
            tone: row.line.head !== undefined ? Tui.accent : row.line.quiet ? Tui.dim : row.line.strong ? Tui.fg : Tui.soft
            strong: row.line.head !== undefined || row.line.strong === true
            end: row.line.end ?? ""
        }
    }
    Row {
        visible: !ShellUpdates.isUpdating && !root.desk && root.rows >= 7
        y: parent.height - Tui.ch
        spacing: Tui.cw
        TButton { visible: root.can; focusable: false; on: root.active; label: ShellUpdates.repoDiverged ? Translation.tr("Repair & Update") : Translation.tr("Update Now"); onClicked: root.update() }
        TButton { visible: root.waits; focusable: false; label: Translation.tr("Dismiss"); onClicked: root.dismiss() }
        TButton { visible: !root.waits; focusable: false; label: Translation.tr("Check for updates"); onClicked: ShellUpdates.check() }
        TButton { visible: root.trouble.length > 0; focusable: false; hot: "y"; label: Translation.tr("Copy diagnostics"); onClicked: root.diagnose() }
    }
    Row {
        visible: ShellUpdates.isUpdating
        y: parent.height - Tui.ch
        spacing: Tui.cw
        TGauge { visible: ShellUpdates.updateTotalSteps > 0; width: Tui.cw * 16; value: ShellUpdates.updateStep / Math.max(1, ShellUpdates.updateTotalSteps) }
        TText { width: Math.max(0, root.width - Tui.cw * 18); say: ShellUpdates.updateStepMessage.length > 0 ? Translation.tr(ShellUpdates.updateStepMessage) : Translation.tr("Updating..."); color: Tui.soft }
    }
}
