pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.ansi.style
import inir.modules.ansi.bar

// What stands at the edges, on the shrunk desktop, for a hand to move: the status lines, and while their page is open
// where notifications and levels come up. Each lands on the nearest place it can take.
Item {
    id: root

    required property string output
    property var card: ({ x: 0, y: 0, s: 1, p: 0 })
    property bool open: false       // the page of the edges is on show
    property string part: ""        // the one that page is about
    signal asked(string part)

    readonly property var ansi: Config.options?.ansi
    readonly property int line: AnsiBars.space
    readonly property int roomTop: AnsiBars.stands("top", root.output) ? root.line : 0
    readonly property int roomBottom: AnsiBars.stands("bottom", root.output) ? root.line : 0
    function onCard(x: real, y: real, width: real, height: real): rect {
        return Qt.rect(Math.round(root.card.x + x * root.card.s), Math.round(root.card.y + y * root.card.s), Math.round(width * root.card.s), Math.round(height * root.card.s))
    }
    readonly property var linePlaces: [{ value: "top", at: root.onCard(0, 0, root.width, root.line) }, { value: "bottom", at: root.onCard(0, root.height - root.line, root.width, root.line) }]
    // As AnsiNotices and AnsiOsd stand.
    readonly property var noticePlaces: {
        const width = Number(root.ansi?.notifications?.width ?? 48) * Tui.cw, height = Tui.ch * 4, air = Math.round(Tui.ch / 2)
        const xs = { Left: Tui.cw, "": (root.width - width) / 2, Right: root.width - width - Tui.cw }
        const ys = { top: root.roomTop + air, bottom: root.height - root.roomBottom - air - height }
        return ["topLeft", "top", "topRight", "bottomLeft", "bottom", "bottomRight"].map(value => {
            const row = value.startsWith("top") ? "top" : "bottom"
            return { value: value, at: root.onCard(xs[value.slice(row.length)], ys[row], width, height) }
        })
    }
    readonly property var levelPlaces: {
        const width = Tui.cw * 44, height = Tui.ch * 3
        const ys = { top: root.roomTop + Tui.ch, center: (root.height - height) / 2, bottom: root.height - root.roomBottom - Tui.ch * 2 - height }
        return ["top", "center", "bottom"].map(value => ({ value: value, at: root.onCard((root.width - width) / 2, ys[value], width, height) }))
    }

    // ── In hand ─────────────────────────────────────────────────────────
    property var held: null         // a Hand
    property point at: Qt.point(0, 0)
    readonly property var landing: {
        if (!root.held) return null
        const far = place => Math.hypot(place.at.x + place.at.width / 2 - root.at.x, place.at.y + place.at.height / 2 - root.at.y)
        return root.held.places.reduce((best, place) => far(place) < far(best) ? place : best, root.held.places[0])
    }
    readonly property list<Region> regions: [upper.region, lower.region, notices.region, levels.region, all]
    Region { id: all; item: cover }
    // The whole window while something is in hand, so it is never dropped on the way.
    Item { id: cover; width: root.held ? root.width : 0; height: root.held ? root.height : 0 }

    component Hand: THand {
        id: hand
        required property string part
        property string called: ""
        property var places: []
        property string value: ""
        property bool drawn: false      // draws a sample of itself; a status line is already there
        property bool offered: true
        readonly property rect rest: hand.places.find(place => place.value === hand.value)?.at ?? Qt.rect(0, 0, 0, 0)
        readonly property Region region: Region { item: hand }
        property point from
        signal landed(string value)
        x: hand.rest.x
        y: hand.rest.y
        width: hand.offered ? hand.rest.width : 0
        height: hand.offered ? hand.rest.height : 0
        visible: hand.offered && width > 0
        opacity: root.held === hand ? 0.4 : root.card.p
        preventStealing: true
        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        Accessible.role: Accessible.Button
        Accessible.name: hand.called
        onPressed: mouse => hand.from = Qt.point(mouse.x, mouse.y)
        onPositionChanged: mouse => {
            if (!hand.pressed || !root.held && Math.hypot(mouse.x - hand.from.x, mouse.y - hand.from.y) < 6) return
            root.at = Qt.point(hand.x + mouse.x, hand.y + mouse.y)
            root.held = hand
        }
        onReleased: {
            const place = root.held === hand ? root.landing : null
            root.held = null
            if (place && place.value !== hand.value) hand.landed(place.value)
        }
        onCanceled: root.held = null
        onClicked: root.asked(hand.part)
        TFrame {
            visible: hand.drawn
            anchors.fill: parent
            kind: Tui.frame === "none" ? "light" : Tui.frame
            ground: true
            title: hand.called
            focused: hand.over || root.part === hand.part
        }
        Rectangle { anchors.fill: parent; visible: !hand.drawn && (hand.over || root.open && root.part === hand.part); color: Qt.alpha(Tui.accent, 0.22) }
    }
    component Line: Hand {
        places: root.linePlaces
        value: part
        offered: AnsiBars.stands(part, root.output)
        onLanded: AnsiBars.swap()
    }
    Line { id: upper; part: "top"; called: Translation.tr("Top line") }
    Line { id: lower; part: "bottom"; called: Translation.tr("Bottom line") }
    Hand {
        id: notices
        part: "notifications"
        called: Translation.tr("Notifications")
        drawn: true
        places: root.noticePlaces
        value: String(root.ansi?.notifications?.position ?? "topRight")
        offered: root.open && value !== "off"
        onLanded: value => Config.setNestedValue("ansi.notifications.position", value)
    }
    Hand {
        id: levels
        part: "osd"
        called: Translation.tr("Volume and brightness")
        drawn: true
        places: root.levelPlaces
        value: String(root.ansi?.osd?.position ?? "bottom")
        offered: root.open && value !== "off"
        onLanded: value => Config.setNestedValue("ansi.osd.position", value)
    }

    // Where it would land, and what is in hand.
    Rectangle {
        visible: root.landing !== null
        x: root.landing?.at.x ?? 0
        y: root.landing?.at.y ?? 0
        width: root.landing?.at.width ?? 0
        height: root.landing?.at.height ?? 0
        color: Qt.alpha(Tui.accent, 0.3)
    }
    Rectangle {
        visible: root.held !== null
        x: Math.round(root.at.x - width / 2)
        y: Math.round(root.at.y - Tui.ch / 2)
        width: Math.ceil(name.implicitWidth / Tui.cw + 2) * Tui.cw
        height: Tui.ch
        color: Tui.accent
        TText { id: name; x: Tui.cw; label: true; say: root.held?.called ?? ""; color: Tui.inkOnAccent; font.bold: true }
    }
}
