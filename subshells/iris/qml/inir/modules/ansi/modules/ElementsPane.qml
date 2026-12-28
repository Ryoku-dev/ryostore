pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.shared.cheatsheet as Sheet
import inir.modules.ansi.style
import inir.modules.ansi.state

// The periodic table, a cell for each element: a letter goes to it, and what it is stands below.
Pane {
    id: root
    // The two long series hang under the table.
    readonly property var all: {
        const out = []
        Sheet.PeriodicTable.elements.forEach((line, row) => line.forEach((item, col) => { if (item.type !== "empty") out.push(Object.assign({ row, col }, item)) }))
        Sheet.PeriodicTable.series.forEach((line, row) => line.forEach((item, col) => { if (item.type !== "empty") out.push(Object.assign({ row: row + 7, col, apart: true }, item)) }))
        return out
    }
    readonly property var kinds: ({ metal: { ink: Tui.blue, label: Translation.tr("Metal") }, nonmetal: { ink: Tui.green, label: Translation.tr("Nonmetal") }, noblegas: { ink: Tui.magenta, label: Translation.tr("Noble Gas") },
        lanthanum: { ink: Tui.yellow, label: Translation.tr("Lanthanide") }, actinium: { ink: Tui.red, label: Translation.tr("Actinide") } })
    readonly property bool tall: root.rows >= 21
    readonly property int cellW: Math.max(2, Math.min(root.tall ? 7 : 5, Math.floor(root.cols / 18)))
    readonly property int cellH: root.tall ? 2 : 1
    readonly property int over: Math.floor((root.cols - root.cellW * 18) / 2)
    readonly property int down: root.cellH * 9 + (root.rows >= root.cellH * 9 + 3 ? 1 : 0)
    property int at: 0
    readonly property var here: root.all[root.at] ?? null
    // Letters written one after another go on with the same word.
    property string words: ""
    Timer { id: pause; interval: 900; onTriggered: root.words = "" }
    status: root.words.length > 0 ? root.words : root.here?.symbol ?? ""
    rawStatus: true
    hints: "a-z " + Translation.tr("Search") + "  ⏎ " + Translation.tr("Copy")
    function spot(word: string): int {
        const by = [item => item.symbol.toLowerCase() === word, item => item.name.toLowerCase().startsWith(word), item => String(item.number) === word]
        for (const test of by) { const found = root.all.findIndex(test); if (found >= 0) return found }
        return -1
    }
    function step(across: int, down: int): void {
        let near = -1, best = 999
        root.all.forEach((item, index) => {
            const dx = item.col - root.here.col, dy = item.row - root.here.row
            if (across !== 0 ? dy !== 0 || dx * across <= 0 : dy * down <= 0) return
            const far = across !== 0 ? Math.abs(dx) : Math.abs(dy) * 20 + Math.abs(dx)
            if (far < best) { best = far; near = index }
        })
        if (near >= 0) root.at = near
    }
    function key(event: var): bool {
        switch (event.key) {
        case Qt.Key_Left: root.step(-1, 0); return true
        case Qt.Key_Right: root.step(1, 0); return true
        case Qt.Key_Up: root.step(0, -1); return true
        case Qt.Key_Down: root.step(0, 1); return true
        case Qt.Key_Return: case Qt.Key_Enter: root.copy(); return true
        }
        if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier) || !/^[a-z0-9]$/i.test(event.text)) return false
        const more = root.words + event.text.toLowerCase()
        const found = root.spot(more)
        root.words = found >= 0 ? more : event.text.toLowerCase()
        const to = found >= 0 ? found : root.spot(root.words)
        if (to >= 0) root.at = to
        pause.restart()
        return true
    }
    function copy(): void { Quickshell.clipboardText = root.here.symbol; AnsiState.told(Translation.tr("Copied"), root.here.symbol + "  " + root.here.name) }

    Repeater {
        model: root.all
        THand {
            id: cell
            required property var modelData
            required property int index
            readonly property bool on: root.at === cell.index && !root.desk
            readonly property color ink: root.kinds[cell.modelData.type]?.ink ?? Tui.fg
            enabled: !root.desk
            x: (root.over + cell.modelData.col * root.cellW) * Tui.cw
            y: (cell.modelData.row * root.cellH + (cell.modelData.apart && root.down > root.cellH * 9 ? 1 : 0)) * Tui.ch
            width: root.cellW * Tui.cw
            height: root.cellH * Tui.ch
            Accessible.role: Accessible.Button
            Accessible.name: cell.modelData.name
            onMoved: root.at = cell.index
            onClicked: { root.at = cell.index; root.copy() }
            Rectangle { width: parent.width - (root.cellW > 2 ? 1 : 0); height: parent.height - 1; color: cell.on ? cell.ink : ColorUtils.mix(cell.ink, Tui.bg, 0.14) }
            TText { visible: root.tall && root.cellW >= 3; x: root.cellW >= 5 ? Tui.cw : 0; elide: Text.ElideNone; say: String(cell.modelData.number); color: cell.on ? Tui.inkOn(cell.ink) : Tui.dim }
            TText { x: root.cellW >= 3 ? Tui.cw * (root.cellW >= 5 && root.tall ? 1 : root.cellW >= 4 ? 1 : 0) : 0; y: root.tall ? Tui.ch : 0; elide: Text.ElideNone; say: cell.modelData.symbol; color: cell.on ? Tui.inkOn(cell.ink) : cell.ink; font.bold: true }
        }
    }
    // The chosen one in the empty middle of the table, as large as it goes.
    Item {
        visible: root.tall && root.cellW >= 4 && root.here !== null
        x: (root.over + root.cellW * 3) * Tui.cw
        width: root.cellW * 9 * Tui.cw
        TText { width: parent.width; say: root.here?.name ?? ""; color: root.kinds[root.here?.type]?.ink ?? Tui.fg; font.bold: true }
        TText { y: Tui.ch; width: parent.width; label: true; say: root.kinds[root.here?.type]?.label ?? ""; color: Tui.soft }
        TText { y: Tui.ch * 2; width: parent.width; say: root.here ? root.here.number + "  " + root.here.weight + " u" : ""; color: Tui.soft }
    }
    TText {
        visible: !(root.tall && root.cellW >= 4) && root.rows > root.down + 1
        y: (root.down + 1) * Tui.ch
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        say: root.here ? root.here.number + "  " + root.here.name + "  " + root.here.weight + " u  " + Tui.say(root.kinds[root.here.type]?.label ?? "") : ""
        color: Tui.soft
    }
    // What the colours say.
    Row {
        visible: root.rows > root.down + 1 && root.tall && root.cellW >= 4
        anchors.horizontalCenter: parent.horizontalCenter
        y: (root.down + 1) * Tui.ch
        spacing: Tui.cw * 2
        Repeater {
            model: Object.keys(root.kinds)
            TText { required property string modelData; elide: Text.ElideNone; label: true; say: "■ " + root.kinds[modelData].label; color: root.kinds[modelData].ink }
        }
    }
}
