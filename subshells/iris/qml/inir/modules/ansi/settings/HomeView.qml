pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.ansi.board
import inir.modules.ansi.modules
import inir.modules.ansi.style
import "Options.js" as Options
import "../state/Layouts.js" as Layouts
import "../style/KeySigns.js" as KeySigns

// Where Settings opens: who sits here, the families, and under them panes tiled as the board's are, that the person
// adds, fills and moves the same way.
FocusScope {
    id: root

    required property var host
    signal pageAsked(string id)
    readonly property var opts: Config.options?.ansi?.home
    readonly property bool editing: tiles.editing
    property bool dressing: false   // the header's options are open
    property bool laying: false     // the layouts are
    readonly property var option: root.dressing ? sheet.item?.option ?? null : families.activeFocus || root.editing ? null : tiles.pane?.option ?? null
    readonly property string help: families.activeFocus ? families.help : root.editing ? tiles.told || Translation.tr("Drop a pane in the middle of another to swap them, on an edge to stand beside it. Arrows choose, Shift resizes, Ctrl moves.") : tiles.pane?.help ?? ""
    function edit(): void { root.dressing = false; root.laying = false; tiles.zoomed = false; tiles.choosing = false; tiles.editing = !tiles.editing; tiles.take() }
    function back(): bool {
        if (root.dressing || root.laying) { root.dressing = false; root.laying = false; return true }
        return tiles.back()
    }
    function pressed(event: var): bool {
        if (!tiles.editing || event.modifiers & (Qt.ControlModifier | Qt.AltModifier)) return false
        if (event.text === "h") { root.dressing = true; return true }
        if (event.text === "l") { root.laying = true; return true }
        return false
    }
    // A key of the lower line, pressed there.
    function hinted(sign: string): void {
        const press = KeySigns.event(sign)
        if (!press) return
        if (press.key === Qt.Key_Escape) { root.back(); return }
        while ((root.dressing || root.laying || tiles.choosing || tiles.asking) && root.back()) {}
        if (!root.pressed(press)) tiles.pressed(press)
    }

    readonly property int rows: Tui.rows(root.height)
    readonly property int cols: Tui.cols(root.width)
    readonly property int headRows: root.opts?.head === "none" ? 2 : root.opts?.head !== "low" && root.rows >= 36 ? 12 : root.rows >= 26 ? 9 : 7
    readonly property bool named: root.opts?.families ?? true
    readonly property int bodyRow: root.headRows + (root.named ? Tui.rows(families.height) + 1 : 0)

    HomeHead {
        id: head
        visible: root.opts?.head !== "none"
        width: parent.width
        height: Math.max(7, root.headRows) * Tui.ch
        host: root.host
        THand {
            id: headHand
            anchors.fill: parent
            visible: root.editing
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            Accessible.ignored: true
            onClicked: root.dressing = !root.dressing
            Rectangle { anchors.fill: parent; visible: headHand.over || root.dressing; color: Qt.alpha(Tui.accent, 0.15) }
        }
    }
    TText { visible: !head.visible; x: Tui.cw * 2; label: true; say: Translation.tr("Home"); font.bold: true; color: Tui.fg }
    Row {
        visible: root.editing
        z: 1
        anchors { right: parent.right; rightMargin: Tui.cw }
        y: (head.visible ? root.headRows - 1 : 1) * Tui.ch
        TButton { focusable: false; hot: "a"; label: Translation.tr("Add"); onClicked: { root.dressing = false; root.laying = false; tiles.add() } }
        TButton { focusable: false; hot: "u"; label: Translation.tr("Undo"); enabled: tiles.past.length > 0; onClicked: tiles.undo() }
        TButton { focusable: false; hot: "h"; label: Translation.tr("Header"); on: root.dressing; onClicked: root.dressing = !root.dressing }
        TButton { focusable: false; hot: "l"; label: Translation.tr("Layouts"); on: root.laying; onClicked: root.laying = !root.laying }
    }
    FamilyLine {
        id: families
        visible: root.named
        x: Tui.cw * 2
        y: root.headRows * Tui.ch
        width: root.width - x
        // Part of the header while it is arranged: its switch is there.
        enabled: !root.editing
        opacity: root.editing ? 0.45 : 1
    }
    Tiles {
        id: tiles
        z: tiles.choosing || tiles.asking ? 3 : 0     // over that press, its own is under its menu
        x: Tui.cw
        y: root.bodyRow * Tui.ch
        width: (root.cols - 1) * Tui.cw
        height: (root.rows - root.bodyRow) * Tui.ch
        focus: true
        loops: false
        ground: false
        part: ""
        leastCols: 26
        leastRows: 6
        offered: ModuleList.home
        within: root
        stored: Layouts.homeOf(root.opts?.tree)
        first: event => root.pressed(event)
        onWritten: tree => Config.setNestedValue("ansi.home.tree", tree)
    }

    // A press beside what is open only closes it.
    MouseArea {
        anchors.fill: parent
        z: 2
        visible: root.dressing || root.laying || tiles.choosing || tiles.asking
        acceptedButtons: Qt.AllButtons
        onPressed: root.back()
        onWheel: wheel => wheel.accepted = true
    }
    Loader {
        id: sheet
        active: root.dressing
        z: 2
        x: Tui.cw
        y: root.headRows * Tui.ch
        width: Math.min(root.cols - 1, 100) * Tui.cw
        height: Math.min(root.rows - root.headRows, 22) * Tui.ch
        onLoaded: item.forceActiveFocus()
        onActiveChanged: if (!active) tiles.take()
        sourceComponent: FocusScope {
            readonly property alias option: page.option
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
            TFrame {
                anchors.fill: parent
                ground: true
                groundColor: Tui.bg
                focused: true
                padX: 0
                title: Translation.tr("Header")
                footerRight: "esc " + Tui.say(Translation.tr("Done"))
                pressable: true
                onHinted: root.back()
                OptionsPage { id: page; anchors.fill: parent; focus: true; host: root.host; sections: [{ title: "", rows: Options.find("home").sections[0].rows }] }
            }
        }
    }
    Loader {
        id: shelf
        active: root.laying
        z: 2
        readonly property var homes: Layouts.homesWith(root.opts?.kept, tiles.tree)
        x: Tui.snapW((root.width - width) / 2)
        y: Math.max(0, Math.min(root.bodyRow, root.rows - Tui.rows(height))) * Tui.ch
        width: Tui.cw * (Math.max(1, Math.min(homes.length, 4, Math.floor((root.cols - 2) / 24))) * 24 + 2)
        height: Math.min(item?.implicitHeight ?? 0, root.rows * Tui.ch)
        onActiveChanged: if (!active) tiles.take()
        sourceComponent: PagePicker {
            title: Translation.tr("Layouts")
            templates: shelf.homes
            onKept: home => Config.setNestedValue("ansi.home.kept", Array.from(root.opts?.kept ?? []).concat([{ root: home }]))
            onDropped: own => Config.setNestedValue("ansi.home.kept", Array.from(root.opts?.kept ?? []).filter((item, i) => i !== own))
            onPicked: home => { tiles.at = 0; tiles.write(home.root); root.laying = false }
            onFinished: root.laying = false
        }
    }
}
