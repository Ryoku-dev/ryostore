pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.ansi.style

Pane {
    id: root
    property date cursor: new Date()
    readonly property date today: DateTime.clock.date
    readonly property int firstDay: Number(root.pick("weekStart", Config.options?.background?.widgets?.monthCalendar?.weekStart ?? 1)) % 7
    readonly property bool others: Boolean(root.pick("showAdjacentDays", true))
    readonly property int year: root.cursor.getFullYear()
    readonly property int month: root.cursor.getMonth()
    readonly property int lead: (new Date(root.year, root.month, 1).getDay() - root.firstDay + 7) % 7
    readonly property var agenda: Diary.on(root.cursor)
    // Short and wide, the day's events stand beside the month instead of under it.
    readonly property bool wide: root.cols >= 38 && root.rows < 9
    readonly property int cell: root.wide ? 3 : Math.max(3, Math.min(6, Math.floor((root.cols + 1) / 7)))
    readonly property int weeks: Math.ceil((root.lead + new Date(root.year, root.month + 1, 0).getDate()) / 7) > 5 ? 6 : 5
    // Beside the month while they fit there, under it when they are more.
    // Room for six weeks in every month, so the keys under it stay where they are.
    wants: root.cols >= 38 && root.agenda.length < 8 ? Math.max(6, root.agenda.length) + 1 : 6 + 2 + Math.max(1, Math.min(8, root.agenda.length))
    // With room to spare the weeks stand a row apart.
    readonly property int air: !root.wide && root.cell > 4 && root.rows >= root.weeks * 2 + 5 ? 1 : 0
    readonly property int listRows: root.wide ? root.rows : root.rows - root.weeks * (1 + root.air) - 2
    hints: "←→↑↓ " + Translation.tr("Day") + "  n/p " + Translation.tr("Month") + "  t " + Translation.tr("Today")
    title: Translation.locale.toString(root.cursor, "MMMM yyyy")

    function same(a: date, b: date): bool { return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate() }
    function step(days: int): void { root.cursor = new Date(root.year, root.month, root.cursor.getDate() + days) }
    function turn(months: int): void {
        const last = new Date(root.year, root.month + months + 1, 0).getDate()
        root.cursor = new Date(root.year, root.month + months, Math.min(last, root.cursor.getDate()))
    }
    function key(event: var): bool {
        switch (event.key) {
        case Qt.Key_Left: case Qt.Key_H: root.step(-1); return true
        case Qt.Key_Right: case Qt.Key_L: root.step(1); return true
        case Qt.Key_Up: case Qt.Key_K: root.step(-7); return true
        case Qt.Key_Down: case Qt.Key_J: root.step(7); return true
        case Qt.Key_N: case Qt.Key_PageDown: root.turn(1); return true
        case Qt.Key_P: case Qt.Key_PageUp: root.turn(-1); return true
        case Qt.Key_T: case Qt.Key_Home: root.cursor = new Date(); return true
        }
        return false
    }
    WheelHandler { onWheel: event => root.turn(event.angleDelta.y > 0 ? -1 : 1) }

    Column {
        id: month
        // The first column carries one empty cell it can do without.
        readonly property int spare: root.cell * 7 > root.cols ? Tui.cw : 0
        x: root.wide ? 0 : Math.round((root.width - width - month.spare) / 2)
        width: root.cell * 7 * Tui.cw
        Row {
            Repeater {
                model: 7
                TText {
                    required property int index
                    width: root.cell * Tui.cw
                    horizontalAlignment: Text.AlignRight
                    label: true
                    say: Translation.locale.dayName((index + root.firstDay) % 7, Locale.ShortFormat).slice(0, root.cell > 3 ? 3 : 2)
                    color: Tui.dim
                }
            }
        }
        Grid {
            columns: 7
            rowSpacing: root.air * Tui.ch
            Repeater {
                model: 42
                MouseArea {
                    id: day
                    required property int index
                    readonly property date date: new Date(root.year, root.month, day.index - root.lead + 1)
                    readonly property bool inside: day.date.getMonth() === root.month
                    readonly property bool now: root.same(day.date, root.today)
                    readonly property bool here: root.same(day.date, root.cursor)
                    readonly property bool busy: day.inside && Diary.on(day.date).length > 0
                    width: root.cell * Tui.cw
                    height: Tui.ch
                    opacity: day.inside || root.others ? 1 : 0
                    visible: day.index < 35 || root.lead + new Date(root.year, root.month + 1, 0).getDate() > 35
                    onClicked: root.cursor = day.date
                    Rectangle {
                        anchors.right: parent.right
                        anchors.rightMargin: -Math.round(Tui.cw / 2)
                        width: Tui.cw * 3
                        height: Tui.ch
                        color: day.now ? Tui.accent : day.here && !root.desk ? Tui.cursorRow : "transparent"
                    }
                    TText {
                        width: parent.width
                        horizontalAlignment: Text.AlignRight
                        say: String(day.date.getDate())
                        color: day.now ? Tui.inkOnAccent : !day.inside ? Tui.line : day.busy ? Tui.accent : Tui.fg
                        font.bold: day.now || day.busy
                        font.underline: day.busy
                    }
                }
            }
        }
    }
    Column {
        x: root.wide ? month.width + Tui.cw * 3 : 0
        y: root.wide ? 0 : month.height + Tui.ch
        width: root.width - x
        visible: root.listRows >= 1
        TText {
            visible: root.wide
            width: parent.width
            label: true
            say: Translation.locale.toString(root.cursor, "dddd d")
            color: Tui.accent
            font.bold: true
        }
        Repeater {
            model: root.agenda.slice(0, Math.max(0, root.listRows - (root.wide ? 1 : 0)))
            Row {
                id: event
                required property var modelData
                spacing: Tui.cw
                TText { say: event.modelData.allDay ? "--:--" : Qt.locale().toString(event.modelData.at, "HH:mm"); color: root.wide ? Tui.dim : Tui.accent }
                TText { width: event.parent.width - Tui.cw * 6; say: event.modelData.title }
            }
        }
        TText { visible: root.agenda.length === 0; width: parent.width; horizontalAlignment: root.wide ? Text.AlignLeft : Text.AlignHCenter; label: true; say: Translation.tr("Nothing on this day"); color: Tui.dim; wrapMode: Text.WordWrap }
    }
}
