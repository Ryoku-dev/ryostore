pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.models
import inir.modules.ansi.style
import inir.modules.ansi.state
import inir.modules.ansi.modules
import inir.modules.ansi.settings

// The command line: type and what matches is listed, with the one under the cursor told beside it. The shell's prefixes
// work as everywhere (> apps, = sums, $ commands, ? web, : emoji, ; clipboard, / actions).
FocusScope {
    id: root

    property bool open: false
    property int top0: 0
    property int bottom0: 0
    readonly property var opts: Config.options?.ansi?.launcher
    readonly property string place: Tui.oneOf(root.opts?.place ?? "center", ["center", "top", "bottom"])
    readonly property bool rising: root.place === "bottom"
    readonly property alias region: reveal.region
    readonly property bool blurs: reveal.blurs
    signal finished()

    readonly property string words: line.text.trim()
    readonly property var usage: root.opts?.usage ?? ({})
    readonly property var windows: Array.from(NiriService.windows ?? [])
    function windowRow(win: var): var {
        return { kind: "window", name: win.title || AppSearch.appName(win.app_id ?? ""), type: AppSearch.appName(win.app_id ?? ""), icon: AppSearch.guessIcon(win.app_id ?? ""), win,
            execute: () => MinimizedWindows.reach(win.id) }
    }
    function appRow(entry: var): var {
        return { kind: "app", id: entry.id ?? entry.name, name: entry.name, type: entry.genericName || "", icon: entry.icon, comment: entry.comment ?? "", entry, execute: () => AppSearch.launchEntry(entry) }
    }
    readonly property var home: {
        const recent = AppSearch.list.filter(entry => (root.usage[entry.id] ?? 0) > 0).sort((a, b) => root.usage[b.id] - root.usage[a.id]).slice(0, 8)
        const rest = AppSearch.list.filter(entry => !recent.includes(entry)).slice().sort((a, b) => String(a.name).localeCompare(String(b.name)))
        const windows = (root.opts?.home ?? "recent") === "windows" ? root.windows.map(win => root.windowRow(win)) : []
        return windows.concat(recent.concat(rest).map(entry => root.appRow(entry)))
    }
    readonly property var found: {
        const query = LauncherSearch.settledQuery
        if (query.length === 0) return []
        const low = query.toLowerCase()
        const plain = Tui.isWord(query.charAt(0))
        const windows = !plain ? [] : root.windows.filter(win => (String(win.title) + " " + AppSearch.appName(win.app_id ?? "")).toLowerCase().includes(low)).slice(0, 4).map(win => root.windowRow(win))
        const panes = !plain || low.length < 2 ? [] : ModuleList.all.filter(item => item.id.includes(low) || ModuleList.title(item.id).toLowerCase().includes(low)).slice(0, 3)
            .map(item => ({ kind: "pane", name: ModuleList.title(item.id), type: Translation.tr("Pane"), module: item.id, execute: () => AnsiState.open(item.id) }))
        const looks = !plain || low.length < 2 ? [] : AnsiState.presets.map(item => ({ kind: "look", name: Translation.tr(item.label), id: item.id, type: Translation.tr("Look"), comment: Translation.tr(item.note), values: AnsiState.presetValues(item.id), execute: () => AnsiState.wearPreset(item.id) }))
            .concat(AnsiState.saved.map(item => ({ kind: "look", name: String(item.name ?? ""), id: "", type: Translation.tr("Look"), values: Object.assign(AnsiState.presetValues("box"), item.values ?? {}), execute: () => AnsiState.wearSaved(item) })))
            .filter(item => (item.name + " " + item.id + " " + item.type).toLowerCase().includes(low)).slice(0, low === Translation.tr("Look").toLowerCase() ? 20 : 3)
        const orders = !plain ? [] : Orders.read(query).map(order => ({ kind: "order", name: order.name, type: order.type, fill: order.fill ?? "", execute: order.run }))
        const deeds = !plain || low.length < 3 ? [] : ShellCommands.likely(query).slice(0, 4).map(one => ({ kind: "do", name: one.name, type: Translation.tr("Action"), comment: ShellCommands.keysOf(one) || ShellCommands.line(one.words), execute: () => ShellCommands.run(one.words) }))
        const given = orders.filter(order => order.fill.length === 0)
        const rest = LauncherSearch.results.map(result => ({
            kind: result.iconType === LauncherSearchResult.IconType.System ? "app" : result.iconType === LauncherSearchResult.IconType.Text ? "emoji" : result.type === Translation.tr("Math") ? "math" : result.type === Translation.tr("Command") ? "sh" : result.type === Translation.tr("Web") ? "web" : "do",
            id: result.id ?? "", name: String(result.name ?? ""), type: result.iconType === LauncherSearchResult.IconType.System ? result.genericName ?? "" : result.type ?? "",
            icon: result.iconName ?? "", comment: result.comment ?? "", verb: result.verb ?? "", rawValue: result.rawValue ?? "", execute: result.execute,
            entry: result.iconType === LauncherSearchResult.IconType.System ? AppSearch.lookupDesktopEntry(result.id ?? "") : null
        }))
        const best = rest.length > 0 && rest[0].kind === "app" && rest[0].name.toLowerCase().startsWith(low) ? 1 : rest.length > 0 && rest[0].kind === "math" ? 1 : 0
        return given.concat(rest.slice(0, best), windows, panes, deeds, orders.filter(order => order.fill.length > 0), looks, rest.slice(best)).slice(0, 80)
    }
    readonly property var rows: root.words.length === 0 ? root.home : root.found
    readonly property var here: root.rows[list.currentIndex] ?? null
    onRowsChanged: if (root.words !== root.asked) { root.asked = root.words; list.begin() }
    property string asked: ""
    readonly property var deeds: Array.from(root.here?.entry?.actions ?? [])

    onOpenChanged: if (root.open) root.begin()
    Component.onCompleted: if (root.open) root.begin()
    Component.onDestruction: LauncherSearch.query = ""
    // What a line can start with to be read as something else.
    readonly property var signs: {
        const by = Config.options?.search?.prefix
        return [[by?.app ?? ">", Translation.tr("Apps")], [by?.math ?? "=", Translation.tr("Math")], [by?.shellCommand ?? "$", Translation.tr("Command")],
            [by?.webSearch ?? "?", Translation.tr("Web")], [by?.emojis ?? ":", Translation.tr("Emoji")], [by?.clipboard ?? ";", Translation.tr("Clipboard")]]
    }
    function write(text: string): void { line.text = text; LauncherSearch.query = text; line.input.forceActiveFocus() }
    function begin(): void {
        line.text = AnsiState.query
        LauncherSearch.query = AnsiState.query
        list.begin()
        line.input.forceActiveFocus()
    }
    function use(row: var): void {
        if (!row) return
        // The word is there; what it needs is still to be written.
        if (row.fill) { root.write(row.fill); return }
        if (row.kind === "app" && row.id) {
            const counts = Object.assign({}, root.usage)
            counts[row.id] = (counts[row.id] ?? 0) + 1
            Config.setNestedValue("ansi.launcher.usage", counts)
        }
        root.finished()
        row.execute()
        if (row.kind === "math" || row.kind === "emoji") AnsiState.told(Translation.tr("Copied"), row.kind === "emoji" ? row.icon : row.name)
    }
    function lit(text: string): string {
        const safe = StringUtils.escapeHtml(text)
        const q = root.words.toLowerCase().replace(/^[>/]/, "")
        const at = q.length === 0 ? -1 : text.toLowerCase().indexOf(q)
        if (at < 0) return safe
        return StringUtils.escapeHtml(text.slice(0, at)) + "<font color=\"" + Tui.accent + "\"><b>" + StringUtils.escapeHtml(text.slice(at, at + q.length)) + "</b></font>" + StringUtils.escapeHtml(text.slice(at + q.length))
    }

    TReveal {
        id: reveal
        open: root.open
        upward: root.rising
        readonly property int cols: Math.max(40, Math.min(Math.round(Number(root.opts?.width ?? 96)), Tui.cols(root.width) - 4))
        readonly property int rows: Math.max(6, Math.min(Math.round(Number(root.opts?.rows ?? 14)), Tui.rows(root.height - root.top0 - root.bottom0) - 6))
        readonly property bool wide: (root.opts?.preview ?? true) && reveal.cols >= 72
        readonly property int listCols: reveal.wide ? Math.floor((reveal.cols - 4) * 0.58) : reveal.cols - 2
        width: reveal.cols * Tui.cw
        height: (reveal.rows + 4) * Tui.ch
        x: Math.round((root.width - width) / 2)
        y: root.place === "top" ? root.top0 : root.rising ? root.height - root.bottom0 - height : Math.round(root.top0 + (root.height - root.top0 - root.bottom0 - height) * 0.42)
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

        TFrame {
            id: frame
            part: "launcher"
            anchors.fill: parent
            ground: true
            focused: true
            padX: 0
            title: Translation.tr("Run")
            status: root.rows.length + "/" + (AppSearch.list.length + root.windows.length)
            footerRight: (Config.options?.ansi?.board?.hints ?? true) ? Tui.say(root.signs.map(sign => sign.join(" ")).join("  ")) : ""
            pressable: true
            onHinted: (words, sign) => root.write(sign)

            TField {
                id: line
                x: Tui.cw
                y: root.rising ? (reveal.rows + 1) * Tui.ch : 0
                width: frame.body.width - Tui.cw * 2
                placeholder: Translation.tr("Type an app, a sum, a command")
                onEdited: text => LauncherSearch.query = text
                onEntered: root.use(root.here)
                onStepped: by => list.step(root.rising ? -by : by)
                input.Keys.onPressed: event => {
                    const ctrl = (event.modifiers & Qt.ControlModifier) !== 0
                    const alt = (event.modifiers & Qt.AltModifier) !== 0
                    if (event.key === Qt.Key_Escape) { if (line.text.length > 0) { line.text = ""; LauncherSearch.query = "" } else root.finished(); event.accepted = true }
                    else if (event.key === Qt.Key_Tab || (ctrl && (event.key === Qt.Key_N || event.key === Qt.Key_J))) { list.step(root.rising ? -1 : 1); event.accepted = true }
                    else if (event.key === Qt.Key_Backtab || (ctrl && (event.key === Qt.Key_P || event.key === Qt.Key_K))) { list.step(root.rising ? 1 : -1); event.accepted = true }
                    else if (event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp) event.accepted = list.key(event)
                    else if (alt && event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
                        const deed = root.deeds[event.key - Qt.Key_1]
                        if (deed) { root.finished(); AppSearch.launchDesktopAction(root.here.entry, deed) }
                        event.accepted = true
                    }
                }
            }
            Rectangle { y: Math.round((root.rising ? reveal.rows + 0.5 : 1.5) * Tui.ch); width: frame.body.width; height: 1; color: Tui.line }

            TList {
                id: list
                y: root.rising ? 0 : Tui.ch * 2
                width: reveal.listCols * Tui.cw
                height: reveal.rows * Tui.ch
                verticalLayoutDirection: root.rising ? ListView.BottomToTop : ListView.TopToBottom
                total: root.rows.length
                onUsed: index => root.use(root.rows[index])
                delegate: TRow {
                    id: row
                    readonly property var entry: root.rows[index] ?? null
                    words: ""
                    Accessible.name: entry?.name ?? ""
                    end: entry?.type ?? ""
                    TText {
                        // The name, with what was typed lit in it.
                        parent: row
                        x: Tui.cw * 5
                        width: Math.max(0, row.width - x - Math.min(row.width * 0.5, (row.end.length + 3) * Tui.cw))
                        textFormat: Text.StyledText
                        text: row.entry?.kind === "sh" || row.entry?.kind === "web" ? StringUtils.escapeHtml(row.entry.name) : root.lit(row.entry?.name ?? "")
                        color: Tui.fg
                        font.bold: row.here
                    }
                    TAppIcon {
                        parent: row
                        x: Tui.cw * 2
                        anchors.verticalCenter: parent.verticalCenter
                        visible: row.entry?.kind === "app" || row.entry?.kind === "window"
                        icon: visible ? row.entry.icon ?? "" : ""
                        name: visible ? row.entry.name ?? "" : ""
                    }
                    TText {
                        parent: row
                        x: Tui.cw * 2
                        visible: row.entry !== null && row.entry.kind !== "app" && row.entry.kind !== "window"
                        elide: Text.ElideNone
                        say: ({ emoji: row.entry?.icon ?? "", math: "=", pane: "#", look: "%", order: "+", sh: "$", web: "?", "do": "/" })[row.entry?.kind ?? ""] ?? ""
                        color: Tui.accent
                        font.bold: true
                    }
                }
            }
            TEmpty {
                anchors.centerIn: list
                visible: root.rows.length === 0 && root.words.length > 0 && LauncherSearch.settledQuery === LauncherSearch.query
                cols: Tui.cols(list.width)
                rows: Tui.rows(list.height)
                say: Translation.tr("Nothing like that")
                drawing: "ghost"
            }

            Rectangle { visible: reveal.wide; x: reveal.listCols * Tui.cw + Math.floor(Tui.cw / 2); y: list.y; width: 1; height: list.height; color: Tui.line }
            // What the cursor is on.
            Item {
                id: preview
                visible: reveal.wide && root.here !== null
                x: (reveal.listCols + 2) * Tui.cw
                y: list.y
                width: Tui.snapW(frame.body.width - x - Tui.cw)
                height: list.height
                readonly property string kind: root.here?.kind ?? ""
                readonly property bool iconic: preview.kind === "app" || preview.kind === "window"
                readonly property int artRows: Math.min(8, reveal.rows - 6)
                // The picture waits for the cursor to rest: one passing over twenty apps draws one icon and not twenty.
                property var rested: null
                readonly property var passing: preview.iconic ? root.here : null
                onPassingChanged: if (preview.passing && !preview.rested) preview.rested = preview.passing; else rest.restart()
                Timer { id: rest; interval: 70; onTriggered: preview.rested = preview.passing }
                TPicture {
                    id: art
                    visible: preview.iconic && preview.artRows >= 3
                    height: preview.artRows * Tui.ch
                    width: Math.round(height / Tui.cw) * Tui.cw
                    anchors.horizontalCenter: parent.horizontalCenter
                    source: preview.rested ? AppSearch.resolveIcon(preview.rested.icon ?? "", "application-x-executable") : ""
                    grain: 0.5
                    see: true
                }
                // One without a picture stands by its letter.
                TBig {
                    visible: art.visible && preview.rested !== null && (art.source.toString().length === 0 || art.failed)
                    text: visible ? String(preview.rested.name ?? "").slice(0, 1) : ""
                    anchors.centerIn: art
                    size: 2
                }
                TBig {
                    id: sum
                    visible: preview.kind === "math" || preview.kind === "order" && /^[\d:]+%?$/.test(root.here?.name ?? "")
                    text: visible ? String(root.here.name).slice(0, 16) : ""
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: Tui.ch
                    size: sum.fit(preview.width, Tui.ch * 6)
                }
                Text {
                    visible: preview.kind === "emoji"
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.here?.icon ?? ""
                    font.pixelSize: preview.artRows * Tui.ch * 0.75
                }
                Loader {
                    active: preview.kind === "look"
                    width: parent.width
                    height: Math.min(9, reveal.rows - 3) * Tui.ch
                    sourceComponent: Poster { enabled: false; name: root.here?.name ?? ""; values: root.here?.values ?? ({}) }
                }
                Column {
                    y: preview.kind === "look" ? Math.min(10, reveal.rows - 2) * Tui.ch : preview.iconic || preview.kind === "emoji" || sum.visible ? (preview.artRows + 1) * Tui.ch : 0
                    width: parent.width
                    TText { width: parent.width; horizontalAlignment: Text.AlignHCenter; say: root.here?.name ?? ""; font.bold: true; wrapMode: Text.Wrap; maximumLineCount: preview.iconic ? 1 : 6 }
                    TText { width: parent.width; horizontalAlignment: Text.AlignHCenter; visible: say.length > 0; say: root.here?.comment || root.here?.type || ""; color: Tui.soft; wrapMode: Text.Wrap; maximumLineCount: 2 }
                    Repeater {
                        model: root.deeds.slice(0, Math.max(0, reveal.rows - preview.artRows - 5))
                        TButton {
                            required property var modelData
                            required property int index
                            x: Tui.snapW((preview.width - width) / 2)
                            width: Math.min(implicitWidth, preview.width)
                            focusable: false
                            raw: true
                            hot: "alt " + (index + 1)
                            label: modelData.name ?? ""
                            onClicked: { root.finished(); AppSearch.launchDesktopAction(root.here.entry, modelData) }
                        }
                    }
                }
            }
        }
    }
}
