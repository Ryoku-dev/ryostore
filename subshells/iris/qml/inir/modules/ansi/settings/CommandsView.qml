pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.services.deferred
import inir.modules.ansi.style

// Everything the shell can be told, looked for in plain words. The letters always go to the search; the arrows walk what
// it finds, and beside it the one in hand says its command and the keys it has. Enter gives it keys.
FocusScope {
    id: root

    required property var host
    signal placed(string action, string does)    // to be given keys on the page of the shortcuts
    readonly property int cols: Tui.cols(root.width)
    readonly property bool beside: root.cols >= 84
    readonly property var here: root.lines[list.currentIndex]?.one ?? null
    readonly property var words: root.here ? ShellCommands.withArgs(root.here, extra.text) : []
    readonly property string keys: ShellCommands.keysOf(root.here)
    property string said: ""
    readonly property string help: root.said
    readonly property string hints: (ShellCommands.keysWritable ? "enter " + Translation.tr("Put it on a key") + "   " : "") + "^t " + Translation.tr("Try it now") + "   ^y " + Translation.tr("Copy the command") + (root.here?.args.length > 0 ? "   ^a " + Translation.tr("What goes after it") : "") + "   tab " + Translation.tr("Pages")
    readonly property var lines: {
        const out = []
        let kind = ""
        for (const one of ShellCommands.among(find.text)) {
            // By how well they answer when something is asked, by what they are about when not.
            if (find.text.trim().length === 0 && one.kind !== kind) { if (out.length > 0) out.push({ gap: true }); out.push({ head: ShellCommands.kindName(one.kind) }); kind = one.kind }
            out.push({ one: one })
            if (out.length > 700) break
        }
        return out
    }
    onHereChanged: { extra.clear(); root.said = "" }
    onLinesChanged: Qt.callLater(root.land)
    function land(): void { if (!root.here) list.currentIndex = Math.max(0, root.lines.findIndex(line => line.one)) }
    Component.onCompleted: { ShellCommands.ensure(); root.land() }

    function lacks(): bool {
        if (!root.here || root.here.args.length === 0 || extra.text.trim().length > 0) return false
        extra.take()
        return true
    }
    function give(): void { if (root.here && ShellCommands.keysWritable && !root.lacks()) root.placed(ShellCommands.bindAction(root.words), root.here.name) }
    function test(): void { if (root.here && !root.lacks()) { ShellCommands.run(root.words); root.said = "$ " + ShellCommands.line(root.words) } }
    function copy(): void { if (root.here) { ShellCommands.copy(root.words); root.said = Translation.tr("Copied") + ": " + ShellCommands.line(root.words) } }
    function find_(): void { find.take() }
    function find(): bool { root.find_(); return true }
    function back(): bool {
        if (extra.input.activeFocus) { find.input.forceActiveFocus(); return true }
        if (find.text.length === 0) return false
        find.clear()
        return true
    }
    function key(event: var): bool {
        if (event.modifiers & Qt.ControlModifier) switch (event.key) {
        case Qt.Key_T: root.test(); return true
        case Qt.Key_Y: root.copy(); return true
        case Qt.Key_A: if (root.here?.args.length > 0) { extra.take(); return true } return false
        }
        else if ([Qt.Key_Down, Qt.Key_Up, Qt.Key_PageDown, Qt.Key_PageUp].includes(event.key)) return list.key(event)
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { ShellCommands.keysWritable ? root.give() : root.copy(); return true }
        return false
    }

    TField {
        id: find
        x: Tui.cw * 2
        width: root.width - x - Tui.cw * 12
        focus: true
        prompt: "$ ryoku-shell ipc call " // Ryoku
        name: Translation.tr("What do you want to do?")
        placeholder: Translation.tr("What do you want to do?")
        input.activeFocusOnTab: true
        input.Keys.forwardTo: [hands]
        Item { id: hands; Keys.onPressed: event => event.accepted = root.key(event) }
    }
    TText { anchors.right: parent.right; anchors.rightMargin: Tui.cw; elide: Text.ElideNone; say: String(root.lines.filter(line => line.one).length); color: Tui.dim }
    TList {
        id: list
        x: Tui.cw
        y: Tui.ch * 2
        width: (root.beside ? Math.floor(root.cols * 0.56) : root.cols - 1) * Tui.cw
        height: Tui.snapH(root.height) - y - (root.beside ? 0 : Tui.ch * 6)
        active: root.activeFocus
        total: root.lines.length
        passes: index => !root.lines[index]?.one
        delegate: THand {
            id: row
            required property int index
            readonly property var line: root.lines[row.index] ?? ({})
            readonly property bool here: list.currentIndex === row.index && Boolean(row.line.one)
            readonly property string keys: ShellCommands.keysOf(row.line.one)
            width: list.width - Tui.cw
            height: Tui.ch
            enabled: Boolean(row.line.one)
            onClicked: { list.currentIndex = row.index; find.input.forceActiveFocus() }
            onDoubleClicked: root.give()
            Accessible.role: Accessible.ListItem
            Accessible.name: (row.line.one?.name ?? "") + (row.keys.length > 0 ? ", " + row.keys : "")
            Rectangle { anchors.fill: parent; color: row.here ? Tui.cursorRow : row.over ? Tui.hover : "transparent" }
            Rectangle { visible: row.here; width: 2; height: parent.height; color: Tui.accent }
            TText { id: head; visible: row.line.head !== undefined; x: Tui.cw; label: true; say: row.line.head ?? ""; color: Tui.accent; font.bold: true; elide: Text.ElideNone }
            Rectangle { visible: head.visible; x: head.x + head.implicitWidth + Tui.cw; y: Math.floor(Tui.ch / 2); width: Math.max(0, parent.width - x); height: 1; color: Tui.line }
            TText { visible: row.enabled; x: Tui.cw; width: parent.width - x - (combo.visible ? combo.implicitWidth + Tui.cw * 2 : 0); say: row.line.one?.name ?? ""; color: row.here ? Tui.fg : row.line.one?.kind === "rest" ? Tui.dim : Tui.soft; font.bold: row.here }
            TText { id: combo; visible: row.keys.length > 0; anchors.right: parent.right; anchors.rightMargin: Tui.cw; elide: Text.ElideNone; say: row.keys; color: Tui.accent }
        }
    }
    TEmpty { visible: root.lines.length === 0; x: list.x; y: list.y + Tui.ch * 2; cols: Tui.cols(list.width); say: Translation.tr("Nothing like that") }

    Column {
        id: card
        x: root.beside ? list.x + list.width + Tui.cw * 2 : Tui.cw * 2
        y: root.beside ? Tui.ch * 2 : Tui.snapH(root.height) - Tui.ch * 6
        width: root.width - x - Tui.cw
        visible: root.here !== null
        TText { width: parent.width; say: root.here?.name ?? ""; font.bold: true; wrapMode: root.beside ? Text.WordWrap : Text.NoWrap; maximumLineCount: 4 }
        TText { width: parent.width; visible: root.beside && text.length > 0; say: root.here?.note ?? ""; color: Tui.soft; wrapMode: Text.WordWrap; maximumLineCount: 5 }
        Item { width: 1; height: Tui.ch; visible: root.beside }
        Rectangle {
            width: parent.width
            height: command.height
            color: Tui.track
            TText { id: command; x: Tui.cw; width: parent.width - Tui.cw * 2; say: "$ " + ShellCommands.line(root.words); color: Tui.accent; wrapMode: root.beside ? Text.WrapAnywhere : Text.NoWrap }
        }
        TField {
            id: extra
            width: parent.width
            visible: root.here?.args.length > 0
            enabled: visible
            prompt: "+ "
            raw: true
            name: Translation.tr("What goes after it")
            placeholder: (root.here?.values.length > 0 ? root.here.values : root.here?.args ?? []).join(root.here?.values.length > 0 ? " | " : " ")
            input.activeFocusOnTab: visible
            input.Keys.forwardTo: [hands]
        }
        Item { width: 1; height: Tui.ch; visible: root.beside }
        Row {
            visible: root.keys.length > 0
            spacing: Tui.cw
            TText { label: true; say: Translation.tr("On"); color: Tui.dim; elide: Text.ElideNone }
            TText { say: root.keys.split("+").join(" + "); color: Tui.accent; font.bold: true; elide: Text.ElideNone }
        }
        Item { width: 1; height: Tui.ch; visible: root.beside && root.keys.length > 0 }
        Grid {
            columns: root.beside ? 1 : 3
            columnSpacing: Tui.cw
            TButton { visible: ShellCommands.keysWritable; focusable: false; hot: "enter"; label: root.keys.length > 0 ? Translation.tr("Other keys") : Translation.tr("Put it on a key"); onClicked: root.give() }
            TButton { focusable: false; hot: "^t"; label: Translation.tr("Try it now"); onClicked: root.test() }
            TButton { focusable: false; hot: "^y"; label: Translation.tr("Copy the command"); onClicked: root.copy() }
        }
    }
}
