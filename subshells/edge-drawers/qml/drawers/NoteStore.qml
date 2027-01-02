pragma ComponentBehavior: Bound
import QtQuick
import "notes.js" as Notes
import "categories.js" as Categories

// The notes, their tabs, and what is saved when.
//
// Typing never touches a note's file. It goes to a draft, half a second after
// the last key and at least every two seconds; save() writes the file, and only
// then is the draft dropped. A draft is read back when the drawers start, so a
// crash costs two seconds of typing.
//
// A note is called what its file is. One never saved goes by the name the user
// gave it, or else by its first line. A category (see categories.js) is a
// folder in the notes folder, so moving a note moves its file; what is typed and
// not saved stays a draft then too.
//
// `files` does the reading and writing: NoteFiles, or a stand-in in the tests.
Item {
    id: store

    property bool on: true              // nothing is read or made until it is
    required property var files
    required property string home       // the user's home folder
    required property string stateDir
    property string chosen: ""          // the user's folder for new notes, if any
    readonly property string folder: store.chosen === "" ? store.stateDir + "/notes" : Notes.folder(store.chosen, store.home)
    readonly property string draftDir: store.stateDir + "/drafts"
    readonly property string stateFile: store.stateDir + "/notes.json"

    property bool ready: false
    property var notes: []               // every note that is open or unsaved
    readonly property ListModel tabs: ListModel {}   // { uid }, in order
    property string current: ""
    readonly property var note: store.byUid(store.current)
    property var outside: []             // notes kept in other folders
    property var rows: []                // the list of all notes
    readonly property var entries: store.category === "" ? store.rows : store.rows.filter(r => r.category === store.category)
    property string message: ""
    property var deleted: null           // what the last delete took, a list of notes, for undoDelete

    function byUid(uid) { return store.notes.find(n => n.uid === uid) || null; }
    function say(text) { store.message = text; }
    function short(path) { return Notes.shorten(path, store.home); }
    function titleOf(note) { return note.path ? Notes.stemOf(note.path) : note.name || Notes.title(note.text) || "New note"; }

    Component { id: noteType; Note {} }
    property int made: 0
    function make(props) {
        const n = noteType.createObject(store, Object.assign({ uid: Date.now().toString(36) + "-" + (store.made++) }, props));
        store.notes = store.notes.concat([n]);
        return n;
    }
    function drop(note) {
        store.notes = store.notes.filter(n => n !== note);
        note.destroy();
    }

    // ── files ──
    function sumOf(raw) { return Qt.md5(raw).toString(); }
    // a file's text as it is typed in, without its byte order mark
    function plain(raw) { return raw.replace(/^\ufeff/, "").replace(/\r\n/g, "\n"); }
    // take a file's text as the saved version
    function adopt(note, raw) {
        note.crlf = raw.indexOf("\r\n") >= 0;
        note.base = store.plain(raw);
        note.sum = store.sumOf(raw);
        note.lost = false;
    }
    function raw(note) { return note.crlf ? note.text.replace(/\n/g, "\r\n") : note.text; }
    function draftOf(note) { return store.draftDir + "/" + note.uid + ".json"; }

    // ── drafts ──
    property var due: []                 // uids with typing not yet in a draft
    Timer { id: pause; interval: 500; onTriggered: store.writeDrafts() }
    Timer { id: longest; interval: 2000; onTriggered: store.writeDrafts() }
    function edit(uid, text) {
        const n = store.byUid(uid);
        if (!n || n.text === text) return;
        n.text = text;
        n.touched = Date.now();
        if (store.due.indexOf(uid) < 0) store.due = store.due.concat([uid]);
        pause.restart();
        if (!longest.running) longest.start();
    }
    // a rebuilt service (Main.qml) must find everything that was typed
    Component.onDestruction: if (store.ready) { store.writeDrafts(); store.files.finish(); }
    function writeDrafts() {
        pause.stop(); longest.stop();
        const due = store.due;
        store.due = [];
        for (const uid of due) {
            const n = store.byUid(uid);
            if (!n) continue;
            if (n.unsaved) store.files.writeLater(store.draftOf(n), JSON.stringify({ path: n.path, name: n.name, category: n.category, sum: n.sum, crlf: n.crlf, touched: n.touched, text: n.text }));
            else store.files.remove(store.draftOf(n));
        }
    }
    function draft(note) { store.due = store.due.concat([note.uid]); store.writeDrafts(); }
    function dropDraft(note) {
        store.due = store.due.filter(u => u !== note.uid);
        store.files.remove(store.draftOf(note));
    }
    Connections {
        target: store.files
        function onDraftFailed() { store.say("This text could not be backed up. Is the disk full?"); }
        function onChanged(path) { store.changedOutside(path); }
    }

    // ── starting ──
    property bool started: false
    Component.onCompleted: store.start()
    onOnChanged: store.start()
    function start() {
        if (!store.on || store.started) return;
        store.started = true;
        store.files.ensure([store.stateDir, store.folder, store.draftDir], () =>
            store.files.list(store.draftDir, found => store.restore(found)));
    }
    function parse(text) { try { return JSON.parse(text); } catch (e) { return null; } }
    function restore(found) {
        for (const f of found.filter(f => f.name.endsWith(".json"))) {
            const read = store.files.read(f.path), d = read.ok ? store.parse(read.text) : null;
            if (!d || typeof d.text !== "string") continue;
            const n = store.make({ uid: f.name.slice(0, -5), path: d.path || "", name: Notes.cleanName(String(d.name || "")), category: String(d.category || ""), touched: d.touched || 0 });
            const file = n.path ? store.files.read(n.path) : { ok: false };
            if (file.ok && !store.ruined(file.text, d.sum)) store.adopt(n, file.text);
            else if (n.path) n.lost = true;
            n.text = d.text;
            n.sum = d.sum || "";     // what it was written against, to notice a change since
            n.crlf = !!d.crlf;
            // saved, but stopped before the draft was dropped
            if (!n.unsaved) { store.dropDraft(n); store.drop(n); }
        }
        const read = store.files.read(store.stateFile), s = (read.ok && store.parse(read.text)) || {};
        store.outside = (s.outside || []).filter(p => typeof p === "string" && !store.inside(p));
        store.order = (s.categories || []).filter(c => typeof c === "string");
        store.category = String(s.category || "");
        for (const t of s.tabs || []) {
            const n = store.byUid(t.uid) || (t.path ? store.load(t.path) : null);
            if (n) store.tabs.append({ uid: n.uid });
        }
        if (store.tabs.count === 0) store.addTab(store.notes[0] || store.make({}));
        const at = Math.min(Math.max(0, s.current || 0), store.tabs.count - 1);
        store.current = store.last[store.category] = store.tabs.get(at).uid;
        store.used = s.folder || store.folder;
        store.ready = true;
        store.follow();
        store.remember();
        store.refresh();
    }
    // the open tabs and where notes are, for next time
    function remember() {
        if (!store.ready) return;
        const tabs = [];
        for (let i = 0; i < store.tabs.count; i++) {
            const n = store.byUid(store.tabs.get(i).uid);
            tabs.push({ uid: n.uid, path: n.path });
        }
        store.files.watch(store.notes.map(n => n.path).filter(p => p));
        store.files.writeLater(store.stateFile, JSON.stringify({ tabs: tabs, current: store.indexOf(store.current), outside: store.outside, folder: store.used, categories: store.order, category: store.category }));
    }

    // When another folder is chosen, the notes in the old one stay there, and
    // in the list.
    property string used: ""             // the folder when last looked at
    onFolderChanged: if (store.ready) store.follow()
    function follow() {
        const old = store.used, now = store.folder;
        if (old === now) return;
        store.used = now;
        store.showCategory("");
        store.files.ensure([now], ok => { if (!ok) store.say("Could not use the folder " + store.short(now)); });
        store.files.list(old, found => {
            const kept = found.filter(f => !f.isDir && Notes.isNote(f.name) && !Notes.hidden(f.path, old)).map(f => f.path);
            store.outside = store.outside.concat(kept).filter((p, i, all) => !store.inside(p) && all.indexOf(p) === i);
            store.remember();
            store.refresh();
        }, 2);
    }

    // ── tabs ──
    // those of the category shown
    readonly property var shownTabs: {
        const out = [];
        for (let i = 0; i < store.tabs.count; i++) {
            const n = store.byUid(store.tabs.get(i).uid);
            if (n && (store.category === "" || store.categoryOf(n) === store.category)) out.push(n.uid);
        }
        return out;
    }
    property var last: ({})              // the note last shown in each category
    function indexOf(uid) {
        for (let i = 0; i < store.tabs.count; i++) if (store.tabs.get(i).uid === uid) return i;
        return -1;
    }
    function addTab(note) {
        if (store.indexOf(note.uid) < 0) store.tabs.append({ uid: note.uid });
        store.show(note.uid);
    }
    // one of another category brings that along
    function show(uid) {
        const n = store.byUid(uid);
        if (store.category !== "" && store.categoryOf(n) !== store.category) store.category = store.categoryOf(n);
        store.last[store.category] = uid;
        store.current = uid;
        store.remember();
    }
    // shows `uid` if it is in the category shown, or else something that is
    function settle(uid) {
        const s = store.shownTabs, to = s.indexOf(uid) >= 0 ? uid : s.indexOf(store.current) >= 0 ? store.current : s[0];
        if (to) store.show(to); else store.addTab(store.fresh());
    }
    function step(by) {
        const s = store.shownTabs, n = s.length;
        store.show(s[(s.indexOf(store.current) + by + n) % n]);
    }
    function blank(note) { return note && !note.path && note.text === "" && note.name === ""; }
    function fresh() { return store.make({ touched: Date.now(), category: store.category }); }
    function create() {
        store.say("");
        if (!store.blank(store.note)) store.addTab(store.fresh());
    }
    // an unsaved note stays, with its draft
    function closeTab(uid) {
        const n = store.byUid(uid);
        if (store.indexOf(uid) < 0) return;
        store.writeDrafts();
        if (store.current === uid) {
            const s = store.shownTabs, at = s.indexOf(uid), next = s[at + 1] || s[at - 1];
            if (next) store.show(next); else store.addTab(store.fresh());
        }
        store.tabs.remove(store.indexOf(uid));
        if (!n.unsaved) store.drop(n);
        store.remember();
    }

    // ── opening ──
    function garbled(text) { return /[\0\ufffd]/.test(text); }     // it is no text
    // no text, and not what this note put there itself
    function ruined(raw, sum) { return store.garbled(raw) && store.sumOf(raw) !== sum; }
    // a note from its file, or null with a message
    function load(path) {
        const have = store.notes.find(n => n.path === path);
        if (have) return have;
        const read = store.files.read(path);
        if (!read.ok) { store.say("Could not open " + store.short(path)); return null; }
        if (store.garbled(read.text)) { store.say("Not a text file: " + store.short(path)); return null; }
        const n = store.make({ path: path });
        store.adopt(n, read.text);
        n.text = n.base;
        return n;
    }
    function open(path) {
        store.say("");
        const n = store.load(path);
        if (!n) { store.outside = store.outside.filter(p => p !== path); return false; }
        const was = store.note;
        store.noteOutside(path);
        store.addTab(n);
        if (store.blank(was) && was !== n) store.closeTab(was.uid);
        return true;
    }
    // a large file is opened the second time it is asked for
    property string confirmed: ""
    function sure(path, size) {
        if (size <= Notes.LARGE || store.confirmed === path) return true;
        store.confirmed = path;
        store.say(Notes.size(size) + " is large, so typing may lag. Enter again to open it");
        return false;
    }
    function noteOutside(path) {
        if (!store.inside(path) && store.outside.indexOf(path) < 0) store.outside = store.outside.concat([path]);
    }
    // the list: unsaved ones first, then the newest
    // The folder is read, and its folders, which are the categories. Only the
    // newest reading counts; `then` runs after one that began after the call.
    property int reading: 0
    property var after: []
    function refresh(then) {
        if (!store.ready) return;
        if (then) store.after.push(then);
        const turn = ++store.reading;
        store.files.list(store.folder, all => {
            if (turn !== store.reading) return;
            const found = all.filter(f => !Notes.hidden(f.isDir ? f.path + "/" : f.path, store.folder));
            store.categories = Categories.ordered(found.filter(f => f.isDir && Notes.dirOf(f.path) === store.folder).map(f => f.name), store.order);
            for (const n of store.notes) if (!n.path && store.categories.indexOf(n.category) < 0) n.category = "";
            if (store.category !== "" && store.categories.indexOf(store.category) < 0) store.showCategory("");
            const rows = found.filter(f => !f.isDir && Notes.isNote(f.name)).map(f => ({ path: f.path, title: Notes.stemOf(f.path), touched: f.modified, size: f.size }));
            for (const p of store.outside) if (!rows.some(r => r.path === p)) rows.push({ path: p, title: Notes.stemOf(p), touched: 0, size: 0 });
            for (const n of store.notes) {
                if (!n.unsaved) continue;
                const row = n.path ? rows.find(r => r.path === n.path) : null;
                if (row) row.uid = n.uid;
                else rows.push({ path: n.path, title: store.titleOf(n), touched: n.touched, size: 0, uid: n.uid });
            }
            for (const r of rows) r.category = r.path ? store.categoryAt(r.path) : store.categoryOf(store.byUid(r.uid));
            store.rows = rows.sort((a, b) => (b.uid ? 1 : 0) - (a.uid ? 1 : 0) || b.touched - a.touched);
            const after = store.after;
            store.after = [];
            for (const f of after) f();
        }, 2);
    }
    function openEntry(e) {
        if (!e.uid) return store.sure(e.path, e.size) && store.open(e.path);
        store.say("");
        store.addTab(store.byUid(e.uid));
        return true;
    }

    // ── saving ──
    function taken(path) { return store.files.exists(path); }
    function put(note, path) {
        const raw = store.raw(note);
        if (!store.files.write(path, raw)) {
            store.say("Could not save to " + store.short(path) + ". Your text is kept as a draft.");
            store.draft(note);       // it may not be in one yet
            return false;
        }
        note.path = path;
        store.adopt(note, raw);
        note.base = note.text;   // a byte order mark can be pasted in, and stays then
        store.dropDraft(note);
        store.noteOutside(path);
        store.remember();
        return true;
    }
    function save() {
        const n = store.note;
        if (!n || store.blank(n)) { store.say("Nothing to save yet"); return false; }
        if (store.held(n)) return false;
        if (!n.path) {
            const ok = store.put(n, Notes.freePath(store.dirOf(n.category), n.name || Notes.fileName(n.text), store.taken));
            if (ok) store.say("Saved as " + Notes.nameOf(n.path));
            return ok;
        }
        if (!n.unsaved) { store.say("Already saved"); return true; }
        const now = store.files.read(n.path);
        if (now.ok ? store.sumOf(now.text) !== n.sum : store.taken(n.path)) {
            const was = Notes.nameOf(n.path);
            const ok = store.put(n, Notes.freePath(Notes.dirOf(n.path), Notes.stemOf(n.path) + " (mine)", store.taken));
            if (ok) store.say(was + " was changed elsewhere, so yours is " + Notes.nameOf(n.path));
            return ok;
        }
        const ok = store.put(n, n.path);
        if (ok) store.say("Saved");
        return ok;
    }
    // Moves the note. The old file goes to the trash once the new one is written.
    function saveTo(typed) {
        const n = store.note;
        if (!n || store.blank(n)) { store.say("Nothing to save yet"); return false; }
        if (store.held(n)) return false;
        const t = Notes.target(typed, store.home, n.name || n.text);
        if (t.error) { store.say(t.error); return false; }
        if (t.path === n.path) return store.save();
        if (store.taken(t.path)) { store.say(Notes.nameOf(t.path) + " is already there"); return false; }
        const from = n.path, there = from ? store.files.read(from) : { ok: false };
        const changed = there.ok && store.sumOf(there.text) !== n.sum;
        if (!store.put(n, t.path)) return false;
        store.outside = store.outside.filter(p => p !== from);
        store.say("Moved to " + store.short(t.path));
        // one changed elsewhere holds text this note doesn't, so it stays
        if (there.ok && !changed) store.files.trash([from], ok => { if (!ok) store.say("Moved, but the old file is still there"); });
        store.show(n.uid);
        return true;
    }
    // back to the file as it is now
    function revert() {
        const n = store.note;
        if (!n || !n.path) return;
        const now = store.files.read(n.path);
        if (!now.ok) { store.say("Its file is gone"); return; }
        if (store.ruined(now.text, n.sum)) { store.say("Not a text file: " + store.short(n.path)); return; }
        store.adopt(n, now.text);
        n.text = n.base;
        store.dropDraft(n);
        store.say("Back to the saved version");
    }
    function changedOutside(path) {
        const n = store.notes.find(n => n.path === path);
        if (!n || n.moving) return;
        const now = store.files.read(path);
        if (!now.ok) {
            // its text is kept, so that it can be saved again
            if (store.taken(path) || (n.lost && n.sum === "")) return;
            n.lost = true;
            n.sum = "";
            store.draft(n);
        } else if (store.ruined(now.text, n.sum)) {
            // As if it were gone, for saving that text would ruin the file. The
            // sum stays, to tell this from one that is.
            if (n.lost) return;
            n.lost = true;
            store.draft(n);
            store.say(Notes.nameOf(path) + " is no longer a text file. Your text is kept as a draft");
        } else if (n.lost && n.sum !== "" && n.text === n.base) {
            // text again, and nothing was typed meanwhile
            store.adopt(n, now.text);
            n.text = n.base;
            store.dropDraft(n);
        } else if (!n.unsaved && store.sumOf(now.text) !== n.sum) {
            store.adopt(n, now.text);
            n.text = n.base;
        }
    }

    // ── names and moving ──
    // `e` is a note as the list has it: { path } and, when it is open or
    // unsaved, { uid }
    function noteOf(e) { return e.uid ? store.byUid(e.uid) : store.notes.find(n => n.path === e.path) || null; }
    function held(note) { if (note.moving) store.say("Its file is being moved. Try again"); return note.moving; }
    // what was at `from`, or in that folder, is now at `to`
    function _follow(from, to) {
        const at = p => p === from ? to : p.startsWith(from + "/") ? to + p.slice(from.length) : p;
        for (const n of store.notes) {
            const path = at(n.path);
            if (path === n.path) continue;
            n.path = path;
            if (n.unsaved) store.draft(n);
        }
        store.outside = store.outside.map(at).filter(p => !store.inside(p));
    }
    // renames a note's file, or a whole folder of them
    function _move(from, to, done) {
        const uids = store.notes.filter(n => n.path === from || n.path.startsWith(from + "/")).map(n => n.uid);
        const hold = on => { for (const n of store.notes) if (uids.indexOf(n.uid) >= 0) n.moving = on; };
        hold(true);
        store.files.move(from, to, ok => {
            hold(false);
            if (ok) store._follow(from, to);
            else store.say("Could not move " + Notes.nameOf(from));
            done(ok);
        });
    }
    function _moved() {
        store.settle(store.current);
        store.remember();
        store.refresh();
    }
    // what is wrong with the name, or ""
    function renameNote(e, typed) {
        const n = store.noteOf(e), name = Notes.cleanName(typed), path = n ? n.path : e.path;
        if (name === "") return "Type a name";
        if (n && store.held(n)) return "";
        if (!path) { n.name = name; store.draft(n); store.refresh(); return ""; }
        const to = Notes.dirOf(path) + "/" + name + Notes.endOf(path);
        if (to === path) return "";
        if (store.taken(to)) return Notes.nameOf(to) + " is already there";
        store._send(n, path, to, () => {});
        return "";
    }
    // puts a note in a category, "" for none
    function place(e, category) {
        const n = store.noteOf(e), path = n ? n.path : e.path;
        if ((n ? store.categoryOf(n) : store.categoryAt(path)) === category || (n && store.held(n))) return;
        if (!path) { n.category = category; store.draft(n); store._moved(); return; }
        store._send(n, path, Notes.freePath(store.dirOf(category), Notes.stemOf(path), store.taken, Notes.endOf(path)),
            () => store.say("Moved to " + (category || "the notes folder")));
    }
    function _send(n, path, to, then) {
        // it has no file, so the next one it gets is there
        if (n && n.lost) { n.sum = ""; store._follow(path, to); store._moved(); return; }
        store._move(path, to, ok => { store._moved(); if (ok) then(); });
    }

    // ── categories ──
    property var categories: []
    property var order: []               // as the user put them, for next time
    property string category: ""
    function dirOf(category) { return category === "" ? store.folder : store.folder + "/" + category; }
    function categoryAt(path) {
        const dir = Notes.dirOf(path);
        return dir !== store.folder && Notes.dirOf(dir) === store.folder && !Notes.hidden(path, store.folder) ? Notes.nameOf(dir) : "";
    }
    function categoryOf(note) { return note.path ? store.categoryAt(note.path) : note.category; }
    function inside(path) { return Notes.dirOf(path) === store.folder || store.categoryAt(path) !== ""; }
    function showCategory(name) {
        const was = store.note;
        store.category = name;
        store.settle(store.last[name]);
        // an empty note was only there to have something to show
        if (was && store.blank(was) && was.uid !== store.current) store.closeTab(was.uid);
    }
    function _names(names) { store.order = names; store.categories = names; }
    function orderCategories(names) { store._names(names); store.remember(); }
    function addCategory(typed, done) {
        const name = typed.trim(), wrong = Categories.problem(name, store.categories, "");
        if (wrong !== "") return wrong;
        store.files.ensure([store.dirOf(name)], ok => {
            if (!ok) { store.say("Could not make a folder for " + name); return; }
            store.order = store.categories.concat([name]);
            store.refresh(() => { store.remember(); if (done) done(name); });
        });
        return "";
    }
    function renameCategory(name, typed) {
        const to = typed.trim(), wrong = Categories.problem(to, store.categories, name);
        if (wrong !== "" || to === name) return wrong;
        store._move(store.dirOf(name), store.dirOf(to), ok => {
            if (!ok) return;
            const shown = store.category === name;
            for (const n of store.notes) if (!n.path && n.category === name) { n.category = to; store.draft(n); }
            store._names(store.categories.map(c => c === name ? to : c));
            store.last[to] = store.last[name];
            if (shown) store.category = to;
            store._moved();
        });
        return "";
    }
    // Its notes go to the notes folder. The folder goes only if nothing else is
    // in it.
    function dropCategory(name) {
        const dir = store.dirOf(name);
        store.files.list(dir, found => {
            const left = found.filter(f => !f.isDir && Notes.isNote(f.name)).map(f => f.path);
            const next = () => {
                const path = left.shift();
                if (path) store._move(path, Notes.freePath(store.folder, Notes.stemOf(path), store.taken, Notes.endOf(path)), next);
                else store.files.rmdir(dir, gone => store._dropped(name, dir, gone, ". Its notes are under All", ""));
            };
            next();
        });
    }
    // `said` when the folder is gone, `more` when it is not
    function _dropped(name, dir, gone, said, more) {
        if (gone) {
            for (const n of store.notes) {
                if (!n.path && n.category === name) { n.category = ""; store.draft(n); }
                // one whose file had gone already
                else if (n.path.startsWith(dir + "/")) { n.sum = ""; store._follow(n.path, Notes.freePath(store.folder, Notes.stemOf(n.path), store.taken, Notes.endOf(n.path))); }
            }
            store._names(store.categories.filter(c => c !== name));
            if (store.category === name) store.category = "";
            store.say("Deleted " + name + said);
        } else store.files.list(dir, rest => store.say(name + " stays, as its folder has other things in it"
            + (rest.length ? ": " + rest[0].name + (rest.length > 1 ? " and " + (rest.length - 1) + " more" : "") : "") + more));
        store._moved();
    }
    // whether a note is in it, for a category that can be deleted with its notes
    function holds(name) { return store.rows.some(r => r.category === name) || store.notes.some(n => n.unsaved && store.categoryOf(n) === name); }
    // Deletes the notes in it, one by one, and then it. Only what the list shows
    // as its notes; the folder goes only if nothing else is in it. It stops at a
    // note that can't be deleted. One undoDelete brings back all that went.
    property bool emptying: false
    function dropContents(name) {
        if (store.emptying) return;
        store.emptying = true;
        const dir = store.dirOf(name), shown = store.category === name, went = [];
        store.files.list(dir, found => {
            const left = found.filter(f => !f.isDir && Notes.isNote(f.name) && !Notes.hidden(f.path, store.folder)).map(f => ({ path: f.path, title: Notes.stemOf(f.path) }));
            // those in no file, or whose file is gone
            for (const n of store.notes)
                if (n.unsaved && store.categoryOf(n) === name && !left.some(e => e.path === n.path)) left.push({ uid: n.uid, path: n.path, title: store.titleOf(n) });
            // so that no empty note is made in it when its last tab closes
            if (shown) store.showCategory("");
            const end = () => {
                store.emptying = false;
                if (went.length > 0) store.deleted = went;
            };
            const next = () => {
                const e = left.shift();
                if (!e) {
                    const n = went.length, notes = n === 1 ? "note" : n + " notes", back = ". Ctrl+Z brings " + (n === 1 ? "it" : "them") + " back";
                    store.files.rmdir(dir, gone => { end(); store._dropped(name, dir, gone, n ? " and its " + notes + back : "", n ? ". Its " + notes + " went" + back : ""); });
                    return;
                }
                // it could not be brought back
                if (!store.noteOf(e) && store.garbled(store.files.read(e.path).text)) { next(); return; }
                store._trash(e, gone => {
                    if (gone) { went.push(gone); next(); return; }
                    end();
                    if (shown) store.showCategory(name);
                    store._moved();
                    store.say(e.title + " could not be deleted, so " + name + " stays" + (went.length ? ". Ctrl+Z brings back the " + went.length + " that went" : ""));
                });
            };
            next();
        });
    }

    // ── deleting ──
    // To the trash. Text that is in no file is put in one first, so that the
    // trash holds that too.
    function remove() { store.removeEntry(store.note); }
    // one from the list, open or not
    function removeEntry(e) {
        if (!e) return;
        const n = store.noteOf(e);
        if (n && store.blank(n)) { store.closeTab(n.uid); return; }
        store._trash(e, gone => {
            if (!gone) return;
            // When it can't be written back, an older undo goes too: Ctrl+Z
            // would bring back another note than the one just deleted.
            const back = !gone.garbled;
            store.deleted = back ? [gone] : null;
            store.say("Deleted " + gone.title + (back ? ". Ctrl+Z brings it back" : ". It is in the trash, and only there, as it is not a text file"));
            store.refresh();
        });
    }
    // done() gets what undoDelete needs to bring it back, or null with a message
    function _trash(e, done) {
        const n = store.noteOf(e), fail = why => { store.say(why); done(null); };
        if (n && store.held(n)) { done(null); return; }
        if (!n) {
            // its text as it is now
            const now = store.files.read(e.path);
            if (!now.ok) { fail("Could not read " + store.short(e.path) + ", so it was not deleted"); return; }
            store.files.trash([e.path], ok => {
                if (!ok) { fail("Could not move it to the trash"); return; }
                store.outside = store.outside.filter(p => p !== e.path);
                store.remember();
                done({ path: e.path, lost: false, base: now.text, text: store.plain(now.text), garbled: store.garbled(now.text), title: e.title, tab: false });
            });
            return;
        }
        const paths = n.path && !n.lost ? [n.path] : [];
        // the file itself has line ends and marks that the note doesn't
        const file = paths.length ? store.files.read(n.path) : { ok: false }, same = file.ok && store.sumOf(file.text) === n.sum;
        const raw = store.raw(n);
        let copy = "";
        if (n.unsaved) {
            copy = Notes.freePath(store.folder, Notes.fileName(n.text), store.taken);
            if (!store.files.write(copy, raw)) {
                if (store.taken(copy)) store.files.remove(copy);
                fail("Could not delete it: the trash needs a copy first");
                return;
            }
            paths.push(copy);
        }
        const gone = { path: n.path, lost: n.lost, base: same ? file.text : n.crlf ? n.base.replace(/\n/g, "\r\n") : n.base, text: n.text, title: store.titleOf(n), name: n.name, category: n.category, tab: store.indexOf(n.uid) >= 0 }, uid = n.uid;
        store.files.trash(paths, ok => {
            const m = store.byUid(uid);      // unless it was closed since
            if (!ok) {
                // the trash may have taken one and not the other
                if (gone.path) store.changedOutside(gone.path);
                // the copy is a note like any other, and may have been changed
                if (copy && m && store._safe(m) && store.files.read(copy).text === raw) store.files.remove(copy);
                fail("Could not move it to the trash");
                return;
            }
            // The trash takes a moment. What was typed or saved in it is in
            // neither the trash nor `gone`, so the note stays.
            if (m && (m.text !== gone.text || m.path !== gone.path)) {
                if (m.path) store.changedOutside(m.path);
                if (m.unsaved) store.draft(m);
                store.refresh();
                fail(store.titleOf(m) + " was changed while it was deleted, so it stays. The trash has it as it was");
                return;
            }
            if (m) {
                store.dropDraft(m);
                m.lost = false; m.base = m.text;     // nothing left to keep
                store.outside = store.outside.filter(p => p !== gone.path);
                if (store.indexOf(uid) >= 0) store.closeTab(uid); else store.drop(m);
                store.remember();
            }
            done(gone);
        });
    }
    // whether its text is on the disk, in its file or in a draft
    function _safe(note) {
        if (!note.unsaved) return true;
        store.draft(note);
        store.files.finish();
        const read = store.files.read(store.draftOf(note)), d = read.ok ? store.parse(read.text) : null;
        return d !== null && d.text === note.text;
    }
    function undoDelete() {
        const all = store.deleted, was = store.note;
        if (!all) return false;
        store.deleted = null;
        for (const d of all) store._back(d);
        // an empty note was only there to have something to show
        if (was && store.blank(was) && was.uid !== store.current) store.closeTab(was.uid);
        store.refresh();
        store.say("Brought back" + (all.length > 1 ? " " + all.length + " notes" : ""));
        return true;
    }
    // to where it was, or to the notes folder if its category is gone
    function _back(d) {
        const at = store.categoryAt(d.path), there = at === "" || store.categories.indexOf(at) >= 0;
        const path = there ? d.path : Notes.freePath(store.folder, Notes.stemOf(d.path), store.taken, Notes.endOf(d.path));
        const back = path && !d.lost && !store.taken(path) && store.files.write(path, d.base);
        const n = store.make({ path: back ? path : "", name: d.name || "", category: store.categories.indexOf(d.category) >= 0 ? d.category : "", touched: Date.now() });
        if (back) { store.adopt(n, d.base); store.noteOutside(path); }
        n.text = d.text;
        if (n.unsaved) store.draft(n);
        if (d.tab) store.addTab(n);
        // it was not open, so only its file and any draft are needed
        else if (!n.unsaved) { store.drop(n); store.remember(); }
    }
}
