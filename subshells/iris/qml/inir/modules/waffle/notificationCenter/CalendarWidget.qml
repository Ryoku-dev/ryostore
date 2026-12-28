pragma ComponentBehavior: Bound
import QtQml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.waffle.looks

BodyRectangle {
    id: root

    // State
    property bool collapsed

    // Selected day for detail view (null = no selection)
    property var selectedDate: null
    readonly property bool showDayDetail: selectedDate !== null

    // Locale
    property var locale: {
        const loc = Config.options?.waffles?.calendar?.locale ?? "";
        if (loc)
            return Qt.locale(loc);

        const envLocale = Quickshell.env("LC_ALL") || Quickshell.env("LC_TIME") || Quickshell.env("LANG") || "";
        const cleaned = (envLocale.split(".")[0] ?? "").split("@")[0] ?? "";
        return cleaned ? Qt.locale(cleaned) : Qt.locale();
    }

    implicitHeight: collapsed ? 0 : calendarContent.implicitHeight
    Layout.preferredHeight: implicitHeight
    implicitWidth: Lattice.s(358)
    color: "transparent"

    clip: true

    // Event triggers for reactivity
    property int _eventsTrigger: 0
    Connections {
        target: Events
        function onEventAdded(event) { root._eventsTrigger++ }
        function onEventRemoved(id) { root._eventsTrigger++ }
        function onEventUpdated(event) { root._eventsTrigger++ }
    }
    property int _externalTrigger: 0
    Connections {
        target: CalendarSync
        function onEventsUpdated() { root._externalTrigger++ }
    }

    // Index the local calendar days once per data change. Limit long all-day
    // spans to the visible six weeks, including the final day as CalendarSync does.
    readonly property var dates: {
        root._eventsTrigger
        root._externalTrigger
        const result = []
        for (const event of Events.list) {
            if (!event.notified)
                result.push({ first: midnight(event.dateTime), color: Lattice.accent })
        }
        for (const event of CalendarSync.events)
            result.push({ first: midnight(event.startDate), last: event.allDay && event.endDate ? midnight(event.endDate) : null,
                color: event.sourceColor || Lattice.accent })
        return result
    }
    function midnight(value: var): real {
        const date = new Date(value)
        return date.setHours(0, 0, 0, 0)
    }
    readonly property var markers: {
        const first = calendarView.start
        const last = new Date(first.getFullYear(), first.getMonth(), first.getDate() + 41).getTime()
        const days = {}
        for (const event of root.dates) {
            const end = Math.min(last, event.last ?? event.first)
            if (event.first > last || end < first.getTime()) continue
            const cursor = new Date(Math.max(event.first, first.getTime()))
            while (cursor.getTime() <= end) {
                const key = cursor.getTime()
                const colors = days[key] ?? []
                if (colors.length < 3 && !colors.includes(event.color)) colors.push(event.color)
                days[key] = colors
                cursor.setDate(cursor.getDate() + 1)
            }
        }
        return days
    }

    // Get events for the selected day
    function getSelectedDayEvents(): var {
        root._eventsTrigger
        root._externalTrigger
        if (!root.selectedDate) return []
        const localEvents = Events.getAllEventsForDate(root.selectedDate).map(e => Object.assign({}, e, {
            source: "local",
            startDate: e.dateTime
        }))
        const externalEvents = CalendarSync.getEventsForDate(root.selectedDate) || []
        const all = localEvents.concat(externalEvents)
        all.sort((a, b) => {
            if (a.allDay && !b.allDay) return -1
            if (!a.allDay && b.allDay) return 1
            return new Date(a.startDate || a.dateTime) - new Date(b.startDate || b.dateTime)
        })
        return all
    }

    // Get upcoming events (next 3 days)
    function getUpcomingEvents(): var {
        root._eventsTrigger
        root._externalTrigger
        const now = new Date()
        now.setHours(0, 0, 0, 0)
        const events = []

        for (let dayOffset = 0; dayOffset < 3; dayOffset++) {
            const date = new Date(now)
            date.setDate(date.getDate() + dayOffset)

            const localEvents = Events.getEventsForDate(date).map(e => Object.assign({}, e, {
                source: "local",
                startDate: e.dateTime,
                _dayOffset: dayOffset
            }))
            const externalEvents = (CalendarSync.getEventsForDate(date) || []).map(e => Object.assign({}, e, {
                _dayOffset: dayOffset
            }))
            const dayEvents = localEvents.concat(externalEvents)
            dayEvents.sort((a, b) => {
                if (a.allDay && !b.allDay) return -1
                if (!a.allDay && b.allDay) return 1
                return new Date(a.startDate || a.dateTime) - new Date(b.startDate || b.dateTime)
            })
            events.push(...dayEvents)
        }

        return events.slice(0, 5) // Cap at 5 items for density
    }

    readonly property var upcomingEvents: getUpcomingEvents()
    readonly property bool hasUpcoming: (Config.options?.calendar?.showUpcoming ?? true) && upcomingEvents.length > 0
    readonly property var selectedDayEvents: getSelectedDayEvents()

    Item {
        id: viewport
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: root.implicitHeight
        clip: true

        ColumnLayout {
            id: calendarContent
            width: parent.width
            spacing: 12
            opacity: 1
            scale: 1

            LCalendar {
                id: calendarView
                Layout.fillWidth: true
                Layout.leftMargin: Lattice.space5
                Layout.rightMargin: Lattice.space5
                locale: root.locale
                markers: root.markers
                pickedDay: root.selectedDate
                onPicked: day => root.selectedDate = root.selectedDate && same(day, root.selectedDate) ? null : day
            }

            // Day detail — opacity + scale crossfade (WPageLoader pattern)
            ColumnLayout {
                id: dayDetailContent
                Layout.fillWidth: true
                Layout.leftMargin: 8
                Layout.rightMargin: 8
                spacing: 4

                visible: opacity > 0
                opacity: root.showDayDetail ? 1 : 0
                scale: root.showDayDetail ? 1.0 : 0.97
                transformOrigin: Item.Top

                Behavior on opacity {
                    NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.medium : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: root.showDayDetail ? Looks.transition.easing.bezierCurve.decelerate : Looks.transition.easing.bezierCurve.standard }
                }
                Behavior on scale {
                    NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.medium : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: root.showDayDetail ? Looks.transition.easing.bezierCurve.decelerate : Looks.transition.easing.bezierCurve.standard }
                }

                // Separator
                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Looks.colors.bg1Border
                    opacity: 0.5
                }

                // Header: selected date + close button
                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 2
                    spacing: 8

                    WText {
                        Layout.fillWidth: true
                        text: {
                            if (!root.selectedDate) return ""
                            const now = new Date()
                            if (now.toDateString() === root.selectedDate.toDateString()) return Translation.tr("Today")
                            const tomorrow = new Date(now)
                            tomorrow.setDate(tomorrow.getDate() + 1)
                            if (tomorrow.toDateString() === root.selectedDate.toDateString()) return Translation.tr("Tomorrow")
                            return root.locale.toString(root.selectedDate, "dddd, d MMMM")
                        }
                        font.pixelSize: Looks.font.pixelSize.normal
                        font.weight: Looks.font.weight.strong
                    }

                    WBorderlessButton {
                        implicitWidth: 24
                        implicitHeight: 24
                        onClicked: root.selectedDate = null
                        contentItem: Item {
                            FluentIcon {
                                anchors.centerIn: parent
                                implicitSize: 10
                                icon: "dismiss"
                                color: Looks.colors.subfg
                            }
                        }
                    }
                }

                // Events for the selected day
                Repeater {
                    model: root.selectedDayEvents

                    delegate: WaffleEventRow {
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        event: modelData
                        showDayPrefix: false
                    }
                }

                // Empty state
                WText {
                    visible: root.selectedDayEvents.length === 0
                    Layout.fillWidth: true
                    Layout.topMargin: 4
                    Layout.bottomMargin: 4
                    horizontalAlignment: Text.AlignHCenter
                    text: Translation.tr("No events")
                    font.pixelSize: Looks.font.pixelSize.small
                    color: Looks.colors.subfg
                    opacity: 0.7
                }
            }

            // Upcoming events — crossfade out when day detail is shown
            ColumnLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 8
                Layout.rightMargin: 8
                Layout.bottomMargin: 8
                spacing: 4

                visible: opacity > 0
                opacity: (root.hasUpcoming && !root.showDayDetail) ? 1 : 0
                scale: (root.hasUpcoming && !root.showDayDetail) ? 1.0 : 0.97
                transformOrigin: Item.Top

                Behavior on opacity {
                    NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.medium : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
                }
                Behavior on scale {
                    NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.medium : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
                }

                // Separator
                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Looks.colors.bg1Border
                    opacity: 0.5
                }

                WText {
                    text: Translation.tr("Upcoming")
                    font.pixelSize: Looks.font.pixelSize.small
                    font.weight: Looks.font.weight.strong
                    color: Looks.colors.subfg
                    Layout.topMargin: 2
                }

                Repeater {
                    model: root.upcomingEvents

                    delegate: WaffleEventRow {
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        event: modelData
                        showDayPrefix: true
                    }
                }
            }

            // Bottom margin
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 8
            }
        }
    }

    // Waffle-styled compact event row
    component WaffleEventRow: Item {
        id: eventRow
        required property var event
        property bool showDayPrefix: true

        implicitHeight: rowContent.implicitHeight + 6
        implicitWidth: parent?.width ?? 200

        readonly property bool isExternal: (event?.source ?? "local") === "external"
        readonly property color dotColor: isExternal ? (event?.sourceColor ?? Looks.colors.accent) : Looks.colors.accent

        Rectangle {
            anchors.fill: parent
            radius: Looks.radius.medium
            color: rowMA.containsMouse ? Looks.colors.bg1Hover : "transparent"

            Behavior on color {
                ColorAnimation {
                    duration: Looks.transition.enabled ? 70 : 0
                }
            }

            RowLayout {
                id: rowContent
                anchors.fill: parent
                anchors.margins: 4
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                spacing: 8

                // Source color bar
                Rectangle {
                    Layout.preferredWidth: 3
                    Layout.preferredHeight: parent.height - 4
                    Layout.alignment: Qt.AlignVCenter
                    radius: 1.5
                    color: eventRow.dotColor
                }

                // Title + source name
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    WText {
                        Layout.fillWidth: true
                        text: eventRow.event?.title ?? ""
                        font.pixelSize: Looks.font.pixelSize.normal
                        color: Looks.colors.fg
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }

                    WText {
                        Layout.fillWidth: true
                        visible: eventRow.isExternal && (eventRow.event?.sourceName ?? "") !== ""
                        text: eventRow.event?.sourceName ?? ""
                        font.pixelSize: Looks.font.pixelSize.tiny
                        color: Looks.colors.subfg
                        elide: Text.ElideRight
                        maximumLineCount: 1
                        opacity: 0.7
                    }
                }

                // Time
                WText {
                    text: {
                        if (eventRow.event?.allDay) return Translation.tr("All day")
                        const d = new Date(eventRow.event?.startDate ?? eventRow.event?.dateTime ?? "")
                        if (isNaN(d.getTime())) return ""
                        if (!eventRow.showDayPrefix) return Qt.formatTime(d, "HH:mm")
                        const now = new Date()
                        const tomorrow = new Date(now)
                        tomorrow.setDate(tomorrow.getDate() + 1)
                        const dayOffset = eventRow.event?._dayOffset ?? 0
                        const prefix = dayOffset === 0 ? "" : dayOffset === 1 ? Translation.tr("Tomorrow") + " " : Qt.formatDate(d, "dd/MM") + " "
                        return prefix + Qt.formatTime(d, "HH:mm")
                    }
                    font.pixelSize: Looks.font.pixelSize.small
                    font.family: Looks.font.family.monospace
                    color: Looks.colors.subfg
                }
            }

            MouseArea {
                id: rowMA
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
            }
        }
    }
}
