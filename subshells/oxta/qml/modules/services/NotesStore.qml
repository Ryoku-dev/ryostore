import QtQuick
import Quickshell
import Quickshell.Io

/**
 * Ryoku adapter for the file access Ambxst's NotesTab did through `sh -c`
 * (mkdir, printf > file, cat, rm). Notes keep upstream's layout, an index.json
 * beside a notes/ folder of <uuid>.html (rich text) and <uuid>.md files, moved
 * from upstream's $XDG_DATA_HOME/ambxst-notes into Ryoku's own data space,
 * named like the item's state file (ryoku/oxta-states.json).
 *
 * The tab creates one of these, so it lives and unloads with the tab. Nothing
 * runs on its own: every read and write is a call the tab makes when it opens
 * or on a user action (select, edit, rename, reorder, delete). Reads and writes
 * are FileView (it creates missing folders); only removing a file needs a
 * process, started per delete.
 */
Item {
    id: root

    visible: false

    readonly property string dataHome: Quickshell.env("XDG_DATA_HOME") || (Quickshell.env("HOME") + "/.local/share")
    readonly property string notesDir: root.dataHome + "/ryoku/oxta-notes"
    readonly property string indexPath: root.notesDir + "/index.json"
    readonly property string notesPath: root.notesDir + "/notes"

    // Whether the last read() found the file.
    property bool lastReadOk: false

    // A delete finished; ok is false when the file could not be removed.
    signal removed(string tag, bool ok)

    // The whole file, or "" when it does not exist or cannot be read.
    function read(path) {
        // A fresh path every time so the text is the file's, never a copy
        // cached from an earlier read of the same path.
        reader.failed = false;
        reader.path = "";
        reader.path = path;
        const text = reader.text();
        root.lastReadOk = !reader.failed;
        return root.lastReadOk ? (text || "") : "";
    }

    // Replaces the file's contents; false when the write failed.
    function write(path, text) {
        writer.ok = false;
        writer.path = path;
        writer.setText(String(text));
        return writer.ok;
    }

    function remove(path, tag) {
        if (remover.running)
            remover.queue.push([path, tag]);
        else
            remover.start(path, tag);
    }

    FileView {
        id: reader

        property bool failed: false

        preload: false
        blockAllReads: true
        printErrors: false
        onLoadFailed: reader.failed = true
    }

    FileView {
        id: writer

        property bool ok: false

        preload: false
        blockWrites: true
        atomicWrites: true
        onSaved: writer.ok = true
        onSaveFailed: error => console.warn("NotesStore: could not write", writer.path, error)
    }

    Process {
        id: remover

        property string tag: ""
        property var queue: []

        function start(path, tag) {
            remover.tag = tag;
            remover.command = ["rm", "-f", "--", path];
            remover.running = true;
        }

        onExited: code => {
            root.removed(remover.tag, code === 0);
            const next = remover.queue.shift();
            if (next)
                Qt.callLater(() => remover.start(next[0], next[1]));
        }
    }
}
