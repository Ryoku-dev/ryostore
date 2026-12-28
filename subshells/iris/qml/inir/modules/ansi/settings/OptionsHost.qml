pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.functions
import inir.modules.shared.background.widgets
import inir.modules.ansi
import inir.modules.ansi.style
import "Options.js" as Options
import "../state/Presets.js" as Presets
import "../../../services/ryoku/HiddenSettings.js" as Hidden
import inir.host

// What the rows of options stand on, wherever they are shown (Settings, and the desk where the desktop is arranged):
// their values, which of them mean something now, what an action does, and the list a choice opens over them.
FocusScope {
    id: root

    signal closeAsked()             // an action that needs the surface out of the way
    signal menuClosed()
    signal pageAsked(string page, string section)
    property bool paged: false      // there are pages to go to
    readonly property bool menuOpen: menu.active

    AnsiConfigSchema { id: factoryValues }  // how ANSi came; never written to
    function plain(value: var): var { return value !== null && typeof value === "object" && value.length !== undefined ? Array.from(value) : value }
    function from(node: var, key: string): var { return root.plain(key.split(".").reduce((at, part) => at?.[part], node)) }
    function read(key: string): var { Config.revision; return root.from(Config.options?.ansi, key) }
    function factory(key: string): var { return root.from(factoryValues, key) }
    function write(key: string, value: var): void { root.writeAll({ [key]: value }) }
    function writeAll(values: var): void {
        const updates = {}
        for (const key of Object.keys(values)) {
            updates["ansi." + key] = values[key]
            if (Presets.keys.includes(key)) updates["ansi.preset"] = ""
        }
        Config.setNestedValues(updates)
    }
    // ANSi's own options; the shell's and the compositor's stay as they are, and so do the looks kept and the board.
    function restoreAll(): void {
        const updates = { "ansi.preset": root.factory("preset") }
        for (const row of Options.allRows()) if (row.key && !row.base) updates["ansi." + row.key] = root.factory(row.key)
        for (const edge of ["top", "bottom"]) for (const key of ["enable", "start", "center", "end"]) updates["ansi.bar." + edge + "." + key] = root.factory("bar." + edge + "." + key)
        Config.setNestedValues(updates)
    }
    // The rows that differ from how ANSi came, by page.
    function changed(): var {
        const seen = []
        const groups = []
        for (const row of Options.allRows()) {
            if (!row.key || row.base || row.type === "screens" || seen.includes(row.key)) continue
            seen.push(row.key)
            if (JSON.stringify(root.read(row.key)) === JSON.stringify(root.factory(row.key))) continue
            let group = groups.find(item => item.key === row.page)
            if (!group) { group = { key: row.page, title: Translation.tr(row.page), raw: true, rows: [] }; groups.push(group) }
            group.rows.push(row)
        }
        return groups
    }
    // Every font whose letters are one width, as fontconfig knows them.
    property var fonts: []
    Process {
        running: true
        command: ["fc-list", ":spacing=100", "family"]
        stdout: StdioCollector { onStreamFinished: root.fonts = Array.from(new Set(text.split("\n").map(line => line.split(",")[0].trim()).filter(name => name.length > 0))).sort((a, b) => a.localeCompare(b)) }
    }

    // ── Rows ────────────────────────────────────────────────────────────
    LiveRows { id: live; host: root }
    // Conditions joined by " & ": a path on ("path"), off ("!path"), at a value ("path=value") or away from one
    // ("path!=value"), more than one screen ("#screens") or Niri ("#niri").
    function holds(when: string): bool {
        if (when.length === 0) return true
        if (when === "#screens") return Quickshell.screens.length > 1
        if (when === "#niri") return CompositorService.isNiri
        if (when === "#switcher") return !CompositorService.niriNative || NiriKeybinds.altTabSource !== "niri"
        const away = when.indexOf("!=")
        if (away > 0) return String(Config.getNestedValue(when.slice(0, away), "")) !== when.slice(away + 2)
        if (when.startsWith("!")) return Config.getNestedValue(when.slice(1), false) !== true
        const at = when.indexOf("=")
        if (at > 0) return String(Config.getNestedValue(when.slice(0, at), "")) === when.slice(at + 1)
        return Config.getNestedValue(when, false) === true
    }
    function shown(row: var): bool {
        const spec = row.widgetSpec
        if (spec) return (!spec.visibleWhen || root.holds(spec.visibleWhen)) && (!spec.showIf || spec.showIf())
        if (!root.paged && String(row.act ?? "").startsWith("dress:")) return false
        return String(row.when ?? "").split(" & ").every(condition => root.holds(condition))
    }
    readonly property var soundEventRows: Audio.eventRows.map(event => ({ type: "choice", base: true, key: "sounds.events." + event.key, label: event.label,
        fallback: "", note: "", options: [], source: "soundEvents", soundEvent: event.key }))
    function sectionRows(section: var): var {
        if (section.raw || section.set) return section.rows
        Config.revision
        CompositorConfig.revision
        let rows = []
        if (section.screenPicker && CompositorConfig.has("display", "scale"))
            rows.push({ type: "compositor", spec: { comp: "display", key: "scale", kind: "choice", label: Translation.tr("Scale"), fallback: 1 } })
        if (section.group) rows = rows.concat(CompositorSettingRows.of(section.group).map(spec => ({ type: "compositor", spec: spec, draw: spec.comp === "layout" && spec.key === "mode" ? "tiling" : "" })))
        if (section.live) rows = rows.concat(live.of(section.live))
        return rows.concat(section.soundEvents ? root.soundEventRows : section.rows).filter(row => root.shown(row))
    }
    // What one widget offers: on one screen while it is arranged there, everywhere from Settings.
    function widgetSections(key: string, output: string): var {
        Config.revision
        const rows = root.widgetRows.filter(row => row.widgetSpec.widget === key && (output.length > 0 ? !row.widgetSpec.widgetEnable && (row.widgetSpec.showIf?.(output) ?? true) : root.shown(row)))
            .map(row => Object.assign({ output: output }, row))
        return [["Widget", "widget"], ["Look", "look"], ["Arrange", "arrange"]].map(([title, page]) => ({
            title: title, set: true, rows: rows.filter(row => row.widgetSpec.widgetEnable ? page === "widget" : row.widgetSpec.page === page) })).filter(section => section.rows.length > 0)
    }
    readonly property var widgetRows: {
        const offered = DesktopWidgetRegistry.entriesFor(Plugins.active).map(entry => entry.key)
        const custom = CustomWidgets.widgets.map(entry => ({ widget: "custom." + entry.id, widgetEnable: true, label: "On the desktop", kind: "switch", group: entry.name, fallback: false }))
        return DesktopWidgetOptions.rows.concat(custom, DesktopWidgetOptions.customRows)
            .filter(spec => !spec.widget || offered.includes(spec.widget) || spec.widget.startsWith("custom."))
            .filter(spec => ["switch", "choice", "range", "text", "action", "pieces"].includes(spec.kind))
            .map(spec => ({ widgetSpec: spec, type: spec.kind, label: spec.label, note: spec.description ?? "", page: "Widgets", key: spec.path ?? "", options: spec.choices ?? [],
                section: spec.group ?? DesktopWidgetRegistry.customEntry(spec.widget ?? "")?.name ?? spec.widget ?? "" }))
    }

    function act(name: string): void {
        const inir = Host.shellPath("scripts/inir")
        if (name === "wallpapers") Quickshell.execDetached([inir, "wallpaperSelector", "open"])
        else if (name === "nextWallpaper") Quickshell.execDetached([inir, "wallpaperSelector", "next"])
        else if (name === "version") { root.closeAsked(); ShellExec.ipc("shellUpdate", "open") }
        else if (name === "previewRest") ShellExec.ipc("rest", "show")
        else if (name === "editLogin") MaterialThemeLoader.editLogin()
        else if (name === "previewSoundPack") Audio.previewEvent("notification", Audio.soundPack)
        else if (name === "resetBoard") Config.setNestedValues({ "ansi.board.pages": [], "ansi.board.page": 0 })
        else if (name === "resetHome") { const came = {}; for (const key of ["head", "face", "big", "words", "line", "lineOwn", "wallpaper", "families", "options", "tree"]) came["home." + key] = root.factory("home." + key); root.writeAll(came) }
        else if (name === "resetTones") { const none = {}; for (const tone of Presets.tones) none["look.tones." + tone] = ""; root.writeAll(none) }
        else if (name.startsWith("dress:")) root.pageAsked("dress", name.slice(6))
        else if (name.startsWith("ryoku:")) { root.closeAsked(); Quickshell.execDetached(Hidden.command(name.slice(6))) }
        else if (name === "arrangeBoard") { root.closeAsked(); ShellExec.ipc("ansi", "arrange") }
        else if (name === "editWidgets") { root.closeAsked(); Quickshell.execDetached([inir, "background", "setEditMode", "true"]) }
    }

    // ── A list of choices over the page ─────────────────────────────────
    property var menuRows: []
    property string menuTitle: ""
    property int menuAt: 0
    property point menuFrom: Qt.point(0, 0)
    function openMenu(title: string, rows: var, anchor: Item, at: int): void {
        const p = anchor.mapToItem(root, 0, Tui.ch)
        root.menuTitle = title
        root.menuRows = rows
        root.menuAt = at
        root.menuFrom = Qt.point(p.x, p.y)
        menu.active = true
    }
    function closeMenu(): void { menu.active = false; root.menuClosed() }

    MouseArea { anchors.fill: parent; enabled: menu.active; visible: enabled; acceptedButtons: Qt.AllButtons; onPressed: root.closeMenu(); onWheel: wheel => wheel.accepted = true }
    Loader {
        id: menu
        active: false
        focus: active
        sourceComponent: TMenu {
            title: root.menuTitle
            entries: root.menuRows
            maxRows: Math.max(6, Math.min(20, Tui.rows(root.height) - 8))
            x: Math.round(Math.max(Tui.cw, Math.min(root.width - width - Tui.cw * 2, root.menuFrom.x)))
            y: Math.round(root.menuFrom.y + implicitHeight > root.height - Tui.ch ? Math.max(Tui.ch, root.menuFrom.y - Tui.ch - implicitHeight) : root.menuFrom.y)
            width: implicitWidth
            height: implicitHeight
            onFinished: root.closeMenu()
            Component.onCompleted: { point(root.menuAt); forceActiveFocus() }
        }
    }
}
