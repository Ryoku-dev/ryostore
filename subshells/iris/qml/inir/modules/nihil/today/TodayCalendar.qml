pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.nihil.style

// Keep a civil date across month boundaries, including short months and DST changes.
Item {
    id: root

    property bool live: true
    property real cell: NihilStyle.s(34)
    readonly property date now: DateTime.clock.date
    property var picked: null
    readonly property date selected: root.picked ?? new Date(root.now.getFullYear(), root.now.getMonth(), root.now.getDate())
    readonly property date first: new Date(root.selected.getFullYear(), root.selected.getMonth(), 1)
    readonly property bool isToday: root.selected.toDateString() === root.now.toDateString()

    function choose(day: date): void {
        root.picked = day.toDateString() === root.now.toDateString() ? null : day
        root.forceActiveFocus()
    }
    function walk(days: int): void {
        root.choose(new Date(root.first.getFullYear(), root.first.getMonth(), root.selected.getDate() + days))
    }
    function month(by: int): void {
        const last = new Date(root.first.getFullYear(), root.first.getMonth() + by + 1, 0)
        root.choose(new Date(last.getFullYear(), last.getMonth(), Math.min(root.selected.getDate(), last.getDate())))
    }

    activeFocusOnTab: true
    Keys.onLeftPressed: root.walk(-1)
    Keys.onRightPressed: root.walk(1)
    Keys.onUpPressed: root.walk(-7)
    Keys.onDownPressed: root.walk(7)
    Keys.onReturnPressed: root.choose(root.now)
    Keys.onSpacePressed: root.choose(root.now)
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Home) root.choose(root.now)
        else if (event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp)
            root.month(event.key === Qt.Key_PageDown ? 1 : -1)
        else return
        event.accepted = true
    }
    Accessible.role: Accessible.Grouping
    Accessible.name: root.selected.toLocaleDateString(Translation.locale, "dddd d MMMM yyyy")

    // The week starts where the desktop calendar's does.
    readonly property int startDay: Number(Config.options?.background?.widgets?.monthCalendar?.weekStart ?? 1) % 7
    readonly property int lead: (root.first.getDay() - root.startDay + 7) % 7
    readonly property int days: new Date(root.first.getFullYear(), root.first.getMonth() + 1, 0).getDate()
    readonly property int daysBefore: new Date(root.first.getFullYear(), root.first.getMonth(), 0).getDate()
    readonly property real cellWidth: Math.floor(root.width / 7)

    readonly property var happenings: root.live ? Array.from(Events.list ?? [])
        .concat(CalendarSync.enabled ? Array.from(CalendarSync.events ?? []) : []) : []
    function timeOf(entry: var): real { return new Date(entry.dateTime ?? entry.startDate).getTime() }
    readonly property var entries: !root.live ? [] : Events.getAllEventsForDate(root.selected)
        .concat(CalendarSync.enabled ? CalendarSync.getEventsForDate(root.selected) : [])
        .sort((a, b) => Number(!!b.allDay) - Number(!!a.allDay) || root.timeOf(a) - root.timeOf(b))
    readonly property var marked: {
        const marks = {}
        const from = root.first.getTime()
        const until = new Date(root.first.getFullYear(), root.first.getMonth() + 1, 1).getTime()
        for (const entry of root.happenings) {
            const start = root.timeOf(entry)
            const end = CalendarSync.lastInstant(entry)
            if (!Number.isFinite(start) || start >= until || end < from) continue
            const last = new Date(Math.min(until - 1, end)).getDate()
            for (let d = new Date(Math.max(from, start)).getDate(); d <= last; d++) marks[d] = true
        }
        return marks
    }
    readonly property var next: !root.isToday ? null : root.happenings.reduce((best, entry) => {
        const at = root.timeOf(entry)
        return !entry.allDay && at >= root.now.getTime() && (!best || at < best.at) ? { entry, at } : best
    }, null)
    function whenNext(at: real): string {
        const then = new Date(at)
        const time = Qt.formatTime(then, Config.options?.time?.format ?? "hh:mm")
        const start = new Date(root.now.getFullYear(), root.now.getMonth(), root.now.getDate()).getTime()
        const away = Math.round((new Date(then.getFullYear(), then.getMonth(), then.getDate()).getTime() - start) / 86400000)
        if (away === 0) return Translation.tr("Today at %1").arg(time)
        if (away === 1) return Translation.tr("Tomorrow at %1").arg(time)
        return then.toLocaleDateString(Translation.locale, "ddd d MMM") + ", " + time
    }

    onLiveChanged: if (!root.live) root.picked = null

    implicitHeight: head.height + NihilStyle.s(10) + initials.height + NihilStyle.s(4) + root.cell * 6
        + (root.next ? NihilStyle.s(10) + coming.height : 0)

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => { if (event.angleDelta.y) root.month(event.angleDelta.y > 0 ? -1 : 1) }
    }

    // The number, the weekday and the month, and the ways to other months.
    Item {
        id: head
        width: parent.width
        height: NihilStyle.s(52)

        MouseArea {
            id: hero
            width: figure.width + names.width + NihilStyle.s(10)
            height: parent.height
            enabled: !root.isToday
            cursorShape: !root.isToday ? Qt.PointingHandCursor : Qt.ArrowCursor
            Accessible.role: Accessible.Button
            Accessible.name: Translation.tr("Back to today")
            onClicked: root.choose(root.now)
            NFocusRing { shown: root.activeFocus; gap: NihilStyle.s(4); round: NihilStyle.radiusSmall }

            NDisplay {
                id: figure
                anchors.verticalCenter: parent.verticalCenter
                width: Math.ceil(implicitWidth)
                size: NihilStyle.s(46)
                font.weight: Font.ExtraLight
                text: root.selected.getDate()
            }
            Column {
                id: names
                anchors.left: figure.right
                anchors.leftMargin: NihilStyle.s(10)
                anchors.verticalCenter: parent.verticalCenter
                NText {
                    text: root.isToday ? Translation.locale.dayName(root.selected.getDay(), Locale.LongFormat) : Translation.tr("Back to today")
                    font.pixelSize: NihilStyle.textSmall
                    font.weight: Font.Medium
                    color: root.isToday ? NihilStyle.text : NihilStyle.accent
                }
                NText {
                    text: root.first.toLocaleDateString(Translation.locale, "MMMM yyyy")
                    font.pixelSize: NihilStyle.textSmall
                    color: NihilStyle.textSecondary
                }
            }
        }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: NihilStyle.s(2)
            NButton {
                width: NihilStyle.s(30)
                height: width
                tone: "transparent"
                icon: "chevron_left"
                iconSize: NihilStyle.s(16)
                activeFocusOnTab: false
                Accessible.name: Translation.tr("Previous")
                onClicked: root.month(-1)
            }
            NButton {
                width: NihilStyle.s(30)
                height: width
                tone: "transparent"
                icon: "chevron_right"
                iconSize: NihilStyle.s(16)
                activeFocusOnTab: false
                Accessible.name: Translation.tr("Next")
                onClicked: root.month(1)
            }
        }
    }

    Row {
        id: initials
        x: Math.round((root.width - root.cellWidth * 7) / 2)
        y: head.height + NihilStyle.s(10)
        height: NihilStyle.s(16)
        Repeater {
            model: 7
            NText {
                id: initial
                required property int index
                width: root.cellWidth
                horizontalAlignment: Text.AlignHCenter
                text: Translation.locale.dayName((root.startDay + initial.index) % 7, Locale.ShortFormat).slice(0, 2)
                font.pixelSize: NihilStyle.textCaption
                color: NihilStyle.textTertiary
            }
        }
    }

    // Six weeks always, so the page keeps its height from month to month; the days around the month are faint.
    Grid {
        x: initials.x
        y: initials.y + initials.height + NihilStyle.s(4)
        columns: 7
        Repeater {
            model: 42
            MouseArea {
                id: step
                readonly property date day: new Date(root.first.getFullYear(), root.first.getMonth(), step.number)
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: step.day.toLocaleDateString(Translation.locale, "dddd d MMMM yyyy")
                Accessible.onPressAction: root.choose(step.day)
                onClicked: root.choose(step.day)

                required property int index
                readonly property int number: step.index - root.lead + 1
                readonly property bool inMonth: step.number >= 1 && step.number <= root.days
                readonly property int shown: step.number < 1 ? root.daysBefore + step.number : step.number > root.days ? step.number - root.days : step.number
                readonly property bool today: step.day.toDateString() === root.now.toDateString()
                readonly property bool chosen: step.inMonth && step.number === root.selected.getDate()
                readonly property bool rest: !Qt.locale().weekDays.includes((root.startDay + step.index) % 7)

                width: root.cellWidth
                height: root.cell

                Rectangle {
                    anchors.centerIn: parent
                    visible: step.chosen || step.containsMouse
                    width: Math.min(root.cell, root.cellWidth) - NihilStyle.s(4)
                    height: width
                    radius: width / 2
                    color: step.chosen ? NihilStyle.accent : NihilStyle.fillHover
                }
                NText {
                    anchors.centerIn: parent
                    figures: true
                    text: step.shown
                    font.pixelSize: NihilStyle.textSmall
                    font.weight: step.today ? Font.DemiBold : Font.Normal
                    color: step.chosen ? NihilStyle.accentText : step.today ? NihilStyle.accent : !step.inMonth ? Qt.alpha(NihilStyle.textTertiary, 0.55)
                        : step.rest ? NihilStyle.textSecondary : NihilStyle.text
                }
                Rectangle {
                    visible: step.inMonth && root.marked[step.number] === true
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: NihilStyle.s(3)
                    width: NihilStyle.s(4)
                    height: width
                    radius: width / 2
                    color: step.chosen ? NihilStyle.accentText : NihilStyle.accent
                }
            }
        }
    }

    Rectangle {
        id: coming
        anchors.bottom: parent.bottom
        visible: root.next !== null
        width: parent.width
        height: NihilStyle.s(48)
        radius: NihilStyle.radiusSmall
        color: NihilStyle.fill

        Rectangle {
            x: NihilStyle.s(12)
            anchors.verticalCenter: parent.verticalCenter
            width: NihilStyle.s(3)
            height: NihilStyle.s(26)
            radius: width / 2
            color: NihilStyle.accent
        }
        Column {
            x: NihilStyle.s(24)
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - x - NihilStyle.s(12)
            NText {
                width: parent.width
                text: root.next?.entry?.title || root.next?.entry?.summary || ""
                textFormat: Text.PlainText
                CalendarEventTip { entry: root.next?.entry ?? null }
                font.pixelSize: NihilStyle.textSmall
                font.weight: Font.Medium
            }
            NText {
                width: parent.width
                text: root.next ? root.whenNext(root.next.at) : ""
                font.pixelSize: NihilStyle.textCaption
                color: NihilStyle.textSecondary
            }
        }
    }
}
