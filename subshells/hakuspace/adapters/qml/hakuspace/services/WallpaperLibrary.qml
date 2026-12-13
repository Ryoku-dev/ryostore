pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "WallpaperStackModel.js" as StackModel

// Ryoku adapter for upstream services/WallpaperLibrary.qml. Upstream lists its
// folders through wallpaper_ctl.py (WALL_DIR and WALL_MPV_DIR from setting.sh).
// Here the folders are Ryogami's, from ~/.config/ryoku/ryogami.json
// (`paths.wallpaper`, `paths.videoWallpaper`) with Ryogami's own defaults
// (<Pictures>/Wallpapers, <Pictures>/livewalls). One `find` lists the root and
// first-level category folders, as upstream did; Ryogami's index adds the
// thumbnails it already made and each file's size. Browsing, stacks, layers and
// selection are upstream's code, unchanged.
QtObject {
    id: root
    // Retain lightweight browsing state while either presentation is unloaded.
    property var items: []
    property var layerSelections: ({})
    property int layerRevision: 0
    property string pendingSelectPath: ""
    property string query: ""
    signal layerCycled(string groupKey, int step)
    property string filter: WallpaperSettingsStore.savedValues.browser.filter
    // Each media type retains its category for this session only.
    property string staticCategory: ""
    property string videoCategory: ""
    readonly property string activeCategory: filter === "video" ? videoCategory : staticCategory
    // Empty category is the All selector, independent of the media filter.
    readonly property var staticCategories: categoriesFor("static")
    readonly property var videoCategories: categoriesFor("video")
    readonly property var categories: filter === "video" ? videoCategories : staticCategories
    onStaticCategoriesChanged: if (!staticCategories.includes(staticCategory)) staticCategory = ""
    onVideoCategoriesChanged: if (!videoCategories.includes(videoCategory)) videoCategory = ""
    property string selectedPath: ""
    property string loadError: ""
    property bool refreshPending: false
    property bool initialized: false
    readonly property bool loading: listing.running
    // Keep PathView's model independent of layerSelections so cycling layers never resets the carousel.
    readonly property var filteredItems: StackModel.buildStacks(
        items, filter, activeCategory, query, WallpaperSettingsStore.savedValues.browser.sort)
    readonly property int selectedIndex: filteredItems.findIndex(item => item.path === selectedPath
        || (item.layers && item.layers.some(layer => layer.path === selectedPath)))
    readonly property string selectedGroupKey: selectedIndex >= 0 ? (filteredItems[selectedIndex].groupKey || "") : ""
    readonly property var selected: selectedIndex >= 0 ? resolveStack(filteredItems[selectedIndex], layerRevision) : null

    // Resolve from the native JS stack in filteredItems so delegates never depend on QVariantList conversion.
    function resolveStack(stack, _revision) {
        if (!stack) return null
        var source = stack.groupKey ? (filteredItems.find(item => item.groupKey === stack.groupKey) || stack) : stack
        return StackModel.resolveStack(source, layerSelections)
    }

    // Derive named categories from media records without rescanning the filesystem.
    function categoriesFor(kind) {
        var kindItems = items.filter(item => item.kind === kind)
        var hasRoot = kindItems.some(item => !item.category || item.category === "[Root]")
        var named = Array.from(new Set(kindItems.filter(item => item.category && item.category !== "[Root]")
            .map(item => item.category))).sort((a, b) => a.localeCompare(b))
        return [""].concat(hasRoot ? ["[Root]"] : []).concat(named)
    }
    // Apply category navigation to the current media type without persisting it.
    function setCategory(category) {
        if (!categories.includes(category)) return
        if (filter === "video") videoCategory = category
        else staticCategory = category
    }

    // Coalesce scans without interrupting a running backend request.
    function refresh() {
        initialized = true
        if (listing.running) { refreshPending = true; return }
        loadError = ""
        index.reload()
        listing.command = ["find"].concat(roots().map(entry => entry.dir), ["-mindepth", "1", "-maxdepth", "2",
            "-type", "f", "-printf", "%T@\\t%s\\t%p\\n"])
        listing.running = true
    }

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string pictures: Quickshell.env("XDG_PICTURES_DIR") || (home + "/Pictures")
    readonly property var imageExtensions: [".png", ".jpg", ".jpeg", ".webp", ".gif", ".bmp", ".avif"]
    readonly property var videoExtensions: [".mp4", ".mkv", ".webm", ".mov", ".m4v"]
    property var ryogamiPaths: ({})
    property var thumbnails: ({})
    function expand(path) {
        var value = String(path || "")
        if (value === "~") return home
        return value.indexOf("~/") === 0 ? home + value.slice(1) : value
    }
    function unique(list) { return list.filter((value, i) => value && list.indexOf(value) === i) }
    // Ryogami's folder resolution: the configured path, else the XDG Pictures
    // folder, else ~/Pictures for a library that predates localization.
    function roots() {
        var walls = expand(ryogamiPaths.wallpaper)
        var videos = expand(ryogamiPaths.videoWallpaper)
        var wallDirs = walls ? [walls] : unique([pictures + "/Wallpapers", home + "/Pictures/Wallpapers"])
        var videoDirs = videos ? [videos] : unique([pictures + "/livewalls", home + "/Pictures/livewalls"]).concat(wallDirs)
        return unique(wallDirs.concat(videoDirs)).map(dir => ({dir: dir}))
    }
    function extensionOf(path) {
        var dot = path.lastIndexOf(".")
        return dot > path.lastIndexOf("/") ? path.slice(dot).toLowerCase() : ""
    }
    // find prints "mtime<TAB>size<TAB>path" per file; keep upstream's record shape.
    function parseListing(text) {
        var dirs = roots().map(entry => entry.dir)
        var seen = {}
        var records = []
        for (var line of String(text || "").split("\n")) {
            var parts = line.split("\t")
            if (parts.length < 3) continue
            var path = parts.slice(2).join("\t")
            var ext = extensionOf(path)
            var kind = imageExtensions.includes(ext) ? "static" : videoExtensions.includes(ext) ? "video" : ""
            if (!kind || seen[path]) continue
            var base = dirs.find(dir => path.indexOf(dir + "/") === 0)
            if (!base) continue
            seen[path] = true
            var relative = path.slice(base.length + 1)
            var slash = path.lastIndexOf("/")
            var name = path.slice(slash + 1)
            var indexed = thumbnails[path] || {}
            var size = Number(parts[1]) || 0
            records.push({id: relative, path: path, label: name.slice(0, name.length - ext.length), kind: kind,
                category: relative.indexOf("/") < 0 ? "[Root]" : relative.split("/")[0],
                selected: path === WallpaperService.current.path,
                thumbnail: indexed.thumb || (kind === "static" ? path : ""), fileSize: size,
                previewVersion: String(Math.round((Number(parts[0]) || 0) * 1e9)),
                metadata: indexed.width > 0 ? {width: indexed.width, height: indexed.height, fileSize: size} : undefined})
        }
        return records.sort((a, b) => a.label.toLowerCase().localeCompare(b.label.toLowerCase()))
    }
    function readIndex(text) {
        var data = {}
        try { data = JSON.parse(text || "{}") } catch (failure) { data = {} }
        var map = {}
        for (var key in data) {
            var row = data[key]
            if (!row || !row.path) continue
            map[expand(row.path)] = {thumb: expand(row.thumb || row.thumb_sm || ""), width: Number(row.width) || 0,
                height: Number(row.height) || 0}
        }
        thumbnails = map
    }
    function readConfig(text) {
        try {
            var value = JSON.parse(text || "{}")
            ryogamiPaths = value && value.paths && typeof value.paths === "object" ? value.paths : ({})
        } catch (failure) { ryogamiPaths = ({}) }
    }
    property FileView config: FileView {
        path: (Quickshell.env("XDG_CONFIG_HOME") || (root.home + "/.config")) + "/ryoku/ryogami.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.readConfig(text())
        onLoadFailed: root.ryogamiPaths = ({})
    }
    property FileView index: FileView {
        path: (Quickshell.env("XDG_CACHE_HOME") || (root.home + "/.cache")) + "/ryogami/wallpaper/index.json"
        blockLoading: true
        printErrors: false
        onLoaded: root.readIndex(text())
        onLoadFailed: root.thumbnails = ({})
    }

    // Keep a surviving selection; otherwise prefer a freshly saved edit or the active wallpaper.
    function resetSelection() {
        if (pendingSelectPath) {
            var pendingStack = filteredItems.find(item => item.path === pendingSelectPath
                || (item.layers && item.layers.some(layer => layer.path === pendingSelectPath)))
            if (pendingStack) {
                var targetPath = pendingSelectPath
                pendingSelectPath = ""
                if (pendingStack.path !== targetPath) {
                    var nextMap = Object.assign({}, layerSelections)
                    nextMap[pendingStack.groupKey] = targetPath
                    layerSelections = nextMap
                    layerRevision++
                }
                selectedPath = targetPath
                return
            }
        }
        var existing = filteredItems.find(item => item.path === selectedPath
            || (item.layers && item.layers.some(layer => layer.path === selectedPath)))
        if (existing) {
            var resolvedExisting = StackModel.resolveStack(existing, layerSelections)
            if (resolvedExisting && resolvedExisting.path !== selectedPath) selectedPath = resolvedExisting.path
            return
        }
        var active = filteredItems.find(item => item.path === WallpaperService.current.path
            || (item.layers && item.layers.some(layer => layer.path === WallpaperService.current.path)))
        var fallback = active ? StackModel.resolveStack(active, layerSelections)
            : filteredItems.length ? StackModel.resolveStack(filteredItems[0], layerSelections) : null
        selectedPath = fallback ? fallback.path : ""
    }
    function selectIndex(index) {
        if (index >= 0 && index < filteredItems.length) {
            var resolved = StackModel.resolveStack(filteredItems[index], layerSelections)
            selectedPath = resolved ? resolved.path : filteredItems[index].path
        }
    }
    function move(step) {
        if (filteredItems.length) selectIndex((selectedIndex + step + filteredItems.length) % filteredItems.length)
    }
    // Cycle the visible top layer within a stacked wallpaper group without replacing filteredItems.
    function cycleLayer(groupKey, step) {
        if (!groupKey || !step) return false
        var baseStack = filteredItems.find(item => item.groupKey === groupKey)
        if (!baseStack || !baseStack.layers || baseStack.layers.length < 2) return false
        var resolved = StackModel.resolveStack(baseStack, layerSelections)
        var nextIndex = (resolved.activeLayerIndex + step + baseStack.layers.length) % baseStack.layers.length
        var nextLayer = baseStack.layers[nextIndex]
        if (!nextLayer) return false
        var wasSelected = selectedGroupKey === groupKey
        layerCycled(groupKey, step)
        var nextMap = Object.assign({}, layerSelections)
        nextMap[groupKey] = nextLayer.path
        layerSelections = nextMap
        layerRevision++
        if (wasSelected) selectedPath = nextLayer.path
        return true
    }
    function siblingsInDir(dirPath) {
        var paths = []
        var stems = []
        for (var i = 0; i < items.length; ++i) {
            var item = items[i]
            if (!item || item.kind !== "static") continue
            var parts = StackModel.splitPath(item.path)
            if (parts.dir === dirPath) {
                paths.push(item.path)
                stems.push(parts.stem)
            }
        }
        return {paths: paths, stems: stems}
    }

    // Browsing never prepares video; only this explicit action selects a source.
    function applySelected() {
        return !!selected && WallpaperService.select(selected.path, WallpaperSettingsStore.savedValues.playback.profile, false)
    }
    onFilteredItemsChanged: resetSelection()

    // One finite listing per scan; a missing default folder only leaves it out.
    property Process listing: Process {
        stdout: StdioCollector { id: listOut }
        stderr: StdioCollector { id: listErr }
        onExited: code => {
            var records = root.parseListing(listOut.text)
            if (code !== 0 && !records.length) root.loadError = "No wallpaper folder found"
            else {
                try {
                    if (root.pendingSelectPath) {
                        var match = records.find(item => item.path === root.pendingSelectPath)
                        if (match) {
                            var nextMap = Object.assign({}, root.layerSelections)
                            nextMap[StackModel.groupKeyFor(match)] = match.path
                            root.layerSelections = nextMap
                            root.layerRevision++
                        }
                    }
                    root.items = records
                    WallpaperService.warm(root.items)
                } catch (error) { root.loadError = "Invalid wallpaper list" }
            }
            if (root.refreshPending) { root.refreshPending = false; root.refresh() }
        }
    }
}
