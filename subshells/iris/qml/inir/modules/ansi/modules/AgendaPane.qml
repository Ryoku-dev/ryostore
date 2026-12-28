pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.ansi.style

// What comes next, a day after another.
Pane {
    id: root
    readonly property date now: DateTime.clock.date
    readonly property bool grouped: Boolean(root.pick("groupByDay", true)) && root.rows >= 4
    readonly property bool placed: Boolean(root.pick("showLocation", !root.widget))
    readonly property var events: {
        const found = []
        for (let i = 0; i < 60 && found.length < 40; i++) {
            const day = new Date(root.now.getFullYear(), root.now.getMonth(), root.now.getDate() + i)
            for (const event of Diary.on(day).filter(event => event.allDay || event.at >= root.now)) found.push({ event: event, day: day, ahead: i })
        }
        return found
    }
    readonly property var lines: {
        const out = []
        let last = -1
        for (const entry of root.events) {
            if (root.grouped && entry.ahead !== last) out.push({ day: root.dayName(entry) })
            last = entry.ahead
            out.push(entry)
        }
        return out
    }
    function dayName(entry: var): string {
        return entry.ahead === 0 ? Translation.tr("Today") : entry.ahead === 1 ? Translation.tr("Tomorrow")
            : Translation.locale.toString(entry.day, entry.ahead < 7 ? "dddd" : root.cols < 24 ? "ddd d MMM" : "dddd d MMMM")
    }
    function hourOf(entry: var): string {
        return entry.event.allDay ? "--:--" : Qt.locale().toString(entry.event.at, "HH:mm")
    }
    status: root.events.length > 0 ? String(root.events.length) : ""
    drawing: "palm"
    empty: root.events.length === 0 ? Translation.tr("Nothing coming up") : ""
    wants: Math.max(4, Math.min(16, root.lines.length))
    hints: "↑↓ " + Translation.tr("Move")
    function key(event: var): bool { return list.key(event) }

    TList {
        id: list
        anchors.fill: parent
        active: root.active
        interactive: !root.desk
        model: root.lines
        passes: index => root.lines[index]?.day !== undefined
        delegate: Item {
            id: line
            required property var modelData
            required property int index
            readonly property bool heading: line.modelData.day !== undefined
            width: list.width
            height: Tui.ch
            Accessible.role: Accessible.ListItem
            Accessible.name: line.heading ? line.modelData.day : root.hourOf(line.modelData) + " " + line.modelData.event.title
            Rectangle { anchors.fill: parent; visible: !line.heading && root.active && list.currentIndex === line.index; color: Tui.cursorRow }
            TText { visible: line.heading; width: parent.width; label: true; say: line.modelData.day ?? ""; color: Tui.accent; font.bold: true }
            TText {
                id: hour
                visible: !line.heading
                x: root.grouped && root.cols >= 24 ? Tui.cw * 2 : 0
                say: line.heading ? "" : root.hourOf(line.modelData)
                color: Tui.dim
            }
            TText {
                x: hour.x + Tui.cw * 6
                visible: !line.heading
                width: parent.width - x - (place.visible ? place.width + Tui.cw : 0)
                say: line.modelData.event?.title ?? ""
            }
            TText {
                id: place
                visible: root.placed && !line.heading && root.cols >= 40 && say.length > 0
                anchors.right: parent.right
                width: Math.min(implicitWidth, Tui.cw * 16)
                say: line.modelData.event?.location ?? ""
                color: Tui.dim
            }
        }
    }
}
