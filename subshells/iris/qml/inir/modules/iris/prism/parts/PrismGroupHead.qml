import QtQuick
import inir.services
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.controls

// A group's head, said once (his 11-18: "Signal" over "Signal" was a basic error of hierarchy). The group's name, and
// under it what the group is for, taken from its master row: the first row named as the group (Clock › Clock), or the
// group's only row. A master that is a switch stands at the head's end and turns the whole group on or off; any other
// master gives the head its words and keeps only its control below (PrismSection.headlessKey).
Item {
    id: root
    property bool ready: false
    readonly property bool reading: root.visible || !root.ready
    Component.onCompleted: root.ready = true
    // { title, rows }
    property var entry: ({ title: "", rows: [] })
    // The page's own head is bigger than a group's.
    property real size: PrismTheme.head
    property real glow: 0
    property color voice: PrismTheme.accentInk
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
    // A group whose master went to the page's lead (PrismLead) promotes no other row to its head.
    readonly property var master: root.leadMaster !== null || root.rows.length === 0 ? null
        : root.same(root.rows[0].label, root.title) || root.enabler(root.rows[0]) || root.rows.length === 1 ? root.rows[0] : null
    readonly property bool masterSwitch: root.master !== null && String(root.master.kind) === "switch"
    // The rows under the head: a master switch lives in the head; another master stays, without its name.
    readonly property var bodyRows: root.masterSwitch ? root.rows.slice(1) : root.rows
    readonly property string headlessKey: root.master !== null && !root.masterSwitch ? String(root.master.key ?? "") : ""
    readonly property string line: {
        const said = root.master ?? root.leadMaster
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
        const row = root.master ?? root.leadMaster
        root.retained.note = row ? PrismModel.note(row) || (PrismModel.locked(row) ? Translation.tr("Unavailable") : "") : ""
        return root.retained.note
    }

    readonly property var leadMaster: root.entry?.lead ?? null
    readonly property bool on: {
        if (!root.reading) return root.retained.on
        const _ = PrismModel.revision
        root.retained.on = root.masterSwitch ? Boolean(PrismModel.read(root.master)) : root.leadMaster ? Boolean(PrismModel.read(root.leadMaster)) : true
        return root.retained.on
    }

    // A group that shows part of another page leads to the whole of it.
    readonly property var more: root.entry?.more ?? null
    readonly property Item ending: root.masterSwitch ? toggle : root.more ? rest : null

    implicitHeight: Math.max(words.implicitHeight, root.ending ? root.ending.height : 0)

    Column {
        id: words
        width: parent.width - (root.ending ? root.ending.width + PrismTheme.dp(16) : 0)
        spacing: PrismTheme.dp(3)
        PrismText {
            id: name
            width: parent.width
            text: Translation.tr(root.title)
            color: root.glow > 0 ? Qt.tint(PrismTheme.ink, Qt.alpha(root.voice, root.glow)) : PrismTheme.ink
            font.pixelSize: root.size
            font.weight: Font.DemiBold
            font.letterSpacing: -root.size * 0.012
            wrapMode: Text.WordWrap
            maximumLineCount: undefined
            elide: Text.ElideNone
        }
        PrismText {
            visible: text.length > 0
            width: parent.width
            text: root.line
            prose: true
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
        anchors.right: parent.right
        y: Math.round((name.implicitHeight - height) / 2)
        tone: "quiet"
        text: Translation.tr("See all")
        Accessible.name: root.title + ", " + rest.text
        onClicked: {
            const to = root.more
            PrismState.go(to.page)
            if (to.group.length > 0) PrismState.pickGroup(to.page, to.group)
        }
    }
    PrismSwitch {
        id: toggle
        Accessible.name: Translation.tr(root.title)
        visible: root.masterSwitch
        anchors.right: parent.right
        y: Math.max(0, Math.round((name.implicitHeight - height) / 2))
        checked: root.on
        enabled: root.masterSwitch && !root.locked
        onToggled: value => PrismModel.write(root.master, value)
    }
}
