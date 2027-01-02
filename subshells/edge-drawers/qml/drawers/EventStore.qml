import QtQuick
import "list.js" as List
import "calendar.js" as Cal

// Calendar events: an array of { id, date, time, endTime, text } in events.json,
// in the widget's own folder (JsonFile.qml). An event without a time is all day.
ListStore {
    id: svc

    name: "events"
    what: "event file"

    // unknown fields are kept, so a newer version's data survives
    clean: e => !Cal.isKey(e.date) ? null
        : Object.assign({}, e, { id: String(e.id || List.newId()), time: String(e.time || ""), endTime: String(e.endTime || "") })

    readonly property var days: new Set(svc.items.map(e => e.date))
    function hasEvents(day) { return svc.days.has(day); }
    // all-day events first, then by time
    function forDate(day) {
        return svc.items.filter(e => e.date === day).sort((a, b) => a.time < b.time ? -1 : a.time > b.time ? 1 : 0);
    }

    // `line` is what the user typed, such as "14:00 dentist"
    function add(day, line) {
        const p = Cal.parseEntry(line);
        if (p.text === "") return false;
        return svc.commit(svc.items.concat([{ id: List.newId(), date: day, time: p.time, endTime: p.endTime, text: p.text }]));
    }
    // the same line again for one there is
    function change(id, line) {
        const p = Cal.parseEntry(line);
        if (p.text === "" || !svc.items.some(e => e.id === id)) return false;
        return svc.commit(svc.items.map(e => e.id === id ? Object.assign({}, e, { time: p.time, endTime: p.endTime, text: p.text }) : e));
    }
    function remove(id) { return svc.take(e => e.id === id); }
    // every event of a day, which one undo brings back
    function removeDay(day) { return svc.take(e => e.date === day); }
    // brings back the last one deleted, and returns it
    function undo() {
        const back = svc.putBack(e => e);
        return back && back[0];
    }
}
