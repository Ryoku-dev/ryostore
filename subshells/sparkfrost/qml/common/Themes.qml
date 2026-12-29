pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "ThemeLook.js" as Look

// Whole looks, saved by name (Settings → Appearance → Themes). A theme is
// only how things look: ThemeLook.js lists every setting it may hold, and a
// file from someone else can set nothing beyond that list. Nothing in one
// says who you are: no names, places, folders or pictures.
Singleton {
    id: root

    readonly property var saved: Array.from(Settings.o.themes ?? [])
    // With "keep my colours" a theme brings its shapes and leaves the rest.
    readonly property var ready: Settings.o.themeKeep ? Look.ready.map(t => {
        const look = Object.assign({}, t.look);
        delete look.colorMode;
        return {
            name: t.name,
            look: look
        };
    }) : Look.ready
    readonly property bool canUndo: Object.keys(Settings.o.themeBefore ?? {}).length > 0
    // What is on screen now, to mark the card it came from.
    readonly property string now: Look.keys.map(k => JSON.stringify(Settings.o[k])).join()

    function capture() {
        const look = {};
        for (const k of Look.keys)
            look[k] = Settings.o[k];
        return look;
    }
    function wears(look) {
        const l = Look.clean(look);
        return root.now !== "" && Object.keys(l).every(k => l[k] === Settings.o[k]);
    }
    function put(look) {
        const l = Look.clean(look);
        // First, as it brings its own frame, tag and bar with it.
        if (l.edition)
            Editions.choose(l.edition);
        for (const k of Object.keys(l))
            if (k !== "edition")
                Settings.o[k] = l[k];
    }
    function apply(look) {
        const was = root.capture();
        root.put(look);
        Settings.o.themeBefore = was;
    }
    function undo() {
        const was = Settings.o.themeBefore;
        Settings.o.themeBefore = ({});
        root.put(was);
    }
    function save(name) {
        root.add(name, root.capture());
    }
    function add(name, look) {
        const base = Look.title(name) || I18n.t("themeMine");
        let title = base;
        for (let n = 2; root.saved.some(t => t.name === title); n++)
            title = base + " " + n;
        Settings.o.themes = root.saved.concat([{
                    name: title,
                    look: Look.clean(look)
                }]).slice(-24);
    }
    function drop(name) {
        Settings.o.themes = root.saved.filter(t => t.name !== name);
    }

    // To a file and back.
    property string note: ""
    function fileOf(name) {
        return "sparkfrost-" + (Look.slug(name) || "tema") + ".json";
    }
    function give(theme) {
        const to = (Quickshell.env("HOME") ?? "") + "/" + root.fileOf(theme.name);
        writer.run(["sh", "-c", "printf '%s\\n' \"$1\" > \"$2\" && echo ok", "sh", JSON.stringify({
                sparkfrostTheme: 1,
                name: theme.name,
                look: Look.clean(theme.look)
            }, null, 2), to], out => root.note = I18n.t(String(out).trim() === "ok" ? "themeGiven" : "themeFailed").replace("%1", "~/" + root.fileOf(theme.name)));
    }
    function fetch(path) {
        const from = String(path).trim().replace(/^~/, Quickshell.env("HOME") ?? "");
        reader.run(["head", "-c", "20000", "--", from], text => {
            const t = Look.read(text);
            if (t)
                root.add(t.name, t.look);
            root.note = I18n.t(t ? "themeTaken" : "themeFailed");
        });
    }
    Cmd {
        id: writer
    }
    Cmd {
        id: reader
    }
}
