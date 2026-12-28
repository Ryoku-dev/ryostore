pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.ansi.style
import inir.modules.ansi.state
import "Characters.js" as Characters

// A character map: every sign in a cell of its own, copied by pressing it.
Pane {
    id: root
    property string group: root.recent.length > 0 ? "recent" : "emoji"
    readonly property var recent: Array.from(Config.options?.ansi?.characters?.recent ?? [])
    readonly property string words: find.text.trim()
    readonly property var groups: (root.recent.length > 0 ? [{ value: "recent", label: Translation.tr("Recent") }] : []).concat([{ value: "emoji", label: "Emoji" }])
        .concat(Characters.sets.map(set => ({ value: set.id, label: Translation.tr(set.title) })))
    // { sign, name }: an emoji brings its own words.
    // Some lines of the list are faces made of words: they do not fit a cell.
    readonly property bool wantsEmoji: root.group === "emoji" || root.words.length > 0
    property var emoji: []
    onWantsEmojiChanged: root.gather()
    Component.onCompleted: root.gather()
    Connections { target: Emojis; function onListChanged(): void { root.emoji = []; root.gather() } }
    function gather(): void {
        if (!root.wantsEmoji || root.emoji.length > 0) return
        const all = []
        const lines = Array.from(Emojis.list)
        for (const line of lines) {
            const at = line.indexOf(" ")
            const sign = at < 0 ? line : line.slice(0, at)
            if (sign.charCodeAt(0) < 256 && sign.charCodeAt(1) !== 0xfe0f) continue
            const name = at < 0 ? "" : line.slice(at + 1)
            all.push({ sign, name, words: " " + name.toLowerCase() })
        }
        root.emoji = all
    }
    readonly property var signs: {
        if (root.words.length > 0) {
            const asked = root.words.toLowerCase().split(/\s+/)
            const starts = [], rest = []
            for (const item of root.emoji) {
                if (!asked.every(word => item.words.includes(word))) continue
                if (item.words.includes(" " + asked[0])) starts.push(item)
                else rest.push(item)
            }
            const code = root.words.toUpperCase().replace(/^U\+/, "")
            const drawn = Characters.sets.reduce((all, set) => all.concat(Array.from(set.signs).filter(sign => Characters.code(sign).includes(code) || sign === root.words || Translation.tr(set.title).toLowerCase().startsWith(root.words.toLowerCase()))), [])
            return starts.concat(rest, drawn.map(sign => ({ sign, name: "" })))
        }
        if (root.group === "recent") return root.recent.map(sign => ({ sign, name: "" }))
        const set = Characters.sets.find(item => item.id === root.group)
        return set ? Array.from(set.signs).map(sign => ({ sign, name: "" })) : root.emoji
    }
    readonly property var here: root.signs[grid.currentIndex] ?? null
    hints: "⏎ " + Translation.tr("Copy") + "  ^←→ " + Translation.tr("Group")
    onActiveChanged: if (root.active) find.input.forceActiveFocus()
    function use(item: var): void {
        if (!item) return
        Quickshell.clipboardText = item.sign
        AnsiState.told(Translation.tr("Copied"), item.sign)
        Config.setNestedValue("ansi.characters.recent", [item.sign].concat(root.recent.filter(sign => sign !== item.sign)).slice(0, 48))
        root.done()
    }
    function turn(by: int): void { const at = root.groups.findIndex(item => item.value === root.group); root.group = root.groups[(at + by + root.groups.length) % root.groups.length].value; find.clear(); grid.currentIndex = 0 }
    function key(event: var): bool {
        if (event.modifiers & Qt.ControlModifier && (event.key === Qt.Key_Left || event.key === Qt.Key_Right)) { root.turn(event.key === Qt.Key_Left ? -1 : 1); return true }
        switch (event.key) {
        case Qt.Key_Left: grid.moveCurrentIndexLeft(); return true
        case Qt.Key_Right: grid.moveCurrentIndexRight(); return true
        case Qt.Key_Up: grid.moveCurrentIndexUp(); return true
        case Qt.Key_Down: grid.moveCurrentIndexDown(); return true
        case Qt.Key_PageUp: case Qt.Key_PageDown: root.turn(event.key === Qt.Key_PageUp ? -1 : 1); return true
        case Qt.Key_Return: case Qt.Key_Enter: root.use(root.here); return true
        }
        if (event.text.length > 0 && event.text >= " ") { find.input.forceActiveFocus(); find.input.insert(find.input.length, event.text); return true }
        return false
    }
    TField {
        id: find
        visible: !root.desk
        width: parent.width
        prompt: "/ "
        placeholder: Translation.tr("Search")
        onEdited: { grid.currentIndex = 0; grid.positionViewAtBeginning() }
        onEntered: root.use(root.here)
        // The arrows walk the signs; the words keep theirs only while there are some to walk.
        input.Keys.priority: Keys.BeforeItem
        input.Keys.onPressed: event => {
            const across = event.key === Qt.Key_Left || event.key === Qt.Key_Right
            if (event.modifiers & Qt.ControlModifier && across || [Qt.Key_Up, Qt.Key_Down, Qt.Key_PageUp, Qt.Key_PageDown].includes(event.key) || across && (find.text.length === 0 || find.input.cursorPosition === find.text.length)) event.accepted = root.key(event)
        }
    }
    TSegmented {
        id: tabs
        y: root.desk ? 0 : Tui.ch
        width: parent.width
        wraps: true
        focusable: false
        lit: false
        options: root.groups
        current: root.words.length > 0 ? "" : root.group
        accessibleName: Translation.tr("Group")
        onPicked: value => { root.group = value; find.clear(); grid.currentIndex = 0 }
    }
    GridView {
        id: grid
        y: tabs.y + tabs.height + Tui.ch
        width: Math.floor(root.cols / 4) * Tui.cw * 4
        height: Math.max(Tui.ch, Math.floor((parent.height - y) / Tui.ch - (root.desk ? 0 : 2)) * Tui.ch)
        cellWidth: Tui.cw * 4
        cellHeight: Tui.ch
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        keyNavigationEnabled: false
        highlightFollowsCurrentItem: false
        model: root.signs.length
        currentIndex: 0
        onCurrentIndexChanged: grid.positionViewAtIndex(grid.currentIndex, GridView.Contain)
        delegate: THand {
            id: cell
            required property int index
            readonly property var item: root.signs[cell.index] ?? null
            readonly property bool on: root.active && cell.index === grid.currentIndex
            width: grid.cellWidth
            height: grid.cellHeight
            Accessible.role: Accessible.Button
            Accessible.name: cell.item?.name || Characters.code(cell.item?.sign ?? "")
            onMoved: grid.currentIndex = cell.index
            onClicked: root.use(cell.item)
            Rectangle { anchors.fill: parent; color: cell.on ? Tui.accent : cell.over ? Tui.hover : "transparent" }
            TText { width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideNone; say: cell.item?.sign ?? ""; color: cell.on ? Tui.inkOnAccent : Tui.fg }
        }
    }
    TEmpty { anchors.centerIn: grid; visible: root.signs.length === 0; cols: root.cols; rows: Tui.rows(grid.height); say: Translation.tr("Nothing like that"); drawing: "ghost" }
    TText {
        visible: !root.desk && root.here !== null
        y: parent.height - Tui.ch
        width: parent.width
        say: root.here ? root.here.sign + "  " + Characters.code(root.here.sign) + (root.here.name.length > 0 ? "  " + root.here.name : "") : ""
        color: Tui.soft
    }
}
