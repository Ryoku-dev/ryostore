pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.ansi.style
import inir.modules.ansi.modules
import inir.services
import "../../common/functions/Find.js" as Find

// What a pane can wear: every module by its kind, or the ones that answer to what is written.
FocusScope {
    id: root
    property string current: ""
    property var offered: ModuleList.all
    readonly property string hovered: root.rows[list.currentIndex]?.id ?? ""
    signal picked(string module)
    signal finished()

    readonly property var entries: root.offered.map(item => ({ id: item.id, find: Find.entry(ModuleList.title(item.id) + " " + item.title, item.id, item.of ? Translation.tr(item.of) + " " + item.of : "", "") }))
    readonly property var rows: {
        if (search.text.trim().length > 0) return Find.among(root.entries, search.text).map(entry => ({ id: entry.id }))
        const kinds = root.offered.reduce((all, item) => all.includes(item.of ?? "") ? all : all.concat([item.of ?? ""]), [])
        // Those of this place first.
        return kinds.filter(kind => kind.length === 0).concat(kinds.filter(kind => kind.length > 0)).reduce((all, kind) => all.concat(kind.length > 0 ? [{ head: kind }] : [], root.offered.filter(item => (item.of ?? "") === kind).map(item => ({ id: item.id }))), [])
    }
    function stand(): void { list.currentIndex = Math.max(0, root.rows.findIndex(row => row.id === root.current)); list.centre(list.currentIndex) }

    focus: true
    Component.onCompleted: { root.stand(); search.take() }
    Keys.onEscapePressed: root.finished()
    Keys.onPressed: event => { if ([Qt.Key_PageDown, Qt.Key_PageUp].includes(event.key)) event.accepted = list.key(event) }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onWheel: wheel => wheel.accepted = true }
    TFrame {
        anchors.fill: parent
        ground: true
        groundColor: Tui.bg
        focused: true
        padX: 0
        title: Translation.tr("Module")
        TField {
            id: search
            x: Tui.cw
            width: parent.width - Tui.cw * 2
            focus: true
            prompt: "/ "
            placeholder: Translation.tr("Search")
            onEdited: search.text.trim().length > 0 ? list.begin() : root.stand()
            onStepped: by => list.step(by)
            onEntered: if (root.hovered.length > 0) root.picked(root.hovered)
        }
        TList {
            id: list
            y: Tui.ch
            width: parent.width
            height: parent.height - y
            total: root.rows.length
            passes: index => root.rows[index]?.head !== undefined
            onUsed: index => root.picked(root.rows[index].id)
            delegate: TRow {
                readonly property var row: root.rows[index] ?? ({})
                enabled: row.head === undefined
                words: row.head !== undefined ? Translation.tr(row.head) : ModuleList.title(row.id ?? "")
                label: row.head !== undefined || !(ModuleList.find(row.id ?? "")?.own ?? false)
                tone: row.head !== undefined ? Tui.accent : Tui.fg
                strong: row.head !== undefined
                indent: row.head !== undefined ? 0 : 1
                end: row.id === root.current ? "*" : ""
            }
        }
        TText { visible: root.rows.length === 0; anchors.centerIn: parent; label: true; say: Translation.tr("Nothing found"); color: Tui.soft }
    }
}
