pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.ansi.style

// A page of options as one list with one cursor. A section may be a whole group of the compositor's settings, as Niri or
// Umbriel can do them now, or a block of its own: what the bar holds, or the person's commands.
TList {
    id: root

    required property var host
    property var sections: []
    property bool housed: true      // its rows say whether they are on Home
    readonly property var option: root.currentItem?.body?.option ?? null
    // Which of the sections the row in hand is in.
    readonly property int section: parseInt(root.entries[root.currentIndex]?.uid ?? "-1")
    function showSection(at: int): void {
        const head = root.entries.findIndex(entry => entry.uid === at + ":head")
        if (head < 0) return
        root.currentIndex = root.entries.findIndex((entry, i) => i > head && !root.passes(i))
        root.positionViewAtIndex(head, ListView.Beginning)
    }
    readonly property string help: root.currentItem?.body?.help ?? ""

    readonly property var entries: {
        const list = []
        root.sections.forEach((section, i) => {
            const rows = root.host.sectionRows(section)
            const block = section.arrange ? "arrange" : section.commands ? "commands" : section.calendars ? "calendars" : section.autostart ? (Autostart.isNiri ? "autostart" : "") : section.own ? "own" : section.sound && rows.length > 0 ? "sound" : ""
            const jay = CompositorConfig.jayActive && (section.screenPicker || section.group === "Layout")
            if (rows.length === 0 && block.length === 0 && !jay) return
            if (list.length > 0) list.push({ uid: i + ":gap", kind: "gap" })
            if (section.title) list.push({ uid: i + ":head", kind: "head", title: section.raw ? section.title : Translation.tr(section.title), note: section.note ?? "" })
            if (jay) list.push({ uid: i + ":jay", kind: "jay" })
            if (section.screenPicker) list.push({ uid: i + ":outputs", kind: "outputs" })
            if (section.screenPicker) list.push({ uid: i + ":keep", kind: "keep" })
            if (block.length > 0) list.push({ uid: i + ":" + block, kind: block, own: section.own })
            for (const row of rows) list.push({ uid: i + ":" + (row.spec ? row.spec.comp + "." + row.spec.key : row.widgetSpec ? (row.widgetSpec.widget ?? "") + "." + (row.widgetSpec.key ?? row.widgetSpec.path ?? "") + row.label : (row.key ?? row.act)), kind: "row", row: row })
        })
        return list
    }
    passes: index => ["gap", "head", "jay", "own", "sound"].includes(root.entries[index]?.kind ?? "gap") || root.entries[index]?.kind === "outputs" && CompositorConfig.outputs.length < 2 || root.entries[index]?.kind === "keep" && CompositorConfig.pending === null
    model: ScriptModel { values: root.entries; objectProp: "uid" }
    active: root.activeFocus
    activeFocusOnTab: true
    // Rows are tall and full of controls: only the ones a page away wait built.
    cacheBuffer: Math.round(root.height)
    reuseItems: false
    Keys.onPressed: event => {
        const leap = event.modifiers & Qt.ControlModifier ? (event.key === Qt.Key_Down ? 1 : event.key === Qt.Key_Up ? -1 : 0) : 0
        event.accepted = leap !== 0 ? root.leap(leap) : root.key(event)
    }
    // To the first row of the next section, or of this one and then the one before.
    function leap(by: int): bool {
        const heads = []
        root.entries.forEach((entry, i) => { if (entry.kind === "head") heads.push(i) })
        const now = heads.filter(at => at < root.currentIndex).length - 1
        const inside = now >= 0 && root.entries.slice(heads[now] + 1, root.currentIndex).some((entry, i) => !root.passes(heads[now] + 1 + i))
        const to = heads[by > 0 ? now + 1 : inside ? now : now - 1]
        if (to !== undefined) root.showSection(parseInt(root.entries[to].uid))
        return true
    }
    // What the list is about: another page or another search starts from its first row.
    property string topic: ""
    onTopicChanged: { if (root.begun.length > 0) root.kept = null; later.begin = true; later.restart() }
    onEntriesChanged: later.restart()
    // Once the rows are in; it goes with the page, where a delayed call outlived it.
    Timer { id: later; property bool begin: false; interval: 0; onTriggered: { if (!root.land()) { if (later.begin || root.untouched()) root.start(); else root.settle() } later.begin = false } }
    // Where it was left: the row in hand and the one at the top. Rows that are read late are waited for a moment.
    property var kept: null
    function place(): var { return { row: root.entries[root.currentIndex]?.uid ?? "", top: root.entries[Math.max(0, root.indexAt(Tui.cw, root.contentY + 1))]?.uid ?? "" } }
    function resume(at: var): void { root.kept = at; later.restart() }
    function land(): bool {
        const row = root.kept ? root.entries.findIndex(entry => entry.uid === root.kept.row) : -1
        if (row < 0) return false
        root.currentIndex = row
        root.positionViewAtIndex(Math.max(0, root.entries.findIndex(entry => entry.uid === root.kept.top)), ListView.Beginning)
        root.positionViewAtIndex(row, ListView.Contain)
        return true
    }
    Timer { running: root.kept !== null; interval: 1200; onTriggered: root.kept = null }
    // A row that left takes the cursor to the nearest one.
    function settle(): void {
        if (root.entries.length === 0 || !root.passes(root.currentIndex)) return
        for (let by = 1; by < root.entries.length; by++) for (const at of [root.currentIndex - by, root.currentIndex + by])
            if (at >= 0 && at < root.entries.length && !root.passes(at)) { root.currentIndex = at; return }
    }
    Component.onCompleted: root.start()
    function start(): void { const first = root.entries.findIndex((entry, i) => !root.passes(i)); root.currentIndex = Math.max(0, first); root.begun = root.entries[root.currentIndex]?.uid ?? ""; root.positionViewAtBeginning() }
    // Still where the page began, and rows that were being read came in before it.
    property string begun: ""
    function untouched(): bool { return root.begun === root.entries[root.currentIndex]?.uid && root.entries.findIndex((entry, i) => !root.passes(i)) < root.currentIndex }
    // The first row brings the head over it back in sight.
    onCurrentIndexChanged: if (root.entries.slice(0, root.currentIndex).every((entry, i) => root.passes(i))) root.positionViewAtBeginning()

    delegate: FocusScope {
        id: cell
        required property var modelData
        required property int index
        readonly property bool here: root.currentIndex === cell.index
        readonly property alias body: body.item
        focus: cell.here
        width: root.width - Tui.cw
        height: body.item?.implicitHeight ?? Tui.ch
        Loader {
            id: body
            focus: true
            width: parent.width
            sourceComponent: ({ head: head, row: row, gap: gap, arrange: arrange, commands: commands, calendars: calendars, autostart: autostart, keep: keep, outputs: outputs, jay: jay, own: own, sound: sound })[cell.modelData.kind] ?? null
        }
        Component { id: gap; Item { implicitHeight: Tui.ch } }
        Component { id: head; Item {
            implicitHeight: Tui.ch
            TText { id: words; x: Tui.cw * 2; width: Math.min(implicitWidth, parent.width - x); label: true; say: cell.modelData.title; color: Tui.accent; font.bold: true }
            Rectangle { x: words.x + words.width + Tui.cw; y: Math.floor(Tui.ch / 2); width: Math.max(0, parent.width - x - Tui.cw); height: 1; color: Tui.line }
        } }
        Component { id: row; OptionRow {
            focus: true
            row: cell.modelData.row
            host: root.host
            housed: root.housed
            here: cell.here
            active: root.active
            onPointed: root.currentIndex = cell.index
        } }
        Component { id: own; Item {
            implicitHeight: controls.implicitHeight
            Loader { id: controls; x: Tui.cw * 2; width: parent.width - x; sourceComponent: cell.modelData.own }
        } }
        // The wallpaper as the options under it leave it, with what plays or, in silence, with a made up song.
        Component { id: sound; Item {
            implicitHeight: Tui.ch * 9
            TPicture { id: below; x: Tui.cw * 2; width: Tui.snapW(parent.width - x - Tui.cw); height: Tui.ch * 8; source: Wallpapers.effectiveWallpaperUrl; kind: Tui.wallpaper; grain: Tui.wallpaperGrain; answers: false }
            TAlive { anchors.fill: below; written: below; motion: "sound"; strength: Tui.wallpaperStrength; sample: !MprisController.isPlaying }
        } }
        Component { id: arrange; BarArrangement { focus: true; host: root.host; active: cell.here && root.active; onPointed: root.currentIndex = cell.index } }
        Component { id: commands; CommandsEditor { focus: true; active: cell.here && root.active; onPointed: root.currentIndex = cell.index } }
        Component { id: calendars; CalendarsEditor { focus: true; active: cell.here && root.active; onPointed: root.currentIndex = cell.index } }
        Component { id: autostart; AutostartEditor { focus: true; active: cell.here && root.active; onPointed: root.currentIndex = cell.index } }
        // Which screen the rows under it set.
        Component { id: outputs; ScreensDesk { focus: true; active: cell.here && root.active; onPointed: root.currentIndex = cell.index } }
        // A screen change that may have left nothing to see goes back by itself unless it is kept.
        Component { id: keep; Item {
            visible: CompositorConfig.pending !== null || CompositorConfig.jayActive && CompositorConfig.error.length > 0
            implicitHeight: visible ? Tui.ch : 0
            Rectangle { anchors.fill: parent; color: Qt.alpha(Tui.yellow, 0.16) }
            TText { x: Tui.cw * 2; width: parent.width - answers.width - Tui.cw * 4; color: Tui.yellow; say: CompositorConfig.pending === null ? CompositorConfig.error : Translation.tr("Keep this display setting? It goes back in %1 s.").arg(CompositorConfig.secondsLeft) }
            Row {
                id: answers
                visible: CompositorConfig.pending !== null
                anchors.right: parent.right
                TButton { focus: true; label: Translation.tr("Keep"); onClicked: CompositorConfig.keepDisplay() }
                TButton { label: Translation.tr("Revert"); onClicked: CompositorConfig.revertDisplay() }
            }
        } }
        Component { id: jay; Column {
            TText { x: Tui.cw * 2; width: cell.width - x; wrapMode: Text.Wrap; say: CompositorConfig.jayCompatibility; color: Tui.soft }
            TButton { x: Tui.cw * 2; label: Translation.tr("Control Center"); onClicked: CompositorConfig.openJayControlCenter() }
        } }
    }
}
