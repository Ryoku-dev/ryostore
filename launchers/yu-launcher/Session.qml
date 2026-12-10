import QtQuick
import Quickshell
import Quickshell.Io
import shell.services
import Ryoku.Ui.Singletons
import "lib/search.js" as Search
import "lib/strings.js" as Strings
import "styles/i18n.js" as Translate

// What the launcher is showing: query, category, results and selection. The
// layouts set the limits and the column count; keys and clicks come back here.
Item {
    id: root

    property var prefs
    function t(text, args) { return Translate.tr(Strings.CATALOG, I18n.lang, text, args); }
    property string query: ""
    property string category: "all"
    property int selected: 0
    // set by the layout: result limits while searching, and grid columns
    property int appLimit: 4
    property int fileLimit: 3
    property int columns: 1

    // emitted when something was opened: the launcher closes
    signal done()

    readonly property bool searching: root.query.trim().length > 0

    readonly property var allApps: DesktopEntries.applications.values
        .filter(e => !e.noDisplay)
        .map(e => ({
            id: String(e.id || e.name), name: String(e.name || ""),
            generic: String(e.genericName || ""), comment: String(e.comment || ""),
            keywords: Array.from(e.keywords || []).map(String),
            categories: Array.from(e.categories || []).map(String),
            icon: String(e.icon || ""), entry: e
        }))
    readonly property var counts: Search.counts(root.allApps)
    readonly property var ranked: Search.rank(root.allApps, root.query, root.category, root.usage)
    readonly property var apps: root.searching ? root.ranked.slice(0, root.appLimit) : root.ranked

    readonly property var files: root.searching && root.foundFor === root.query.trim()
        ? root.found.slice(0, root.fileLimit) : []
    readonly property var web: root.searching ? [{
        kind: "web", title: root.t("Search the web for “%1”", [root.query.trim()]),
        subtitle: root.t("Default browser"), badge: "↗"
    }] : []
    readonly property var extras: root.files.concat(root.web)
    readonly property int total: root.apps.length + root.extras.length

    onQueryChanged: {
        root.selected = 0;
        debounce.restart();
    }
    onCategoryChanged: root.selected = 0
    onTotalChanged: if (root.selected >= root.total) root.selected = Math.max(0, root.total - 1)

    function reset() {
        root.query = "";
        root.category = "all";
        root.selected = 0;
        root.found = [];
        root.foundFor = "";
    }

    function move(dx, dy) {
        root.selected = Search.move(root.selected, dx, dy, root.apps.length, root.columns, root.total);
    }

    function cycleCategory(step) {
        const ids = Search.CATEGORIES.map(c => c.id);
        const at = ids.indexOf(root.category);
        root.category = ids[(at + step + ids.length) % ids.length];
    }

    function activate(index) {
        if (index < 0 || index >= root.total)
            return;
        if (index < root.apps.length) {
            const app = root.apps[index];
            root.bump(app.id);
            root.done();
            AppLaunch.run(app.entry, null);
            return;
        }
        const item = root.extras[index - root.apps.length];
        const target = item.kind === "file" ? item.path
            : (root.prefs.value.engine === "google" ? "https://www.google.com/search?q="
                : "https://duckduckgo.com/?q=") + encodeURIComponent(root.query.trim());
        root.done();
        Spawn.runApp(["xdg-open", target], { label: "yu-launcher" });
    }

    // ── files: one bounded fd run per pause in typing ───────────────────
    property var found: []
    property string foundFor: ""
    property string runningFor: ""
    property bool stale: false
    readonly property string home: Quickshell.env("HOME") || ""

    function findFiles() {
        const q = root.query.trim();
        if (!root.prefs.value.files || q.length < 2) {
            root.found = [];
            root.foundFor = q;
            return;
        }
        if (finder.running) {
            root.stale = true;
            finder.running = false;
            return;
        }
        root.runningFor = q;
        const skip = ["node_modules", "vendor", "target", "dist", "build", "__pycache__", "site-packages"];
        finder.command = ["timeout", "3", "fd", "--type", "f", "--ignore-case", "--fixed-strings",
            "--max-depth", "6", "--max-results", "200"]
            .concat(...skip.map(name => ["--exclude", name]), ["--", q, root.home]);
        finder.running = true;
    }

    function fileItem(path) {
        const cut = path.lastIndexOf("/");
        const name = path.slice(cut + 1);
        const dot = name.lastIndexOf(".");
        const folder = path.slice(0, cut);
        return {
            kind: "file", path: path, title: name,
            subtitle: folder.indexOf(root.home) === 0 ? "~" + folder.slice(root.home.length) : folder,
            badge: dot > 0 ? name.slice(dot + 1, dot + 4).toLowerCase() : "—"
        };
    }

    Timer {
        id: debounce
        interval: 180
        onTriggered: root.findFiles()
    }

    Process {
        id: finder
        stdout: StdioCollector { id: output }
        onExited: {
            if (root.stale) {
                root.stale = false;
                Qt.callLater(root.findFiles);
                return;
            }
            root.found = Search.rankFiles(output.text.split("\n"), root.runningFor, 12).map(root.fileItem);
            root.foundFor = root.runningFor;
        }
    }

    // ── usage counts, so the apps opened most come first ────────────────
    property var usage: ({})
    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (root.home + "/.local/state")) + "/yu-panda"

    function bump(id) {
        const next = Object.assign({}, root.usage);
        next[id] = (next[id] || 0) + 1;
        root.usage = next;
        store.setText(JSON.stringify(next) + "\n");
    }

    Process {
        id: mkdir
        command: ["mkdir", "-p", root.stateDir]
        onExited: store.reload()
    }

    FileView {
        id: store
        path: root.stateDir + "/launcher-usage.json"
        blockWrites: true
        printErrors: false
        onLoaded: {
            try {
                const read = JSON.parse(store.text());
                if (read !== null && typeof read === "object" && !Array.isArray(read))
                    root.usage = read;
            } catch (e) {}
        }
    }

    Component.onCompleted: mkdir.running = true
}
