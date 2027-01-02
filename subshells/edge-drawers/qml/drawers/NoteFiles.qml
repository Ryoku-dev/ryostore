pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io

// The disk, for NoteStore. A write goes to a temporary file that then takes the
// old one's place, so a file is never half written. Quickshell can report a
// write as done though that last step failed, so every write is read back.
Item {
    id: root

    signal changed(string path)     // a watched file was written by anyone
    signal draftFailed()

    component Quiet: FileView { printErrors: false; preload: false; atomicWrites: true }
    Component {
        id: reader
        Quiet {
            property int problem: -1
            blockLoading: true
            onLoadFailed: error => problem = error
        }
    }
    Component { id: writer; Quiet { blockLoading: true; blockWrites: true } }

    function look(path, then) {
        const f = reader.createObject(root, { path: path }), text = f.text(), r = then(f, text);
        f.destroy();
        return r;
    }
    // text() leaves out a byte order mark, and what is written back needs it
    function marked(f) { const d = f.data(); if (!d || !d.byteLength) return false; const b = new Uint8Array(d); return b[0] === 0xef && b[1] === 0xbb && b[2] === 0xbf; }
    function read(path) { return root.look(path, (f, text) => ({ ok: f.loaded, text: !f.loaded ? "" : root.marked(f) ? "\ufeff" + text : text })); }
    // also true of one that is there but cannot be read
    function exists(path) { return root.look(path, f => f.loaded || f.problem !== FileViewError.FileNotFound); }
    function write(path, text) {
        const f = writer.createObject(root, { path: path });
        // Quickshell skips writing what it thinks is there, and it takes a file
        // it has not read, or that is not there, for an empty one
        if (text === "") { if (root.exists(path)) f.text(); else f.setText(" "); }
        f.setText(text);
        f.destroy();
        const now = root.read(path);
        return now.ok && now.text === text;
    }

    // ── in the background, for drafts ──
    Component {
        id: later
        Quiet {
            property string sent: ""
            onSaved: { const now = root.read(path); if (!now.ok || now.text !== sent) root.draftFailed(); }
            onSaveFailed: root.draftFailed()
        }
    }
    property var laters: ({})
    function writeLater(path, text) {
        const f = root.laters[path] || (root.laters[path] = later.createObject(root, { path: path }));
        f.waitForJob();
        f.sent = text;
        f.setText(text);
    }
    // waits until every one of them is written
    function finish() { for (const path in root.laters) root.laters[path].waitForJob(); }
    function remove(path) {
        const f = root.laters[path];
        if (f) { f.waitForJob(); f.destroy(); delete root.laters[path]; }
        root.run(["rm", "-f", "--", path]);
    }

    // ── programs ──
    Component {
        id: process
        Process {
            id: p
            property var done: null
            stdout: StdioCollector { id: out }
            onExited: code => { if (p.done) p.done(code === 0, out.text); p.destroy(); }
        }
    }
    function run(command, done) { process.createObject(root, { command: command, done: done || null, running: true }); }
    function ensure(dirs, done) { root.run(["mkdir", "-p", "--"].concat(dirs), ok => done(ok)); }
    function trash(paths, done) {
        if (paths.length === 0) done(true);
        else root.run(["gio", "trash", "--"].concat(paths), done);
    }
    // Renames a file or a folder, never over another. How `mv -n` says that it
    // did not has changed over the years, so the disk is asked.
    function move(from, to, done) { root.run(["mv", "-n", "-T", "--", from, to], () => done(root.exists(to) && !root.exists(from))); }
    // only an empty one
    function rmdir(path, done) { root.run(["rmdir", "--", path], ok => done(ok)); }
    // what is in a folder, and in its folders down to `depth`: { name, path,
    // size, modified (ms), isDir }
    function list(dir, done, depth) {
        root.run(["find", "-L", dir, "-maxdepth", String(depth || 1), "-mindepth", "1", "-printf", "%y\\t%s\\t%T@\\t%P\\n"], (ok, text) => {
            const base = dir.endsWith("/") ? dir : dir + "/";
            done(text.split("\n").map(l => l.split("\t")).filter(f => f.length === 4)
                .map(f => ({ isDir: f[0] === "d", size: Number(f[1]), modified: Number(f[2]) * 1000, name: f[3].slice(f[3].lastIndexOf("/") + 1), path: base + f[3] })));
        });
    }

    // ── watching ──
    property var watched: []
    function watch(paths) { if (JSON.stringify(paths) !== JSON.stringify(root.watched)) root.watched = paths; }
    Instantiator {
        model: root.watched
        FileView {
            required property string modelData
            path: modelData
            printErrors: false
            watchChanges: true
            onFileChanged: { reload(); root.changed(modelData); }
        }
    }
}
