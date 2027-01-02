import QtQuick
import Quickshell.Io

// One JSON file, in the widget's own folder or one the user chose, watched for changes by
// other programs. Nothing is written until it has been read, and a damaged one is copied
// aside before it is replaced.
//
// `read(text)` takes what the file holds, "" if there is none yet, and returns
// an object whose `damaged` says whether something in it could not be kept.
// `save(value)` returns whether it was saved, so a view can keep unsaved text.
Item {
    id: file

    required property string dir
    property bool on: true              // off, it is neither read nor watched
    // a folder of the user's own is waited for, not made: it may be on a drive
    // that is not mounted yet, and a new one in its place would hide the tasks
    property bool own: true
    required property string name       // without the .json
    required property string what       // as in "The task file is damaged"
    required property var read
    required property var value         // what to write again after a repair
    // an old version that an update replaced must not repair what the new one reads
    property bool lead: true
    signal problem(string text)         // "" when the last one is over

    readonly property string path: file.dir + "/" + file.name + ".json"
    property string at: ""              // the folder that was found
    readonly property bool ready: file.at !== ""
    property bool writable: false
    property bool there: false          // whether there is a file yet
    property bool damaged: false
    property bool rechecked: false

    function save(value) {
        if (!file.writable || file._gone()) return false;
        view.setText(JSON.stringify(value, null, 2));
        file.there = true;
        return true;
    }

    // whether the user's folder went since it was found; then it is waited for again.
    // Writing would make it anew.
    function _gone() {
        if (file.own) return false;
        glance.missing = false;
        glance.path = "";
        glance.path = file.at;
        glance.text();
        if (glance.missing) file._start();
        return glance.missing;
    }
    FileView {
        id: glance
        property bool missing: false
        preload: false
        blockLoading: true
        printErrors: false
        onLoadFailed: error => glance.missing = error === FileViewError.FileNotFound
    }

    function _loaded(raw) {
        const r = file.read(raw);
        file.damaged = r.damaged;
        file.writable = !r.damaged;
        if (r.damaged) file._repair();
        else file.rechecked = false;
    }
    // another program may be halfway through writing, so look twice first
    function _repair() {
        if (!file.lead || !file.damaged || backup.running) return;
        if (!file.rechecked) { recheck.restart(); return; }
        file.rechecked = false;
        backup.name = file.name + ".corrupt-" + Qt.formatDateTime(new Date(), "yyyy-MM-dd-HHmmss") + ".json";
        backup.command = ["cp", "--", file.path, file.dir + "/" + backup.name];
        backup.running = true;
    }
    onLeadChanged: file._repair()
    Timer { id: recheck; interval: 500; onTriggered: { file.rechecked = true; view.reload(); } }
    Process {
        id: backup
        property string name: ""
        onExited: code => {
            if (code !== 0) {
                file.problem("The " + file.what + " is damaged and could not be backed up, so changes are not being saved: " + file.path);
                return;
            }
            file.damaged = false;
            file.writable = true;
            file.save(file.value);
            file.problem("The " + file.what + " was damaged. The original is saved as " + file.dir + "/" + backup.name);
        }
    }

    // looked for a moment later, when `own` is about the new folder too
    onDirChanged: file._start()
    onOnChanged: file._start()
    function _start() { file.at = ""; file.writable = false; file.damaged = false; file.rechecked = false; Qt.callLater(finder.look); }
    Component.onCompleted: finder.look()
    Process {
        id: finder
        property string asked: ""
        property bool missing: false
        // asked while it runs, it looks again after
        function look() {
            if (finder.running || file.dir === "" || !file.on) return;
            finder.asked = file.dir;
            finder.command = file.own ? ["mkdir", "-p", file.dir] : ["find", "-L", file.dir, "-maxdepth", "0"];
            finder.running = true;
        }
        onExited: code => {
            if (!file.on) return;
            if (finder.asked !== file.dir) { Qt.callLater(finder.look); return; }
            const gone = !file.own && code !== 0;
            if (!gone) file.at = file.dir;
            if (gone !== finder.missing) {
                finder.missing = gone;
                file.problem(gone ? "The folder " + file.dir + " is not there, so changes are not being saved" : "");
            }
        }
    }
    Timer { interval: 3000; repeat: true; running: finder.missing && file.on; onTriggered: finder.look() }
    FileView {
        id: view
        path: file.ready ? file.at + "/" + file.name + ".json" : ""   // never one not looked for yet
        watchChanges: true
        atomicWrites: true
        printErrors: false
        onLoaded: if (file.ready) { file.there = true; file._loaded(view.text()); }
        onLoadFailed: error => {
            if (!file.ready || file._gone()) return;
            if (error === FileViewError.FileNotFound) { file.there = false; file.read(""); file.damaged = false; file.writable = true; return; }
            file.writable = false;
            file.problem("The " + file.what + " can't be read, so changes are not being saved: " + file.path);
        }
        onSaveFailed: file.problem("The last change could not be saved to " + file.path)
        onFileChanged: reload()
    }
}
