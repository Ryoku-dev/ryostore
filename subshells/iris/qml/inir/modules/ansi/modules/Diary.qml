pragma Singleton

import QtQuick
import Quickshell
import inir.services

// The person's own events and those of the calendars they follow, one day at a time.
Singleton {
    id: root
    readonly property bool worn: Plugins.active === "ansi"
    property int revision: 0
    Connections {
        target: Events
        enabled: root.worn
        function onListChanged(): void { root.revision++ }
    }
    Connections {
        target: CalendarSync
        enabled: root.worn
        function onEventsUpdated(): void { root.revision++ }
    }
    onWornChanged: root.revision++
    // [{ title, location, at, allDay }], in order.
    function on(day: date): var {
        void root.revision
        return Array.from(Events.getAllEventsForDate(day) ?? []).concat(Array.from(CalendarSync.getEventsForDate(day) ?? [])).map(event => ({
            title: String(event.title || event.summary || Translation.tr("Event")), location: String(event.location ?? ""),
            at: new Date(event.startDate || event.dateTime), allDay: Boolean(event.allDay)
        })).sort((a, b) => (a.allDay ? 0 : a.at.getTime()) - (b.allDay ? 0 : b.at.getTime()))
    }
}
