import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku

// The cards: your wallpapers, and the Wallhaven results while you look there.
Scope {
    id: root

    property bool watching: false
    property string output: ""
    property string current: ""
    property var cards: []
    property int missing: 0
    property bool loaded: false

    property bool online: false
    property var results: []
    property string query: ""
    property int page: 0
    property int pages: 1
    property string error: ""
    property var saving: ({})       // url: "saving" or "saved"
    readonly property bool searching: search.running

    readonly property string helper: decodeURIComponent(String(Qt.resolvedUrl("../../../../bin/tefuda")).replace("file://", ""))

    function refresh(mon) {
        root.output = mon;
        list.running = true;
    }
    function use(card) {
        root.current = card.path;
        Ryoku.WallpaperApply.apply(card.path, "");
    }
    function find(text) {
        root.query = text.trim();
        root.results = [];
        root.page = 0;
        root.pages = 1;
        search.running = false;
        root.more();
    }
    function more() {
        if (search.running || root.page >= root.pages) return;
        root.error = "";
        search.command = [root.helper, "search", String(root.page + 1), root.query];
        search.running = true;
    }
    function save(card, thenUse) {
        if (card.owned || root.saving[card.path] === "saved") {
            const mine = root.cards.find(c => root.stem(c.path) === root.stem(card.path));
            if (thenUse && mine) root.use(mine);
            return;
        }
        if (root.saving[card.path]) return;
        root.mark(card.path, "saving");
        download.queue = download.queue.concat([{ url: card.path, use: thenUse }]);
        download.next();
    }
    function stem(path) { return path.split("/").pop().replace(/\.[^.]+$/, ""); }
    function mark(url, state) { root.saving = Object.assign({}, root.saving, { [url]: state }); }

    Process {
        id: list
        command: [root.helper, "list", root.output]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text) return;
                const d = JSON.parse(text);
                root.current = d.current;
                root.missing = d.missing;
                root.cards = d.cards;
                root.loaded = true;
            }
        }
    }
    // New thumbnails turn up as the helper makes them.
    Timer {
        interval: 1500
        repeat: true
        running: root.watching && root.missing > 0
        onTriggered: list.running = true
    }

    Process {
        id: search
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text) return;      // stopped for a newer search, or failed
                const d = JSON.parse(text);
                root.page += 1;
                root.pages = d.pages;
                root.results = root.results.concat(d.cards);
            }
        }
        onExited: code => { if (code === 1) root.error = "Wallhaven did not answer. Check your connection."; }
    }

    Process {
        id: download
        property var queue: []
        property var job: null
        function next() {
            if (download.running || !download.queue.length) return;
            download.job = download.queue[0];
            download.queue = download.queue.slice(1);
            download.command = [root.helper, "download", download.job.url];
            download.running = true;
        }
        stdout: StdioCollector { id: saved }
        onExited: code => {
            root.mark(download.job.url, code === 0 ? "saved" : "");
            if (code !== 0) root.error = "That wallpaper could not be saved.";
            else if (download.job.use) root.use({ path: saved.text.trim() });
            list.running = true;
            Qt.callLater(download.next);
        }
    }
}
