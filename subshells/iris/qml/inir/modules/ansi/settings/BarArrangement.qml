pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style
import inir.modules.ansi.modules

// What each status line holds: three columns as they stand on it, and what is left over. The arrows walk, Shift carries,
// Enter puts or takes away; or drag it.
FocusScope {
    id: root
    required property var host
    property bool active: false
    signal pointed()
    readonly property string help: Translation.tr("Shift and the arrows carry a part. Enter puts it on the line or takes it away.") + " " + Translation.tr("C changes its colour.")

    property string edge: "top"
    readonly property var zones: ["start", "center", "end"]
    readonly property var lists: root.zones.map(zone => Array.from(root.host.read("bar." + root.edge + "." + zone) ?? []))
    readonly property var used: root.lists.reduce((all, list) => all.concat(list), [])
    readonly property var spare: ModuleList.parts.map(part => part.id).filter(id => !root.used.includes(id))
    readonly property var columns: root.lists.concat([root.spare])
    property int col: 0
    property int at: 0
    property int kept: 2            // the column a part taken up goes to
    property string carried: ""
    readonly property int most: Math.max(5, root.columns.slice(0, 3).reduce((most, list) => Math.max(most, list.length), 0) + 1)
    // Side by side, or what is left over under the three when there is no room for four.
    readonly property bool stacked: Tui.cols(root.width) < 70
    readonly property int spareRows: Math.min(root.stacked ? 6 : 12, root.spare.length)
    readonly property int tall: root.stacked ? root.most : Math.max(root.most, root.spareRows)
    implicitHeight: (root.tall + 5 + (root.stacked ? root.spareRows + 2 : 0)) * Tui.ch + (tone.mixing ? tone.height : 0)
    readonly property var tones: root.host.read("bar.tones") ?? ({})
    function paint(id: string, value: string): void {
        if (id.length === 0) return
        const next = Object.assign({}, root.tones)
        if (value.length > 0) next[id] = value; else delete next[id]
        root.host.write("bar.tones", next)
    }
    focus: true
    onActiveChanged: if (root.active) keys.forceActiveFocus()

    function write(lists: var): void {
        const values = {}
        root.zones.forEach((zone, i) => values["bar." + root.edge + "." + zone] = lists[i])
        root.host.writeAll(values)
    }
    // Puts a part in a column at a place, wherever it was.
    function put(id: string, col: int, at: int): void {
        const lists = root.lists.map(list => list.filter(item => item !== id))
        if (col < 3) lists[col].splice(Math.max(0, Math.min(lists[col].length, at)), 0, id)
        root.write(lists)
    }
    function idAt(): string { return root.columns[root.col]?.[root.at] ?? "" }
    function walk(dx: int, dy: int): void {
        root.col = Math.max(0, Math.min(3, root.col + dx))
        root.at = Math.max(0, Math.min(root.columns[root.col].length - 1, root.at + dy))
    }
    function carry(dx: int, dy: int): void {
        const id = root.idAt()
        if (id.length === 0) return
        const col = Math.max(0, Math.min(3, root.col + dx))
        const at = col === root.col ? root.at + dy : col > root.col ? 0 : root.columns[col].length
        if (col === root.col && (col === 3 || at < 0 || at >= root.columns[col].length)) return
        root.put(id, col, at)
        root.col = col
        root.at = Math.max(0, root.columns[col].indexOf(id))
    }
    function flip(): void {
        const id = root.idAt()
        if (id.length === 0) return
        if (root.col === 3) root.put(id, root.kept, 99)
        else { root.kept = root.col; root.put(id, 3, 0) }
        root.at = Math.max(0, Math.min(root.columns[root.col].length - 1, root.at))
    }
    Item {
        id: keys
        focus: true
        Accessible.role: Accessible.Table
        Accessible.name: Translation.tr("What the bar holds") + (root.idAt().length > 0 ? ", " + ModuleList.partLabel(root.idAt()) : "")
        Keys.onPressed: event => {
            const shift = event.modifiers & Qt.ShiftModifier
            const step = ({ [Qt.Key_Left]: [-1, 0], [Qt.Key_Right]: [1, 0], [Qt.Key_Up]: [0, -1], [Qt.Key_Down]: [0, 1], [Qt.Key_H]: [-1, 0], [Qt.Key_L]: [1, 0], [Qt.Key_K]: [0, -1], [Qt.Key_J]: [0, 1] })[event.key]
            if (step) {
                if (shift) root.carry(step[0], step[1])
                else if (step[1] < 0 && root.at === 0 || step[1] > 0 && root.at >= root.columns[root.col].length - 1) return
                else root.walk(step[0], step[1])
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space || event.key === Qt.Key_Delete && root.col < 3) root.flip()
            else if (event.key === Qt.Key_C) tone.walk(shift ? -1 : 1)
            else if (event.key === Qt.Key_T) root.edge = "top"
            else if (event.key === Qt.Key_B) root.edge = "bottom"
            else return
            event.accepted = true
        }
    }

    Row {
        x: Tui.cw * 2
        spacing: Tui.cw * 2
        TSegmented {
            focusable: false
            options: [{ value: "top", label: Translation.tr("Top line") }, { value: "bottom", label: Translation.tr("Bottom line") }]
            current: root.edge
            accessibleName: Translation.tr("Edge")
            onPicked: value => { root.pointed(); root.edge = value }
        }
        TCheck {
            held: root.host.read("bar." + root.edge + ".enable") === true
            words: Translation.tr("Shown")
            onClicked: { root.pointed(); root.host.write("bar." + root.edge + ".enable", !held) }
        }
    }
    readonly property int each: Math.floor((Tui.cols(root.width) - 3) / (root.stacked ? 3 : 4))
    readonly property int spareTop: Tui.ch + Math.round(Tui.ch / 2) + (root.tall + 2) * Tui.ch
    Repeater {
        model: [Translation.tr("Left"), Translation.tr("Centre"), Translation.tr("Right"), Translation.tr("Not on it")]
        TFrame {
            id: column
            required property string modelData
            required property int index
            readonly property var held: root.columns[column.index] ?? []
            readonly property bool under: root.stacked && column.index === 3
            x: (2 + (column.under ? 0 : column.index * root.each)) * Tui.cw
            y: column.under ? root.spareTop : Tui.ch + Math.round(Tui.ch / 2)
            width: (column.under ? root.each * 3 : root.each - (column.index === 2 && !root.stacked ? 1 : 0)) * Tui.cw
            height: ((column.under ? root.spareRows : root.tall) + 2) * Tui.ch
            title: column.modelData
            padX: 0
            focused: root.active && root.col === column.index
            opacity: column.index === 3 ? 0.85 : 1
            TList {
                id: list
                anchors.fill: parent
                interactive: contentHeight > height
                total: column.held.length
                currentIndex: root.col === column.index ? root.at : -1
                active: root.active && root.col === column.index
                delegate: THand {
                    id: part
                    required property int index
                    readonly property string partId: column.held[part.index] ?? ""
                    readonly property bool here: root.col === column.index && root.at === part.index
                    width: list.width
                    height: Tui.ch
                    preventStealing: true
                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    property point from: Qt.point(0, 0)
                    onPressed: mouse => { root.pointed(); keys.forceActiveFocus(); root.col = column.index; root.at = part.index; part.from = Qt.point(mouse.x, mouse.y) }
                    onMouseXChanged: part.pull()
                    onMouseYChanged: part.pull()
                    function pull(): void { if (pressed && (root.carried.length > 0 || Math.abs(mouseX - part.from.x) + Math.abs(mouseY - part.from.y) > 6)) root.drag(part, Qt.point(mouseX, mouseY), part.partId) }
                    onReleased: root.drop()
                    onDoubleClicked: root.flip()
                    onCanceled: root.carried = ""
                    Rectangle { anchors.fill: parent; color: part.here && root.active ? Tui.cursorRow : part.over ? Tui.hover : "transparent" }
                    TText { x: Tui.cw; width: parent.width - Tui.cw; label: !part.partId.startsWith("cmd:"); say: ModuleList.partLabel(part.partId); color: root.carried === part.partId ? Tui.dim : root.tones[part.partId] ? Tui.tint(root.tones[part.partId], Tui.fg) : column.index === 3 ? Tui.soft : Tui.fg; font.bold: part.here && root.active }
                }
            }
            // Where the carried one would land.
            Rectangle { visible: root.carried.length > 0 && root.toCol === column.index && column.index < 3; parent: column.body; y: Math.min(root.toAt, column.held.length) * Tui.ch - 1; width: parent.width; height: 2; color: Tui.accent }
        }
    }
    // The colour of the part in hand.
    TText { id: whose; x: Tui.cw * 2; y: tone.y; width: Tui.cw * Math.min(22, Math.floor(Tui.cols(root.width) / 3)); label: true; say: root.idAt().length > 0 ? ModuleList.partLabel(root.idAt()) : Translation.tr("Colour"); color: Tui.soft }
    Tones {
        id: tone
        x: whose.x + whose.width + Tui.cw
        y: root.implicitHeight - height - Math.round(Tui.ch / 2)
        width: Tui.snapW(root.width - x - Tui.cw)
        enabled: root.idAt().length > 0
        value: String(root.tones[root.idAt()] ?? "")
        shown: Tui.tint(value, Tui.fg)
        name: Translation.tr("Colour") + ", " + ModuleList.partLabel(root.idAt())
        lit: tone.mixing && root.active
        onPointed: root.pointed()
        onPicked: value => root.paint(root.idAt(), value)
        onDone: keys.forceActiveFocus()
    }
    property int toCol: 0
    property int toAt: 0
    property point hand: Qt.point(0, 0)
    function drag(item: Item, mouse: point, id: string): void {
        const p = item.mapToItem(root, mouse.x, mouse.y)
        root.hand = Qt.point(p.x, p.y)
        root.toCol = root.stacked && p.y > root.spareTop ? 3 : Math.max(0, Math.min(root.stacked ? 2 : 3, Math.floor((p.x / Tui.cw - 2) / root.each)))
        root.toAt = Math.max(0, Math.round((p.y - Tui.ch * 2.5) / Tui.ch))
        root.carried = id
    }
    function drop(): void {
        const id = root.carried
        root.carried = ""
        if (id.length === 0) return
        const from = root.lists[root.toCol]?.indexOf(id) ?? -1
        root.put(id, root.toCol, from >= 0 && from < root.toAt ? root.toAt - 1 : root.toAt)
        root.col = root.toCol
        root.at = Math.max(0, root.columns[root.toCol].indexOf(id))
    }
    Rectangle {
        visible: root.carried.length > 0
        x: root.hand.x + Tui.cw
        y: root.hand.y
        width: ghost.implicitWidth + Tui.cw * 2
        height: Tui.ch
        color: Tui.accent
        TText { id: ghost; x: Tui.cw; elide: Text.ElideNone; say: Tui.say(ModuleList.partLabel(root.carried)); color: Tui.inkOnAccent; font.bold: true }
    }
}
