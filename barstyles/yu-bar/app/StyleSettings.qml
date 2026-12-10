import QtQuick
import Quickshell
import Quickshell.Io
import "styles/prefs.js" as Store

// One part's settings file (~/.config/yu-panda/<name>) as seen by one style:
// see styles/prefs.js for the format. The part watches the file and follows it
// live. A missing file, missing key or bad JSON give the defaults.
Item {
    id: root

    required property string name
    // the keys "Restaurar padrão" clears
    required property var keys
    // turns the style's raw values into checked ones
    required property var normalize
    required property string styleId
    // one monitor's own values over the style's; "" for all of them
    property string monitor: ""

    readonly property string dir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/yu-panda"
    readonly property string path: root.dir + "/" + root.name
    // What the file says. It changes only once a write has reached the disk, so
    // a failed write leaves the controls where they were.
    property string text: ""
    readonly property var value: root.normalize(Store.effective(Store.parse(root.text), root.styleId, root.monitor))
    // Changes waiting for the folder, each for the style it was made in.
    property var pending: []

    signal saveError()

    function set(key, value) {
        const changes = {};
        changes[key] = value;
        root.queue({ style: root.styleId, monitor: root.monitor, changes: changes });
    }

    // Forget what this style has set; the fallback applies again.
    function reset() {
        root.queue({ style: root.styleId, monitor: root.monitor, changes: null });
    }

    function queue(step) {
        root.pending = root.pending.concat([step]);
        // Make the folder again each time: it may have been removed.
        if (!mkdir.running)
            mkdir.running = true;
    }

    // Keys not being changed are kept, known or not. Each write has a fresh
    // writer: a FileView skips text equal to its last one, even if that write
    // failed. The write blocks, so the next one reads this result.
    function write() {
        let data = Store.parse(file.text());
        for (const step of root.pending)
            data = step.changes ? Store.change(data, step.style, step.changes, step.monitor)
                : Store.reset(data, step.style, root.keys, step.monitor);
        root.pending = [];
        const job = writer.createObject(root, { content: Store.stringify(data) });
        job.setText(job.content);
    }

    Component {
        id: writer
        FileView {
            id: job
            property string content
            path: root.path
            preload: false
            blockWrites: true
            printErrors: false
            // Read the file again: a save replaces it, and the reader has to
            // keep watching the new one.
            onSaved: {
                root.text = job.content;
                file.reload();
                job.destroy();
            }
            onSaveFailed: {
                root.saveError();
                file.reload();
                job.destroy();
            }
        }
    }

    // FileView does not create the folder. Make it, then write or (re)read.
    Process {
        id: mkdir
        command: ["mkdir", "-p", root.dir]
        onExited: exitCode => {
            if (root.pending.length === 0) {
                file.reload();
            } else if (exitCode === 0) {
                root.write();
            } else {
                root.pending = [];
                root.saveError();
            }
        }
    }

    FileView {
        id: file
        path: root.path
        blockLoading: true
        watchChanges: true
        printErrors: false
        // The folder may be gone too, and its watch with it: make it again,
        // which reloads once it exists.
        onFileChanged: {
            reload();
            mkdir.running = true;
        }
        onLoaded: root.text = file.text()
        onLoadFailed: root.text = ""
    }

    Component.onCompleted: {
        // blockLoading reads only when asked
        root.text = file.text();
        mkdir.running = true;
    }
}
