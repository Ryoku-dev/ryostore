pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.common
import inir.modules.common.functions
import inir.modules.ansi.style
import inir.modules.ansi.modules

// A status line's three groups on one row of cells. The centre stays in the centre; what does not fit gives up its
// gauges first, then its names, and the parts that can shrink share what is left.
Item {
    id: root

    property string output: ""
    property var screen: null
    property string edge: "top"
    readonly property var bar: Config.options?.ansi?.bar
    readonly property var side: root.edge === "bottom" ? root.bar?.bottom : root.bar?.top
    readonly property bool blocks: (root.bar?.style ?? "strip") === "blocks"
    readonly property string separator: root.blocks ? "block" : Tui.oneOf(root.bar?.separator ?? "pipe", ["space", "pipe", "slash", "dot", "bracket", "arrow"])
    readonly property bool arrows: root.separator === "arrow"
    // A segment fills the line it stands on, not only its row of letters.
    readonly property int swell: AnsiBars.style === "strip" ? AnsiBars.padding : Math.min(AnsiBars.padding, Math.round(Tui.cw / 2))
    // Cells between two parts.
    readonly property int between: root.separator === "block" ? 4 : root.separator === "space" ? 3 : root.separator === "bracket" ? 5 : 3
    readonly property int cols: Tui.cols(root.width)
    signal menu(var item, real at, var icons)

    // The three groups, for the compositor's blur when each part stands alone.
    readonly property var groups: [start, center, end]
    // The part over or under a point of the bar, its letters or the air around them.
    function partAt(x: real): var {
        for (const zone of root.groups) for (const slot of zone.on) {
            const from = slot.mapToItem(root, slot.part.x, 0).x
            if (x >= from - Tui.cw && x < from + slot.part.width + Tui.cw) return slot.part.item
        }
        return null
    }

    function need(zone: Item, level: int): int { return zone.need(level) }
    readonly property int middle: center.need(root.level)
    function fits(level: int): bool {
        const mid = center.need(level)
        const a = start.need(level)
        const b = end.need(level)
        return mid > 0 ? Math.max(a, b) <= Math.floor((root.cols - mid) / 2) - 2 : a + b <= root.cols - 2
    }
    readonly property int level: root.fits(0) ? 0 : root.fits(1) ? 1 : 2
    readonly property int sideRoom: root.middle > 0 ? Math.floor((root.cols - root.middle) / 2) - 2 : root.cols - 2

    component Zone: Row {
        id: zone
        property var parts: []
        property int room: 0
        spacing: 0
        property bool back: false       // its segments point to the start
        property bool both: false       // the first one points there too
        readonly property int extra: root.blocks || root.separator === "bracket" ? 2 : root.arrows ? (zone.both ? 4 : 3) : 0
        readonly property var items: {
            const list = []
            for (let i = 0; i < rep.count; i++) { const item = rep.itemAt(i); if (item) list.push(item) }
            return list
        }
        readonly property var on: zone.items.filter(item => item.wanted)
        function need(level: int): int { return zone.on.reduce((sum, item) => sum + item.part.colsAt(level), 0) + Math.max(0, zone.on.length - 1) * root.between + (zone.on.length > 0 ? zone.extra : 0) }
        readonly property int loose: zone.on.filter(item => item.part.elastic).length
        // What every part that can grow may take.
        readonly property int share: {
            if (zone.loose === 0) return 0
            const fixed = zone.on.filter(item => !item.part.elastic).reduce((sum, item) => sum + item.part.colsAt(root.level), 0) + Math.max(0, zone.on.length - 1) * root.between + Math.max(2, zone.extra)
            return Math.max(0, Math.floor((zone.room - fixed) / zone.loose))
        }
        Repeater {
            id: rep
            model: zone.parts
            Item {
                id: slot
                required property string modelData
                required property int index
                readonly property alias part: part
                readonly property bool wanted: part.wanted
                readonly property bool first: zone.on.length > 0 && zone.on[0] === slot
                readonly property int before: !slot.wanted ? 0 : root.arrows ? (zone.back || zone.both && slot.first ? 2 : 1) : slot.first ? (root.blocks || root.separator === "bracket" ? 1 : 0) : root.between
                readonly property int after: !slot.wanted ? 0 : root.arrows ? (zone.back ? 1 : 2) : zone.on.length > 0 && zone.on[zone.on.length - 1] === slot && (root.blocks || root.separator === "bracket") ? 1 : 0
                // Segments go by turns between two grounds; one written in reverse is all of its colour.
                readonly property int nth: zone.on.indexOf(slot)
                readonly property color paint: part.item?.filled ? part.item.ink : ColorUtils.mix(Tui.fg, Tui.bg, (zone.back ? zone.on.length - slot.nth : slot.nth) % 2 ? 0.1 : 0.2)
                Item {
                    id: segment
                    readonly property Item next: zone.on[slot.nth + (zone.back ? -1 : 1)] ?? null
                    visible: root.arrows
                    y: -root.swell
                    width: slot.width
                    height: Tui.ch + root.swell * 2
                    Rectangle { x: segment.lead * Tui.cw; width: (slot.part.cols + 2) * Tui.cw; height: parent.height; color: slot.paint }
                    readonly property int lead: slot.before - 1
                    // Under the point, the ground of the segment it goes into.
                    Rectangle { visible: segment.next !== null; x: zone.back ? 0 : slot.width - Tui.cw; width: Tui.cw; height: parent.height; color: segment.next?.paint ?? "transparent" }
                    TArrow { x: zone.back ? 0 : slot.width - Tui.cw; width: Tui.cw; height: parent.height; back: zone.back; tone: slot.paint }
                    TArrow { visible: zone.both && slot.first; width: Tui.cw; height: parent.height; back: true; tone: slot.paint }
                }
                visible: slot.wanted
                width: slot.wanted ? part.width + (slot.before + slot.after) * Tui.cw : 0
                height: Tui.ch
                // Its own frame, one cell of desktop between two.
                TBox {
                    part: "bar"
                    visible: root.blocks
                    tight: true
                    x: part.x - Tui.cw * 1.5
                    width: part.width + Tui.cw * 3
                    y: Math.round((Tui.ch - height) / 2)
                    height: Tui.ch + Math.round(Tui.cw * 1.4)
                }
                Rectangle {
                    visible: root.separator === "pipe" && !slot.first
                    x: Math.floor(Tui.cw * 1.5)
                    y: Math.round(Tui.ch * 0.14)
                    width: 1
                    height: Math.round(Tui.ch * 0.72)
                    color: Tui.line
                }
                TText { visible: !slot.first && (root.separator === "slash" || root.separator === "dot"); x: Tui.cw; say: root.separator === "slash" ? "/" : "·"; color: Tui.line }
                TText { visible: root.separator === "bracket"; x: part.x - Tui.cw; say: "["; color: Tui.line }
                TText { visible: root.separator === "bracket"; x: part.x + part.width; say: "]"; color: Tui.line }
                PartLoader {
                    id: part
                    x: slot.before * Tui.cw
                    modelData: slot.modelData
                    output: root.output
                    screen: root.screen
                    edge: root.edge
                    up: root.y
                    level: root.level
                    room: zone.share
                    onMenu: (item, at, icons) => root.menu(item, at, icons)
                }
            }
        }
    }
    Zone { id: start; parts: Array.from(root.side?.start ?? []); room: root.middle > 0 ? root.sideRoom : root.cols - end.need(root.level) - 2 }
    Zone { id: center; both: true; parts: Array.from(root.side?.center ?? []); room: root.cols - 4; x: Math.round((root.cols - center.width / Tui.cw) / 2) * Tui.cw }
    // While the screen is recorded the first line says so and stops it, also when nobody gave that part a place.
    readonly property bool tells: AnsiBars.enabledEdges[0] === root.edge && ![root.bar?.top, root.bar?.bottom].some(side => ["start", "center", "end"].some(zone => Array.from(side?.[zone] ?? []).includes("record")))
    Zone { id: end; back: true; parts: (root.tells ? ["record"] : []).concat(Array.from(root.side?.end ?? [])); room: root.middle > 0 ? root.sideRoom : root.cols - start.width / Tui.cw - 2; x: root.cols * Tui.cw - width }
}
