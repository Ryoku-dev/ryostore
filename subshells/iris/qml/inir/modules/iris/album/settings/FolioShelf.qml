import QtQuick
import Quickshell
import inir.modules.iris.settings
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model

Column {
    id: root
    property bool ready: false
    readonly property bool reading: root.visible || !root.ready
    Component.onCompleted: root.ready = true
    property var groups: []
    property string page: ""
    // Something stands over the first group: a rule parts them.
    property bool led: false
    property string flashPath: ""

    function laysOut(row: var): bool {
        const kind = String(row?.kind ?? ""), spec = row?.spec ?? {}
        return kind === "pieces" || Boolean(spec.flags) || kind === "designs" || (kind === "list" && Boolean(spec.view))
            || ["icon", "curve", "niriMotion", "widgets", "themes"].includes(kind) || (kind === "choice" && spec.cards === "island")
            || (kind === "choice" && Boolean(spec.previewFont))
            || (kind === "choice" && spec.tiles === true && PrismModel.choicesOf(row).every(choice => choice.palette))
    }
    function same(a: string, b: string): bool { return String(a ?? "").trim().toLowerCase() === String(b ?? "").trim().toLowerCase() }
    function single(group: var): bool {
        const rows = Array.from(group?.rows ?? [])
        return rows.length === 1 && root.same(rows[0].label, group.title) && !root.laysOut(rows[0])
    }
    // A chapter page (Each bubble) reads its area's bands.
    readonly property var bands: IrisOptions.groupBands[root.page] ?? IrisOptions.groupBands[PrismModel.page(root.page)?.area ?? ""] ?? []
    function bandOf(title: string): var {
        return root.bands.find(band => band.groups.includes(title)) ?? null
    }
    readonly property var retained: ({ cards: [] })
    readonly property var cards: {
        if (!root.reading) return root.retained.cards
        const out = []
        let run = []
        const flush = () => {
            if (run.length >= 2) {
                const band = root.bandOf(run[0].title)
                const named = band && String(band.title) !== "More" && run.every(group => root.bandOf(group.title) === band)
                out.push({ title: named ? String(band.title) : "", titles: run.map(group => String(group.title)),
                    rows: run.map(group => group.rows[0]), merged: true })
            } else out.push(...run)
            run = []
        }
        for (const group of root.groups) {
            if (root.single(group) && (run.length === 0 || root.bandOf(group.title) === root.bandOf(run[0].title))) { run.push(group); continue }
            flush()
            if (root.single(group)) { run.push(group); continue }
            out.push(group)
        }
        flush()
        root.retained.cards = out
        return out
    }
    function boxOf(title: string): var {
        for (let i = 0; i < cardsRepeater.count; ++i) {
            const box = cardsRepeater.itemAt(i)
            if (box && box.titles.includes(title)) return box
        }
        return null
    }

    Repeater {
        id: cardsRepeater
        model: ScriptModel { objectProp: "key"; values: root.cards.map(card => Object.assign({ key: (card.titles ?? [card.title]).join("+") }, card)) }
        delegate: FolioGroup {
            required property var modelData
            required property int index
            width: root.width
            entry: modelData
            first: index === 0 && !root.led
            follows: index > 0 && cardsRepeater.count >= index && (cardsRepeater.itemAt(index - 1)?.alone ?? false)
            flashPath: root.flashPath
        }
    }
}
