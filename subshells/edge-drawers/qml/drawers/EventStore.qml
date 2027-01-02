import QtQuick
import "leader.js" as Leader
import "list.js" as List
import "calendar.js" as Cal

// Calendar events: an array of { id, date, time, endTime, text } in events.json,
// in the plugin's own folder (JsonFile.qml). An event without a time is all day.
Item {
    id: svc

    property alias lead: file.lead
    required property string dir

    property var events: []
    property string notice: ""
    function dismissNotice() { svc.notice = ""; }

    // unknown fields are kept, so a newer version's data survives
    function clean(e) {
        if (!Cal.isKey(e.date)) return null;
        return Object.assign({}, e, { id: String(e.id || List.newId()), time: String(e.time || ""), endTime: String(e.endTime || "") });
    }
    JsonFile {
        id: file
        dir: svc.dir
        name: "events"
        what: "event file"
        value: svc.events
        read: text => {
            const r = List.parse(text, svc.clean);
            // keep the events already in memory if the file gives us nothing
            if (!r.unreadable) svc.events = r.items;
            return r;
        }
        onProblem: text => svc.notice = text
    }

    readonly property var days: new Set(svc.events.map(e => e.date))
    function hasEvents(day) { return svc.days.has(day); }
    // all-day events first, then by time
    function forDate(day) {
        return svc.events.filter(e => e.date === day).sort((a, b) => a.time < b.time ? -1 : a.time > b.time ? 1 : 0);
    }

    // every edit returns whether it was saved, so a view can keep unsaved text
    function _commit(next) {
        if (!file.save(next)) return false;
        svc.events = next;
        return true;
    }
    // `line` is what the user typed, such as "14:00 dentist"
    function add(day, line) {
        const p = Cal.parseEntry(line);
        if (p.text === "") return false;
        return svc._commit(svc.events.concat([{ id: List.newId(), date: day, time: p.time, endTime: p.endTime, text: p.text }]));
    }
    // the same line again for one there is
    function change(id, line) {
        const p = Cal.parseEntry(line);
        if (p.text === "" || !svc.events.some(e => e.id === id)) return false;
        return svc._commit(svc.events.map(e => e.id === id ? Object.assign({}, e, { time: p.time, endTime: p.endTime, text: p.text }) : e));
    }
    function remove(id) { return svc._remove(e => e.id === id); }
    // every event of a day, which one undo brings back
    function removeDay(day) { return svc._remove(e => e.date === day); }
    function _remove(which) {
        const r = List.take(svc.events, which);
        if (r.taken.length === 0 || !svc._commit(r.kept)) return false;
        Leader.state.undoEvents = Leader.state.undoEvents.concat([r.taken]).slice(-20);
        return true;
    }
    // brings back the last one deleted, and returns it
    function undo() {
        const stack = Leader.state.undoEvents;
        if (stack.length === 0) return null;
        const last = stack[stack.length - 1];
        if (!svc._commit(List.putBack(svc.events, last))) return null;
        Leader.state.undoEvents = stack.slice(0, -1);
        return last[0].item;
    }
}
