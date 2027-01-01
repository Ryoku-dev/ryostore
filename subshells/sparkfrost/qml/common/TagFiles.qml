pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "TagFile.js" as File

// The tags to a file and back (Settings → Identity → Tags, at the foot):
// every tag of yours, which one is worn, which stand beside it, the ribbon
// and their words. Reading one adds its tags to yours and wears them the same
// way; `undo` puts back what was there.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME") ?? ""
    readonly property var known: ({
            shapes: Tags.shapes,
            scenes: Tags.scenes,
            frames: Tags.frames,
            tones: ["auto", "custom", "wallpaper"].concat(Tags.toneNames),
            effects: Tags.effects
        })
    property string note: ""
    // The files found, newest first: { path, name }.
    property var found: []
    property var before: null
    property var brought: []

    function now() {
        return {
            tags: Array.from(Settings.o.tags ?? []),
            current: Settings.o.tagCurrent,
            extra: Array.from(Settings.o.tagExtra ?? []),
            ribbon: Settings.o.ribbonTag,
            centre: Settings.o.tagCentre,
            lock: Settings.o.tagLock,
            title: Settings.o.titleTag,
            ribbonWords: Settings.o.ribbon
        };
    }
    function put(s) {
        Settings.o.tags = s.tags;
        Settings.o.tagCurrent = s.current;
        Settings.o.tagExtra = s.extra;
        Settings.o.ribbonTag = s.ribbon;
        Settings.o.tagCentre = s.centre;
        Settings.o.tagLock = s.lock;
        Settings.o.titleTag = s.title;
        Settings.o.ribbon = s.ribbonWords;
    }
    function undo() {
        if (!root.before)
            return;
        // Only what the file brought leaves; tags made since then stay.
        const was = root.before;
        root.put(Object.assign({}, was, {
            tags: was.tags.concat(Array.from(Settings.o.tags ?? []).filter(t => !root.brought.includes(t.id) && !was.tags.some(x => x.id === t.id)))
        }));
        root.before = null;
        root.note = "";
    }
    // Worn as the file says. A tag you already have is not added again.
    function wear(s) {
        const was = root.now();
        const all = was.tags.slice(), brought = [];
        const ids = s.tags.map(t => {
            const same = all.find(x => Tags.same(x, t));
            if (same)
                return same.id;
            const made = Tags.make(Object.assign({}, t, {
                id: Tags.newId()
            }));
            all.push(made);
            brought.push(made.id);
            return made.id;
        });
        root.put({
            tags: all,
            current: s.current === "plain" ? "plain" : ids[s.current] ?? "",
            extra: s.extra.map(i => ids[i]),
            ribbon: ids[s.ribbon] ?? "",
            centre: s.centre,
            lock: s.lock,
            title: s.title,
            ribbonWords: s.ribbonWords
        });
        root.before = was;
        root.brought = brought;
    }

    function save() {
        const name = "sparkfrost-tags-" + Qt.formatDateTime(new Date(), "yyyy-MM-dd-HHmmss") + ".json";
        writer.run(["sh", "-c", "printf '%s\\n' \"$1\" > \"$2\" && echo ok", "sh", File.write(root.now(), root.home), root.home + "/" + name], out => {
            const ok = String(out).trim() === "ok";
            root.note = I18n.t(ok ? "themeGiven" : "tagFileNo").replace("%1", "~/" + name);
            root.look();
        });
    }
    // Where such files are usually put: home, Downloads, Documents.
    function look() {
        finder.run(["sh", "-c", 'd=$(xdg-user-dir DOWNLOAD 2>/dev/null); o=$(xdg-user-dir DOCUMENTS 2>/dev/null); ls -1t "$HOME"/sparkfrost-tags*.json "${d:-$HOME/Downloads}"/sparkfrost-tags*.json "${o:-$HOME/Documents}"/sparkfrost-tags*.json 2>/dev/null | awk \'!s[$0]++\' | head -n 8'], out => {
            root.found = String(out).split("\n").filter(p => p.startsWith("/")).map(p => ({
                        path: p,
                        name: File.away(p, root.home)
                    }));
        });
    }
    function take(path) {
        const from = String(path).trim().replace(/^~(?=\/)/, root.home);
        reader.run(["head", "-c", "400000", "--", from], text => {
            const s = File.read(text, root.known, root.home);
            if (s)
                root.wear(s);
            root.note = I18n.t(s ? "tagFileTaken" : "tagFileNo");
        });
    }
    Cmd {
        id: writer
    }
    Cmd {
        id: finder
    }
    Cmd {
        id: reader
    }
}
