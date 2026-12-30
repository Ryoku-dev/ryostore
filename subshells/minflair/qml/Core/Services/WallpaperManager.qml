import QtQuick
import Quickshell
import shell.services as Ryoku
import Ryoku.Ui.Singletons as Ui
import ".."
import "."
pragma Singleton

// Ryoku adapter for minflair's WallpaperManager. Upstream drew wallpapers with
// awww, kept the choice in ~/.cache/quickshell and re-themed the system with a
// python script. In Ryoku, Ryogami owns every wallpaper and its transitions:
// the current one is Ryoku.Session.wallpaper (written by the daemon on every
// set), and a choice is applied with the same `ryogami wallpaper` verbs Hub's
// picker uses. Ryoku derives the palette from the wallpaper itself. The
// transition members mirror the item's settings for the settings page; Ryogami
// applies its own transitions.
QtObject {
    id: root

    readonly property string wallpaperDirectory: Ui.Paths.picturesDir + "/Wallpapers"
    function resolveWallpaper(path) {
        if (!path || path.startsWith("/"))
            return path || "";
        return root.wallpaperDirectory + "/" + path;
    }

    // The path just applied, shown until the daemon reports it.
    property string _pendingPath: ""
    readonly property string currentWallpaperPath: root._pendingPath !== "" ? root._pendingPath : Ryoku.Session.wallpaper
    readonly property string currentWallpaper: root.currentWallpaperPath.replace(/^.*\//, "")
    readonly property string transitionType: HyprlandService.wpTransitionType
    readonly property int transitionStep: HyprlandService.wpTransitionStep
    readonly property string transitionPos: HyprlandService.wpTransitionPos
    readonly property int transitionFps: HyprlandService.wpTransitionFps
    readonly property int transitionAngle: HyprlandService.wpTransitionAngle
    readonly property string resizeMode: HyprlandService.wpResizeMode
    readonly property string cropGravity: HyprlandService.wpCropGravity
    readonly property bool enableTransitions: HyprlandService.wpEnableTransitions
    readonly property bool autoShuffle: HyprlandService.wpAutoShuffle
    readonly property int shuffleInterval: HyprlandService.wpShuffleInterval
    readonly property string displayPath: root.currentWallpaperPath
    // The still the lock screen and the settings preview draw.
    readonly property string previewUrl: poster.url
    property WallpaperPoster poster: WallpaperPoster {
        path: root.currentWallpaperPath
    }
    property Timer shuffleTimer
    property Connections sessionWatch

    function requestWallpaper(path) {
        root.applyWallpaperWithSync("", path);
    }

    // Upstream's framing, used by the lock screen still.
    function cropFor(path) {
        const saved = SettingsService.wallpaperCrops[path];
        if (saved && saved.x >= 0 && saved.x <= 1 && saved.y >= 0 && saved.y <= 1 && saved.zoom >= 1 && saved.zoom <= 4)
            return saved;

        return { "x": 0.5, "y": 0.5, "zoom": 1 };
    }

    function saveCrop(path, crop) {
        if (!path)
            return;

        const crops = Object.assign({}, SettingsService.wallpaperCrops);
        crops[path] = crop;
        SettingsService.wallpaperCrops = crops;
        SettingsService.saveSettings();
    }

    function applyWallpaperWithSync(wallpaperName, rawPath) {
        const p = root.resolveWallpaper(rawPath || wallpaperName);
        if (!p)
            return;

        root._pendingPath = p;
        applyWallpaper(p);
    }

    function reapplyCurrentWallpaper() {
        Quickshell.execDetached(["ryogami", "wallpaper", "repaint"]);
    }

    function applyWallpaperInstant(rawPath) {
        applyWallpaper(rawPath);
    }

    function applyWallpaper(rawPath) {
        if (rawPath)
            Quickshell.execDetached(["ryogami", "wallpaper", "set", String(rawPath)]);

    }

    function shuffle() {
        Quickshell.execDetached(["ryogami", "wallpaper", "random"]);
    }

    shuffleTimer: Timer {
        interval: Math.max(1, root.shuffleInterval) * 60000
        running: root.autoShuffle
        repeat: true
        onTriggered: root.shuffle()
    }

    sessionWatch: Connections {
        function onWallpaperChanged() {
            root._pendingPath = "";
        }

        target: Ryoku.Session
    }

}
