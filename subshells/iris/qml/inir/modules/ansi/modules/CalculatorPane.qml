pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.ansi.style
import inir.modules.ansi.state

// A calculator with its paper: what was worked out stays on the tape, and `ans` is the last of it.
Pane {
    id: root
    readonly property var tape: Array.from(Config.options?.ansi?.calculator?.tape ?? [])
    property string answer: ""
    property bool lacking: false
    readonly property string last: String(root.tape[root.tape.length - 1]?.is ?? "0")
    hints: "⏎ " + Translation.tr("Save") + "  ^c " + Translation.tr("Copy") + "  ^x " + Translation.tr("Clear")
    drawing: "box"
    empty: root.lacking ? Translation.tr("It needs qalc, from the package libqalculate") : ""
    onActiveChanged: if (root.active) line.input.forceActiveFocus()
    function work(): void { root.answer = ""; if (line.text.trim().length > 0) wait.restart(); else wait.stop() }
    Timer {
        id: wait
        interval: 90
        onTriggered: { now.asked = line.text; now.exec(StringUtils.sumCommand(root.sum(line.text))) }
    }
    Process {
        id: now
        property string asked: ""
        stdout: StdioCollector { onStreamFinished: if (now.asked === line.text) root.answer = text.trim().split("\n").pop() }
        onExited: code => { if (code === 127 || code === 255) root.lacking = true }
    }
    // Enter can come before the answer: the line is let go of at once and lands on the tape when it is worked out.
    Process {
        id: late
        property string asked: ""
        stdout: StdioCollector { onStreamFinished: if (text.trim().length > 0) root.write(late.asked, text.trim().split("\n").pop()) }
    }
    function keep(): void {
        const words = line.text.trim()
        if (words.length === 0 || root.answer.length === 0 && late.running) return
        if (root.answer.length > 0) root.write(words, root.answer)
        else { late.asked = words; late.exec(StringUtils.sumCommand(root.sum(words))) }
        wait.stop()
        line.clear()
        root.answer = ""
    }
    function sum(words: string): string { return words.replace(/\bans\b/gi, "(" + root.last.replace(/^[≈~]\s*/, "") + ")") }
    function write(of: string, is: string): void {
        Config.setNestedValue("ansi.calculator.tape", root.tape.concat([{ of, is }]).slice(-60))
        Qt.callLater(() => { list.currentIndex = Math.max(0, list.count - 1); list.positionViewAtEnd() })
    }
    function copy(): void { const words = root.answer || root.tape[list.currentIndex]?.is; if (words) { Quickshell.clipboardText = String(words); AnsiState.told(Translation.tr("Copied"), String(words)); root.done() } }
    function key(event: var): bool {
        if (event.modifiers & Qt.ControlModifier) {
            if (event.key === Qt.Key_C) { root.copy(); return true }
            if (event.key === Qt.Key_X) { Config.setNestedValue("ansi.calculator.tape", []); return true }
            return false
        }
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { root.keep(); return true }
        if ([Qt.Key_Up, Qt.Key_Down, Qt.Key_PageUp, Qt.Key_PageDown].includes(event.key)) return list.key(event)
        if (event.text.length > 0 && event.text >= " ") { line.input.forceActiveFocus(); line.input.insert(line.input.length, event.text); return true }
        return false
    }
    TList {
        id: list
        visible: !root.lacking
        width: parent.width
        height: Math.min(Math.max(1, root.tape.length) * Tui.ch, parent.height - (root.desk ? 0 : Tui.ch * 4))
        y: root.desk ? 0 : parent.height - Tui.ch * 4 - height
        active: root.active
        total: root.tape.length
        Component.onCompleted: { list.currentIndex = Math.max(0, root.tape.length - 1); list.positionViewAtEnd() }
        // A line of the tape goes back to the one being written.
        onUsed: index => { line.input.insert(line.input.cursorPosition, String(root.tape[index]?.is ?? "").replace(/^[≈~]\s*/, "")); line.input.forceActiveFocus(); root.work() }
        delegate: TRow { words: root.tape[index]?.of ?? ""; tone: Tui.dim; end: root.tape[index]?.is ?? ""; endTone: Tui.soft }
    }
    Rectangle { visible: !root.desk && !root.lacking; y: parent.height - Math.round(Tui.ch * 3.5); width: parent.width; height: 1; color: Tui.line }
    TField {
        id: line
        visible: !root.desk && !root.lacking
        y: parent.height - Tui.ch * 3
        width: parent.width
        prompt: "= "
        raw: true
        placeholder: "12.5% of 80, 3 USD to EUR, 5 ft to m"
        onEdited: root.work()
        onEntered: root.keep()
        onStepped: by => list.step(by)
        input.Keys.onPressed: event => { if (event.modifiers & Qt.ControlModifier && (event.key === Qt.Key_X || event.key === Qt.Key_C && line.input.selectedText.length === 0)) event.accepted = root.key(event) }
    }
    TText {
        visible: line.visible
        y: parent.height - Tui.ch
        width: parent.width - Tui.cw
        horizontalAlignment: Text.AlignRight
        say: root.answer
        color: Tui.accent
        font.bold: true
    }
}
