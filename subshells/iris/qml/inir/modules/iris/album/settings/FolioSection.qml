import QtQuick
import Quickshell
import inir.services
import inir.modules.iris.settings
import inir.modules.iris.style
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.controls

// A group's rows, bare on the page: a hairline between lines and nothing round them, beside the group's name (FolioGroup). One setting to a line, its
// name at the left and its control at the right, so the eye runs down one edge of each. A part of the group is a run
// of its own under its caption.
Item {
    id: root
    property bool ready: false
    readonly property bool reading: root.visible || !root.ready
    Component.onCompleted: root.ready = true
    property string title: ""
    property var rows: []
    property bool editable: true
    property bool searchResults: false
    property string flashPath: ""
    // Search and Changes: a press on a row's name opens it where it lives.
    signal reach(var row)
    // The group's master row, whose name the head already says: it shows its control alone.
    property string headlessKey: ""

    readonly property real inner: root.width
    readonly property real controlWidth: root.compact ? root.inner : Math.min(PrismTheme.dp(300), root.inner * 0.4)
    // A folder on the shelf: too narrow for a control beside its name.
    property bool compact: false

    readonly property var retained: ({ lines: [] })
    readonly property var lines: {
        if (!root.reading) return root.retained.lines
        const out = []
        const list = root.rows
        for (let i = 0; i < list.length; i++) {
            const row = list[i]
            out.push({ key: row.key, row: row })
        }
        // Where a run starts and ends: a part is a run of its own.
        const partOf = line => String(line.row.spec?.part ?? "")
        for (let i = 0; i < out.length; i++) {
            out[i].opens = i === 0 || !root.searchResults && partOf(out[i]) !== partOf(out[i - 1])
            if (i > 0) out[i - 1].closes = out[i].opens
            out[i].closes = i === out.length - 1
        }
        const previous = root.retained.lines
        let same = out.length === previous.length
        for (let i = 0; i < out.length; i++) {
            const a = out[i], b = previous[i]
            if (b && a.key === b.key && a.row === b.row && a.opens === b.opens && a.closes === b.closes) out[i] = b
            else same = false
        }
        if (same) return previous
        root.retained.lines = out
        return out
    }

    implicitHeight: body.implicitHeight

    Column {
        id: body
        width: root.width

        // A write changes Config.revision and with it every row list; the model keys lines by their rows' `key` so a
        // value changing keeps every row's delegate (a plain array rebuilt the whole page on each click, and a handler
        // still running in a row that was gone read "root is not defined").
        Repeater {
            model: ScriptModel { objectProp: "key"; values: root.lines }
            delegate: Column {
                id: entry
                required property var modelData
                required property int index
                width: body.width
                spacing: 0
                readonly property string part: String(entry.modelData.row.spec?.part ?? "")
                // A search's hits come from many groups: a part's caption there would name one group's inside.
                // A part named as its folder already is says nothing twice.
                readonly property bool partStarts: !root.searchResults && entry.part.length > 0 && entry.part !== root.title && entry.modelData.opens
                Item { visible: entry.modelData.opens && entry.index > 0 && !entry.partStarts; width: 1; height: PrismTheme.dp(8) }
                PrismText {
                    visible: entry.partStarts
                    x: 0
                    topPadding: PrismTheme.dp(entry.index === 0 ? 0 : 16)
                    bottomPadding: PrismTheme.dp(8)
                    width: parent.width - 2 * x
                    text: Translation.tr(entry.part)
                    prose: true
                    color: PrismTheme.ink2
                    font.weight: Font.DemiBold
                }
                Item {
                    width: body.width
                    height: line.height
                    Rectangle {
                        visible: !entry.modelData.opens
                        width: parent.width
                        height: 1
                        color: IrisTone.line
                    }
                    FolioRow {
                        id: line
                        width: parent.width
                        row: entry.modelData.row
                        editable: root.editable
                        headless: String(row.key ?? "") === root.headlessKey && root.headlessKey.length > 0
                        compact: root.compact
                        searchResults: root.searchResults
                        controlWidth: root.controlWidth
                        flash: root.flashPath === row.path
                        onOpenRequested: root.reach(row)
                    }
                }
            }
        }
    }
}
