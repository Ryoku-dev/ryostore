pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

// What opens at login: the person's own list, with a line to add an app by its name or any command. What the system's
// file starts by itself is told under it.
FocusScope {
    id: root
    property bool active: false
    signal pointed()
    readonly property string help: Translation.tr("Space turns one off, Delete removes it. The line at the end takes an app's name or a command.")
    readonly property var entries: Array.from(Autostart.entries ?? [])
    readonly property var others: Array.from(Autostart.externalLines ?? []).filter(line => line.enabled)
    readonly property string words: add.text.trim()
    readonly property var matches: root.words.length < 2 ? [] : AppSearch.list.filter(entry => String(entry.name).toLowerCase().includes(root.words.toLowerCase()))
        .sort((a, b) => (String(b.name).toLowerCase().startsWith(root.words.toLowerCase()) ? 1 : 0) - (String(a.name).toLowerCase().startsWith(root.words.toLowerCase()) ? 1 : 0)).slice(0, 5)
    property int at: 0
    property int chosen: 0
    readonly property int last: root.entries.length
    implicitHeight: (root.entries.length + 1 + root.matches.length + (root.others.length > 0 ? 2 + told.lines : 0)) * Tui.ch
    focus: true
    onActiveChanged: if (root.active) { root.at = Math.min(root.at, root.last); keys.forceActiveFocus() }
    onWordsChanged: root.chosen = 0
    function nameOf(entry: var): string { return entry.type === "app" ? AppSearch.lookupDesktopEntry(entry.desktopId)?.name ?? entry.desktopId : entry.command }
    function flip(at: int): void { Autostart.setEntryEnabled(at, !root.entries[at].enabled) }
    function take(entry: var): void {
        if (entry) Autostart.addApp(String(entry.id).replace(/\.desktop$/, ""))
        else if (root.words.length > 0) Autostart.addCommand(root.words)
        add.clear()
        root.at = root.last
    }

    Item {
        id: keys
        focus: true
        Accessible.role: Accessible.List
        Accessible.name: Translation.tr("Autostart")
        Keys.onPressed: event => {
            if ((event.key === Qt.Key_Down || event.key === Qt.Key_J) && root.at < root.last) root.at++
            else if ((event.key === Qt.Key_Up || event.key === Qt.Key_K) && root.at > 0) root.at--
            else if ([Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key)) root.at === root.last ? add.take() : root.flip(root.at)
            else if (event.key === Qt.Key_Delete && root.at < root.last) Autostart.removeEntry(root.at)
            else return
            event.accepted = true
        }
    }
    Repeater {
        model: root.entries.length
        THand {
            id: line
            required property int index
            readonly property var entry: root.entries[line.index] ?? ({})
            readonly property bool here: root.active && root.at === line.index
            y: line.index * Tui.ch
            width: root.width
            height: Tui.ch
            Accessible.role: Accessible.CheckBox
            Accessible.name: root.nameOf(line.entry)
            Accessible.checked: line.entry.enabled ?? false
            onClicked: { root.pointed(); root.at = line.index; root.flip(line.index) }
            Rectangle { anchors.fill: parent; color: line.here ? Tui.cursorRow : line.over ? Tui.hover : "transparent" }
            TText { x: Tui.cw * 2; say: line.entry.enabled ? "[x]" : "[ ]"; color: line.entry.enabled ? Tui.accent : Tui.dim }
            TText { x: Tui.cw * 6; width: Math.max(0, parent.width - x - drop.width - Tui.cw * 14); say: root.nameOf(line.entry); color: line.entry.enabled ? Tui.fg : Tui.dim }
            TText { anchors.right: drop.left; anchors.rightMargin: Tui.cw; label: true; say: line.entry.type === "app" ? Translation.tr("App") : Translation.tr("Command"); color: Tui.dim }
            TButton { id: drop; anchors.right: parent.right; plain: true; focusable: false; danger: true; label: "x"; name: Translation.tr("Remove"); onClicked: Autostart.removeEntry(line.index) }
        }
    }
    Rectangle { y: root.last * Tui.ch; width: parent.width; height: Tui.ch; color: root.active && root.at === root.last && !add.input.activeFocus ? Tui.cursorRow : "transparent" }
    TField {
        id: add
        x: Tui.cw * 2
        y: root.last * Tui.ch
        width: parent.width - x
        prompt: "+ "
        name: Translation.tr("Add an app or a command")
        placeholder: Translation.tr("Add an app or a command")
        input.activeFocusOnTab: false
        input.onActiveFocusChanged: if (input.activeFocus) { root.pointed(); root.at = root.last }
        onStepped: by => { if (root.matches.length > 0) root.chosen = Math.max(0, Math.min(root.matches.length, root.chosen + by)); else { add.clear(); keys.forceActiveFocus(); root.at = Math.max(0, root.last + Math.min(0, by)) } }
        onEntered: { root.take(root.matches[root.chosen]); keys.forceActiveFocus() }
        Keys.onEscapePressed: { add.clear(); keys.forceActiveFocus() }
    }
    Repeater {
        model: root.matches.length
        THand {
            id: match
            required property int index
            x: Tui.cw * 4
            y: (root.last + 1 + match.index) * Tui.ch
            width: root.width - x
            height: Tui.ch
            Accessible.role: Accessible.Button
            Accessible.name: String(root.matches[match.index]?.name ?? "")
            onMoved: root.chosen = match.index
            onClicked: { root.take(root.matches[match.index]); keys.forceActiveFocus() }
            Rectangle { anchors.fill: parent; color: root.chosen === match.index ? Tui.cursorRow : "transparent" }
            TText { x: Tui.cw; width: parent.width - x; say: String(root.matches[match.index]?.name ?? ""); color: root.chosen === match.index ? Tui.fg : Tui.soft }
        }
    }
    TText {
        visible: root.others.length > 0
        x: Tui.cw * 2
        y: (root.last + 2 + root.matches.length) * Tui.ch
        label: true
        say: Translation.tr("The system also starts")
        color: Tui.dim
    }
    TText {
        id: told
        visible: root.others.length > 0
        x: Tui.cw * 2
        y: (root.last + 3 + root.matches.length) * Tui.ch
        width: parent.width - x
        wrapMode: Text.Wrap
        say: root.others.map(line => String((line.tokens ?? []).slice(1)[0] ?? line.raw).split("/").pop().split(" ")[0]).filter((word, i, all) => word && all.indexOf(word) === i).join("  ")
        color: Tui.dim
    }
}
