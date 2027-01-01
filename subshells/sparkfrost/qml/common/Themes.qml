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
        // What the edition would go back to, which trying one on changes.
        was.editionBefore = Settings.o.editionBefore;
        root.put(look);
        Settings.o.themeBefore = was;
    }
    function undo() {
        const was = Settings.o.themeBefore;
        Settings.o.themeBefore = ({});
        root.put(was);
        if (was.editionBefore)
            Settings.o.editionBefore = was.editionBefore;
    }
    function save(name) {
        return root.add(name, root.capture());
    }
    readonly property int most: 24
    function add(name, look) {
        if (root.saved.length >= root.most) {
            root.note = I18n.t("themeFull").replace("%1", root.most);
            return false;
        }
        const base = Look.title(name) || I18n.t("themeMine");
        let title = base;
        for (let n = 2; root.saved.some(t => t.name === title); n++)
            title = base + " " + n;
        Settings.o.themes = root.saved.concat([{
                    name: title,
                    look: Look.clean(look)
                }]);
        root.note = "";
        return true;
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
        // Under a name nothing has yet.
        writer.run(["sh", "-c", "b=${2%.json}; f=$b.json; n=2; while [ -e \"$HOME/$f\" ]; do f=$b-$n.json; n=$((n + 1)); done; printf '%s\\n' \"$1\" > \"$HOME/$f\" && printf '%s' \"$f\"", "sh", JSON.stringify({
                sparkfrostTheme: 1,
                name: theme.name,
                look: Look.clean(theme.look)
            }, null, 2), root.fileOf(theme.name)], out => root.note = I18n.t(String(out).trim() !== "" ? "themeGiven" : "themeFailed").replace("%1", "~/" + String(out).trim()));
    }
    function fetch(path) {
        const from = String(path).trim().replace(/^~/, Quickshell.env("HOME") ?? "");
        reader.run(["head", "-c", "20000", "--", from], text => {
            const t = Look.read(text);
            if (!t)
                root.note = I18n.t("themeFailed");
            else if (root.add(t.name, t.look))
                root.note = I18n.t("themeTaken");
        });
    }
    Cmd {
        id: writer
    }
    Cmd {
        id: reader
    }
}
