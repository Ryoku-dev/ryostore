pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import Ryoku.Ui.Singletons as RyokuUi
import "../../config"

// Ryoku adapter for the wallpaper manager Ambxst's Wallpaper.qml was
// (GlobalStates.wallpaperManager). The public API is upstream's, so the
// wallpapers tab, its filter bar and scheme selector, the overview and the
// players read it unchanged; what it drove now belongs to Ryoku:
// - the wallpapers and their thumbnails are Ryogami's library
//   (<cache>/wallpaper/index.json), the folder is Ryogami's
//   (ryogami.json paths.wallpaper, else Pictures/Wallpapers);
// - what is on screen is Ryogami's outputs.json ("*" and per-output picks);
// - choosing a wallpaper goes to Ryogami through WallpaperApply; Ryogami draws
//   it, extracts the stills and runs matugen, so nothing here renders,
//   thumbnails or themes anything;
// - the Material scheme is Ryogami's matugen.schemeType knob, light and dark
//   its theme.mode, and the colour presets are 0xta's colour schemes installed
//   as Ryoku themes, applied with Ryoku's `theme` verb.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || (root.home + "/.config")
    readonly property string cacheHome: Quickshell.env("XDG_CACHE_HOME") || (root.home + "/.cache")
    readonly property string dataHome: Quickshell.env("XDG_DATA_HOME") || (root.home + "/.local/share")
    readonly property string picturesDir: Quickshell.env("XDG_PICTURES_DIR") || (root.home + "/Pictures")

    // ---- Ryogami paths --------------------------------------------------
    property string configuredWallpaperDir: ""
    property string ryogamiCacheDir: root.cacheHome + "/ryogami"
    // The folder the library was scanned from, read off its own entries when
    // ryogami.json names none.
    property string scannedWallpaperDir: ""

    // ---- upstream's public state -----------------------------------------
    readonly property string wallpaperDir: root.configuredWallpaperDir !== "" ? root.configuredWallpaperDir
        : (root.scannedWallpaperDir !== "" ? root.scannedWallpaperDir : root.picturesDir + "/Wallpapers")
    readonly property string fallbackDir: ""
    property var libraryPaths: []
    readonly property var wallpaperPaths: root.libraryPaths.concat(root.makerPaths)

    // Ambxst's example wallpapers: fetched from the maker on a click, kept in the item's data.
    property var makerPaths: []
    property string makerError: ""
    readonly property bool makerBusy: maker.running
    readonly property string makerHelper: decodeURIComponent(Qt.resolvedUrl("../../scripts/community_parts.py").toString().replace("file://", ""))
    function toggleMakerWallpapers() {
        root.runMaker(root.makerPaths.length > 0 ? ["remove-pack", "maker-wallpapers"]
            : ["pack", "maker-wallpapers", "Axenide/Ambxst", "--commit", "730f0f7bce1cc11740ac98ff3141f14bbc968fb2",
               "--dir", "assets/wallpapers_example"]);
    }
    function runMaker(args) {
        if (maker.running)
            return;
        maker.command = ["python3", "-B", root.makerHelper, "oxta"].concat(args);
        maker.running = true;
    }
    property Process maker: Process {
        stdout: StdioCollector {
            onStreamFinished: {
                let reply = null;
                try {
                    reply = JSON.parse(text);
                } catch (e) {
                    return;
                }
                root.makerError = reply.ok ? "" : String(reply.error);
                const pack = reply.pack || (reply.packs || []).find(p => p.name === "maker-wallpapers");
                if (pack || reply.packs)
                    root.makerPaths = pack ? pack.files.map(f => pack.path + "/" + f) : [];
            }
        }
    }
    property var subfolderFilters: []
    property var allSubdirs: []
    readonly property int currentIndex: root.wallpaperPaths.indexOf(root.currentWallpaper)
    readonly property string currentWallpaper: root.globalWallpaper !== "" ? root.globalWallpaper : Ryoku.Session.wallpaper
    property bool initialLoadCompleted: false
    readonly property bool usingFallback: false
    property string currentMatugenScheme: "scheme-tonal-spot"
    readonly property var perScreenWallpapers: {
        const map = {};
        for (const output in root.outputs) {
            if (output === "*")
                continue;
            const path = root.expandTilde(root.outputs[output] && root.outputs[output].path);
            if (path !== "" && (path !== root.globalWallpaper || root.pinnedScreens.indexOf(output) !== -1))
                map[output] = path;
        }
        return map;
    }
    readonly property string effectiveWallpaper: root.currentWallpaper
    readonly property string currentScreenName: ""
    readonly property var screen: null
    property bool tintEnabled: false
    property int thumbnailsVersion: 0
    // Ryogami plays video wallpapers; there is no player here to follow.
    readonly property var activeVideo: null

    property list<string> colorPresets: []
    readonly property string activeColorPreset: root.presetLabels[RyokuUi.ShellSettings.get("theme.theme", "")] || ""
    property bool isLightMode: Config.theme.lightMode

    // ---- internal ---------------------------------------------------------
    property var entriesByPath: ({})
    property var outputs: ({})
    readonly property string globalWallpaper: root.expandTilde(root.outputs["*"] && root.outputs["*"].path)
    // Outputs the user put in per-screen mode while they show the shared wallpaper.
    property var pinnedScreens: []
    // Installed 0xta colour schemes: Ryoku theme id -> label, and back.
    property var presetLabels: ({})
    property var presetIds: ({})
    property bool mirroringMode: false

    function expandTilde(path) {
        if (!path)
            return "";
        path = String(path);
        if (path === "~")
            return root.home;
        if (path.startsWith("~/"))
            return root.home + path.substring(1);
        return path;
    }

    function getFileType(path) {
        var extension = String(path).toLowerCase().split('.').pop();
        if (['jpg', 'jpeg', 'png', 'webp', 'tif', 'tiff', 'bmp', 'avif'].includes(extension)) {
            return 'image';
        } else if (['gif'].includes(extension)) {
            return 'gif';
        } else if (['mp4', 'webm', 'mov', 'avi', 'mkv'].includes(extension)) {
            return 'video';
        }
        return 'unknown';
    }

    // Ryogami's own thumbnail; an image it has not thumbnailed yet shows
    // itself (the grid bounds the decode size), a video shows nothing.
    function getThumbnailPath(filePath) {
        const entry = root.entriesByPath[filePath];
        const thumb = entry ? root.expandTilde(entry.thumb_sm || entry.thumb) : "";
        if (thumb !== "")
            return thumb;
        return root.getFileType(filePath) === 'video' ? "" : filePath;
    }

    function getDisplaySource(filePath) {
        return root.getThumbnailPath(filePath);
    }

    function getColorSource(filePath) {
        return root.getFileType(filePath) === 'video' ? root.getThumbnailPath(filePath) : filePath;
    }

    // A still for videos and GIFs: Ryogami's live frame for the wallpaper on
    // screen, else its full-size thumbnail of the clip.
    function getLockscreenFramePath(filePath) {
        if (!filePath)
            return "";
        const fileType = root.getFileType(filePath);
        if (fileType === 'image')
            return filePath;
        if (fileType === 'video' || fileType === 'gif') {
            if (filePath === Ryoku.Session.wallpaper)
                return Ryoku.Session.livePoster;
            const entry = root.entriesByPath[filePath];
            return entry ? root.expandTilde(entry.thumb || entry.thumb_sm) : "";
        }
        return filePath;
    }

    // Ryogami extracts the stills itself on every apply.
    function generateLockscreenFrame(filePath) {}

    function getSubfolderFromPath(filePath) {
        const entry = root.entriesByPath[filePath];
        if (entry && entry.name) {
            const parts = String(entry.name).split("/");
            return parts.length > 1 ? parts[0] : "";
        }
        var basePath = wallpaperDir.endsWith("/") ? wallpaperDir : wallpaperDir + "/";
        if (!String(filePath).startsWith(basePath))
            return "";
        var parts2 = String(filePath).substring(basePath.length).split("/");
        return parts2.length > 1 ? parts2[0] : "";
    }

    // Ryogami rescans its folders itself; re-read its library.
    function scanSubfolders() {
        indexFile.reload();
    }

    function scanColorPresets() {
        themeFolders.folder = "";
        themeFolders.folder = "file://" + root.dataHome + "/ryoku/themes";
    }

    function setWallpaper(path, targetScreen = null) {
        if (!path || root.wallpaperPaths.indexOf(path) === -1) {
            console.warn("0xta wallpapers: not in Ryogami's library:", path);
            return;
        }
        root.initialLoadCompleted = true;
        if (targetScreen) {
            if (root.pinnedScreens.indexOf(targetScreen) === -1)
                root.setPinned(root.pinnedScreens.concat([targetScreen]));
            Ryoku.WallpaperApply.apply(path, targetScreen);
        } else {
            Ryoku.WallpaperApply.apply(path, "");
        }
    }

    // Ryogami keeps no "follow the shared wallpaper" state per output, so the
    // output takes the shared wallpaper again and leaves per-screen mode.
    function clearPerScreenWallpaper(targetScreen) {
        if (!targetScreen)
            return;
        root.setPinned(root.pinnedScreens.filter(name => name !== targetScreen));
        const outputEntry = root.outputs[targetScreen];
        const own = root.expandTilde(outputEntry && outputEntry.path);
        if (own !== "" && root.globalWallpaper !== "" && own !== root.globalWallpaper)
            Ryoku.WallpaperApply.apply(root.globalWallpaper, targetScreen);
    }

    function nextWallpaper() {
        if (root.wallpaperPaths.length === 0)
            return;
        root.setWallpaperByIndex((Math.max(root.currentIndex, -1) + 1) % root.wallpaperPaths.length);
    }

    function previousWallpaper() {
        if (root.wallpaperPaths.length === 0)
            return;
        root.setWallpaperByIndex(root.currentIndex <= 0 ? root.wallpaperPaths.length - 1 : root.currentIndex - 1);
    }

    function setWallpaperByIndex(index) {
        if (index >= 0 && index < root.wallpaperPaths.length)
            root.setWallpaper(root.wallpaperPaths[index]);
    }

    // The settings window's wallpaper folder is Ryogami's paths.wallpaper;
    // "" returns to Ryogami's default folder.
    function setWallpaperDir(dir) {
        const path = root.expandTilde(String(dir || "").trim());
        if (path === root.configuredWallpaperDir)
            return;
        root.configuredWallpaperDir = path;
        Quickshell.execDetached(["ryogami", "settings", "set", "paths.wallpaper", path]);
    }

    // A Material scheme means wallpaper colours: Ryogami's matugen knob, and
    // Ryoku's Wallpaper theme when a fixed palette is applied.
    function setMatugenScheme(scheme) {
        if (!scheme)
            return;
        root.currentMatugenScheme = scheme;
        Quickshell.execDetached(["ryogami", "settings", "set", "matugen.schemeType", String(scheme)]);
        if (RyokuUi.ShellSettings.get("theme.theme", "") !== "Wallpaper")
            RyokuUi.Bus.run("theme Wallpaper");
    }

    // Ryoku's daemon re-runs matugen on every wallpaper and knob change.
    function runMatugenForCurrentWallpaper() {}

    function setColorPreset(name) {
        const id = root.presetIds[name];
        if (!id) {
            console.warn("0xta wallpapers: no installed colour scheme named", name);
            return;
        }
        RyokuUi.Bus.run("theme " + id);
    }

    function applyColorPreset() {
        if (root.activeColorPreset)
            root.setColorPreset(root.activeColorPreset);
    }

    // Ryogami keeps every output in step; nothing to realign.
    function requestVideoSync() {}

    function setPinned(list) {
        root.pinnedScreens = list;
        StateService.set("wallpaperPinnedScreens", list);
    }

    // ---- light and dark: Ryoku's theme.mode --------------------------------
    // The selector's switch writes Config.theme.lightMode; it mirrors Ryoku's
    // mode and a user flip sets Ryogami's theme.mode.
    function mirrorMode() {
        if (!Config.ready)
            return;
        const light = !Ryoku.Theme.dark;
        if (Config.theme.lightMode === light)
            return;
        root.mirroringMode = true;
        Config.theme.lightMode = light;
        root.mirroringMode = false;
    }

    onIsLightModeChanged: {
        if (root.mirroringMode || Config.syncing || !Config.ready)
            return;
        if (root.isLightMode === !Ryoku.Theme.dark)
            return;
        Quickshell.execDetached(["ryogami", "settings", "set", "theme.mode", root.isLightMode ? "light" : "dark"]);
    }

    Connections {
        target: Ryoku.Theme
        function onDarkChanged() { root.mirrorMode(); }
    }
    Connections {
        target: Config
        // after Config has applied shell.json for the first time
        function onReadyChanged() { Qt.callLater(root.mirrorMode); }
    }

    // ---- tint: shell.json oxta.wallpaper.tintEnabled -----------------------
    readonly property bool storedTint: RyokuUi.ShellSettings.get("oxta.wallpaper.tintEnabled", false) === true
    onStoredTintChanged: root.tintEnabled = root.storedTint
    onTintEnabledChanged: {
        if (root.tintEnabled !== root.storedTint && RyokuUi.ShellSettings.ready)
            RyokuUi.ShellSettings.patch("oxta.wallpaper.tintEnabled", root.tintEnabled);
    }

    Component.onCompleted: {
        root.tintEnabled = root.storedTint;
        root.pinnedScreens = StateService.get("wallpaperPinnedScreens", []) || [];
        root.mirrorMode();
        root.runMaker(["packs"]);
    }

    Connections {
        target: StateService
        function onStateLoaded() {
            root.pinnedScreens = StateService.get("wallpaperPinnedScreens", []) || [];
        }
    }

    // ---- Ryogami's files -----------------------------------------------
    function loadRyogamiConfig(text) {
        let data = null;
        try {
            data = JSON.parse(String(text || "{}"));
        } catch (e) {
            data = null;
        }
        const paths = (data && data.paths) || {};
        root.configuredWallpaperDir = root.expandTilde(paths.wallpaper);
        const cache = root.expandTilde(paths.cache);
        root.ryogamiCacheDir = cache !== "" ? cache : root.cacheHome + "/ryogami";
    }

    function loadIndex(text) {
        let data = null;
        try {
            data = JSON.parse(String(text || "{}"));
        } catch (e) {
            data = null;
        }
        const byPath = {};
        const paths = [];
        const folders = {};
        const roots = {};
        if (data && typeof data === "object") {
            for (const key in data) {
                const entry = data[key];
                if (!entry || (entry.type !== "static" && entry.type !== "video"))
                    continue;
                const path = root.expandTilde(entry.path);
                if (path === "" || root.getFileType(path) === 'unknown' || byPath[path])
                    continue;
                byPath[path] = {
                    name: String(entry.name || ""),
                    thumb: entry.thumb || "",
                    thumb_sm: entry.thumb_sm || ""
                };
                paths.push(path);
                const name = String(entry.name || "");
                const parts = name.split("/");
                if (parts.length > 1)
                    folders[parts[0]] = true;
                if (entry.type === "static" && name !== "" && path.endsWith("/" + name)) {
                    const base = path.substring(0, path.length - name.length - 1);
                    roots[base] = (roots[base] || 0) + 1;
                }
            }
        }
        paths.sort((a, b) => a.localeCompare(b));
        let scanned = "";
        let best = 0;
        for (const base in roots) {
            if (roots[base] > best) {
                best = roots[base];
                scanned = base;
            }
        }
        root.entriesByPath = byPath;
        root.scannedWallpaperDir = scanned;
        root.libraryPaths = paths;
        const subdirs = Object.keys(folders).sort((a, b) => a.localeCompare(b));
        root.allSubdirs = subdirs;
        if (JSON.stringify(subdirs) !== JSON.stringify(root.subfolderFilters))
            root.subfolderFilters = subdirs;
        root.thumbnailsVersion++;
        root.initialLoadCompleted = true;
    }

    function loadOutputs(text) {
        let data = null;
        try {
            data = JSON.parse(String(text || "{}"));
        } catch (e) {
            data = null;
        }
        root.outputs = data && typeof data === "object" ? data : {};
    }

    function loadMatugen(text) {
        let data = null;
        try {
            data = JSON.parse(String(text || "{}"));
        } catch (e) {
            data = null;
        }
        const scheme = data && typeof data.schemeType === "string" && data.schemeType !== "" ? data.schemeType : "scheme-tonal-spot";
        root.currentMatugenScheme = scheme;
    }

    FileView {
        id: ryogamiConfigFile
        path: root.configHome + "/ryoku/ryogami.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.loadRyogamiConfig(text())
        onLoadFailed: root.loadRyogamiConfig("")
    }

    FileView {
        id: indexFile
        path: root.ryogamiCacheDir + "/wallpaper/index.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.loadIndex(text())
        onLoadFailed: root.loadIndex("")
    }

    FileView {
        id: outputsFile
        path: root.ryogamiCacheDir + "/outputs.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.loadOutputs(text())
        onLoadFailed: root.loadOutputs("")
    }

    FileView {
        id: matugenFile
        path: root.configHome + "/ryoku/matugen.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.loadMatugen(text())
        onLoadFailed: root.loadMatugen("")
    }

    // ---- colour presets: installed 0xta schemes in Ryoku's theme library ----
    FolderListModel {
        id: themeFolders
        folder: "file://" + root.dataHome + "/ryoku/themes"
        showDirs: true
        showFiles: false
        showDotAndDotDot: false
        nameFilters: ["oxta-*"]
        sortField: FolderListModel.Name
    }

    property var presetMeta: ({})

    function rebuildPresets() {
        const labels = {};
        const ids = {};
        const names = [];
        for (const id in root.presetMeta) {
            let label = root.presetMeta[id] || id;
            if (ids[label])
                label = label + " (" + id + ")";
            labels[id] = label;
            ids[label] = id;
            names.push(label);
        }
        names.sort((a, b) => a.localeCompare(b));
        root.presetLabels = labels;
        root.presetIds = ids;
        root.colorPresets = names;
    }

    Instantiator {
        model: themeFolders
        delegate: FileView {
            required property string fileName
            path: root.dataHome + "/ryoku/themes/" + fileName + "/meta.json"
            printErrors: false
            function store(label) {
                const meta = Object.assign({}, root.presetMeta);
                meta[fileName] = label;
                root.presetMeta = meta;
                root.rebuildPresets();
            }
            onLoaded: {
                let label = "";
                try {
                    const parsed = JSON.parse(text() || "{}");
                    label = typeof parsed.label === "string" ? parsed.label : "";
                } catch (e) {
                    label = "";
                }
                store(label || fileName);
            }
            onLoadFailed: store(fileName)
        }
        onObjectRemoved: (index, object) => {
            const meta = Object.assign({}, root.presetMeta);
            delete meta[object.fileName];
            root.presetMeta = meta;
            root.rebuildPresets();
        }
    }
}
