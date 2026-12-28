pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Window
import Quickshell
import Quickshell.Io
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets as Shared
import inir.modules.nihil
import inir.modules.nihil.style
import inir.modules.shared.background.widgets
import inir
import "NihilOptions.js" as Options
import "../../common/functions/Find.js" as Find
import "../state/NihilProfiles.js" as Profiles
import "../../../services/ryoku/HiddenSettings.js" as Hidden
import inir.host

// NiHiL's Settings, built like the dashboard: the search and the pages down the side, the page beside them, all on one
// sheet: rows and what is chosen are told apart by light and hairlines, never by boxes.
// Every row comes from NihilOptions.js. The same view is its own window (NihilSettingsApp) and the overlay over the
// desktop (NihilSettingsHost); `windowed` tells which, and the head's buttons ask the holder to switch or close.
Item {
    id: root

    property bool windowed: true
    readonly property int pageIndex: Options.pages.findIndex(item => item.id === root.pageId)
    readonly property bool maximized: root.Window.window?.visibility === Window.Maximized
    signal closeRequested()
    signal overlayRequested(int index)
    signal windowRequested(string key)

    property string pageId: "home"
    property int subsection: -1
    readonly property var bannerValues: {
        Config.revision
        const page = root.pageId
        const keys = ({
            bar: ["panel.position", "panel.style", "dashboard.presentation"],
            overview: ["overview.backdrop", "overview.startup"],
            workspaces: ["switcher.popup", "switcher.mode"],
            dock: ["dash.position", "dock.visibility"],
            apps: ["apps.orientation", "apps.order"],
            modules: ["dashboard.presentation", "dashboard.sidebar"],
            windows: [],
            input: [],
            captures: ["regionSelector.ocrLanguage", "screenRecord.audioMode", "screenRecord.qualityPreset"],
            sound: [],
            power: [],
            wallpaper: ["background.transition.type", "background.videoPause"],
            system: ["time.format", "panelFamily"]
        })[page] ?? []
        const rows = Options.allRows()
        return keys.map(key => {
            const row = rows.find(entry => entry.key === key && !entry.module)
                ?? rows.find(entry => entry.key === key)
            if (!row || row.type !== "choice" || !root.shown(row)) return null
            const value = row.base ? Config.getNestedValue(row.key, row.fallback) : root.read(row.key)
            const label = row.options.find(option => option.value === value)?.label
            return label ? { label: Translation.tr(row.label), value: Translation.tr(label) } : null
        }).filter(entry => entry !== null)
    }
    // The side keeps the page on show in sight, however it was opened.
    onPageIdChanged: {
        root.subsection = -1
        menu.close()
        pageChangedLater.restart()
        body.item?.toTop?.()
    }
    Timer { id: pageChangedLater; interval: 0; onTriggered: pages.keep(entries.itemAt(root.pageIndex)?.key) }
    property string query: ""
    onQueryChanged: { menu.close(); root.foundRoom = root.foundStep; if (root.query.length > 0) root.subsection = -1 }
    function look(): void { typed.stop(); root.query = search.text }
    // One search for letters typed in a run.
    Timer { id: typed; interval: 60; onTriggered: root.look() }

    readonly property var page: Options.pages.find(item => item.id === root.pageId) ?? Options.pages[0]
    // Every row search can find, with the words that find it: NiHiL's own, and each compositor group as the running
    // compositor offers it. Put together once, soon after Settings opens or at the first letter, never per letter.
    property bool ready: false
    Timer { running: true; interval: 700; onTriggered: root.ready = true }
    readonly property var everyRow: {
        if (!root.ready && root.query.length === 0) return []
        CompositorConfig.revision
        const said = {}
        const tr = text => said[text] ?? (said[text] = Translation.tr(text))
        const rows = Options.allRows().concat(root.soundEventRows.map(row => Object.assign({}, row, { page: "Sound and alerts", section: "Event sounds" })))
        for (const page of Options.pages)
            for (const section of page.sections ?? [])
                if (section.group)
                    for (const spec of CompositorSettingRows.of(section.group))
                        rows.push({ type: "compositor", spec: spec, label: spec.label, note: spec.description ?? "", page: page.title, section: section.title })
        for (const page of Options.pages)
            rows.push({ type: "action", act: "page:" + page.id, label: page.title, note: page.summary ?? "", page: page.heading ?? "Pages", section: page.title, button: "Open it", keywords: page.keywords ?? [] })
        return rows.concat(root.widgetOptions).map(row => {
            const keywords = (row.widgetSpec?.keywords ?? []).concat(row.keywords ?? [])
            const options = (row.options ?? []).map(option => String(option.label ?? ""))
            return { row: row, title: tr(row.page) + ", " + tr(row.section), find: Find.entry(row.label + " " + tr(row.label),
                keywords.concat(keywords.map(word => tr(word.charAt(0).toUpperCase() + word.slice(1))), options, options.map(tr), row.key ?? "").join(" "),
                [row.section, row.page, tr(row.section), tr(row.page)].join(" "), row.note ? row.note + " " + tr(row.note) : "") }
        })
    }
    // An option that waits for another is found all the same, with the key that meets what it waits for.
    function standIn(row: var): var {
        if (root.shown(row)) return row
        const spec = row.widgetSpec
        const need = row.module && root.read(row.module) === false ? { path: "nihil." + row.module, value: true }
            : spec?.showIf && !spec.showIf() ? "" : Find.unmet(spec ? spec.visibleWhen : row.when, condition => root.holds(condition))
        if (!need) return null
        const first = root.everyRow.find(item => !item.row.module && (item.row.widgetSpec ? item.row.widgetSpec.path : item.row.base ? item.row.key : "nihil." + item.row.key) === need.path)?.row
            ?? root.everyRow.find(item => !item.row.base && "nihil." + item.row.key === need.path)?.row
        if (!first) return null
        const pick = (first.options ?? []).find(option => String(option.value) === String(need.value))
        const page = Options.pages.find(item => item.title === first.page)
        return { type: "action", key: "", label: row.label, note: row.note ?? "", raw: true,
            button: Translation.tr(first.label) + (need.value === undefined ? "" : ": " + (pick ? Translation.tr(pick.label) : need.value ? Translation.tr("On") : Translation.tr("Off"))),
            run: () => { if (need.value !== undefined) Config.setNestedValue(need.path, pick ? pick.value : need.value); else if (page) root.goTo(page.id) } }
    }
    readonly property var widgetOptions: {
        const offered = DesktopWidgetRegistry.entriesFor(Plugins.active).map(entry => entry.key)
        const customEnable = CustomWidgets.widgets.map(entry => ({
            widget: "custom." + entry.id, widgetEnable: true, label: "On the desktop", kind: "switch", group: entry.name, fallback: false
        }))
        return DesktopWidgetOptions.rows.concat(customEnable, DesktopWidgetOptions.customRows)
            .filter(spec => !spec.widget || offered.includes(spec.widget) || spec.widget.startsWith("custom."))
            .filter(spec => ["switch", "choice", "range", "text", "action", "pieces"].includes(spec.kind))
            .map(spec => ({ widgetSpec: spec, type: spec.kind, label: spec.label, note: spec.description ?? "",
                page: "Widgets", section: spec.group ?? DesktopWidgetRegistry.customEntry(spec.widget ?? "")?.name ?? spec.widget ?? "",
                key: spec.path ?? "", options: spec.choices ?? [] }))
    }
    readonly property var found: {
        Config.revision
        const rows = []
        for (const entry of Find.among(root.everyRow, root.query)) {
            const row = root.standIn(entry.row)
            if (row && rows.push({ title: entry.title, row: row }) >= 90) break
        }
        return rows
    }
    // One letter finds hundreds: the first are drawn at once and the rest a few at a time, a screen ahead of the scroll.
    readonly property int foundStep: 8
    property int foundRoom: root.foundStep
    readonly property var foundSections: {
        const sections = {}
        for (const entry of root.found.slice(0, root.foundRoom))
            (sections[entry.title] ?? (sections[entry.title] = { title: entry.title, rows: [] })).rows.push(entry.row)
        return Object.values(sections)
    }

    // A list option arrives as a QML list; rows compare and write plain arrays.
    function plain(value: var): var {
        return value !== null && typeof value === "object" && value.length !== undefined ? Array.from(value) : value
    }

    function read(key: string): var {
        return root.plain(key.split(".").reduce((node, part) => node?.[part], Config.options?.nihil))
    }

    function factory(key: string): var {
        return root.plain(key.split(".").reduce((node, part) => node?.[part], factoryValues))
    }

    function write(key: string, value: var): void {
        root.writeAll({ [key]: value })
    }

    function writeAll(values: var): void {
        const updates = {}
        for (const key of Object.keys(values)) {
            updates["nihil." + key] = values[key]
            if (Profiles.keys.includes(key))
                updates["nihil.profile"] = "custom"
        }
        Config.setNestedValues(updates)
    }

    readonly property bool pickingAccent: accentPicker.visible
    function closeAccentPicker(): void { accentPicker.close() }

    function pickAccent(): void {
        accentPicker.selectedColor = NihilStyle.customAccent
        accentPicker.open()
    }
    Shared.ColorPickerDialog {
        id: accentPicker
        title: Translation.tr("Accent")
        onAccepted: Config.setNestedValues({ "nihil.look.customAccent": String(accentPicker.selectedColor), "nihil.look.accent": "custom" })
    }

    // Where a level's slider starts once it stops being automatic.
    function levelStart(option: var): real {
        const factoryValue = root.factory(option.key)
        if (factoryValue !== option.fit)
            return factoryValue
        const middle = (option.from + option.to) / 2
        return Number((Math.round(middle / option.step) * option.step).toFixed(3))
    }

    function openMenu(row: var, anchor: Item): void {
        menu.show(row, anchor)
    }

    // A row shows only while its part (`module`) is on and each condition of its `when` holds, joined by " & ": a path
    // on ("path"), off ("!path"), at a value ("path=value") or away from one ("path!=value"), or more than one screen
    // ("#screens") or Niri ("#niri").
    function shown(row: var): bool {
        if (row.widgetSpec) {
            const spec = row.widgetSpec
            return (!spec.visibleWhen || root.holds(spec.visibleWhen)) && (!spec.showIf || spec.showIf())
        }
        if (row.module && root.read(row.module) === false) return false
        return String(row.when ?? "").split(" & ").every(condition => root.holds(condition))
    }

    function holds(when: string): bool {
        if (when.length === 0) return true
        if (when === "#screens") return Quickshell.screens.length > 1
        if (when === "#niri") return CompositorService.isNiri
        const away = when.indexOf("!=")
        if (away > 0) return String(Config.getNestedValue(when.slice(0, away), "")) !== when.slice(away + 2)
        if (when.startsWith("!")) return Config.getNestedValue(when.slice(1), false) !== true
        const at = when.indexOf("=")
        if (at > 0) return String(Config.getNestedValue(when.slice(0, at), "")) === when.slice(at + 1)
        return Config.getNestedValue(when, false) === true
    }

    // The switch of a whole part, as Modules lists it; it leads the part's first section on its own page.
    function moduleRow(key: string): var {
        return Options.allRows().find(row => row.key === key && !row.module) ?? null
    }

    function act(name: string): void {
        const inir = Host.shellPath("scripts/inir")
        if (name === "wallpapers") Quickshell.execDetached([inir, "wallpaperSelector", "open"])
        else if (name === "previewRest") ShellExec.ipc("rest", "show")
        else if (name === "nextWallpaper") Quickshell.execDetached([inir, "wallpaperSelector", "next"])
        else if (name === "editLogin") MaterialThemeLoader.editLogin()
        else if (name === "editWidgets") root.editWidgets()
        else if (name.startsWith("page:")) root.goTo(name.slice(5))
        else if (name.startsWith("ryoku:")) { Quickshell.execDetached(Hidden.command(name.slice(6))); root.closeRequested() }
        else if (name === "previewSoundPack") Audio.previewEvent("notification", Audio.soundPack)
    }

    function editWidgets(): void {
        Quickshell.execDetached([Host.shellPath("scripts/inir"), "background", "setEditMode", "true"])
        root.closeRequested()
    }

    // Restores NiHiL's own options; the shell's and the compositor's settings are left as they are.
    function restoreAll(): void {
        const updates = { "nihil.profile": root.factory("profile") }
        for (const row of Options.allRows().filter(item => !item.base && item.type !== "compositor" && item.type !== "action"))
            for (const key of row.keys ?? [row.key])
                updates["nihil." + key] = root.factory(key)
        Config.setNestedValues(updates)
    }

    // The next or the previous page, round the ends.
    readonly property var soundEventRows: Audio.eventRows.map(event => ({
        type: "choice", base: true, key: "sounds.events." + event.key, label: event.label,
        fallback: "", note: "", options: [], source: "soundEvents", soundEvent: event.key
    }))

    function sectionRows(section: var, index: int, all: var, appearance: bool): var {
        Config.revision
        CompositorConfig.revision
        const module = section.module ?? ""
        const leads = module.length > 0 && !all.slice(0, index).some(item => item.module === module)
        let rows = leads ? [root.moduleRow(module)].filter(row => row !== null) : []
        if (module.length > 0 && root.read(module) === false) return rows
        if (section.screenPicker && CompositorConfig.has("display", "scale"))
            rows.push({ type: "compositor", spec: { comp: "display", key: "scale", kind: "choice", label: Translation.tr("Scale"), fallback: 1 } })
        if (section.group) rows = rows.concat(CompositorSettingRows.of(section.group).map(spec => ({ type: "compositor", spec: spec })))
        return rows.concat(section.soundEvents ? root.soundEventRows : section.rows ?? []).filter(row => root.shown(row) && !(appearance && ["look.accent", "look.customAccent"].includes(row.key)))
    }

    readonly property var navigationSections: root.page.view === "widgets" && root.query.length === 0 ? (body.item?.navigationSections ?? []) : (root.page.sections ?? [])
    readonly property var subsectionRows: {
        const list = root.navigationSections
        if (root.page.view === "widgets") return list.map(section => section.rows)
        return list.map((section, index) => root.sectionRows(section, index, list, root.pageId === "appearance"))
    }
    onSubsectionRowsChanged: if (root.subsection >= 0 && !(root.subsectionRows[root.subsection]?.length > 0)) root.subsection = -1

    function stepPage(by: int): void {
        const at = Math.max(0, Options.pages.findIndex(item => item.id === root.pageId))
        root.goTo(Options.pages[(at + by + Options.pages.length) % Options.pages.length].id)
    }
    // Takes the keys to a page of the side and opens it.
    function enterPage(at: int): void {
        const entry = entries.itemAt(NihilStyle.clamp(at, 0, Options.pages.length - 1))
        if (!entry) return
        entry.key.forceActiveFocus()
        if (root.pageId !== entry.modelData.id || root.query.length > 0) root.goTo(entry.modelData.id)
        pages.keep(entry.key)
    }

    // A page by its id or its number; anything else leaves the page as it is.
    function goTo(page: var): void {
        const number = parseInt(page)
        const found = !isNaN(number) ? Options.pages[number] : Options.pages.find(item => item.id === String(page))
        if (!found)
            return
        search.clear()
        root.look()
        root.subsection = -1
        root.pageId = found.id
        body.item?.toTop?.()
    }

    // Where Settings was left, for the overlay and the window alike: opened again within five minutes it comes back to
    // that page and spot; later it starts on its home.
    FileView {
        id: memory
        path: Directories.stateUserPath + "/nihil-settings.json"
        blockLoading: true
        blockWrites: true
        printErrors: false
    }
    function remember(): void {
        memory.setText(JSON.stringify({ page: root.pageId, subsection: root.subsection, scroll: body.item?.contentY ?? 0, at: Date.now() }))
    }
    function recall(): void {
        let kept = null
        try {
            kept = JSON.parse(memory.text())
        } catch (error) {
            return
        }
        if (!kept || Date.now() - Number(kept.at ?? 0) > 5 * 60 * 1000) return
        root.goTo(String(kept.page ?? ""))
        if (root.pageId === kept.page && Number.isInteger(kept.subsection) && kept.subsection >= 0 && (root.subsectionRows[kept.subsection]?.length ?? 0) > 0) root.subsection = kept.subsection
        if (root.pageId === kept.page && Number(kept.scroll) > 0) body.item?.scrollTo?.(Number(kept.scroll))
    }

    function toggleMaximized(): void {
        const window = root.Window.window
        if (window)
            window.visibility = root.maximized ? Window.Windowed : Window.Maximized
    }

    focus: true

    // How NiHiL came: a fresh copy of its options, never written to.
    NihilConfigSchema { id: factoryValues }

    Component.onCompleted: CompositorConfig.ensure()

    // Ctrl+F searches from anywhere in here; Ctrl+Tab and Ctrl+Page Down walk the pages, with Shift or Page Up back.
    Shortcut {
        sequence: "Ctrl+F"
        enabled: root.visible
        onActivated: {
            if (root.page.view === "hub" && root.query.length === 0 && body.item?.focusSearch?.()) return
            search.take()
        }
    }
    Shortcut {
        sequences: ["Ctrl+Tab", "Ctrl+PgDown"]
        enabled: root.visible
        onActivated: root.stepPage(1)
    }
    Shortcut {
        sequences: ["Ctrl+Shift+Tab", "Ctrl+Backtab", "Ctrl+PgUp"]
        enabled: root.visible
        onActivated: root.stepPage(-1)
    }

    // Escape first closes what is open in here; then it goes on to whoever holds this view (the overlay closes).
    Keys.onEscapePressed: event => {
        if (menu.shown)
            menu.close()
        else if (root.query.length > 0)
            search.clear()
        else if (root.page.view === "hub" && body.item?.back?.())
            event.accepted = true
        else
            event.accepted = false
    }

    // The top of the sheet moves the window, and a double click fills the screen with it.
    WindowGrip {
        width: parent.width
        height: NihilStyle.s(76)
        enabled: root.windowed
        onMaximize: root.toggleMaximized()
    }

    // The side: the family's name, the search, and every page. The page on show wears the accent.
    Item {
        id: side
        readonly property bool compact: Config.options?.nihil?.settings?.density === "compact"
        width: Math.min(NihilStyle.s(Math.max(200, Math.min(320, Number(Config.options?.nihil?.settings?.sidebarWidth ?? 268)))), Math.round(root.width * 0.38))
        height: parent.height

        NRule {
            upright: true
            anchors.right: parent.right
            y: NihilStyle.s(28)
            height: parent.height - NihilStyle.s(56)
        }

        Row {
            x: NihilStyle.s(30)
            y: NihilStyle.s(28)
            height: NihilStyle.s(32)
            spacing: NihilStyle.s(12)
            NLogo {
                anchors.verticalCenter: parent.verticalCenter
                size: NihilStyle.s(20)
            }
            NText {
                anchors.verticalCenter: parent.verticalCenter
                text: "NiHiL"
                font.pixelSize: NihilStyle.textLarge
                font.weight: Font.DemiBold
            }
        }

        NField {
            id: search
            x: NihilStyle.s(20)
            y: NihilStyle.s(82)
            width: parent.width - NihilStyle.s(30)
            height: NihilStyle.s(40)
            radius: height / 2
            glyph: "search"
            glyphSize: NihilStyle.s(16)
            textSize: NihilStyle.textSmall
            textWeight: Font.Normal
            placeholder: Translation.tr("Search options")
            clearable: true
            onEdited: text => text.length > 0 ? typed.restart() : root.look()
            // Down leaves the search: into what it found, or to the page on show in the side.
            onStepped: by => {
                if (by < 0) return
                root.look()
                if (root.query.length > 0) body.item?.nextItemInFocusChain(true)?.forceActiveFocus()
                else root.enterPage(Math.max(0, root.pageIndex))
            }
            onEntered: { root.look(); if (root.query.length > 0) body.item?.nextItemInFocusChain(true)?.forceActiveFocus() }
        }

        NScroller {
            id: pages
            x: NihilStyle.s(20)
            y: NihilStyle.s(134)
            width: parent.width - NihilStyle.s(30)
            height: parent.height - y - NihilStyle.s(20)
            spacing: NihilStyle.s(2)

            Repeater {
                id: entries
                model: Options.pages

                delegate: Column {
                    id: entry
                    required property var modelData
                    required property int index
                    readonly property bool here: root.query.length === 0 && root.pageId === entry.modelData.id
                    readonly property alias key: pageKey
                    width: pages.innerWidth
                    spacing: NihilStyle.s(2)

                    NText {
                        visible: Boolean(entry.modelData.heading)
                        width: parent.width
                        leftPadding: NihilStyle.s(14)
                        topPadding: NihilStyle.s(side.compact ? 7 : 13)
                        bottomPadding: NihilStyle.s(side.compact ? 4 : 7)
                        text: Translation.tr(entry.modelData.heading ?? "")
                        font.pixelSize: NihilStyle.textCaption
                        font.weight: Font.DemiBold
                        color: NihilStyle.textSecondary
                    }

                    MouseArea {
                        id: pageKey
                        width: parent.width
                        height: NihilStyle.s(side.compact ? 34 : 40)
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        activeFocusOnTab: activeFocus || entry.here
                        Accessible.role: Accessible.PageTab
                        Accessible.name: Translation.tr(entry.modelData.title)
                        Accessible.selected: entry.here
                        onClicked: root.goTo(entry.modelData.id)
                        Keys.onUpPressed: entry.index > 0 ? root.enterPage(entry.index - 1) : search.resume()
                        Keys.onDownPressed: root.enterPage(entry.index + 1)
                        Keys.onReturnPressed: root.goTo(entry.modelData.id)
                        Keys.onSpacePressed: root.goTo(entry.modelData.id)

                        NWash {
                            anchors.fill: parent
                            tone: entry.here ? Qt.alpha(NihilStyle.accent, 0.2) : NihilStyle.fill
                            visible: entry.here || pageKey.containsMouse
                        }
                        NFocusRing { shown: pageKey.activeFocus; gap: 0; round: pageKey.height / 2 }
                        NIcon {
                            id: glyph
                            x: NihilStyle.s(14)
                            anchors.verticalCenter: parent.verticalCenter
                            text: entry.modelData.glyph ?? "tune"
                            size: NihilStyle.s(20)
                            color: entry.here ? NihilStyle.accent : NihilStyle.textSecondary
                        }
                        NText {
                            anchors.left: glyph.right
                            anchors.leftMargin: NihilStyle.s(12)
                            anchors.right: arrow.left
                            anchors.rightMargin: NihilStyle.s(5)
                            anchors.verticalCenter: parent.verticalCenter
                            text: Translation.tr(entry.modelData.title)
                            font.pixelSize: NihilStyle.textBody
                            font.weight: entry.here ? Font.DemiBold : Font.Medium
                            color: entry.here || pageKey.containsMouse ? NihilStyle.text : NihilStyle.textSecondary
                        }
                        NIcon {
                            id: arrow
                            anchors.right: parent.right
                            anchors.rightMargin: NihilStyle.s(10)
                            anchors.verticalCenter: parent.verticalCenter
                            text: (entry.modelData.view === "widgets" || (entry.modelData.sections?.length ?? 0) > 1) ? (entry.here ? "expand_more" : "chevron_right") : ""
                            size: NihilStyle.s(15)
                            color: NihilStyle.textTertiary
                        }
                    }
                    Repeater {
                        model: entry.here && root.navigationSections.length > 1 ? root.navigationSections : []
                        delegate: MouseArea {
                            id: child
                            required property var modelData
                            required property int index
                            readonly property bool selected: root.subsection === child.index
                            readonly property bool available: (root.subsectionRows[child.index]?.length ?? 0) > 0
                            width: entry.width
                            height: NihilStyle.s(side.compact ? 28 : 32)
                            visible: available
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            activeFocusOnTab: visible
                            Accessible.role: Accessible.PageTab
                            Accessible.name: Translation.tr(child.modelData.title)
                            Accessible.selected: selected
                            function choose(): void {
                                root.subsection = child.index
                                body.item?.toTop?.()
                                pages.keep(child)
                            }
                            onClicked: choose()
                            Keys.onReturnPressed: choose()
                            Keys.onSpacePressed: choose()
                            NWash {
                                x: NihilStyle.s(28)
                                width: parent.width - x
                                height: parent.height
                                tone: child.selected ? Qt.alpha(NihilStyle.accent, 0.14) : NihilStyle.fill
                                visible: child.selected || child.containsMouse
                            }
                            NFocusRing { anchors.leftMargin: NihilStyle.s(28); shown: child.activeFocus; gap: 0; round: child.height / 2 }
                            NText {
                                anchors.left: parent.left
                                anchors.leftMargin: NihilStyle.s(46)
                                anchors.right: parent.right
                                anchors.rightMargin: NihilStyle.s(12)
                                anchors.verticalCenter: parent.verticalCenter
                                text: Translation.tr(child.modelData.title)
                                font.pixelSize: NihilStyle.textSmall
                                font.weight: child.selected ? Font.DemiBold : Font.Normal
                                color: child.selected ? NihilStyle.accent : child.containsMouse ? NihilStyle.text : NihilStyle.textSecondary
                            }
                        }
                    }
                }
            }
        }
    }

    Item {
        id: stage
        anchors.left: side.right
        anchors.leftMargin: NihilStyle.s(root.width < NihilStyle.s(850) ? 16 : 28)
        anchors.right: parent.right
        anchors.rightMargin: NihilStyle.s(root.width < NihilStyle.s(850) ? 16 : 28)
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        // The page's head; a search shows what it found in its place. Home leads with its own.
        PageBanner {
            id: banner
            y: NihilStyle.s(20)
            width: parent.width
            height: NihilStyle.s(root.query.length === 0 && root.pageId === "appearance" ? (root.height < NihilStyle.s(650) ? 212 : 236) : root.height < NihilStyle.s(650) ? 150 : 184)
            host: root
            visible: root.query.length > 0 || root.page.view !== "home"
            reserve: controls.width
            glyph: root.query.length > 0 ? "search" : root.page.glyph ?? "tune"
            title: root.query.length > 0 ? Translation.tr("Results") : Translation.tr(root.page.title)
            summary: root.query.length === 0 ? Translation.tr(root.page.summary ?? "")
                : root.found.length === 1 ? Translation.tr("1 option matches") : Translation.tr("%1 options match").arg(root.found.length)
            pageId: root.query.length > 0 ? "search" : root.pageId
            facts: root.query.length > 0 ? [] : root.bannerValues
            version: root.page.view === "about" ? (body.item?.version ?? "") : ""
        }

        // How Settings is held: over the desktop or in its own window, and closed from here in either.
        // A plate of their own keeps them readable over the banner and over Home's wallpaper.
        Rectangle {
            anchors.fill: controls
            anchors.margins: -NihilStyle.s(4)
            radius: height / 2
            color: Qt.alpha(NihilStyle.surface, 0.82)
            z: 1
        }
        Row {
            id: controls
            anchors.right: parent.right
            anchors.rightMargin: NihilStyle.s(18)
            y: NihilStyle.s(28)
            spacing: NihilStyle.s(2)
            z: 1

            NButton {
                icon: root.windowed ? "layers" : "open"
                tone: "transparent"
                Accessible.name: root.windowed ? Translation.tr("Open over the desktop") : Translation.tr("Open as a window")
                onClicked: root.windowed ? root.overlayRequested(root.pageIndex) : root.windowRequested(root.pageId)
            }
            NButton {
                visible: root.windowed
                icon: root.maximized ? "restore" : "maximize"
                tone: "transparent"
                Accessible.name: root.maximized ? Translation.tr("Restore") : Translation.tr("Maximize")
                onClicked: root.toggleMaximized()
            }
            NButton {
                icon: "close"
                tone: "transparent"
                Accessible.name: Translation.tr("Close")
                onClicked: root.closeRequested()
            }
        }

        Loader {
            id: body
            anchors.fill: parent
            anchors.topMargin: banner.visible ? banner.y + banner.height + NihilStyle.s(22) : NihilStyle.s(20)
            active: root.query.length === 0 || root.found.length > 0
            sourceComponent: root.query.length > 0 ? foundPage
                : root.page.view === "home" ? homePage
                : root.page.view === "profiles" ? profilesPage
                : root.page.view === "about" ? aboutPage
                : root.page.view === "widgets" ? widgetsPage
                : root.page.view === "commands" ? commandsPage
                : root.page.view === "hub" ? hubPage : optionsPage
        }

        NEmpty {
            anchors.centerIn: parent
            visible: root.query.length > 0 && root.found.length === 0
            icon: "search_off"
            title: Translation.tr("No option by that name")
            note: Translation.tr("Try another word")
        }
    }

    Component {
        id: widgetsPage
        WidgetsView { host: root; selectedSection: root.subsection }
    }
    Component {
        id: commandsPage
        CommandsView {}
    }
    Component {
        id: hubPage
        HubView { host: root }
    }
    Component {
        id: optionsPage
        OptionsPage {
            sections: root.page.sections
            host: root
            leadsWithLight: root.page.id === "appearance"
            selectedSection: root.subsection
        }
    }
    Component {
        id: foundPage
        OptionsPage {
            id: results
            sections: root.foundSections
            host: root
            Timer { running: results.nearEnd && root.foundRoom < root.found.length; interval: 16; repeat: true; onTriggered: root.foundRoom += root.foundStep }
        }
    }
    Component {
        id: homePage
        HomeView {
            host: root
        }
    }
    Component {
        id: profilesPage
        ProfilesView {}
    }
    Component {
        id: aboutPage
        AboutView {
            host: root
        }
    }

    ChoiceMenu {
        id: menu
        anchors.fill: parent
        onPicked: value => menu.row?.write(value)
    }
}
