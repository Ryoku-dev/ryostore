pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.ansi.modules
import inir.modules.ansi.state
import inir.modules.ansi.style

// One key, then another: every module, look and deed of the shell under a letter, along the foot of the screen. Tab goes
// from one set to the next.
FocusScope {
    id: root
    property bool open: false
    property string page: "open"
    readonly property alias region: reveal.region
    readonly property bool blurs: reveal.blurs
    readonly property var pages: [{ value: "open", label: Translation.tr("Open") }, { value: "do", label: Translation.tr("Do") }, { value: "look", label: Translation.tr("Looks") }]
    signal finished()

    // The first free letter of its own name, then the same in capitals.
    function lettered(items: var): var {
        const taken = {}
        return items.map(item => {
            const word = String(item.id).toLowerCase().replace(/^cmd:/, "").replace(/[^a-z]/g, "")
            const wished = word.split("").concat(word.toUpperCase().split(""), "abcdefghijklmnopqrstuvwxyz0123456789".split(""))
            const key = wished.find(letter => !taken[letter]) ?? ""
            taken[key] = true
            return Object.assign({ key }, item)
        })
    }
    readonly property var deeds: ["lock-screen", "screenshot", "screen-record", "color-picker", "random-wallpaper", "dark-mode", "light-mode", "toggle-dnd", "toggle-nightlight", "toggle-gamemode", "toggle-mic-mute",
        "media-play-pause", "media-next", "media-previous", "music-recognition", "toggle-wifi", "toggle-bluetooth", "toggle-osk", "open-cheatsheet", "update-system"]
    readonly property var items: root.lettered(root.page === "look" ? AnsiState.presets.map(look => ({ id: look.id, label: Translation.tr(look.label), on: AnsiState.preset === look.id, run: () => AnsiState.wearPreset(look.id) }))
        : root.page === "do" ? [{ id: "settings", label: Translation.tr("Settings"), run: () => GlobalStates.openSettings() }, { id: "arrange", label: Translation.tr("Arrange the board"), run: () => AnsiState.arrange() }]
            .concat(root.deeds.map(id => GlobalActions.allActions.find(action => action.id === id)).filter(action => action).map(action => ({ id: action.id.replace(/^(toggle|open|media)-/, ""), label: action.name, run: () => GlobalActions.runById(action.id, "") })))
        : [{ id: "board", of: "Desktop", label: Translation.tr("Board"), run: () => AnsiState.open("board") }, { id: "launcher", of: "Desktop", label: Translation.tr("Launcher"), run: () => AnsiState.open("launcher") }, { id: "power", of: "Desktop", label: Translation.tr("Session"), run: () => AnsiState.open("power") }]
            .concat(ModuleList.all.map(item => ({ id: item.id, of: item.of ?? "Tools", label: ModuleList.title(item.id), run: () => AnsiState.open(item.id) }))))
    // As wide as the longest of them asks, within reason.
    readonly property int cellCols: Math.max(17, Math.min(34, root.items.reduce((most, item) => Math.max(most, String(item.label).length), 0) + 5))
    // What opens stands in lines by what it is of, each with its word before it; the other sets run on.
    readonly property var kinds: root.page === "open" ? ["Desktop", "Time", "Media", "System", "Tools"].map(id => ({ id, label: Translation.tr(id) })) : [{ id: "", label: "" }]
    readonly property int headCols: root.page === "open" ? Math.min(20, root.kinds.reduce((most, kind) => Math.max(most, kind.label.length), 0) + 3) : 0
    readonly property var sorted: root.kinds.map(kind => ({ kind, items: root.items.filter(item => (item.of ?? "") === kind.id) }))
    // As many columns as fit, each as wide as the longest thing in it.
    readonly property var wide: {
        const room = Tui.cols(root.width) - 4 - root.headCols
        for (let many = 12; many > 1; many--) {
            const cols = Array(many).fill(0)
            for (const set of root.sorted) set.items.forEach((item, at) => cols[at % many] = Math.max(cols[at % many], Math.min(root.cellCols, String(item.label).length + 5)))
            if (cols.reduce((sum, one) => sum + one, 0) <= room) return cols
        }
        return [room]
    }
    readonly property var lines: {
        const out = []
        for (const set of root.sorted)
            for (let i = 0; i < set.items.length; i += root.wide.length) out.push({ head: i === 0 ? set.kind.label : "", items: set.items.slice(i, i + root.wide.length) })
        return out
    }
    readonly property int down: root.lines.length

    function use(item: var): void {
        if (!item) return
        // A look is worn and the strip stays: the next one is a key away.
        if (root.page !== "look") root.finished()
        item.run()
    }
    function turn(by: int): void { const at = root.pages.findIndex(page => page.value === root.page); root.page = root.pages[(at + by + root.pages.length) % root.pages.length].value }
    Keys.onPressed: event => {
        event.accepted = true
        if (event.key === Qt.Key_Escape) root.finished()
        else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Right) root.turn(1)
        else if (event.key === Qt.Key_Backtab || event.key === Qt.Key_Left) root.turn(-1)
        else if (event.text.length > 0) root.use(root.items.find(item => item.key === event.text))
    }
    TReveal {
        id: reveal
        open: root.open
        upward: true
        width: root.width
        height: (root.down + 2) * Tui.ch
        y: root.height - height
        Behavior on height { enabled: reveal.shown && Tui.motion > 0; NumberAnimation { duration: Tui.ms(120); easing.type: Easing.OutCubic } }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        TFrame {
            id: frame
            anchors.fill: parent
            ground: true
            focused: true
            title: root.pages.find(page => page.value === root.page)?.label ?? ""
            footerRight: Tui.say(root.pages.map(page => page.value === root.page ? "[" + page.label + "]" : page.label).join("  ") + "  tab")
            Repeater {
                model: root.lines
                Row {
                    id: line
                    required property var modelData
                    required property int index
                    y: line.index * Tui.ch
                    height: Tui.ch
                    TText { visible: root.headCols > 0; width: root.headCols * Tui.cw; label: true; say: line.modelData.head; color: Tui.dim }
                    Repeater {
                        model: line.modelData.items
                        THand {
                            id: cell
                            required property var modelData
                            required property int index
                            width: root.wide[cell.index] * Tui.cw
                            height: Tui.ch
                            Accessible.role: Accessible.Button
                            Accessible.name: cell.modelData.label
                            onClicked: root.use(cell.modelData)
                            Rectangle { width: parent.width - Tui.cw; height: parent.height; color: cell.over ? Tui.hover : "transparent" }
                            TText { x: Tui.cw; elide: Text.ElideNone; say: cell.modelData.key; color: Tui.accent; font.bold: true }
                            TText { x: Tui.cw * 3; width: parent.width - x - Tui.cw; label: true; say: cell.modelData.label; color: cell.modelData.on ? Tui.accent : cell.over ? Tui.fg : Tui.soft; font.bold: cell.modelData.on ?? false }
                        }
                    }
                }
            }
        }
    }
}
