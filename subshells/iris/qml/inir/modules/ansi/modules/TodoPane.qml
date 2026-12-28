pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

Pane {
    id: root
    readonly property var lines: Array.from(Todo.list ?? []).map((task, at) => ({ task, at })).filter(line => !line.task.done || Boolean(root.pick("showCompleted", true))).sort((a, b) => (a.task.done ? 1 : 0) - (b.task.done ? 1 : 0))
    readonly property int undone: root.lines.filter(line => !line.task.done).length
    readonly property var here: root.lines[list.currentIndex] ?? null
    status: root.lines.length > 0 ? (root.lines.length - root.undone) + "/" + root.lines.length : ""
    wants: (root.lines.length > 0 ? Math.max(3, root.lines.length) : 9) + 2
    hints: "a " + Translation.tr("Add") + "  ␣ " + Translation.tr("Done") + "  x " + Translation.tr("Delete") + "  c " + Translation.tr("Clear done")
    function flip(line: var): void { if (line) line.task.done ? Todo.markUnfinished(line.at) : Todo.markDone(line.at) }
    function key(event: var): bool {
        switch (event.key) {
        case Qt.Key_A: case Qt.Key_I: add.take(); return true
        case Qt.Key_Space: root.flip(root.here); return true
        case Qt.Key_X: case Qt.Key_Delete: if (root.here) Todo.deleteItem(root.here.at); return true
        case Qt.Key_C: Todo.clearCompleted(); return true
        }
        return list.key(event)
    }
    TList {
        id: list
        width: parent.width
        height: parent.height - (root.desk ? 0 : Tui.ch * 2)
        active: root.active && !add.input.activeFocus
        total: root.lines.length
        onUsed: index => root.flip(root.lines[index])
        onMiddle: index => Todo.deleteItem(root.lines[index].at)
        delegate: TRow {
            readonly property var line: root.lines[index] ?? null
            lead: line?.task?.done ? "[x]" : "[ ]"
            leadTone: line?.task?.done ? Tui.dim : Tui.accent
            words: line?.task?.content ?? ""
            tone: line?.task?.done ? Tui.dim : Tui.fg
        }
    }
    TEmpty { anchors.centerIn: list; visible: root.lines.length === 0; cols: root.cols; rows: Tui.rows(list.height); say: Translation.tr("Nothing to do"); drawing: "mug" }
    TField {
        id: add
        visible: !root.desk
        anchors.bottom: parent.bottom
        x: Tui.cw
        width: parent.width - Tui.cw * 2
        prompt: "+ "
        placeholder: Translation.tr("Add a task")
        onEntered: { if (text.trim().length > 0) Todo.addTask(text.trim()); clear() }
        Keys.onEscapePressed: { clear(); root.letGo() }
    }
}
