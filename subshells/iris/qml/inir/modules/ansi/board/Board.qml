pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.ansi.style
import inir.modules.ansi.state
import "../style/KeySigns.js" as KeySigns

// The tiled board: the panes of one page, and the status line under them with the rest.
FocusScope {
    id: root

    property bool open: false
    property bool naming: false
    property bool adding: false     // choosing what a new page starts as
    signal finished()

    readonly property int cols: Tui.cols(root.width)
    readonly property int rows: Tui.rows(root.height) - 1
    readonly property var reveals: tiles.reveals

    onOpenChanged: if (root.open) { tiles.reset(); tiles.editing = AnsiState.arranging; AnsiState.arranging = false; root.naming = false; root.adding = false; root.take() }
    Component.onCompleted: root.take()
    function take(): void { tiles.take() }
    function show(page: int): void { tiles.reset(); AnsiState.setPage(page) }
    function turn(by: int): void { root.show(AnsiState.page + by) }

    // The keys of the pages, over whatever the pane in focus would do with them.
    function paged(event: var): bool {
        const ctrl = (event.modifiers & Qt.ControlModifier) !== 0
        if (ctrl && (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab)) { root.turn(event.key === Qt.Key_Backtab || event.modifiers & Qt.ShiftModifier ? -1 : 1); return true }
        if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9 && (tiles.editing || event.modifiers & Qt.AltModifier)) {
            if (event.key - Qt.Key_1 < AnsiState.pages.length) root.show(event.key - Qt.Key_1)
            return true
        }
        if (!tiles.editing || ctrl) return false
        switch (event.text) {
        case "n": root.adding = true; return true
        case "r": root.naming = true; name.text = AnsiState.pages[AnsiState.page].name; name.take(); return true
        case "d": tiles.at = 0; AnsiState.removePage(AnsiState.page); return true
        case "[": root.turn(-1); return true
        case "]": root.turn(1); return true
        }
        return false
    }
    // What the panes left alone.
    function rest(event: var): bool {
        if (event.key === Qt.Key_Escape) { root.finished(); return true }
        switch (event.text) {
        case "q": root.finished(); return true
        case "[": root.turn(-1); return true
        case "]": root.turn(1); return true
        }
        const page = event.text >= "1" && event.text <= "9" ? Number(event.text) - 1 : -1
        if (page < 0 || page >= AnsiState.pages.length) return false
        root.show(page)
        return true
    }
    // One step out of whatever is open here: a press beside the board does only that.
    function stepOut(): bool {
        if (!root.naming && !root.adding) return tiles.back()
        root.naming = false
        root.adding = false
        root.take()
        return true
    }
    function pressed(event: var): bool { return root.paged(event) || tiles.pressed(event) || root.rest(event) }
    Keys.onPressed: event => event.accepted = root.rest(event)

    Tiles {
        id: tiles
        width: root.width
        height: root.rows * Tui.ch
        focus: true
        open: root.open
        stored: AnsiState.tree
        hints: Config.options?.ansi?.board?.hints ?? true
        first: event => root.paged(event)
        onWritten: tree => AnsiState.writeTree(tree)
        onFinished: root.finished()
    }

    // The status line: the pages as tmux keeps its windows.
    TReveal {
        id: foot
        y: root.rows * Tui.ch
        width: root.cols * Tui.cw
        height: Tui.ch
        open: root.open
        readonly property alias region: foot.region
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        Rectangle { anchors.fill: parent; color: Tui.ground }
        WheelHandler {
            property real travel: 0
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => { travel += event.angleDelta.y; if (Math.abs(travel) < 120) return; root.turn(travel < 0 ? 1 : -1); travel = 0 }
        }
        Row {
            visible: !root.naming
            Repeater {
                model: AnsiState.pages.length
                TButton {
                    required property int index
                    plain: true
                    raw: true
                    focusable: false
                    label: (index + 1) + ":" + (AnsiState.pages[index]?.name ?? "")
                    on: index === AnsiState.page
                    onClicked: root.show(index)
                }
            }
            TButton { visible: tiles.editing; plain: true; raw: true; focusable: false; label: "+"; name: Translation.tr("New page"); onClicked: root.adding = true }
        }
        TField {
            id: name
            visible: root.naming
            x: Tui.cw
            width: parent.width / 2
            prompt: Tui.say(Translation.tr("Page name")) + ": "
            onEntered: { AnsiState.renamePage(AnsiState.page, text); root.naming = false; root.take() }
            Keys.onEscapePressed: { root.naming = false; root.take() }
        }
        Row {
            anchors.right: parent.right
            TText {
                id: told
                visible: (Config.options?.ansi?.board?.hints ?? true) && root.cols >= 96
                elide: Text.ElideNone
                say: Tui.say(tiles.editing ? tiles.told || "a " + Translation.tr("Add") + "  m " + Translation.tr("Module") + "  u " + Translation.tr("Undo") + "  n " + Translation.tr("New page") + "  r " + Translation.tr("Rename") + "  d " + Translation.tr("Delete page")
                    : "tab " + Translation.tr("Next pane") + "  z " + Translation.tr("Zoom") + (AnsiState.pages.length > 1 ? "  1-" + AnsiState.pages.length + " " + Translation.tr("Page") : "")) + "  "
                color: Tui.dim
                THints { anchors.fill: parent; words: told.say; onHinted: (words, sign) => { const press = KeySigns.event(sign); if (press) root.pressed(press) } }
            }
            TButton { focusable: false; hot: "e"; label: tiles.editing ? Translation.tr("Done") : Translation.tr("Edit"); on: tiles.editing; onClicked: { tiles.editing = !tiles.editing; root.take() } }
        }
    }

    MouseArea { anchors.fill: parent; z: 5; visible: root.adding; acceptedButtons: Qt.AllButtons; onPressed: root.adding = false; onWheel: wheel => wheel.accepted = true }
    Loader {
        active: root.adding
        z: 6
        onActiveChanged: if (!active) root.take()
        x: Tui.snapW((root.width - width) / 2)
        y: Tui.snapH(Math.max(0, (root.rows * Tui.ch - height) / 2))
        width: Tui.cw * (Math.max(1, Math.min(4, Math.floor((root.cols - 2) / 24))) * 24 + 2)
        sourceComponent: PagePicker {
            onPicked: page => { tiles.reset(); AnsiState.addPage(page); root.adding = false }
            onFinished: root.adding = false
        }
    }
}
