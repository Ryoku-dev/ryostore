pragma Singleton

import Quickshell
import inir.services
import inir.modules.common
import "Options.js" as Options
import "../state/Layouts.js" as Layouts

// The options the person keeps on the home of Settings, by where each lives: "ansi.look.scheme", "wm.layout.gaps" for the
// compositor's, "do.nextWallpaper" for something to do.
Singleton {
    id: root

    readonly property var ids: Array.from(Config.options?.ansi?.home?.options ?? []).map(id => String(id))
    function idOf(row: var): string {
        if (!row || row.widgetSpec || row.run || row.live) return ""
        if (row.spec) return "wm." + row.spec.comp + "." + row.spec.key
        return row.key ? (row.base ? "" : "ansi.") + row.key : row.act ? "do." + row.act : ""
    }
    function has(row: var): bool { return root.ids.includes(root.idOf(row)) }
    function write(ids: var): void { Config.setNestedValue("ansi.home.options", ids) }
    // Pinned with no pane to show it in, it brings the pane.
    function toggle(row: var): void {
        const id = root.idOf(row)
        if (id.length === 0) return
        if (root.ids.includes(id)) { root.write(root.ids.filter(item => item !== id)); return }
        const tree = Layouts.homeOf(Config.options?.ansi?.home?.tree)
        root.write(root.ids.concat([id]))
        if (!Layouts.holds(tree, "options")) Config.setNestedValue("ansi.home.tree", Layouts.join(tree, "options", 120, 24))
    }
    function step(row: var, by: int): void {
        const list = root.ids.slice(), at = list.indexOf(root.idOf(row)), to = at + by
        if (at < 0 || to < 0 || to >= list.length) return
        list.splice(to, 0, list.splice(at, 1)[0])
        root.write(list)
    }
    // The rows themselves, in the person's order: one whose name others have too says what it is of. What this compositor
    // cannot do waits for the one that can.
    function rows(host: var): var {
        const found = {}, named = {}
        const nameOf = row => String(row.label || row.spec?.label)
        for (const page of Options.pages) for (const section of page.sections ?? []) for (const row of host.sectionRows(section)) {
            const id = root.idOf(row)
            if (id.length === 0 || found[id]) continue
            found[id] = { row: row, place: section.title }
            named[nameOf(row)] = (named[nameOf(row)] ?? 0) + 1
        }
        return root.ids.map(id => found[id]).filter(item => item).map(item => named[nameOf(item.row)] > 1 && item.place !== nameOf(item.row) ? Object.assign({ place: item.place }, item.row) : item.row)
    }
}
