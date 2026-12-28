import QtQuick
import inir.services
import inir.modules.ansi.modules
import inir.modules.ansi.style
import "Options.js" as Options

// The options the person wants at hand, live, in the order they give them. Any option of Settings gets here with P.
Pane {
    id: root

    readonly property var host: root.within?.host ?? null
    readonly property var rows: root.host ? Pins.rows(root.host) : []
    readonly property var option: root.rows.length > 0 ? page.option : null
    empty: root.rows.length === 0 ? Translation.tr("Nothing pinned yet") : ""
    drawing: "pencil"
    cure: Translation.tr("Add")
    onCured: root.add()
    status: root.rows.length > 0 ? String(root.rows.length) : ""
    hints: "a " + Translation.tr("Add") + "  x " + Translation.tr("Take out") + "  [/] " + Translation.tr("Move")

    function step(by: int): void {
        const row = page.currentItem?.modelData.row
        const to = page.currentIndex + by
        if (!row || to < 0 || to >= root.rows.length) return
        Pins.step(row, by)
        page.currentIndex = to
    }
    // Every option there is, page by page; the ones here are marked.
    function add(): void {
        const pages = Options.pages.filter(item => (item.sections ?? []).length > 0 && item.id !== "home").map(item => ({ text: Translation.tr(item.title), sub: item.sections.map(section => ({ title: section.title,
            rows: root.host.sectionRows(section).filter(row => Pins.idOf(row).length > 0) })).filter(section => section.rows.length > 0).reduce((all, section) => all.concat([{ text: Translation.tr(section.title), enabled: false }],
            section.rows.map(row => ({ text: row.spec && !row.label ? row.spec.label : Translation.tr(row.label), on: Pins.has(row), run: () => Pins.toggle(row) }))), []) })).filter(item => item.sub.length > 0)
        root.host.openMenu(Translation.tr("Add an option"), pages, root, 0)
    }
    function key(event: var): bool {
        const shift = (event.modifiers & Qt.ShiftModifier) !== 0
        if (event.text === "a" || event.text === "+") { root.add(); return true }
        if (root.rows.length === 0) return false
        if (event.text === "[" || shift && event.key === Qt.Key_Up) { root.step(-1); return true }
        if (event.text === "]" || shift && event.key === Qt.Key_Down) { root.step(1); return true }
        if (event.text === "x") { Pins.toggle(page.currentItem?.modelData.row); return true }
        return (page.currentItem?.body?.key?.(event) ?? false) || page.key(event)
    }

    OptionsPage {
        id: page
        // Out to the line of the pane, where the row in hand is held.
        x: -Tui.cw
        width: root.width + Tui.cw * 2
        height: root.height
        visible: root.rows.length > 0
        housed: false
        host: root.host
        active: root.active
        activeFocusOnTab: false
        sections: root.rows.length > 0 ? [{ title: "", rows: root.rows }] : []
    }
}
