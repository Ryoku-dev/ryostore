pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.shared.background.edit
import inir.modules.shared.background.widgets
import inir.modules.ansi.modules
import inir.modules.ansi.state
import inir.modules.ansi.style

// What this desktop is made of, each line a way to its page.
Pane {
    id: root

    readonly property var host: root.within?.host ?? null
    help: root.lines[list.currentIndex]?.note ?? ""

    function some(names: var): string { return names.length > 3 ? names.slice(0, 3).join(", ") + " +" + (names.length - 3) : names.join(", ") }
    readonly property var held: {
        Config.revision
        return DesktopWidgetRegistry.entriesFor(Plugins.active).filter(entry => DesktopWidgetOptions.on(entry.key)).map(entry => Tui.say(Translation.tr(entry.name)))
            .concat(CustomWidgets.widgets.filter(entry => DesktopWidgetOptions.on("custom." + entry.id)).map(entry => entry.name))
    }
    readonly property var lines: {
        const look = AnsiState.presets.find(item => item.id === AnsiState.preset)
        const edges = [["top", "Top"], ["bottom", "Bottom"]].filter(([edge]) => root.read("bar." + edge + ".enable")).map(([, label]) => Tui.say(Translation.tr(label)))
        return [
            { name: Translation.tr("Look"), what: look ? Tui.say(Translation.tr(look.label)) : Tui.say(Translation.tr("Your own")), page: "looks", inks: true, note: Translation.tr("A whole look at once, yours included") },
            { name: Translation.tr("Font"), what: Tui.fontFamily.replace(/ Nerd Font.*$/, "") + " " + Tui.fontSize, page: "appearance", note: Translation.tr("Colours, lines, letters and how things are drawn") },
            { name: Translation.tr("Wallpaper"), what: FileUtils.fileNameForPath(String(Wallpapers.effectiveWallpaperPath)), page: "wallpaper", note: Translation.tr("The picture, how it changes and which apps take its colours") },
            { name: Translation.tr("Status lines"), what: edges.join(", ") || Tui.say(Translation.tr("None")), page: "bar", note: Translation.tr("What each line holds, and how it is written") },
            { name: Translation.tr("Dock"), what: Tui.say(Translation.tr(root.read("dock.enable") ? ({ left: "Left", right: "Right" })[root.read("dock.edge")] ?? "Bottom" : "Off")), page: "dock", note: Translation.tr("The apps you keep and the ones that are open") },
            { name: Translation.tr("Board"), what: root.some(AnsiState.pages.map(page => page.name)), page: "board", note: Translation.tr("The tiled desk of modules, and your own commands") },
            { name: Translation.tr("Widgets"), what: root.some(root.held) || Tui.say(Translation.tr("None")), page: "widgets", note: Translation.tr("What lives on the desktop") },
            { name: Translation.tr("What you changed"), what: String(root.changed), page: "about", note: Translation.tr("The family, and what you changed") },
            { name: Translation.tr("Arrange the desktop"), what: "", act: "editWidgets", note: Translation.tr("Carry them, size them, dress them, all on the desktop itself") }
        ]
    }
    function read(key: string): var { return root.host?.read(key) }
    readonly property int changed: root.host ? root.host.changed().reduce((sum, group) => sum + group.rows.length, 0) : 0
    function go(at: int): void { const line = root.lines[at]; if (line.act) root.host.act(line.act); else root.within.pageAsked(line.page) }
    readonly property int nameCols: root.lines.reduce((most, line) => Math.max(most, line.name.length), 0)
    function key(event: var): bool {
        if (event.key !== Qt.Key_Right && event.key !== Qt.Key_L) return list.key(event)
        root.go(list.currentIndex)
        return true
    }

    TList {
        id: list
        // Out to the line of the pane, where the row in hand is held.
        x: -Tui.cw
        width: root.width + Tui.cw * 2
        height: root.height
        active: root.active
        total: root.lines.length
        onUsed: index => root.go(index)
        Accessible.role: Accessible.List
        Accessible.name: Translation.tr("Your desktop")
        delegate: TRow {
            id: row
            readonly property var line: root.lines[row.index] ?? ({ name: "", what: "" })
            readonly property bool inked: row.line.inks === true && root.cols >= 54
            words: row.line.name
            label: true
            tone: Tui.soft
            end: ">"
            Accessible.name: [row.line.name, row.line.what].filter(Boolean).join(", ")
            // The sixteen inks it is all written with.
            Row {
                visible: row.inked
                y: Math.round(Tui.ch * 0.25)
                Repeater { model: row.inked ? 16 : 0; Rectangle { required property int index; width: Tui.cw; height: Math.round(Tui.ch / 2); color: Tui.sixteen[index] } }
            }
            TText {
                parent: row
                x: Tui.cw * (root.nameCols + 4)
                width: Math.max(0, parent.width - x - Tui.cw * (row.inked ? 21 : 4))
                say: row.line.what
            }
        }
    }
}
