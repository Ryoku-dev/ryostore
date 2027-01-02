import QtQuick
import "list.js" as List
import "categories.js" as Categories
import "notes.js" as Notes

// Tasks: an array of { id, text, done, created, category } in todos.json, in the
// widget's own folder or the one the user chose (JsonFile.qml). One in no
// category has none of that name. Their categories (see categories.js) are { names, shown } in a file of their own.
ListStore {
    id: svc

    required property string stateDir
    property string home: ""             // the user's home folder
    property string chosen: ""           // the user's folder for the tasks, if any
    dir: svc._dirOf(svc.chosen)
    own: svc.dir === svc.stateDir
    name: "todos"
    what: "task file"
    function _dirOf(typed) { return typed === "" ? svc.stateDir : Notes.folder(typed, svc.home); }

    // those of the category shown, which is what the counts are about
    readonly property var shown: svc.items.filter(svc._here)
    function _here(t) { return svc.category === "" || t.category === svc.category; }
    readonly property int openCount: svc.shown.filter(t => !t.done).length
    readonly property int doneCount: svc.shown.length - svc.openCount

    // unknown fields are kept, so a newer version's data survives
    clean: t => Object.assign({}, t, { id: String(t.id || List.newId()), done: !!t.done, created: Number(t.created) || 0 })

    function add(text) {
        const t = String(text || "").trim();
        if (t.length === 0) return false;
        return svc.commit([svc._put({ id: List.newId(), text: t, done: false, created: Date.now() }, svc.category)].concat(svc.items));
    }
    function toggle(id) {
        return svc.commit(svc.items.map(t => t.id === id ? Object.assign({}, t, { done: !t.done }) : t));
    }
    function rename(id, text) {
        const t = String(text || "").trim();
        if (t.length === 0) return svc.remove(id);
        return svc.commit(svc.items.map(e => e.id === id ? Object.assign({}, e, { text: t }) : e));
    }
    function remove(id) { return svc.take(t => t.id === id); }
    function clearDone() { return svc.take(t => t.done && svc._here(t)); }
    // brings back the last delete or clear, where it can be seen
    function undo() {
        const back = svc.putBack(t => svc.categories.indexOf(t.category) >= 0 ? t : svc._put(t, ""));
        if (!back) return false;
        if (!back.some(svc._here)) svc.showCategory("");
        return true;
    }

    // ── another folder ──
    // Takes the tasks to the folder the user typed, "" for the widget's own, and
    // calls done() with what went wrong, or "": then `chosen` is to be set. A
    // list that is there already is used as it is, and this one stays behind.
    property bool moving: false
    function moveTo(typed, done) {
        const from = svc.dir, to = svc._dirOf(typed);
        if (svc.moving) { done("The tasks are being moved. Try again"); return; }
        if (to === from) { done(""); return; }
        const end = wrong => { svc.moving = false; done(wrong); };
        svc.moving = true;
        program.start(["mkdir", "-p", "--", to], made => {
            if (!made) { end("That folder can't be made"); return; }
            // the folder itself is at depth 0, and listed if it can be written to
            program.start(["find", "-L", to, "-maxdepth", "1", "(", "-name", "todos.json", "-o", "-writable", ")", "-printf", "%d %f\\n"], (ok, text) => {
                const found = text.split("\n");
                if (!found.some(l => l.startsWith("0 "))) { end("That folder can't be written to"); return; }
                if (found.indexOf("1 todos.json") >= 0) {
                    svc.undoable = [];      // of the other list
                    end("");
                    svc.notice = "The task list that was already in " + to + " is now used. The one from before is still " + from + "/todos.json";
                    return;
                }
                const move = (f, then) => {
                    if (f.there) program.start(["mv", "-n", "-T", "--", f.path, to + "/" + f.name + ".json"], then); else then(true);
                };
                move(svc.file, moved => {
                    if (!moved) end("The tasks can't be moved there");
                    else move(names, () => end(""));
                });
            });
        });
    }
    Run { id: program }

    // ── categories ──
    property var listed: ({ names: [], shown: "" })
    // one that tasks are in is there, whatever its file says
    readonly property var categories: Categories.ordered(svc.listed.names.concat(svc.items.map(t => t.category || ""))
        .filter((n, i, all) => n !== "" && all.indexOf(n) === i), svc.listed.names)
    readonly property string category: svc.categories.indexOf(svc.listed.shown) >= 0 ? svc.listed.shown : ""
    JsonFile {
        id: names
        on: svc.on
        dir: svc.dir
        own: svc.dir === svc.stateDir
        name: "todo-categories"
        what: "list of task categories"
        value: svc.listed
        read: text => {
            let d = null;
            try { d = text.trim() === "" ? {} : JSON.parse(text); } catch (e) {}
            const list = d && Array.isArray(d.names) ? d.names : [];
            const good = list.filter(n => typeof n === "string" && Categories.problem(n, [], "") === "");
            if (d) svc.listed = { names: good, shown: String(d.shown || "") };
            return { damaged: !d || good.length !== list.length };
        }
        onProblem: text => svc.notice = text
    }
    function _list(names_, shown) {
        const next = { names: names_, shown: shown };
        if (!names.save(next)) return false;
        svc.listed = next;
        return true;
    }
    function _put(task, name) {
        const t = Object.assign({}, task);
        if (name === "") delete t.category; else t.category = name;
        return t;
    }
    // every task in one category to another
    function _refile(from, to) {
        return !svc.items.some(t => t.category === from) || svc.commit(svc.items.map(t => t.category === from ? svc._put(t, to) : t));
    }
    function place(id, name) { return svc.commit(svc.items.map(t => t.id === id ? svc._put(t, name) : t)); }
    function showCategory(name) { svc._list(svc.categories, name); }
    function orderCategories(list) { svc._list(list, svc.category); }
    function addCategory(typed, done) {
        const name = typed.trim(), wrong = Categories.problem(name, svc.categories, "");
        if (wrong !== "") return wrong;
        if (!svc._list(svc.categories.concat([name]), svc.category)) return "It could not be saved";
        if (done) done(name);
        return "";
    }
    // the tasks last: a category that lost its name still shows, by its tasks
    function renameCategory(name, typed) {
        const to = typed.trim(), wrong = Categories.problem(to, svc.categories, name);
        if (wrong !== "" || to === name) return wrong;
        const ok = svc._list(svc.categories.map(n => n === name ? to : n), svc.category === name ? to : svc.category);
        return ok && svc._refile(name, to) ? "" : "It could not be saved";
    }
    function dropCategory(name) {
        if (svc._refile(name, "")) svc._list(svc.categories.filter(n => n !== name), svc.category === name ? "" : svc.category);
    }
    function holds(name) { return svc.items.some(t => t.category === name); }
    // with its tasks, which one undo() brings back; whether any went
    function dropContents(name) {
        const went = svc.take(t => t.category === name);
        if (went || !svc.holds(name)) svc.dropCategory(name);
        return went;
    }
}
