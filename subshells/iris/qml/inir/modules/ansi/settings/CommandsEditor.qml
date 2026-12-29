pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.ansi.style

// The person's own modules: a name, the command whose words fill it, and how often it runs again.
FocusScope {
    id: root
    property bool active: false
    signal pointed()
    readonly property string help: Translation.tr("Enter writes, Delete removes. A command has its own colours, and stays open if it never ends.")
    readonly property var commands: Array.from(Config.options?.ansi?.commands ?? [])
    property int at: 0
    property int field: 0
    readonly property int rows: root.commands.length + 1
    readonly property int cols: Tui.cols(root.width) - 2
    readonly property var wide: [Math.max(12, Math.floor(root.cols * 0.22)), Math.max(16, root.cols - Math.max(12, Math.floor(root.cols * 0.22)) - 24), 8]
    implicitHeight: (root.commands.length + 2) * Tui.ch
    focus: true
    onActiveChanged: if (root.active) { root.at = Math.min(root.at, root.rows - 1); keys.forceActiveFocus() }

    function save(list: var): void { Config.setNestedValue("ansi.commands", list) }
    function put(at: int, key: string, value: var): void { root.save(root.commands.map((item, i) => i === at ? Object.assign({}, item, { [key]: value }) : item)) }
    function add(): void {
        let n = root.commands.length + 1
        while (root.commands.some(item => item.id === "my" + n)) n++
        root.save(root.commands.concat([{ id: "my" + n, title: Translation.tr("Command %1").arg(n), command: "", interval: 30 }]))
        root.at = root.commands.length - 1
        root.field = 1
        Qt.callLater(() => lines.itemAt(root.at)?.write())
    }
    function remove(at: int): void { root.save(root.commands.filter((item, i) => i !== at)); keys.forceActiveFocus() }

    Item {
        id: keys
        focus: true
        Accessible.role: Accessible.List
        Accessible.name: Translation.tr("Your commands")
        Keys.onPressed: event => {
            const last = root.rows - 1
            if ((event.key === Qt.Key_Down || event.key === Qt.Key_J) && root.at < last) root.at++
            else if ((event.key === Qt.Key_Up || event.key === Qt.Key_K) && root.at > 0) root.at--
            else if ((event.key === Qt.Key_Left || event.key === Qt.Key_H) && root.field > 0) root.field--
            else if ((event.key === Qt.Key_Right || event.key === Qt.Key_L) && root.field < 2) root.field++
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) root.at === last ? root.add() : lines.itemAt(root.at)?.write()
            else if (event.key === Qt.Key_Delete && root.at < last) root.remove(root.at)
            else return
            event.accepted = true
        }
    }
    readonly property var heads: [Translation.tr("Name"), Translation.tr("Command"), Translation.tr("Seconds")]
    Row {
        x: Tui.cw * 2
        Repeater {
            model: root.heads
            TText { required property string modelData; required property int index; width: (root.wide[index] + 2) * Tui.cw; label: true; say: modelData; color: Tui.dim }
        }
    }
    Repeater {
        id: lines
        model: root.commands.length
        Item {
            id: line
            required property int index
            readonly property var item: root.commands[line.index] ?? ({})
            readonly property bool here: root.active && root.at === line.index
            y: (line.index + 1) * Tui.ch
            width: root.width
            height: Tui.ch
            function write(): void { fields.itemAt(root.field)?.take() }
            // Tab goes on to the next field, and out of the last one.
            function pass(to: int): void { const next = fields.itemAt(to); if (next) next.take(); else keys.forceActiveFocus() }
            Rectangle { anchors.fill: parent; color: line.here ? Tui.cursorRow : "transparent" }
            Row {
                x: Tui.cw * 2
                spacing: Tui.cw * 2
                Repeater {
                    id: fields
                    model: ["title", "command", "interval"]
                    TField {
                        id: cell
                        required property string modelData
                        required property int index
                        width: root.wide[cell.index] * Tui.cw
                        prompt: ""
                        name: root.heads[cell.index]
                        raw: true
                        text: String(line.item[cell.modelData] ?? "")
                        placeholder: cell.modelData === "command" ? "sensors | tail -5" : ""
                        input.activeFocusOnTab: false
                        input.onActiveFocusChanged: {
                            if (input.activeFocus) { root.pointed(); root.at = line.index; root.field = cell.index }
                            else cell.keep()
                        }
                        function keep(): void {
                            const value = cell.modelData === "interval" ? Math.max(1, Math.round(Number(cell.text)) || 30) : cell.text.trim()
                            if (value !== line.item[cell.modelData]) root.put(line.index, cell.modelData, value)
                        }
                        onEntered: { cell.keep(); keys.forceActiveFocus() }
                        Keys.onTabPressed: line.pass(cell.index + 1)
                        Keys.onBacktabPressed: line.pass(cell.index - 1)
                        Keys.onEscapePressed: { cell.text = String(line.item[cell.modelData] ?? ""); keys.forceActiveFocus() }
                        Rectangle { z: -1; y: Tui.ch - 1; width: parent.width; height: 1; color: cell.input.activeFocus ? Tui.accent : line.here && root.field === cell.index ? Tui.soft : Tui.line }
                    }
                }
            }
            TButton { anchors.right: parent.right; plain: true; focusable: false; danger: true; label: "x"; name: Translation.tr("Remove"); onClicked: root.remove(line.index) }
        }
    }
    TButton {
        x: Tui.cw * 2
        y: (root.commands.length + 1) * Tui.ch
        focusable: false
        label: Translation.tr("Add a command")
        on: root.active && root.at === root.rows - 1
        onClicked: { root.pointed(); root.add() }
    }
}
