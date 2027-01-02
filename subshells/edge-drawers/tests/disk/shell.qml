import QtQuick
import Quickshell
import "drawers"

// NoteStore on a real disk, driven by tests/run-disk.
ShellRoot {
    id: r
    readonly property string dir: Quickshell.env("DIR")
    readonly property string act: Quickshell.env("ACT")
    function out(k, v) { console.log("OUT " + k + "=" + JSON.stringify(v)); }
    property int n: 0
    property int built: 0
    property var store
    property var files
    // as in Main.qml: side by side, and gone together
    Loader {
        id: service
        sourceComponent: Component {
            Item {
                id: both
                NoteFiles { id: files }
                NoteStore {
                    id: store
                    files: files
                    home: r.dir
                    stateDir: r.dir + "/state"
                    chosen: Quickshell.env("CHOSEN") || ""
                    onReadyChanged: { r.store = store; r.files = files; if (r.built++ === 0) r[r.act](); else r.rebuilt(); }
                }
            }
        }
    }
    function rebuild() { type("Half a tho\n" + "x".repeat(3000000)); service.active = false; service.active = true; }
    function rebuilt() { out("kept", store.note.text.length === 3000011); Qt.quit(); }
    function type(t) { store.edit(store.current, t); }
    Timer { id: typing; interval: 20; repeat: true; onTriggered: { r.n++; r.type("Note " + r.n + "\n" + "x".repeat(200000) + "\nend " + r.n); } }
    Timer { id: next; property var then; onTriggered: then() }
    function after(ms, f) { next.then = f; next.interval = ms; next.restart(); }

    function endless() { typing.start(); }
    function show() {
        const t = store.note.text.split("\n");
        out("whole", t.length === 3 && t[0].slice(5) === t[2].slice(4) && t[1].length === 200000);
        out("unsaved", store.note.unsaved);
        Qt.quit();
    }
    function life() {
        type("Café plan\nline");
        out("saved", store.save()); out("path", store.note.path); out("unsaved", store.note.unsaved);
        const p = store.note.path;
        out("missing", files.exists(r.dir + "/none.md")); out("there", files.exists(p));
        Quickshell.execDetached(["sh", "-c", 'printf "from another app" > "$1"', "sh", p]);
        after(700, () => {
            out("followed", store.note.text);
            store.refresh();
            after(400, () => {
                out("listed", store.entries.map(e => e.title));
                type("newer"); store.trash.remove();
                after(900, () => {
                    out("trashed", !files.exists(p) && store.trash.deleted !== null);
                    store.trash.undoDelete();
                    out("back", [files.read(p).text, store.note.text]);
                    type(""); out("emptied", [store.save(), files.read(p).ok, files.read(p).text]);
                    after(400, () => Qt.quit());
                });
            });
        });
    }
    // each step, once what it started is over
    function steps(list) { const f = list.shift(); if (f) { f(); after(500, () => steps(list)); } else Qt.quit(); }
    function here() { return { uid: store.note.uid, path: store.note.path }; }
    function folders() {
        const root = r.dir + "/state/notes";
        steps([
            () => { type("-n odd"); store.save(); type("-n odd, unsaved"); out("problem", store.addCategory("Büro $(x) 'q'")); },
            () => store.place(here(), "Büro $(x) 'q'"),
            () => { out("placed", [store.note.path.slice(root.length), files.read(store.note.path).text, store.note.text, store.note.lost]); store.renameNote(here(), "-rf"); },
            () => { out("renamed", [store.note.path.slice(root.length), files.read(store.note.path).text, store.note.lost]); files.write(root + "/-rf.md", "another"); store.renameCategory("Büro $(x) 'q'", "Work"); },
            () => { out("category", [store.categories, store.note.path.slice(root.length), store.note.lost, store.note.unsaved]); files.write(root + "/Work/photo.png", "p"); store.dropCategory("Work"); },
            () => { out("stays", [store.categories, store.message, files.read(root + "/Work/photo.png").text, files.read(root + "/-rf 2.md").text, files.read(root + "/-rf.md").text]); files.remove(root + "/Work/photo.png"); },
            () => store.dropCategory("Work"),
            () => { out("gone", [store.categories, files.exists(root + "/Work")]); files.move(root + "/-rf 2.md", root + "/-rf.md", ok => out("over", ok)); },
            () => { out("whole", [files.read(root + "/-rf 2.md").text, files.read(root + "/-rf.md").text]); store.save(); out("saved", files.read(store.note.path).text); }
        ]);
    }
    // a category and its notes, one of them typed in since, then all of it back
    function contents() {
        const root = r.dir + "/state/notes", odd = "Büro $(x) 'q'", at = root + "/" + odd, all = ["-rf.md", "crlf.txt", "Ünï.md"];
        const now = dir => all.map(n => files.read(dir + "/" + n).text);
        steps([
            () => { type("loose"); store.save(); store.addCategory(odd); },
            () => { files.write(at + "/-rf.md", "dash"); files.write(at + "/crlf.txt", "a\r\nb"); files.write(at + "/Ünï.md", "ü\n"); files.write(at + "/photo.png", "p");
                files.ensure([at + "/deep"], () => files.write(at + "/deep/d.md", "deep")); store.open(at + "/-rf.md"); type("dash, unsaved"); store.showCategory(odd); store.create(); type("never saved"); store.writeDrafts(); store.refresh(); },
            () => store.dropContents(odd), () => {},
            () => { out("kept", [now(at), files.read(at + "/photo.png").text, files.read(at + "/deep/d.md").text, files.read(root + "/loose.md").text, store.categories, store.message]); store.trash.undoDelete(); },
            () => { out("back", [now(at), store.notes.map(n => n.text).sort()]);
                Quickshell.execDetached(["sh", "-c", 'rm "$1/photo.png" "$1/deep/d.md" && rmdir "$1/deep"', "sh", at]); },
            () => store.dropContents(odd), () => {},
            () => { out("gone", [store.categories, files.exists(at), store.notes.map(n => n.text)]); store.trash.undoDelete(); },
            () => out("all", [now(root), store.notes.map(n => n.text).sort()]),
            () => { store.addCategory("Stuck"); },
            () => { files.write(root + "/Stuck/s.md", "s"); Quickshell.execDetached(["chmod", "555", root + "/Stuck"]); },
            () => store.dropContents("Stuck"),
            () => { out("stuck", [files.read(root + "/Stuck/s.md").text, store.categories, store.message]); Quickshell.execDetached(["chmod", "755", root + "/Stuck"]); }
        ]);
    }
    // what `ok` waits for, looked at often, so that many files take little time
    Timer { id: poll; property var ok; property var then; property int left; interval: 5; repeat: true; onTriggered: if (ok() || --left === 0) { stop(); then(); } }
    function when(ok, then) { poll.ok = ok; poll.then = then; poll.left = 1000; poll.start(); }
    // each file is deleted and undone, those called o- while open
    function bytes() {
        const got = {};
        store.refresh();
        when(() => store.entries.length > 0, () => {
            const left = store.entries.slice();
            const next = () => {
                const e = left.shift();
                if (!e) { out("got", got); after(300, () => Qt.quit()); return; }
                if (e.title.startsWith("o-")) store.open(e.path);
                store.say("");
                store.trash.removeEntry(e);
                when(() => store.message !== "", () => { const said = store.message; got[e.title] = [store.trash.undoDelete(), said]; next(); });
            };
            next();
        });
    }
    // another app writes bytes that are no text over an open note
    function rewritten() {
        const root = r.dir + "/state/notes";
        const over = name => Quickshell.execDetached(["sh", "-c", "printf 'caf\\351' > \"$1\"", "sh", root + "/" + name]);
        steps([
            () => { type("saved"); store.save(); over("saved.md"); },
            () => { out("kept", [store.note.text, store.note.unsaved]); type("saved, and more"); store.save(); out("mine", [store.note.path.slice(root.length), files.read(store.note.path).text]); store.create(); type("typed"); store.save(); type("typed in"); over("typed.md"); },
            () => { store.revert(); out("reverted", store.note.text); store.save(); }
        ]);
    }
    // typing goes on while a note is deleted; and a ruined file is deleted and made anew
    function meanwhile() {
        const root = r.dir + "/state/notes", sh = text => Quickshell.execDetached(["sh", "-c", text, "sh", root]);
        type("plan"); store.save(); store.trash.remove(); type("plan and more");
        after(1000, () => {
            out("typed", [store.note.text, store.note.unsaved, files.exists(root + "/plan.md")]);
            store.save(); out("typedSaved", files.read(root + "/plan.md").text);
            store.create(); type("long"); store.save();
            steps([
                () => sh("printf '\\351' > \"$1/long.md\""),
                () => { out("ruined", store.note.lost); sh("rm \"$1/long.md\""); },
                () => sh(": > \"$1/long.md\""),
                () => out("anew", [store.note.text, store.note.unsaved])
            ]);
        });
    }
    // the trash takes nothing, and then only the copy
    function refused() {
        const root = r.dir + "/state/notes", list = () => store.entries.map(e => e.path.slice(root.length)).sort();
        // what a try leaves is removed in the background, so it is given time to go
        const copies = ["Plan, more", "Fixed, more"].reduce((all, t) => all.concat([".md", " 2.md", " 3.md"].map(end => root + "/" + t + end)), []);
        const tries = (then, n) => { if (n === 0) { when(() => !copies.some(files.exists), () => { store.refresh(); after(300, then); }); return; } store.say(""); store.trash.remove(); when(() => store.message !== "", () => tries(then, n - 1)); };
        type("Plan"); store.save(); type("Plan, more");
        tries(() => {
            out("none", [list(), files.read(root + "/Plan.md").text, store.note.text, store.note.unsaved, store.message]);
            Quickshell.execDetached(["sh", "-c", 'rm "$1/data/Trash"; mkdir "$1/ro"; printf Fixed > "$1/ro/Fixed.md"; chmod 555 "$1/ro"', "sh", r.dir]);
            after(300, () => {
                store.open(r.dir + "/ro/Fixed.md"); type("Fixed, more");
                tries(() => {
                    out("some", [list(), files.read(r.dir + "/ro/Fixed.md").text, store.note.text, store.note.unsaved, store.message]);
                    Quickshell.execDetached(["chmod", "755", r.dir + "/ro"]);
                    after(200, () => Qt.quit());
                }, 3);
            });
        }, 3);
    }
    TaskStore { id: todo; stateDir: r.dir + "/state"; home: r.dir }
    function texts() { return todo.items.map(t => t.text); }
    function move(to) { r.told = null; todo.moveTo(to, wrong => { r.told = wrong; if (wrong === "") todo.chosen = to; }); }
    property var told
    function tasks() {
        steps([
            () => move("~/My $(x) 'tasks'/"),
            () => { out("moved", [r.told, texts(), todo.categories, todo.add("new")]); move("~/locked"); },
            () => { out("locked", [r.told, texts()]); move("~/has"); },
            () => { out("has", [r.told, texts()]); move(""); },
            () => { out("back", [r.told, texts()]); todo.chosen = "~/late"; },
            () => { out("gone", [todo.add("x"), todo.notice.indexOf("/late") > 0]);
                Quickshell.execDetached(["sh", "-c", 'mkdir "$1/late"; printf \'[{"id":"3","text":"late"}]\' > "$1/late/todos.json"', "sh", r.dir]); },
            () => {}, () => {}, () => {}, () => {}, () => {}, () => {}, () => {}, () => {},
            () => { out("found", texts()); Quickshell.execDetached(["mv", r.dir + "/late", r.dir + "/away"]); },
            () => { out("went", [todo.add("lost"), files.exists(r.dir + "/late")]); },
            () => { out("told", todo.notice.indexOf("/late") > 0); Quickshell.execDetached(["mv", r.dir + "/away", r.dir + "/late"]); },
            () => {}, () => {}, () => {}, () => {}, () => {}, () => {}, () => {}, () => {},
            () => out("again", [todo.notice, todo.add("kept"), texts()])
        ]);
    }
    function drive() {
        type("typed without it");
        const saved = store.save();
        out("gone", [saved, files.exists(r.dir + "/drive"), store.note.text]);
        Quickshell.execDetached(["sh", "-c", 'mkdir -p "$1/drive/notes"; printf there > "$1/drive/notes/Old.md"', "sh", r.dir]);
        after(4500, () => { out("back", [store.shownTabs.map(u => store.titleOf(store.byUid(u))), store.save(), files.exists(r.dir + "/drive/notes/typed without it.md")]); Qt.quit(); });
    }
    function locked() { type("x"); out("locked", store.saveTo("/proc/x.md")); out("text", store.note.text); Qt.quit(); }
    function full() {
        type("small"); out("small", store.save());
        type("y".repeat(3000000)); out("big", store.save());
        out("file", files.read(store.note.path).text); out("unsaved", store.note.unsaved);
        after(900, () => { out("message", store.message); Qt.quit(); });
    }
}
