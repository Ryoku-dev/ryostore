pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.ansi.style

// The year in cells: what is gone, today, what is left, and the days that hold something. A row for each month, or for
// each day of the week when the pane is low.
Pane {
    id: root
    readonly property date today: DateTime.clock.date
    property date cursor: root.today
    property int year: root.today.getFullYear()
    readonly property int days: root.dayOf(new Date(root.year, 11, 31))
    readonly property int gone: root.year < root.today.getFullYear() ? root.days : root.year > root.today.getFullYear() ? 0 : root.dayOf(root.today)
    readonly property bool months: root.rows >= 14 && root.cols >= 35
    readonly property int firstDay: Number(Config.options?.background?.widgets?.monthCalendar?.weekStart ?? 1) % 7
    readonly property int lead: (new Date(root.year, 0, 1).getDay() - root.firstDay + 7) % 7
    readonly property int across: root.months ? 31 : Math.ceil((root.lead + root.days) / 7)
    readonly property int down: root.months ? 12 : 7
    // Rows under the days: the one that says the day in hand, and air.
    readonly property int under: root.rows > 8 ? 2 : root.rows === 8 ? 1 : 0
    // A day is whole pixels wide, and as wide as fits.
    readonly property int dayW: Math.max(2, Math.min(Tui.cw * 3, Math.floor((root.width - Tui.cw * 4) / root.across)))
    readonly property int dayH: root.months ? Tui.ch * (root.rows >= 28 ? 2 : 1) : Math.max(3, Math.min(Tui.ch, Math.floor((root.height - Tui.ch * root.under) / 7)))
    readonly property int over: Math.round((root.width - Tui.cw * 4 - root.dayW * root.across) / 2) + Tui.cw * 4
    readonly property color full: ColorUtils.mix(Tui.accent, Tui.bg, 0.5)
    readonly property color quiet: ColorUtils.mix(Tui.accent, Tui.bg, 0.32)
    title: String(root.year)
    status: Math.round(root.gone / root.days * 100) + "%"
    readonly property string said: {
        const agenda = Diary.on(root.cursor)
        return Tui.say(Translation.locale.toString(root.cursor, "ddd d MMMM")) + "  " + root.dayOf(root.cursor) + "/" + root.days + (agenda.length > 0 ? "  " + agenda.map(item => item.title).join(", ") : "")
    }
    hints: "←→↑↓ " + Translation.tr("Day") + "  n/p " + Translation.tr("Year") + "  t " + Translation.tr("Today")
    help: root.under > 0 ? "" : root.said
    wants: 16
    function dayOf(day: date): int { return Math.round((Date.UTC(day.getFullYear(), day.getMonth(), day.getDate()) - Date.UTC(day.getFullYear(), 0, 1)) / 86400000) + 1 }
    function go(day: date): void { root.cursor = day; root.year = day.getFullYear() }
    function step(by: int): void { root.go(new Date(root.cursor.getFullYear(), root.cursor.getMonth(), root.cursor.getDate() + by)) }
    function month(by: int): void {
        const last = new Date(root.cursor.getFullYear(), root.cursor.getMonth() + by + 1, 0).getDate()
        root.go(new Date(root.cursor.getFullYear(), root.cursor.getMonth() + by, Math.min(last, root.cursor.getDate())))
    }
    function key(event: var): bool {
        switch (event.key) {
        case Qt.Key_Left: case Qt.Key_H: root.step(root.months ? -1 : -7); return true
        case Qt.Key_Right: case Qt.Key_L: root.step(root.months ? 1 : 7); return true
        case Qt.Key_Up: case Qt.Key_K: root.months ? root.month(-1) : root.step(-1); return true
        case Qt.Key_Down: case Qt.Key_J: root.months ? root.month(1) : root.step(1); return true
        case Qt.Key_N: case Qt.Key_PageDown: root.month(12); return true
        case Qt.Key_P: case Qt.Key_PageUp: root.month(-12); return true
        case Qt.Key_T: case Qt.Key_Home: root.go(new Date()); return true
        }
        return false
    }
    WheelHandler { enabled: !root.desk; onWheel: event => root.month(event.angleDelta.y > 0 ? -12 : 12) }

    Repeater {
        model: root.months ? 12 : 7
        TText {
            required property int index
            readonly property bool now: root.months && root.year === root.today.getFullYear() && index === root.today.getMonth()
            visible: root.months || root.dayH >= Tui.ch - 3 && index % 2 === 0
            x: root.over - Tui.cw * 4
            y: index * root.dayH + Math.round((root.dayH - Tui.ch) / 2)
            label: true
            say: root.months ? Translation.locale.monthName(index, Locale.ShortFormat).slice(0, 3) : Translation.locale.dayName((index + root.firstDay) % 7, Locale.ShortFormat).slice(0, 3)
            color: now ? Tui.accent : Tui.dim
            font.bold: now
        }
    }
    Repeater {
        model: root.days
        Item {
            id: cell
            required property int index
            readonly property date day: new Date(root.year, 0, cell.index + 1)
            readonly property bool now: cell.index + 1 === root.gone && root.year === root.today.getFullYear()
            readonly property bool past: cell.index < root.gone
            readonly property bool rest: cell.day.getDay() % 6 === 0
            readonly property bool busy: root.live && Diary.on(cell.day).length > 0
            readonly property bool here: !root.desk && root.active && cell.day.getTime() === new Date(root.cursor.getFullYear(), root.cursor.getMonth(), root.cursor.getDate()).getTime()
            x: root.over + (root.months ? cell.day.getDate() - 1 : Math.floor((root.lead + cell.index) / 7)) * root.dayW
            y: (root.months ? cell.day.getMonth() : (root.lead + cell.index) % 7) * root.dayH
            width: root.dayW
            height: root.dayH
            Rectangle { visible: cell.here; anchors.fill: parent; color: Tui.cursorRow }
            Rectangle {
                readonly property int air: root.dayW > 5 ? 2 : 1
                readonly property bool small: !cell.past && !cell.busy
                x: small ? Math.floor((parent.width - width) / 2) : 0
                y: Math.floor((parent.height - height) / 2)
                width: small ? Math.max(2, Math.floor(root.dayW / 3)) : root.dayW - air
                height: small ? width : root.months ? Math.min(root.dayH - 4, Math.round(Tui.ch * 0.6)) : root.dayH - air
                color: cell.now ? Tui.fg : cell.busy ? Tui.yellow : cell.past ? (cell.rest ? root.quiet : root.full) : Tui.track
            }
        }
    }
    // The pointer reads any of them.
    THand {
        id: over
        enabled: !root.desk
        x: root.over
        width: root.across * root.dayW
        height: root.down * root.dayH
        cursorShape: Qt.ArrowCursor
        Accessible.ignored: true
        onMoved: {
            const col = Math.floor(over.mouseX / root.dayW)
            const row = Math.floor(over.mouseY / root.dayH)
            const day = root.months ? new Date(root.year, row, col + 1) : new Date(root.year, 0, col * 7 + row - root.lead + 1)
            if (day.getFullYear() === root.year && (!root.months || day.getMonth() === row)) root.cursor = day
        }
    }
    // The day in hand, and what is on it.
    TText {
        visible: root.under > 0 && root.rows * Tui.ch >= root.down * root.dayH + Tui.ch * root.under
        y: root.down * root.dayH + Tui.ch * (root.under - 1)
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        say: root.said
        color: Tui.soft
    }
}
