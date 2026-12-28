pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.ansi.style

// The calendars that come from a link: on or off, their colour, their name and what they bring.
FocusScope {
    id: root
    property bool active: false
    signal pointed()
    readonly property string help: Translation.tr("Space turns one on or off, Enter renames it, Delete removes it. A new one is its iCal link.")
    readonly property var feeds: Array.from(Config.options?.calendar?.externalSync?.sources ?? [])
    property int at: 0
    implicitHeight: (root.feeds.length + 1) * Tui.ch
    focus: true
    onActiveChanged: if (root.active) { root.at = Math.min(root.at, root.feeds.length); keys.forceActiveFocus() }

    // The service keeps the words of curl and of the parser; here is what they mean (22 is an error of the site).
    function trouble(feed: var): string {
        const error = String(CalendarSync.sourceStatuses?.[feed.id]?.error ?? "")
        return error.length === 0 ? "" : error.startsWith("Parse error") ? Translation.tr("That link is not a calendar")
            : /code 22\b/.test(error) ? Translation.tr("The link answered with an error") : Network.online ? Translation.tr("Couldn't reach it") : Translation.tr("Offline")
    }
    function brings(feed: var): string {
        const now = new Date()
        const next = Array.from(CalendarSync.events ?? []).filter(event => event.sourceId === feed.id && new Date(event.endDate) >= now).sort((a, b) => new Date(a.startDate) - new Date(b.startDate))[0]
        return next ? Translation.locale.toString(new Date(next.startDate), "ddd d") + "  " + next.title : Translation.tr("Nothing in the next weeks")
    }
    function nameOf(link: string): string {
        const host = (/^[a-z]+:\/\/([^\/:?#]+)/i.exec(link)?.[1] ?? "").toLowerCase().replace(/^www\./, "")
        return host.includes("google") ? "Google Calendar" : /outlook|office|live\.com/.test(host) ? "Outlook" : host.includes("icloud") ? "iCloud" : link.includes("remote.php/dav") ? "Nextcloud" : host || Translation.tr("Calendar")
    }
    function add(text: string): void {
        const link = text.trim().replace(/^webcal:\/\//i, "https://")
        if (!/^https?:\/\/\S+$/i.test(link)) return
        CalendarSync.addSource(root.nameOf(link), link, "")
        if (!(Config.options?.calendar?.externalSync?.enable ?? false)) Config.setNestedValue("calendar.externalSync.enable", true)
        CalendarSync.forceRefreshAll()
        fresh.clear()
        root.at = root.feeds.length
    }
    function recolour(feed: var): void {
        const from = CalendarSync.presetColors, at = from.findIndex(colour => colour.toLowerCase() === String(feed.color).toLowerCase())
        CalendarSync.updateSource(feed.id, { color: from[(at + 1) % from.length] })
    }

    Item {
        id: keys
        focus: true
        Accessible.role: Accessible.List
        Accessible.name: Translation.tr("Other calendars")
        Keys.onPressed: event => {
            const feed = root.feeds[root.at]
            if ((event.key === Qt.Key_Down || event.key === Qt.Key_J) && root.at < root.feeds.length) root.at++
            else if ((event.key === Qt.Key_Up || event.key === Qt.Key_K) && root.at > 0) root.at--
            else if ([Qt.Key_Return, Qt.Key_Enter].includes(event.key)) feed ? lines.itemAt(root.at).write() : fresh.input.forceActiveFocus()
            else if (event.key === Qt.Key_Space) feed ? CalendarSync.toggleSource(feed.id, !feed.enabled) : fresh.input.forceActiveFocus()
            else if (event.key === Qt.Key_Delete && feed) CalendarSync.removeSource(feed.id)
            else if (event.key === Qt.Key_C && feed) root.recolour(feed)
            else return
            event.accepted = true
        }
    }
    Repeater {
        id: lines
        model: root.feeds.length
        THand {
            id: line
            required property int index
            readonly property var feed: root.feeds[line.index] ?? ({})
            readonly property bool here: root.active && root.at === line.index
            readonly property string wrong: line.feed.enabled ? root.trouble(line.feed) : ""
            function write(): void { called.input.forceActiveFocus() }
            y: line.index * Tui.ch
            width: root.width
            height: Tui.ch
            onClicked: { root.pointed(); root.at = line.index; keys.forceActiveFocus(); CalendarSync.toggleSource(line.feed.id, !line.feed.enabled) }
            Accessible.role: Accessible.CheckBox
            Accessible.name: String(line.feed.name ?? "")
            Accessible.checked: line.feed.enabled === true
            Rectangle { anchors.fill: parent; color: line.here ? Tui.cursorRow : line.over ? Tui.hover : "transparent" }
            TText { x: Tui.cw * 2; say: line.feed.enabled ? "[x]" : "[ ]"; color: line.feed.enabled ? Tui.accent : Tui.dim }
            THand {
                x: Tui.cw * 6
                width: Tui.cw * 2
                height: Tui.ch
                Accessible.role: Accessible.Button
                Accessible.name: Translation.tr("Color")
                onClicked: { root.pointed(); root.at = line.index; root.recolour(line.feed) }
                TText { say: "■"; color: line.feed.color ?? Tui.accent }
            }
            TField {
                id: called
                x: Tui.cw * 9
                width: Tui.cw * Math.max(12, Math.floor(Tui.cols(root.width) * 0.3))
                prompt: ""
                raw: true
                name: Translation.tr("Name")
                text: String(line.feed.name ?? "")
                input.activeFocusOnTab: false
                input.onActiveFocusChanged: if (input.activeFocus) { root.pointed(); root.at = line.index } else called.keep()
                function keep(): void { const said = called.text.trim(); if (said.length > 0 && said !== line.feed.name) CalendarSync.updateSource(line.feed.id, { name: said }) }
                onEntered: { called.keep(); keys.forceActiveFocus() }
                Keys.onEscapePressed: { called.text = String(line.feed.name ?? ""); keys.forceActiveFocus() }
            }
            TText {
                x: called.x + called.width + Tui.cw * 2
                width: Math.max(0, root.width - x - Tui.cw * 5)
                say: line.wrong || (line.feed.enabled ? root.brings(line.feed) : "")
                color: line.wrong.length > 0 ? Tui.yellow : Tui.soft
            }
            TButton { anchors.right: parent.right; plain: true; focusable: false; danger: true; label: "x"; name: Translation.tr("Remove"); onClicked: CalendarSync.removeSource(line.feed.id) }
        }
    }
    Rectangle { y: root.feeds.length * Tui.ch; width: parent.width; height: Tui.ch; color: root.active && root.at === root.feeds.length ? Tui.cursorRow : "transparent" }
    TField {
        id: fresh
        x: Tui.cw * 2
        y: root.feeds.length * Tui.ch
        width: root.width - Tui.cw * 4
        prompt: "+ "
        raw: true
        name: Translation.tr("Add a calendar")
        placeholder: "https://…/basic.ics"
        input.activeFocusOnTab: false
        input.onActiveFocusChanged: if (input.activeFocus) { root.pointed(); root.at = root.feeds.length }
        onEntered: { root.add(fresh.text); keys.forceActiveFocus() }
        Keys.onEscapePressed: { fresh.clear(); keys.forceActiveFocus() }
    }
}
