pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import "KarumaSchema.js" as Schema

/*
 * Karuma's configuration: one object, one file.
 *
 * The file is Karuma's item settings file
 * (~/.config/ryoku/subshells/karuma/settings.json), the one Ryoku Hub's
 * Subshell settings page also edits; this component only extends it. The bar
 * (through KarumaPalette) and the hub both hold the same instance, so a hub edit
 * repaints the running bar at once, and the file is written a moment later.
 *
 *   raw   the object as read from disk, edited in place-by-copy, so keys this
 *         component does not know about are written back untouched
 *   conf  raw normalised by KarumaSchema: always complete, always in range
 *
 * Writes are debounced (a dragged slider is one write), atomic, and never echo
 * back over a newer in-memory edit. A file that cannot be parsed is read as
 * empty, and is copied to settings.json.invalid before the first write replaces it.
 *
 * Karuma used to keep this object in ~/.config/karuma/style.json (`legacyPath`).
 * When the settings file is missing, that file is copied to it once: atomically,
 * never over an existing file, and the old file is left as it was.
 */
Item {
    id: root

    property string path: ""
    // the file this configuration lived in before; copied to `path` once when that is missing
    property string legacyPath: ""
    property bool migrationTried: false

    function migrateLegacy() {
        if (root.legacyPath.length === 0 || root.path.length === 0 || root.migrationTried)
            return;
        root.migrationTried = true;
        migrate.running = true;
    }
    property var raw: ({})
    readonly property var conf: Schema.normalize(raw)
    property bool dirty: false
    property bool unreadable: false
    property string pending: ""

    readonly property string dir: path.length ? path.substring(0, path.lastIndexOf("/")) : ""

    function parse(text) {
        const t = String(text || "").trim();
        if (!t.length) { root.unreadable = false; return {}; }
        try {
            const v = JSON.parse(t);
            if (v && typeof v === "object" && !Array.isArray(v)) { root.unreadable = false; return v; }
        } catch (e) {
        }
        root.unreadable = true;
        return {};
    }

    // ------------------------------------------------------------ edits
    function commit(next) {
        root.raw = next;
        root.dirty = true;
        flushTimer.restart();
    }
    function set(key, value) { root.commit(Schema.withValue(root.raw, key, value)); }
    function setGap(side, value) { root.commit(Schema.withGap(root.raw, side, value)); }
    function setHidden(id, hide) { root.commit(Schema.withHidden(root.raw, id, hide)); }
    function move(id, to) { root.commit(Schema.withMoved(root.raw, id, to)); }
    function place(id, lane, to) { root.commit(Schema.withPlaced(root.raw, id, lane, to)); }
    function setModuleStyle(id, style) { root.commit(Schema.withModuleStyle(root.raw, id, style)); }
    function setModuleOption(id, key, value) { root.commit(Schema.withModuleOption(root.raw, id, key, value)); }
    function applyPreset(id) { root.commit(Schema.withPreset(root.raw, id)); }
    function setQuickHidden(id, hide) { root.commit(Schema.withQuickHidden(root.raw, id, hide)); }
    function reset(which) { root.commit(Schema.withoutKaruma(root.raw, which)); }

    // ------------------------------------------------------------ persistence
    function flushNow() {
        flushTimer.stop();
        if (!root.dirty || root.path.length === 0 || prepare.running || migrate.running)
            return;
        root.pending = JSON.stringify(root.raw, null, 2) + "\n";
        root.dirty = false;
        hold.restart();
        prepare.command = ["sh", "-c",
            "mkdir -p \"$1\" && { [ \"$3\" != 1 ] || cp -f \"$2\" \"$2.invalid\" 2>/dev/null || true; }",
            "sh", root.dir, root.path, root.unreadable ? "1" : "0"];
        prepare.running = true;
    }

    Timer { id: flushTimer; interval: 180; onTriggered: root.flushNow() }
    // Ignore the file-change echo of our own write.
    Timer { id: hold; interval: 700 }

    Process {
        id: prepare
        onExited: (code) => {
            file.setText(root.pending);
            root.unreadable = false;
            // an edit that arrived while the directory was being prepared
            if (root.dirty) flushTimer.restart();
        }
    }

    // A hard link of a finished copy: the settings file appears whole or not at
    // all, an existing one is never replaced, and the legacy file stays.
    Process {
        id: migrate
        command: ["sh", "-c",
            "old=\"$1\"; new=\"$2\"; mkdir -p \"${new%/*}\" || exit 1; "
            + "[ -e \"$new\" ] && exit 0; [ -f \"$old\" ] || exit 0; tmp=\"$new.migrate.$$\"; "
            + "cp \"$old\" \"$tmp\" && ln \"$tmp\" \"$new\" 2>/dev/null; rm -f \"$tmp\"",
            "sh", root.legacyPath, root.path]
        onExited: {
            if (root.dirty) flushTimer.restart();
            else file.reload();
        }
    }

    FileView {
        id: file
        path: root.path
        blockLoading: true
        watchChanges: true
        printErrors: false
        atomicWrites: true
        onFileChanged: { if (!root.dirty && !hold.running && !prepare.running) reload(); }
        onLoaded: { if (!root.dirty && !hold.running && !prepare.running) root.raw = root.parse(file.text()); }
        // deferred: the load can fail while `legacyPath` is still being assigned
        onLoadFailed: (error) => { if (error === FileViewError.FileNotFound) Qt.callLater(root.migrateLegacy); }
    }

    Component.onDestruction: root.flushNow()
}
