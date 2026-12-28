pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.iris.style
import inir.modules.shared.background.widgets

Singleton {
    id: root

    // The gallery's order (DesktopWidgetRegistry holds the widgets; one missing here goes last) and the glyphs iRiS
    // draws its own way.
    readonly property var order: ["clock", "weather", "mediaControls", "controls", "monthCalendar", "calendarUpcoming", "todo",
        "notes", "timers", "screenTime", "systemMonitor", "battery", "worldClock", "dayProgress", "dateBadge", "userCard",
        "uptime", "newsTicker", "palette", "lyrics", "visualizer", "editorial", "mascot", "japaneseTypography", "customImage",
        "imageConverter", "shape"]
    readonly property var ordered: root.order.filter(key => DesktopWidgetRegistry.has(key))
        .concat(DesktopWidgetRegistry.keys.filter(key => !root.order.includes(key)))
    readonly property var glyphs: ({ weather: "partly_cloudy_day", mediaControls: "music_note", calendarUpcoming: "event_upcoming",
        dayProgress: "wb_twilight", uptime: "timelapse" })
    function entryOf(key: string, ownTint: bool): var {
        const name = DesktopWidgetRegistry.nameOf(key)
        const tint = DesktopWidgetRegistry.tint(key)
        return { key: key, glyph: root.glyphs[key] ?? DesktopWidgetRegistry.glyph(key), english: name, label: Translation.tr(name),
            tint: ownTint ? IrisStyle.identityOf(tint) : tint }
    }

    // What the lock and the gallery offer, in identity colours.
    readonly property var galleryEntries: root.ordered.filter(key => DesktopWidgetRegistry.entry(key).lock).map(key => root.entryOf(key, true))

    // Widgets without an iRiS face that the active Design prints all the same (IrisDesignFace): they take that print as
    // their face under iRiS and keep drawing themselves everywhere else.
    readonly property var prints: ({ visualizer: IrisDesign.has("widgetVisualizer"), editorial: IrisDesign.has("widgetEditorial"),
        japaneseTypography: IrisDesign.has("widgetJapanese") })

    // The rest, listed wherever the set is: they count on the desktop and can be taken away.
    readonly property var otherEntries: root.ordered.filter(key => !DesktopWidgetRegistry.entry(key).lock)
        .map(key => root.entryOf(key, false))

    // The screens desktop widgets show on (Settings › Displays › Widgets on; none chosen: all of them). With two or more
    // the gallery and search put a widget on one of them; with one, its own switch turns it on or off.
    readonly property var widgetScreens: {
        Config.revision
        return Quickshell.screens.map(screen => String(screen?.name ?? "")).filter(name => name && DesktopWidgetLayout.outputAllowed(name))
    }
    function setWidgetOn(output: string, key: string, on: bool): void {
        if (output && root.widgetScreens.length > 1) DesktopWidgetLayout.setEnabled(output, key, on)
        else DesktopWidgetLayout.setGloballyEnabled(key, on)
    }

    // The last two words travel together, so a wrapped line never ends on a lone word ("...shows / here").
    function unwidowed(text: string): string {
        const value = String(text ?? "")
        return value.replace(/ (\S{1,12})$/, "\u00a0$1")
    }

    function capitalized(text: string): string {
        const value = String(text ?? "")
        return value.length > 0 ? value.charAt(0).toUpperCase() + value.slice(1) : value
    }

    // The cities a face can keep beside the time, west to east, by their zone (Settings offers them; a face names them).
    readonly property var cities: [
        { label: "Honolulu", value: "Pacific/Honolulu" }, { label: "Anchorage", value: "America/Anchorage" },
        { label: "Los Angeles", value: "America/Los_Angeles" }, { label: "Denver", value: "America/Denver" },
        { label: "Mexico City", value: "America/Mexico_City" }, { label: "Chicago", value: "America/Chicago" },
        { label: "New York", value: "America/New_York" }, { label: "Toronto", value: "America/Toronto" },
        { label: "Bogotá", value: "America/Bogota" }, { label: "Lima", value: "America/Lima" },
        { label: "Santiago", value: "America/Santiago" },
        { label: "Buenos Aires", value: "America/Argentina/Buenos_Aires" },
        { label: "Montevideo", value: "America/Montevideo" }, { label: "São Paulo", value: "America/Sao_Paulo" },
        { label: "Nuuk", value: "America/Nuuk" }, { label: "UTC", value: "UTC" },
        { label: "London", value: "Europe/London" }, { label: "Lisbon", value: "Europe/Lisbon" },
        { label: "Lagos", value: "Africa/Lagos" }, { label: "Madrid", value: "Europe/Madrid" },
        { label: "Paris", value: "Europe/Paris" }, { label: "Amsterdam", value: "Europe/Amsterdam" },
        { label: "Berlin", value: "Europe/Berlin" }, { label: "Stockholm", value: "Europe/Stockholm" },
        { label: "Warsaw", value: "Europe/Warsaw" }, { label: "Rome", value: "Europe/Rome" },
        { label: "Athens", value: "Europe/Athens" }, { label: "Cairo", value: "Africa/Cairo" },
        { label: "Jerusalem", value: "Asia/Jerusalem" }, { label: "Kyiv", value: "Europe/Kyiv" },
        { label: "Johannesburg", value: "Africa/Johannesburg" }, { label: "Istanbul", value: "Europe/Istanbul" },
        { label: "Riyadh", value: "Asia/Riyadh" }, { label: "Nairobi", value: "Africa/Nairobi" },
        { label: "Moscow", value: "Europe/Moscow" }, { label: "Tehran", value: "Asia/Tehran" },
        { label: "Dubai", value: "Asia/Dubai" }, { label: "Karachi", value: "Asia/Karachi" },
        { label: "New Delhi", value: "Asia/Kolkata" }, { label: "Bangkok", value: "Asia/Bangkok" },
        { label: "Jakarta", value: "Asia/Jakarta" }, { label: "Ho Chi Minh City", value: "Asia/Ho_Chi_Minh" },
        { label: "Singapore", value: "Asia/Singapore" }, { label: "Manila", value: "Asia/Manila" },
        { label: "Beijing", value: "Asia/Shanghai" }, { label: "Hong Kong", value: "Asia/Hong_Kong" },
        { label: "Seoul", value: "Asia/Seoul" }, { label: "Tokyo", value: "Asia/Tokyo" },
        { label: "Sydney", value: "Australia/Sydney" }, { label: "Auckland", value: "Pacific/Auckland" }
    ]
    // A zone's city in the person's language; one written by hand is named by its last part.
    function cityName(zone: string): string {
        const known = root.cities.find(city => city.value === zone)
        return known ? Translation.tr(known.label) : String(zone ?? "").split("/").pop().replace(/_/g, " ")
    }

    // Where a "6:52 AM" falls in the day, 0 to 1; -1 when the weather has not said.
    function dayShare(text: var): real {
        const minutes = Weather._timeToMinutes(text)
        return minutes < 0 ? -1 : minutes / 1440
    }

    function eventDate(event: var): var {
        return new Date(event?.dateTime ?? event?.startDate ?? 0)
    }

    function upcomingEvents(from: var, days: int): var {
        const now = new Date(from)
        const local = Array.from(Events.getUpcomingEvents(days) ?? [])
        const external = Array.from(CalendarSync.getUpcomingEvents(days) ?? [])
        const today = new Date(now)
        today.setHours(0, 0, 0, 0)
        const allDay = Array.from(CalendarSync.getEventsForDate(today) ?? []).filter(event => event.allDay)
        return local.concat(external, allDay.filter(event => !external.includes(event)))
            .sort((a, b) => root.eventDate(a) - root.eventDate(b))
    }

    // What the calendar has next at `at` (ms): the event running, else the next timed one within `reach` minutes, else
    // today's all-day one. `when` says it in words; title empty means nothing ahead.
    function nextEntry(at: real, reach: int): var {
        const here = new Date(at)
        const running = Array.from(CalendarSync.getEventsForDate(here) ?? []).find(event => !event.allDay && event.endDate
            && new Date(event.startDate).getTime() <= at && at < new Date(event.endDate).getTime())
        if (running) {
            const end = new Date(running.endDate).getTime()
            return { title: root.eventTitle(running), running: true, start: new Date(running.startDate).getTime(), end: end,
                left: Math.ceil((end - at) / 60000), when: Translation.tr("%1 left").arg(root.spanWords(Math.ceil((end - at) / 60000))) }
        }
        const ahead = root.upcomingEvents(here, 1)
        const next = ahead.find(event => {
            const left = root.eventDate(event).getTime() - at
            return !event.allDay && left > 0 && left <= reach * 60000
        })
        if (next) {
            const start = root.eventDate(next).getTime()
            const left = Math.ceil((start - at) / 60000)
            return { title: root.eventTitle(next), running: false, start: start, end: start + 1800000, left: left,
                when: left < 180 ? Translation.tr("in %1").arg(root.spanWords(left)) : root.clockText(new Date(start)) }
        }
        const allDay = ahead.find(event => event.allDay && root.eventDate(event).getTime() <= at)
        return { title: allDay ? root.eventTitle(allDay) : "", running: false, start: 0, end: 0, left: 0, when: "" }
    }
    function spanWords(minutes: int): string {
        return minutes < 60 ? Translation.tr("%1 min").arg(minutes)
            : minutes % 60 === 0 ? Translation.tr("%1 h").arg(minutes / 60)
            : Translation.tr("%1 h %2 min").arg(Math.floor(minutes / 60)).arg(minutes % 60)
    }

    function hasEvents(date: var): bool {
        return (Events.getEventsForDate(date) ?? []).length > 0
            || (CalendarSync.getEventsForDate(date) ?? []).length > 0
    }

    function eventTitle(event: var): string {
        return String(event?.title || event?.summary || Translation.tr("Event"))
    }

    function eventTint(event: var, fallback: color): color {
        const tint = String(event?.sourceColor ?? "")
        return tint.length > 0 ? tint : fallback
    }

    function eventWhen(event: var, now: var): string {
        if (!event)
            return ""
        const when = root.eventDate(event)
        const today = new Date(now)
        today.setHours(0, 0, 0, 0)
        const day = new Date(when)
        day.setHours(0, 0, 0, 0)
        const days = Math.round((day.getTime() - today.getTime()) / 86400000)
        // the shell's clock format, as the figures beside it ("21:30" over "9:30 p. m." read as two times)
        const time = event.allDay ? Translation.tr("All day") : root.clockText(when)
        const minutes = Math.round((when.getTime() - new Date(now).getTime()) / 60000)
        if (!event.allDay && minutes >= 0 && minutes < 60)
            return minutes < 1 ? Translation.tr("Now") : Translation.tr("In %1 min").arg(minutes)
        if (days === 0)
            return time
        if (days === 1)
            return Translation.tr("Tomorrow · %1").arg(time)
        // A week out the weekday is today's own name again ("Saturday" under Saturday 24): the date says it.
        return root.capitalized(Translation.locale.toString(when, days < 7 ? "dddd" : "ddd d")) + " · " + time
    }

    // A time as the shell writes it (12 or 24 h).
    function clockText(when: var): string {
        return Translation.locale.toString(when, String(Config.options?.time?.format ?? "hh:mm").replace(/:ss/, ""))
    }
    // Any locale's clock in its parts: "08:12", "8.12", "8:12:05 PM", "8:12 a. m.".
    function clockParts(text: var): var {
        const raw = String(text ?? "").trim()
        const match = raw.match(/^(\d{1,2})[:.](\d{2})(?:[:.](\d{2}))?\s*(.*)$/)
        return match ? { hours: match[1], minutes: match[2], seconds: match[3] ?? "", period: match[4] }
            : { hours: raw, minutes: "", seconds: "", period: "" }
    }
    // "06:02 AM" reads as "6:02" with its AM a step down, like a unit.
    function timeParts(text: string): var {
        const match = String(text).match(/^0?(\d{1,2}:\d{2})\s*([AaPp]\.?\s?[Mm]\.?)$/)
        return match ? { main: match[1], suffix: match[2].toUpperCase() } : { main: String(text), suffix: "" }
    }
    // A smooth line through values set at the middle of equal steps (cubic Hermite, Catmull-Rom tangents), flat past
    // the first and the last: what a drawn day reads its hours from.
    function smooth(values: var, t: real): real {
        const n = values.length
        if (n === 0)
            return 0
        const x = t * n - 0.5
        if (x <= 0)
            return values[0]
        if (x >= n - 1)
            return values[n - 1]
        const i = Math.floor(x)
        const f = x - i
        const p0 = values[i]
        const p1 = values[i + 1]
        const m0 = (p1 - values[Math.max(0, i - 1)]) / (i > 0 ? 2 : 1)
        const m1 = (values[Math.min(n - 1, i + 2)] - p0) / (i + 2 < n ? 2 : 1)
        const f2 = f * f
        const f3 = f2 * f
        return (2 * f3 - 3 * f2 + 1) * p0 + (f3 - 2 * f2 + f) * m0 + (-2 * f3 + 3 * f2) * p1 + (f3 - f2) * m1
    }
}
