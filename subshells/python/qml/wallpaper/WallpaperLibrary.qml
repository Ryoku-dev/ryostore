import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import "../"

// Ryoku adapter: what the picker listed with a FolderListModel over the
// wallpaper folder and indexed with `serpantinum-core wallpaper index` (colour,
// bucket, poster) is Ryogami's library. Its index.json (written by Ryogami's
// scan) already carries each wallpaper's hue bucket and thumbnails, so the
// picker reads it while it is loaded, and never scans or thumbnails itself.
// The members the picker uses are FolderListModel's (status, count, get) plus
// reindex(), which hands the indexer's result to indexReady.
Item {
    id: lib
    visible: false

    property string srcDir: Wallpaper.wallpaperDir
    property int status: FolderListModel.Loading
    property var entries: []
    readonly property int count: lib.entries.length

    signal indexReady(var data)

    // Upstream's bundled wallpaper ships with the item. Choosing it imports it
    // into Ryogami's library; once there, the library copy is listed instead.
    readonly property var bundled: [{
        "fileName": "christmas.jpg",
        "filePath": Caching.assetsPath + "/wallpapers/christmas.jpg",
        "fileUrl": "file://" + Caching.assetsPath + "/wallpapers/christmas.jpg",
        "isVideo": false,
        "posterPath": "",
        "posterUrl": "",
        "hex": "#574725",
        "bucket": "Orange",
        "bundled": true,
        "mtime": 0
    }]

    // Ryogami's hue wheel (scan.go hueToBucketIdx) onto upstream's colour filters.
    readonly property var bucketNames: ({
        0: "Red", 1: "Orange", 2: "Yellow", 3: "Green", 4: "Green", 5: "Green",
        6: "Blue", 7: "Blue", 8: "Blue", 9: "Purple", 10: "Pink", 11: "Pink", 99: "Monochrome"
    })
    readonly property var bucketHex: ({
        0: "#d93a3a", 1: "#e0812f", 2: "#e0c22f", 3: "#9ed92f", 4: "#3fbf4f", 5: "#2fbfa0",
        6: "#2fb0d9", 7: "#2f6fd9", 8: "#4a3fd9", 9: "#8a3fd9", 10: "#d03fc0", 11: "#e0608f", 99: "#808080"
    })

    function isBundled(path) {
        return String(path || "").indexOf(Caching.assetsPath + "/wallpapers/") === 0;
    }

    function get(i, role) {
        let e = lib.entries[i];
        if (!e) return undefined;
        if (role === "fileModified") return e.mtime * 1000;
        return e[role];
    }

    function copyItems() {
        return lib.entries.map(e => Object.assign({}, e));
    }

    function reindex() {
        if (lib.status !== FolderListModel.Ready) return;
        lib.indexReady({ "srcDir": lib.srcDir, "items": lib.copyItems() });
    }

    function load(text) {
        let data = Wallpaper.parseJson(text);
        let list = [];
        let seen = {};
        for (let key in data) {
            let e = data[key];
            if (!e || (e.type !== "static" && e.type !== "video")) continue;
            let path = Wallpaper.expandTilde(e.path);
            if (!path) continue;
            let name = Wallpaper.baseName(path);
            if (!name || seen[name]) continue;
            seen[name] = true;
            let isVid = e.type === "video";
            let thumb = Wallpaper.expandTilde(e.thumb || e.thumb_sm || "");
            let hue = Number(e.hue);
            let bucketIdx = (hue === 99 || (hue >= 0 && hue <= 11)) ? hue : 99;
            list.push({
                "fileName": name,
                "filePath": path,
                // A still shows Ryogami's thumbnail; a clip plays its own file.
                "fileUrl": "file://" + (isVid ? path : (thumb || path)),
                "isVideo": isVid,
                "posterPath": isVid ? thumb : "",
                "posterUrl": (isVid && thumb) ? "file://" + thumb : "",
                "hex": lib.bucketHex[bucketIdx] || "#808080",
                "bucket": isVid ? "Video" : (lib.bucketNames[bucketIdx] || "Monochrome"),
                "bundled": false,
                "mtime": Number(e.mtime) || 0
            });
        }
        for (let i = 0; i < lib.bundled.length; i++) {
            let b = lib.bundled[i];
            if (!seen[b.fileName]) list.push(Object.assign({}, b));
        }
        list.sort((a, b) => String(a.fileName).localeCompare(String(b.fileName)));
        lib.entries = list;
        lib.status = FolderListModel.Ready;
        lib.reindex();
    }

    FileView {
        id: indexFile
        path: Wallpaper.ryogamiCacheDir + "/wallpaper/index.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: lib.load(text())
        onLoadFailed: lib.load("{}")
    }
}
