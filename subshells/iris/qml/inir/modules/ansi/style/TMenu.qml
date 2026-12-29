pragma ComponentBehavior: Bound

import QtQuick

// A list of things to do in a frame, as deep as its entries go. An entry: { text, raw, run, on, image, enabled, danger,
// radio, sub: [entries] }, or { line: true }.
FocusScope {
    id: root

    property string title: ""
    property var entries: []
    property var trail: []
    // What an entry with a `handle` holds, read by whoever gave it.
    property var handleRows: []
    readonly property var here: root.trail.length > 0 ? root.trail[root.trail.length - 1] : null
    readonly property var rows: {
        const given = !root.here ? root.entries : root.here.handle ? root.handleRows : root.here.sub ?? []
        return (root.here ? [{ text: "..", raw: true, back: true }] : []).concat(given.filter(entry => entry))
    }
    readonly property bool marks: root.rows.some(row => row.on !== undefined)
    readonly property bool images: root.rows.some(row => String(row.image ?? "").length > 0)
    property int maxRows: 24
    signal finished()
    // Letters find a row in a list too long to walk.
    readonly property bool tall: root.rows.length > 12
    property string typed: ""
    Timer { id: pause; interval: 900; onTriggered: root.typed = "" }
    function seek(text: string): bool {
        if (!root.tall || text.length !== 1 || text !== " " && !Tui.isWord(text)) return false
        root.typed += text.toLowerCase()
        pause.restart()
        const said = row => String(row.text ?? "").toLowerCase()
        let next = root.rows.findIndex(row => !row.line && said(row).startsWith(root.typed))
        if (next < 0) next = root.rows.findIndex(row => !row.line && said(row).includes(root.typed))
        if (next >= 0) list.currentIndex = next
        return true
    }
    // In a short one each row has a letter of its own, lit in its words: that of a word if it is free, or any other. The four
    // that walk a list keep doing so.
    readonly property var hots: {
        if (root.tall) return []
        const taken = { h: true, j: true, k: true, l: true }
        return root.rows.map(row => {
            if (!root.able(row) || row.back) return -1
            const words = String(row.text ?? "").toLowerCase()
            const free = at => /[^\s\d!-\/:-@\[-`{-~\u2e80-\uffff]/.test(words[at]) && !taken[words[at]] && !/[\u2e80-\uffff]/.test(words.slice(0, at))
            const all = Array.from({ length: Math.min(words.length, 40) }, (_, at) => at).filter(free)
            const plain = all.filter(at => words[at] >= "a" && words[at] <= "z")      // on every Latin keyboard
            const good = plain.length > 0 ? plain : all
            const at = good.find(at => at === 0 || words[at - 1] === " ") ?? good[0] ?? -1
            if (at >= 0) taken[words[at]] = true
            return at
        })
    }
    function press(text: string): bool {
        const at = text.length === 0 ? -1 : root.hots.findIndex((hot, i) => hot >= 0 && String(root.rows[i].text).toLowerCase()[hot] === text.toLowerCase())
        if (at >= 0) root.take(root.rows[at])
        return at >= 0
    }
    function point(at: int): void { if (at >= 0 && at < root.rows.length) { list.currentIndex = at; list.centre(at) } }

    readonly property int cols: Math.max(14, Math.min(46, root.rows.reduce((most, row) => Math.max(most, String(row.text ?? "").length + (row.sub || row.handle ? 3 : 0)), root.title.length) + (root.marks ? 4 : 0) + (root.images ? 3 : 0) + 3))
    // It never gets narrower while it is open: a menu that says the time, or a deeper one, would move under the pointer.
    property int widest: 0
    onColsChanged: root.widest = Math.max(root.widest, root.cols)
    implicitWidth: (Math.max(root.widest, root.cols) + 2) * Tui.cw
    implicitHeight: (Math.min(root.maxRows, root.rows.length) + 2) * Tui.ch

    function take(entry: var): void {
        if (!root.able(entry)) return
        if (entry.back) { root.trail = root.trail.slice(0, -1); list.currentIndex = 0; return }
        if (entry.sub || entry.handle) { root.trail = root.trail.concat([entry]); list.currentIndex = 1; return }
        root.finished()
        if (entry.run) entry.run()
    }
    function able(row: var): bool { return Boolean(row) && !row.line && row.enabled !== false }
    function start(): void { list.currentIndex = Math.max(0, root.rows.findIndex(row => root.able(row))) }
    function reset(): void { root.trail = []; root.widest = root.cols; root.start() }
    // An app's rows come after its frame, and can change under the cursor.
    onRowsChanged: if (!root.able(root.rows[list.currentIndex])) root.start()
    focus: true
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) { if (root.here) root.take({ back: true }); else root.finished(); event.accepted = true; return }
        if (!(event.modifiers & (Qt.ControlModifier | Qt.AltModifier)) && (root.seek(event.text) || root.press(event.text))) { event.accepted = true; return }
        if ((event.key === Qt.Key_Left || event.key === Qt.Key_H) && root.here) { root.take({ back: true }); event.accepted = true; return }
        if ((event.key === Qt.Key_Right || event.key === Qt.Key_L) && (root.rows[list.currentIndex]?.sub || root.rows[list.currentIndex]?.handle)) { root.take(root.rows[list.currentIndex]); event.accepted = true; return }
        event.accepted = list.key(event)
    }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
    TFrame {
        anchors.fill: parent
        ground: true
        part: "menus"
        groundColor: Qt.alpha(wear.solid, Math.max(0.96, Tui.opacity))
        focused: true
        padX: 0
        title: root.here ? root.here.text : root.title
        TList {
            id: list
            anchors.fill: parent
            wraps: true
            passes: index => !root.able(root.rows[index])
            total: root.rows.length
            onUsed: index => root.take(root.rows[index])
            delegate: Item {
                id: cell
                required property int index
                readonly property var entry: root.rows[cell.index] ?? ({})
                width: list.width
                height: Tui.ch
                Rectangle { visible: cell.entry.line === true; y: Math.floor(Tui.ch / 2); width: parent.width; height: 1; color: Tui.line }
                TRow {
                    visible: cell.entry.line !== true
                    enabled: cell.entry.enabled !== false
                    index: cell.index
                    list: list
                    label: cell.entry.raw !== true
                    words: String(cell.entry.text ?? "")
                    hot: root.hots[cell.index] ?? -1
                    lead: root.marks && cell.entry.on !== undefined ? (cell.entry.radio ? (cell.entry.on ? "(*)" : "( )") : cell.entry.on ? "[x]" : "[ ]") : root.marks ? "   " : ""
                    leadTone: cell.entry.on ? Tui.accent : Tui.dim
                    tone: cell.entry.enabled === false ? Tui.dim : cell.entry.danger ? Tui.red : Tui.fg
                    indent: root.images ? 3 : 0
                    end: cell.entry.sub || cell.entry.handle ? ">" : ""
                }
                Image {
                    visible: String(cell.entry.image ?? "").length > 0
                    x: Tui.cw
                    anchors.verticalCenter: parent.verticalCenter
                    width: Tui.cw * 2
                    height: width
                    sourceSize: Qt.size(width * 2, height * 2)
                    source: cell.entry.image ?? ""
                }
            }
        }
    }
}
