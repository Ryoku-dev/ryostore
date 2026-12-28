pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Window
import Quickshell
import Quickshell.Io
import inir.services
import inir.modules.common
import inir.modules.ansi.style
import "Options.js" as Options
import "../../common/functions/Find.js" as Find

// Settings as a program of the terminal: the pages down the side, one list of rows, and a line at the foot that explains
// the row in hand. The same view is its own window (AnsiSettingsApp) and the one over the desktop (AnsiSettingsHost).
FocusScope {
    id: root

    property bool windowed: true
    signal closeRequested()
    signal overlayRequested(int index)
    signal windowRequested(string key)

    property string pageId: "home"
    readonly property var pages: Options.pages
    readonly property int pageIndex: root.pages.findIndex(item => item.id === root.pageId)
    readonly property var page: root.pages[root.pageIndex] ?? root.pages[0]
    property string query: ""
    readonly property bool searching: root.query.trim().length > 0
    readonly property bool home: root.page.view === "home" && !root.searching   // it draws its own opening
    readonly property int cols: Tui.cols(frame.body.width)
    readonly property int sideCols: root.cols < 96 ? 20 : 25
    readonly property bool maximized: root.Window.window?.visibility === Window.Maximized

    // ── Search ──────────────────────────────────────────────────────────
    // Every option with the words that find it, put together once: soon after Settings opens, or at the first letter.
    property bool ready: false
    Timer { running: true; interval: 700; onTriggered: root.ready = true }
    readonly property var everyRow: {
        if (!root.ready && !root.searching) return []
        CompositorConfig.revision
        const rows = Options.allRows().concat(host.soundEventRows.map(row => Object.assign({ page: "Sound and alerts", section: "Event sounds" }, row)))
        for (const page of root.pages) for (const section of page.sections ?? []) if (section.group)
            for (const spec of CompositorSettingRows.of(section.group)) rows.push({ type: "compositor", spec: spec, label: "", note: "", said: spec.label + " " + (spec.description ?? ""), page: page.title, section: section.title })
        const said = {}
        const tr = text => said[text] ?? (said[text] = Translation.tr(text))
        // A page, and a block that is no row (what the bar holds, the person's commands), is found as the way into it.
        for (const page of root.pages) {
            rows.push(root.wayTo(page, page.title, page.summary, page.heading ?? "", page.keywords))
            for (const section of page.sections ?? []) if (section.arrange || section.commands || section.calendars || section.autostart || section.own || section.live || section.screenPicker)
                rows.push(root.wayTo(page, section.title, section.note ?? page.summary, page.title, section.keywords))
        }
        return rows.concat(host.widgetRows).map(row => {
            const keywords = (row.widgetSpec?.keywords ?? []).concat(row.keywords ?? [])
            const options = (row.options ?? []).map(option => String(option.label ?? ""))
            return { row: row, title: tr(row.page) + " / " + tr(row.section), find: Find.entry([row.said ?? "", row.label, tr(row.label)].join(" "),
                keywords.concat(keywords.map(word => tr(word.charAt(0).toUpperCase() + word.slice(1))), options, options.map(tr), row.key ?? "").join(" "),
                [row.section, row.page, tr(row.section), tr(row.page)].join(" "), row.note ? row.note + " " + tr(row.note) : "") }
        })
    }
    function wayTo(page: var, label: string, note: string, place: string, keywords: var): var {
        return { type: "action", act: "page:" + page.id + label, label: label, note: note, page: place, section: "Pages", button: "Open it", keywords: keywords ?? [], run: () => { root.goTo(page.id); root.takeBody() } }
    }
    // An option that waits for another is found all the same, with the key that meets what it waits for.
    function standIn(entry: var): var {
        const row = entry.row
        if (host.shown(row)) return row
        const spec = row.widgetSpec
        const need = spec?.showIf && !spec.showIf() ? "" : Find.unmet(spec ? spec.visibleWhen : row.when, condition => host.holds(condition))
        if (!need) return null
        const first = root.everyRow.find(item => (item.row.widgetSpec ? item.row.widgetSpec.path : item.row.base ? item.row.key : "ansi." + item.row.key) === need.path)?.row
        if (!first) return null
        const pick = (first.options ?? []).find(option => String(option.value) === String(need.value))
        const page = root.pages.find(item => item.title === first.page)
        return { type: "action", act: "need:" + (row.key ?? row.label), label: row.label, note: row.note ?? "", raw: true,
            button: Translation.tr(first.label) + (need.value === undefined ? "" : ": " + (pick ? Translation.tr(pick.label) : need.value ? Translation.tr("On") : Translation.tr("Off"))),
            run: () => { if (need.value !== undefined) Config.setNestedValue(need.path, pick ? pick.value : need.value); else if (page) root.goTo(page.id) } }
    }
    readonly property var found: {
        if (!root.searching) return []
        Config.revision
        // The pages that go by those words come first, whatever their options weigh.
        const sections = {}, ways = []
        let shown = 0
        for (const entry of Find.among(root.everyRow, root.query)) {
            const row = root.standIn(entry)
            if (!row) continue
            if (row.section === "Pages") { if (ways.length < 6) ways.push(row); continue }
            if (++shown > 90) break
            const section = sections[entry.title] ?? (sections[entry.title] = { title: entry.title, raw: true, rows: [] })
            section.rows.push(row)
        }
        return (ways.length > 0 ? [{ title: "Pages", rows: ways }] : []).concat(Object.values(sections))
    }

    // ── Moving about ────────────────────────────────────────────────────
    function goTo(page: var): void {
        const number = parseInt(page)
        const next = !isNaN(number) ? root.pages[number] : root.pages.find(item => item.id === String(page))
        if (!next) return
        search.clear()
        if (root.searching || next.id !== root.pageId) root.leftAt = null
        root.query = ""
        if (next.id === root.pageId) return
        if (root.landed) root.trail = root.trail.slice(-20).concat([root.pageId])
        root.pageId = next.id
    }
    // The pages come through, for the way back.
    property var trail: []
    function retrace(): void {
        const was = root.trail[root.trail.length - 1]
        if (!was) return
        const rest = root.trail.slice(0, -1)
        root.goTo(was)
        root.trail = rest
        root.takeBody()
    }
    // The page that goes by what is written opens at once; anything else is looked through.
    function enterFound(): void {
        typed.stop()
        root.query = search.text
        const asked = Find.fold(root.query).trim(), first = root.found[0]?.title === "Pages" ? root.found[0].rows : []
        const way = asked.length < 2 ? null : first.find(row => [row.label, Translation.tr(row.label)].some(name => Find.fold(name).startsWith(asked)))
        way ? way.run() : root.takeBody()
    }
    function stepPage(by: int): void { root.goTo(root.pages[(Math.max(0, root.pageIndex) + by + root.pages.length) % root.pages.length].id) }
    function takeBody(): void { body.forceActiveFocus() }
    // Something found among the commands goes on to be given its keys.
    function bind(action: string, does: string): void { root.goTo("shortcuts"); root.takeBody(); Qt.callLater(() => body.item?.begin?.(action, does)) }
    // Where Settings was left: it comes back to that page or search, and to the row that was in hand.
    property var leftAt: null
    FileView { id: memory; path: Directories.stateUserPath + "/ansi-settings.json"; blockLoading: true; blockWrites: true; printErrors: false }
    function remember(): void { memory.setText(JSON.stringify({ page: root.pageId, asked: root.query, at: body.item?.place?.() ?? null })) }
    function recall(): void {
        try {
            const kept = JSON.parse(memory.text())
            root.goTo(String(kept.page))
            search.text = String(kept.asked ?? "")
            root.query = search.text
            root.leftAt = kept.at ?? null
        } catch (error) {}
    }

    // One step out of whatever is open over a page, or of what it is doing: a press beside Settings does only that.
    function stepOut(): bool {
        if (host.menuOpen) { host.closeMenu(); return true }
        return body.item?.back?.() ?? false
    }

    focus: true
    // The first page waits for whoever opened this to say which, so Home is not made to be thrown away.
    property bool landed: false
    Component.onCompleted: { CompositorConfig.ensure(); root.takeBody(); Qt.callLater(() => root.landed = true) }
    Keys.onPressed: event => {
        const control = event.modifiers & Qt.ControlModifier
        if (event.key === Qt.Key_Escape) {
            if (root.searching || search.text.length > 0) { search.clear(); root.query = ""; root.takeBody() }
            else if (search.activeFocus) root.takeBody()
            else if (!root.stepOut()) root.closeRequested()
        } else if (event.text === "/" && !control || control && event.key === Qt.Key_F) { if (!body.item?.find?.()) search.take() }
        else if (event.modifiers & Qt.AltModifier && event.key === Qt.Key_Left) root.retrace()
        else if (control && event.key === Qt.Key_O) root.windowed ? root.overlayRequested(root.pageIndex) : root.windowRequested(root.pageId)
        else if (event.key === Qt.Key_F11 && root.windowed) root.Window.window.visibility = root.maximized ? Window.Windowed : Window.Maximized
        else if (control && (event.key === Qt.Key_Tab || event.key === Qt.Key_PageDown)) root.stepPage(1)
        else if (control && (event.key === Qt.Key_Backtab || event.key === Qt.Key_PageUp)) root.stepPage(-1)
        else return
        event.accepted = true
    }

    TFrame {
        id: frame
        anchors.fill: parent
        ground: true
        groundColor: root.windowed ? Tui.bg : Qt.alpha(Tui.bg, Math.max(0.86, Tui.opacity))
        focused: true
        padX: 0
        title: Translation.tr("Settings")
        pressable: root.home && !side.activeFocus && !host.menuOpen
        onHinted: (words, sign) => { if (sign === "/") search.take(); else body.item?.hinted?.(sign) }
        footer: Tui.say(host.menuOpen ? Translation.tr("Write to find") : root.home && body.item?.editing ? "a " + Translation.tr("Add") + "  m " + Translation.tr("Module") + "  x " + Translation.tr("Take out") + "  u " + Translation.tr("Undo") + "  h " + Translation.tr("Header") + "  l " + Translation.tr("Layouts") + "  esc " + Translation.tr("Done")
            : root.home && !side.activeFocus ? "⏎ " + Translation.tr("Open it") + "  tab " + Translation.tr("Next pane") + "  e " + Translation.tr("Edit") : side.activeFocus ? Translation.tr("Arrows change page") + "   enter " + Translation.tr("Open it")
            : body.item?.hints ? body.item.hints : Translation.tr("Arrows move and change") + "   ^↑↓ " + Translation.tr("Sections") + "   enter " + Translation.tr("List") + "   u " + Translation.tr("Undo") + "   p " + Translation.tr("On Home") + "   tab " + Translation.tr("Pages")) + "   / " + Tui.say(Translation.tr("Search"))

        TField {
            id: search
            x: Tui.cw
            width: (root.sideCols - 2) * Tui.cw
            prompt: "/ "
            focus: false
            placeholder: Translation.tr("Search")
            activeFocusOnTab: true
            onEdited: typed.restart()
            onEntered: root.enterFound()
            onStepped: by => { if (by > 0) root.takeBody() }
        }
        // One search for letters typed in a run.
        Timer { id: typed; interval: 50; onTriggered: root.query = search.text }
        // The pages, and the sections of the one on show.
        TList {
            id: side
            y: Tui.ch * 2
            width: root.sideCols * Tui.cw
            height: parent.height - y
            active: side.activeFocus
            activeFocusOnTab: true
            readonly property var rows: {
                const list = [{ head: "ANSi" }]
                for (const page of root.pages) {
                    if (page.heading) list.push({ gap: true }, { head: Translation.tr(page.heading) })
                    list.push({ page: page.id, title: Translation.tr(page.title) })
                    if (page.id === root.pageId && !root.searching && root.height > Tui.ch * 34)
                        (page.sections ?? []).forEach((section, i) => { if ((section.arrange || section.commands || host.sectionRows(section).length > 0) && page.sections.length > 1) list.push({ section: i, title: Translation.tr(section.title) }) })
                }
                return list
            }
            total: side.rows.length
            readonly property int at: side.rows.findIndex(row => row.page === root.pageId)
            onAtChanged: side.currentIndex = side.at
            onCountChanged: side.currentIndex = side.at
            Accessible.role: Accessible.List
            Accessible.name: Translation.tr("Pages") + ", " + Translation.tr(root.page.title)
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Down || event.key === Qt.Key_J) { if (root.pageIndex < root.pages.length - 1) root.stepPage(1) }
                else if (event.key === Qt.Key_Up || event.key === Qt.Key_K) { if (root.pageIndex > 0) root.stepPage(-1); else search.take() }
                else if (event.key === Qt.Key_Home) root.goTo(0)
                else if (event.key === Qt.Key_End) root.goTo(root.pages.length - 1)
                else if ([Qt.Key_Right, Qt.Key_L, Qt.Key_Return, Qt.Key_Enter].includes(event.key)) root.takeBody()
                else return
                event.accepted = true
            }
            delegate: THand {
                id: entry
                required property int index
                readonly property var row: side.rows[entry.index] ?? ({})
                readonly property bool isPage: entry.row.page !== undefined
                readonly property bool here: entry.isPage && entry.row.page === root.pageId && !root.searching
                readonly property bool inHand: entry.row.section !== undefined && entry.row.section === (body.item?.section ?? -1)
                width: side.width
                height: Tui.ch
                enabled: entry.isPage || entry.row.section !== undefined
                onClicked: {
                    if (entry.isPage) root.goTo(entry.row.page)
                    else body.item?.showSection?.(entry.row.section)
                    root.takeBody()
                }
                Accessible.role: Accessible.PageTab
                Accessible.name: entry.row.title ?? ""
                Accessible.selected: entry.here
                Rectangle { anchors.fill: parent; color: entry.here ? (side.activeFocus ? Tui.accent : Tui.cursorRow) : entry.over ? Tui.hover : "transparent" }
                // The page on show is held by a bar of the accent; the group's name runs into a line.
                Rectangle { visible: entry.here && !side.activeFocus; width: Math.max(2, Math.round(Tui.cw / 3)); height: parent.height; color: Tui.accent }
                Rectangle { visible: entry.row.head !== undefined; x: Tui.cw * (String(entry.row.head ?? "").length + 2); y: Math.floor(Tui.ch / 2); width: Math.max(0, parent.width - x - Tui.cw); height: 1; color: Tui.line }
                TText {
                    x: Tui.cw * (entry.row.section !== undefined ? 4 : entry.isPage ? 2 : 1)
                    width: parent.width - x
                    label: entry.row.head !== "ANSi"
                    say: entry.row.head ?? entry.row.title ?? ""
                    color: entry.here ? (side.activeFocus ? Tui.inkOnAccent : Tui.accent) : entry.row.head !== undefined || !entry.inHand && entry.row.section !== undefined ? Tui.dim : entry.inHand ? Tui.accent : Tui.fg
                    font.bold: entry.here
                }
                // The branch the sections hang from.
                Rectangle { visible: entry.row.section !== undefined; x: Math.round(Tui.cw * 2.5); width: 1; height: parent.height; color: Tui.line }
            }
        }
        Rectangle { id: seam; x: root.sideCols * Tui.cw + Math.floor(Tui.cw / 2); width: 1; height: parent.height; color: Tui.line }

        Item {
            id: main
            x: (root.sideCols + 1) * Tui.cw
            width: Tui.snapW(parent.width - x)
            height: parent.height
            // The page opens with the wallpaper in the look's cells and its name built out of them. A low window keeps the line.
            Item {
                id: cover
                readonly property int rows: root.home || root.searching || root.height < Tui.ch * 38 ? 0 : 7
                readonly property string word: Translation.tr(root.page.title).normalize("NFD").replace(/[\u0300-\u036f]/g, "")
                readonly property bool built: /^[A-Za-z0-9 .:%-]+$/.test(cover.word) && big.width < parent.width - Tui.cw * 6
                visible: cover.rows > 0
                x: Tui.cw * 0.5 - Math.floor(Tui.cw / 2) + 1
                width: parent.width - x
                height: cover.rows * Tui.ch
                Cover { anchors.fill: parent }
                TBig { id: big; visible: cover.built; x: Tui.cw * 2; y: Tui.ch * 2; text: cover.word; tone: Tui.accent }
                TText { visible: !cover.built; x: Tui.cw * 2; y: Tui.ch * 3; label: true; say: Translation.tr(root.page.title); color: Tui.accent; font.bold: true }
                TText { x: Tui.cw * 2; y: Tui.ch * 5; width: parent.width - Tui.cw * 4; say: Translation.tr(root.page.summary); color: Tui.fg }
            }
            TText { id: head; visible: cover.rows === 0 && !root.home; x: Tui.cw * 2; label: true; say: root.searching ? Translation.tr("Results") : Translation.tr(root.page.title); font.bold: true; color: Tui.fg }
            TText {
                x: head.x + head.implicitWidth + Tui.cw * 2
                width: Math.max(0, ways.x - x - Tui.cw)
                visible: head.visible && width > Tui.cw * 12
                say: !root.searching ? Translation.tr(root.page.summary) : root.found.length === 0 ? "" : Translation.tr("%1 options").arg(root.found.reduce((sum, section) => sum + section.rows.length, 0))
                color: Tui.dim
            }
            Row {
                id: ways
                z: 1
                anchors.right: parent.right
                TButton { visible: root.home; focusable: false; plain: true; label: body.item?.editing ? Translation.tr("Done") : Translation.tr("Edit"); on: body.item?.editing ?? false; onClicked: body.item.edit() }
                TButton { focusable: false; plain: true; label: "^o " + (root.windowed ? Translation.tr("Over the desktop") : Translation.tr("As a window")); name: root.windowed ? Translation.tr("Over the desktop") : Translation.tr("As a window"); onClicked: root.windowed ? root.overlayRequested(root.pageIndex) : root.windowRequested(root.pageId) }
                TButton { focusable: false; plain: true; visible: root.windowed; label: root.maximized ? Translation.tr("Restore") : Translation.tr("Maximize"); onClicked: root.Window.window.visibility = root.maximized ? Window.Windowed : Window.Maximized }
                TButton { focusable: false; plain: true; label: "x"; name: Translation.tr("Close"); onClicked: root.closeRequested() }
            }
            Loader {
                id: body
                y: Tui.ch * (root.home ? 0 : cover.rows > 0 ? cover.rows : 2)
                width: parent.width
                height: Tui.snapH(parent.height - y - Tui.ch * 3)
                focus: true
                active: root.landed
                sourceComponent: root.searching ? foundPage : ({ home: home, looks: looks, about: about, widgets: widgets, hub: hub, shortcuts: shortcuts, commands: commands })[root.page.view] ?? options
                onLoaded: {
                    if (body.activeFocus) body.item.forceActiveFocus()
                    if (root.leftAt) body.item.resume?.(root.leftAt)
                    root.leftAt = null
                }
            }
            TText {
                anchors.centerIn: parent
                visible: root.searching && root.found.length === 0
                label: true
                say: Translation.tr("No option by that name")
                color: Tui.soft
            }
            // What the row in hand is about.
            Rectangle { y: help.y - Math.ceil(Tui.ch / 2); x: Tui.cw * 2; width: parent.width - Tui.cw * 3; height: 1; color: Tui.line }
            TText {
                id: help
                readonly property var option: body.item?.option ?? null
                x: Tui.cw * 2
                y: parent.height - Tui.ch * 2
                width: parent.width - Tui.cw * 3
                height: Tui.ch * 2
                wrapMode: Text.Wrap
                maximumLineCount: 2
                say: help.option ? help.option.note || help.option.label + (help.option.said.length > 0 ? ": " + help.option.said : "") : body.item?.help ?? ""
                color: help.option && !help.option.note ? Tui.dim : Tui.soft
            }
        }
    }
    Component { id: shortcuts; ShortcutsView { focus: true; host: host } }
    Component { id: commands; CommandsView { focus: true; host: host; onPlaced: (action, does) => root.bind(action, does) } }
    Component { id: options; OptionsPage { focus: true; host: host; topic: root.pageId; sections: root.page.sections ?? [] } }
    Component { id: foundPage; OptionsPage { focus: true; host: host; topic: root.query; sections: root.found } }
    Component { id: home; HomeView { focus: true; host: host; onPageAsked: id => { root.goTo(id); root.takeBody() } } }
    Component { id: looks; LooksView { focus: true; host: host } }
    Component { id: about; AboutView { focus: true; host: host } }
    Component { id: widgets; WidgetsView { focus: true; host: host } }
    Component { id: hub; HubView { focus: true; host: host } }

    OptionsHost {
        id: host
        anchors.fill: parent
        focus: host.menuOpen
        paged: true
        onPageAsked: (page, section) => {
            root.goTo(page)
            const at = (root.page.sections ?? []).findIndex(item => item.title === section)
            Qt.callLater(() => { root.takeBody(); if (at >= 0) body.item?.showSection?.(at) })
        }
        onCloseAsked: root.closeRequested()
        onMenuClosed: root.takeBody()
    }
    TScan { anchors.fill: parent }
}
