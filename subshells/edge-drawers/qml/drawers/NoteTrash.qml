import QtQuick
import "notes.js" as Notes

// Deleting notes, one or a whole category of them, and bringing them back. What is
// deleted goes to the trash of the desktop. `store` is the NoteStore.
QtObject {
    id: bin
    required property var store
    property var deleted: null           // what the last delete took, a list of notes, for undoDelete

    // To the trash. Text that is in no file is put in one first, so that the
    // trash holds that too.
    function remove() { bin.removeEntry(store.note); }
    // one from the list, open or not
    function removeEntry(e) {
        if (!e) return;
        const n = store.noteOf(e);
        if (n && store.blank(n)) { store.closeTab(n.uid); return; }
        bin._trash(e, gone => {
            if (!gone) return;
            // When it can't be written back, an older undo goes too: Ctrl+Z
            // would bring back another note than the one just deleted.
            const back = !gone.garbled;
            bin.deleted = back ? [gone] : null;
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
            if (!store.write(copy, raw)) {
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
                if (copy && m && bin._safe(m) && store.files.read(copy).text === raw) store.files.remove(copy);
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
        const all = bin.deleted, was = store.note;
        if (!all) return false;
        bin.deleted = null;
        for (const d of all) bin._back(d);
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
        const back = path && !d.lost && !store.taken(path) && store.write(path, d.base);
        const n = store.make({ path: back ? path : "", name: d.name || "", category: store.categories.indexOf(d.category) >= 0 ? d.category : "", touched: Date.now() });
        if (back) { store.adopt(n, d.base); store.noteOutside(path); }
        n.text = d.text;
        if (n.unsaved) store.draft(n);
        if (d.tab) store.addTab(n);
        // it was not open, so only its file and any draft are needed
        else if (!n.unsaved) { store.drop(n); store.remember(); }
    }

    // ── a whole category ──
    // calls act(one, next) for each in turn, and end() after the last
    function _each(list, act, end) {
        const next = () => { const one = list.shift(); if (one) act(one, next); else end(); };
        next();
    }
    // Its notes go to the notes folder. The folder goes only if nothing else is
    // in it.
    function dropCategory(name) {
        const dir = store.dirOf(name);
        store.files.list(dir, found => {
            const left = found.filter(f => !f.isDir && Notes.isNote(f.name)).map(f => f.path);
            bin._each(left, (path, next) => store._move(path, Notes.freePath(store.folder, Notes.stemOf(path), store.taken, Notes.endOf(path)), next),
                () => store.files.rmdir(dir, gone => bin._dropped(name, dir, gone, ". Its notes are under All", "")));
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
    // Deletes the notes in it, one by one, and then it. Only what the list shows
    // as its notes; the folder goes only if nothing else is in it. It stops at a
    // note that can't be deleted. One undoDelete brings back all that went.
    property bool emptying: false
    function dropContents(name) {
        if (bin.emptying) return;
        bin.emptying = true;
        const dir = store.dirOf(name), shown = store.category === name, went = [];
        store.files.list(dir, found => {
            const left = found.filter(f => !f.isDir && Notes.isNote(f.name) && !Notes.hidden(f.path, store.folder)).map(f => ({ path: f.path, title: Notes.stemOf(f.path) }));
            // those in no file, or whose file is gone
            for (const n of store.notes)
                if (n.unsaved && store.categoryOf(n) === name && !left.some(e => e.path === n.path)) left.push({ uid: n.uid, path: n.path, title: store.titleOf(n) });
            // so that no empty note is made in it when its last tab closes
            if (shown) store.showCategory("");
            const end = () => {
                bin.emptying = false;
                if (went.length > 0) bin.deleted = went;
            };
            bin._each(left, (e, next) => {
                // it could not be brought back
                if (!store.noteOf(e) && store.garbled(store.files.read(e.path).text)) { next(); return; }
                bin._trash(e, gone => {
                    if (gone) { went.push(gone); next(); return; }
                    end();
                    if (shown) store.showCategory(name);
                    store._moved();
                    store.say(e.title + " could not be deleted, so " + name + " stays" + (went.length ? ". Ctrl+Z brings back the " + went.length + " that went" : ""));
                });
            }, () => {
                const n = went.length, notes = n === 1 ? "note" : n + " notes", back = ". Ctrl+Z brings " + (n === 1 ? "it" : "them") + " back";
                store.files.rmdir(dir, gone => { end(); bin._dropped(name, dir, gone, n ? " and its " + notes + back : "", n ? ". Its " + notes + " went" + back : ""); });
            });
        });
    }
}
