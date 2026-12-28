import QtQuick
import inir.services
import inir.modules.iris.components
import inir.modules.iris.style
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.controls

// A group's head: its name, and what it is for on hover. A master switch (the first row named as the group, or the
// group's only row) stands at the head's end and turns the whole group on or off. A choice named as its group is laid out
// under the head without saying the name twice (FolioSection.headlessKey); every other row keeps its own name.
Item {
    id: root
    property bool ready: false
    readonly property bool reading: root.visible || !root.ready
    Component.onCompleted: root.ready = true
    // { title, rows }
    property var entry: ({ title: "", rows: [] })
    property real size: PrismTheme.headline
    property real glow: 0
    readonly property real titleHeight: name.implicitHeight

    readonly property string title: String(root.entry?.title ?? "")
    readonly property var rows: Array.from(root.entry?.rows ?? [])
    // Two names built of the same words, in any order or number: "Shuffle wallpapers" and "Wallpaper shuffle".
    function echoes(a: string, b: string): bool {
        const words = text => String(text ?? "").toLowerCase().split(/[^a-z0-9]+/).filter(word => word.length > 2).map(word => word.replace(/s$/, "")).sort().join(" ")
        return words(a).length > 0 && words(a) === words(b)
    }
    // A group that opens on "Enable panel" is turned on by it: that switch is the group's, so it stands in the head.
    function enabler(row: var): bool { return String(row?.kind) === "switch" && /^enable\b/i.test(String(row?.label ?? "")) }
    function same(a: string, b: string): bool { return String(a ?? "").trim().toLowerCase() === String(b ?? "").trim().toLowerCase() }
    readonly property var master: root.rows.length === 0 ? null
        : root.same(root.rows[0].label, root.title) || root.enabler(root.rows[0]) || root.rows.length === 1 ? root.rows[0] : null
    readonly property bool masterSwitch: root.master !== null && String(root.master.kind) === "switch"
    // The rows under the head: a master switch lives in the head; another master stays, without its name.
    readonly property var bodyRows: root.masterSwitch ? root.rows.slice(1) : root.rows
    readonly property string headlessKey: root.master !== null && String(root.master.kind) === "choice" && root.same(root.master.label, root.title) ? String(root.master.key ?? "") : ""
    readonly property string line: {
        const said = root.master
        if (!said) return ""
        const about = String(said.spec?.description ?? said.detail ?? "")
        // Said once: a line the page's own head already says (Login › Login screen) is not said again under it.
        const bare = text => String(text ?? "").trim().replace(/[.]$/, "").toLowerCase()
        if (bare(about) === bare(PrismModel.page(String(said.page ?? ""))?.subtitle)) return ""
        // A master named otherwise than its group says its own name first: Badges › "Unread counts: the colour of…".
        // A name that only turns the group's round (Wallpaper shuffle › Shuffle wallpapers) adds nothing, so it goes.
        return root.same(said.label, root.title) || root.echoes(said.label, root.title) || root.enabler(said) || about.length === 0 ? Translation.tr(about)
            : Translation.tr(String(said.label)) + " · " + Translation.tr(about)
    }
    readonly property var retained: ({ note: "", on: true, locked: false })
    readonly property bool locked: {
        if (!root.reading) return root.retained.locked
        root.retained.locked = root.masterSwitch && PrismModel.locked(root.master)
        return root.retained.locked
    }
    readonly property string note: {
        if (!root.reading) return root.retained.note
        const _ = PrismModel.revision
        const row = root.master
        root.retained.note = row ? PrismModel.note(row) || (PrismModel.locked(row) ? Translation.tr("Unavailable") : "") : ""
        return root.retained.note
    }

    readonly property bool on: {
        if (!root.reading) return root.retained.on
        const _ = PrismModel.revision
        root.retained.on = root.masterSwitch ? Boolean(PrismModel.read(root.master)) : true
        return root.retained.on
    }

    // A group that shows part of another page leads to the whole of it.
    readonly property var more: root.entry?.more ?? null
    readonly property Item ending: root.masterSwitch ? toggle : root.more ? rest : null

    // Where the page has room the name stands in its margin and the rows beside it: what the head holds of its own (the
    // group's switch) is then the first line of those rows.
    property real margin: 0
    readonly property bool beside: root.margin > 0
    readonly property bool alone: root.masterSwitch && root.bodyRows.length === 0
    readonly property real lineHeight: root.beside || root.alone ? PrismTheme.dp(44) : 0
    // The rows start under it, or beside it.
    readonly property real taken: root.masterSwitch || !root.beside ? Math.max(root.beside ? 0 : words.implicitHeight, root.lineHeight) : 0
    implicitHeight: Math.max(words.y + words.implicitHeight + (rest.visible && root.beside ? rest.height : 0), root.lineHeight, root.ending && !root.beside ? root.ending.height : 0)

    Column {
        id: words
        y: root.lineHeight > 0 ? Math.max(0, Math.round((root.lineHeight - name.implicitHeight) / 2)) : 0
        width: root.beside ? root.margin - PrismTheme.dp(24) : parent.width - (root.ending ? root.ending.width + PrismTheme.dp(16) : 0)
        spacing: PrismTheme.dp(3)
        PrismText {
            id: name
            width: parent.width
            text: Translation.tr(root.title)
            Accessible.description: root.line
            HoverHandler { id: asked }
            PrismHint { say: root.line; extraVisibleCondition: asked.hovered }
            color: Qt.tint(PrismTheme.ink, Qt.alpha(IrisTone.spark, root.glow))
            font.pixelSize: root.size
            font.weight: Font.Bold
            font.letterSpacing: -root.size * 0.012
            wrapMode: Text.WordWrap
            maximumLineCount: undefined
            elide: Text.ElideNone
        }
        PrismText {
            visible: text.length > 0
            width: parent.width
            text: root.note
            prose: true
            font.weight: Font.Medium
        }
    }
    PrismPill {
        id: rest
        visible: root.more !== null && !root.masterSwitch
        width: implicitWidth
        height: implicitHeight
        x: root.beside ? 0 : parent.width - width
        y: root.beside ? words.y + words.height + PrismTheme.dp(2) : Math.round((name.implicitHeight - height) / 2)
        tone: "bare"
        text: Translation.tr("See all")
        Accessible.name: root.title + ", " + rest.text
        onClicked: {
            const to = root.more
            PrismState.go(to.page)
            if (to.group.length > 0) PrismState.pickGroup(to.page, to.group)
        }
    }
    PrismText {
        visible: root.beside && root.masterSwitch
        x: root.margin
        y: Math.round((root.lineHeight - height) / 2)
        text: root.on ? Translation.tr("On") : Translation.tr("Off")
        color: PrismTheme.ink2
        font.pixelSize: PrismTheme.row
        font.weight: Font.Medium
        Accessible.ignored: true
    }
    PrismSwitch {
        id: toggle
        Accessible.name: Translation.tr(root.title)
        visible: root.masterSwitch
        anchors.right: parent.right
        y: Math.round(((root.lineHeight > 0 ? root.lineHeight : name.implicitHeight) - height) / 2)
        checked: root.on
        enabled: root.masterSwitch && !root.locked
        onToggled: value => PrismModel.write(root.master, value)
    }
}
