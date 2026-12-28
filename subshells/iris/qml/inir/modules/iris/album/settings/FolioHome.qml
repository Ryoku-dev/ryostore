pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.iris.settings
import inir.modules.iris.style
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.controls

// Home's own part: the settings people touch every day as tracks, set as any group of the page: the name in the margin
// with Edit under it, the tracks beside. A press acts: a switch flips, a choice steps to the next, anything else opens its
// row. The list is the classic Home's (`iris.appearance.settingsHome`), so both Settings show the same; Edit takes
// tracks off and offers the daily ones to add, in place.
Item {
    id: root
    property bool ready: false
    readonly property bool reading: root.visible || !root.ready
    Component.onCompleted: root.ready = true
    signal reach(var row)
    property bool editing: false
    // The column the name keeps beside the tracks; none where the page is narrow and it stands over them.
    property real margin: 0
    implicitHeight: Math.max(head.height, grid.y + grid.implicitHeight)

    readonly property var retained: ({ ids: [] })
    readonly property var ids: {
        if (root.reading) root.retained.ids = Array.from(Config.options?.iris?.appearance?.settingsHome ?? IrisOptions.homeDefault).map(entry => String(entry))
        return root.retained.ids
    }
    // A live switch of the shell (Night Light, Game mode) or a row of Prism's pages; anything else is left out.
    readonly property var glyphs: ({ nightLight: "nightlight", gameMode: "sports_esports" })
    function tileOf(id: string): var {
        const live = IrisOptions.dailySwitches.find(entry => entry.id === id)
        if (live) return { id: id, live: live, label: live.label, glyph: root.glyphs[id] ?? "toggle_on", kind: "switch" }
        const row = PrismModel.find(id)
        return row && !PrismModel.virtual(row) ? { id: id, row: row, label: row.label, glyph: row.glyph ?? "tune", kind: row.kind } : null
    }
    readonly property var tiles: root.ids.map(id => root.tileOf(id)).filter(tile => tile !== null)
    readonly property var offered: IrisOptions.homeSuggested.filter(id => !root.ids.includes(id)).map(id => root.tileOf(id)).filter(tile => tile !== null)

    function isOn(tile: var): bool {
        if (tile.live) return Boolean(tile.live.state())
        return tile.kind === "switch" ? Boolean(PrismModel.read(tile.row)) : false
    }
    function says(tile: var): string {
        if (tile.live) return tile.live.state() ? Translation.tr("On") : Translation.tr("Off")
        return PrismModel.sayNow(tile.row)
    }
    function act(tile: var): void {
        if (tile.live) { tile.live.set(!tile.live.state()); return }
        const row = tile.row
        if (row.kind === "switch") { PrismModel.write(row, !Boolean(PrismModel.read(row))); return }
        const choices = PrismModel.choicesOf(row)
        if ((row.kind === "choice" || row.kind === "swatch") && choices.length > 1) {
            const at = choices.findIndex(entry => PrismModel.same(entry.value, PrismModel.read(row)))
            PrismModel.write(row, choices[(at + 1) % choices.length].value)
            return
        }
        root.reach(row)
    }
    function whereOf(tile: var): string {
        const page = PrismModel.page(tile.row?.page ?? tile.live?.section ?? "")
        return page ? Translation.tr(page.name) : ""
    }
    function setIds(list: var): void { Config.setNestedValue("iris.appearance.settingsHome", list) }

    Item {
        id: head
        width: root.margin > 0 ? root.margin - PrismTheme.dp(24) : root.width
        height: root.margin > 0 ? edit.y + edit.height : name.implicitHeight
        PrismText {
            id: name
            y: root.margin > 0 ? PrismTheme.dp(8) : 0
            width: root.margin > 0 ? parent.width : parent.width - edit.width - PrismTheme.dp(12)
            text: Translation.tr("Every day")
            font.pixelSize: PrismTheme.headline
            font.weight: Font.Bold
            font.letterSpacing: -PrismTheme.headline * 0.012
            wrapMode: Text.WordWrap
        }
        PrismPill {
            id: edit
            x: root.margin > 0 ? 0 : parent.width - width
            y: root.margin > 0 ? name.y + name.height + PrismTheme.dp(4) : 0
            tone: "bare"
            text: root.editing ? Translation.tr("Done") : Translation.tr("Edit")
            onClicked: root.editing = !root.editing
        }
    }

    GridLayout {
        id: grid
        x: root.margin
        y: root.margin > 0 ? 0 : head.height + PrismTheme.dp(6)
        width: root.width - x
        columnSpacing: PrismTheme.dp(28)
        rowSpacing: 0
        columns: Math.max(1, Math.min(3, Math.max(2, entries.count), Math.floor((width + columnSpacing) / (PrismTheme.dp(210) + columnSpacing))))

        Repeater {
            id: entries
            // Keyed by id (an offer apart): a write rebuilds the tile list, the tiles stay.
            model: ScriptModel {
                objectProp: "key"
                values: root.tiles.map(tile => Object.assign({ key: tile.id }, tile)).concat((root.editing ? root.offered : []).map(tile => Object.assign({ offer: true, key: "+" + tile.id }, tile)))
            }
            delegate: FolioTile {
                id: tile
                required property var modelData
                readonly property var retained: ({ on: false, says: "" })
                required property int index
                Layout.preferredWidth: Math.floor((grid.width + grid.columnSpacing) / grid.columns - grid.columnSpacing)
                Layout.fillHeight: true
                offer: Boolean(tile.modelData.offer)
                on: {
                    if (root && (tile.visible || !root.ready)) tile.retained.on = !tile.offer && root.isOn(tile.modelData)
                    return tile.retained.on
                }
                glyph: tile.modelData.glyph
                label: Translation.tr(tile.modelData.label)
                says: {
                    if (root && (tile.visible || !root.ready)) tile.retained.says = String(tile.offer ? root.whereOf(tile.modelData) : root.says(tile.modelData))
                    return tile.retained.says
                }
                isSwitch: tile.modelData.kind === "switch"
                removable: root.editing && !tile.offer
                onClicked: {
                    if (tile.offer) root.setIds(root.ids.concat([tile.modelData.id]))
                    else if (!root.editing) root.act(tile.modelData)
                }
                onRemoveClicked: root.setIds(root.ids.filter(id => id !== tile.modelData.id))
            }
        }
    }
}
