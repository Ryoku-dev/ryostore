pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.nihil.style
import inir.modules.nihil.state

// What was copied: the list, and the marked entry read in full under it in a panel of its own, beside it in the
// dashboard. The search keeps the keys: the arrows walk the rows, Enter copies the marked one and closes.
FocusScope {
    id: root

    property var screen: null
    property bool open: false
    property bool slim: false

    readonly property bool narrow: root.slim || root.width < NihilStyle.s(600)
    readonly property bool filled: Cliphist.entries.length > 0 || (Cliphist.pinned ?? []).length > 0
    readonly property real idealWidth: NihilStyle.s(400)
    // The list keeps six rows whatever the search finds, so the panel does not jump while words are typed.
    readonly property real idealHeight: sheet.inset * 2 + search.height + kinds.height + NihilStyle.s(16)
        + (root.filled ? (NihilStyle.s(42) * 6 + NihilStyle.s(10) + NihilStyle.s(150)) : NihilStyle.s(132))

    property string query: ""
    property string kind: "all"
    property bool armed: false

    readonly property var pins: {
        const words = root.query.trim().toLowerCase()
        if (root.kind === "image")
            return []
        return (Cliphist.pinned ?? [])
            .filter(text => words.length === 0 || String(text).toLowerCase().includes(words))
            .map(text => ({ pinned: true, text: text, entry: "" }))
    }
    readonly property var history: {
        if (root.kind === "pinned")
            return []
        const words = root.query.trim()
        const found = words.length > 0 ? Cliphist.fuzzyQuery(words) : Cliphist.entries
        return found.filter(entry => Cliphist.pinnedTextFor(entry).length === 0)
            .filter(entry => root.kind === "all" || Cliphist.entryIsImage(entry) === (root.kind === "image"))
            .map(entry => ({ pinned: false, text: "", entry: entry }))
    }
    readonly property var rows: [...root.pins, ...root.history]

    onOpenChanged: {
        if (!root.open)
            return
        root.query = ""
        root.kind = "all"
        root.armed = false
        search.clear()
        search.take()
        list.currentIndex = 0
        Cliphist.refresh()
    }

    // Ctrl+F: the search, with what is written chosen.
    function find(): void { search.take() }
    function use(row: var): void {
        if (!row)
            return
        if (row.pinned)
            Quickshell.clipboardText = row.text
        else
            Cliphist.copy(row.entry)
        GlobalStates.clipboardOpen = false
    }

    Timer {
        interval: 3000
        running: root.armed
        onTriggered: root.armed = false
    }

    Item {
        id: sheet

        readonly property real inset: NihilStyle.s(16)

        x: sheet.inset
        y: sheet.inset
        width: root.width - sheet.inset * 2
        height: root.height - sheet.inset * 2

        // With nothing to show, the list takes the whole page.
        Item {
            id: side
            width: plate.visible && !root.narrow ? Math.round(sheet.width * 0.46) : sheet.width
            height: plate.visible && root.narrow ? plate.y - NihilStyle.s(10) : sheet.height

            NField {
                id: search
                width: side.width
                height: NihilStyle.s(40)
                glyph: "search"
                placeholder: Translation.tr("Search what you copied")
                clearable: true
                onEdited: text => {
                    root.query = text
                    list.currentIndex = 0
                }
                onStepped: by => list.currentIndex = NihilStyle.clamp(list.currentIndex + by, 0, Math.max(0, list.count - 1))
                onEntered: root.use(root.rows[list.currentIndex])
            }

            NSegmented {
                id: kinds
                y: search.height + NihilStyle.s(8)
                width: side.width
                height: NihilStyle.s(30)
                options: [
                    { value: "all", label: Translation.tr("All") },
                    { value: "text", label: Translation.tr("Text") },
                    { value: "image", label: Translation.tr("Images") },
                    { value: "pinned", label: Translation.tr("Pinned") }
                ]
                current: root.kind
                onPicked: value => {
                    root.kind = value
                    list.currentIndex = 0
                }
            }

            ListView {
                id: list
                y: kinds.y + kinds.height + NihilStyle.s(8)
                width: side.width
                height: side.height - y
                clip: true
                spacing: NihilStyle.s(2)
                boundsBehavior: Flickable.StopAtBounds
                model: root.rows
                highlightFollowsCurrentItem: false
                onCurrentIndexChanged: list.positionViewAtIndex(list.currentIndex, ListView.Contain)

                delegate: ClipRow {
                    id: clip
                    required property var modelData
                    required property int index
                    width: list.width
                    row: clip.modelData
                    marked: list.currentIndex === clip.index
                    onUsed: root.use(clip.modelData)
                    onContainsMouseChanged: if (clip.containsMouse) list.currentIndex = clip.index
                }
            }

            NEmpty {
                anchors.centerIn: list
                visible: list.count === 0
                icon: root.query.length > 0 ? "search_off" : "clipboard"
                title: root.query.length > 0 ? Translation.tr("Nothing matches") : Translation.tr("Nothing copied yet")
                note: root.query.length > 0 ? Translation.tr("Try another word") : Translation.tr("What you copy lands here")
            }
        }

        // What the marked entry holds, and what can be done with it.
        Rectangle {
            id: plate

            readonly property var row: root.rows[list.currentIndex] ?? null
            readonly property real pad: NihilStyle.s(14)

            visible: !!plate.row
            x: root.narrow ? 0 : side.width + NihilStyle.s(14)
            y: root.narrow ? sheet.height - height : 0
            width: sheet.width - x
            height: root.narrow ? NihilStyle.s(150) : sheet.height
            radius: NihilStyle.radiusCard
            color: NihilStyle.fill

            ClipPreview {
                id: preview
                x: plate.pad
                y: plate.pad
                width: plate.width - plate.pad * 2
                height: plate.height - plate.pad * 2 - actions.height - NihilStyle.s(10)
                row: plate.row
                live: root.open
            }

            Item {
                id: actions
                x: plate.pad
                y: plate.height - plate.pad - height
                width: plate.width - plate.pad * 2
                height: NihilStyle.s(32)
                visible: plate.row !== null

                Row {
                    spacing: NihilStyle.s(6)
                    NButton {
                        height: actions.height
                        icon: "content_copy"
                        label: Translation.tr("Copy")
                        highlighted: true
                        onClicked: root.use(plate.row)
                    }
                    NButton {
                        height: actions.height
                        visible: plate.row !== null && (plate.row.pinned || Cliphist.isPinnable(plate.row.entry))
                        icon: "pin"
                        label: plate.row?.pinned ? Translation.tr("Unpin") : Translation.tr("Pin")
                        onClicked: plate.row.pinned ? Cliphist.unpin(plate.row.text) : Cliphist.pinEntry(plate.row.entry)
                    }
                    NButton {
                        width: actions.height
                        height: actions.height
                        visible: plate.row !== null && !plate.row.pinned
                        icon: "delete"
                        Accessible.name: Translation.tr("Delete")
                        onClicked: Cliphist.deleteEntry(plate.row.entry)
                    }
                }
                NButton {
                    anchors.right: parent.right
                    height: actions.height
                    visible: Cliphist.entries.length > 0
                    icon: "delete_sweep"
                    label: root.armed ? Translation.tr("Clear all") : ""
                    tone: "transparent"
                    Accessible.name: Translation.tr("Clear all")
                    onClicked: {
                        if (!root.armed) {
                            root.armed = true
                            return
                        }
                        root.armed = false
                        Cliphist.wipe()
                    }
                }
            }
        }
    }
}
