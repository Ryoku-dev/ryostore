pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import "../../"

// Ryoku seam: Serpantinum's Wallpaper singleton keeps its members, but Ryogami
// owns the wallpaper. Nothing here renders, lists folders or polls:
// - the wallpaper on screen is Ryoku.Session's (per output, Ryogami's
//   outputs.json); a clip's still is Ryogami's live frame (Session.livePoster);
// - setting one goes to Ryogami (`ryogami wallpaper set|import`), and the
//   transition upstream would have drawn becomes Ryogami's transition keys
//   (`ryogami settings set`) just before, mapped by ryogamiShader();
// - the wallpaper folder is Ryogami's paths.wallpaper, the carousel its
//   general.randomRotate and general.randomInterval (read from ryogami.json,
//   written with `ryogami settings set`);
// - the picker style, the transition mode, pool and per-effect options and the
//   online search provider stay Serpantinum's own settings (python.*).
Item {
    id: root
    visible: false

    signal wallpaperChanged(string screenName, string path, string transition)
    signal playbackChanged(string screenName, string state)
    signal wallpaperCleared(string screenName)

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || (root.home + "/.config")
    readonly property string cacheHome: Quickshell.env("XDG_CACHE_HOME") || (root.home + "/.cache")

    // Ryoku: Ryogami's files (event driven, never polled).
    property var ryogamiConfig: ({})
    property var outputs: ({})
    readonly property string ryogamiCacheDir: {
        let c = root.expandTilde(root.lookup(root.ryogamiConfig, "paths.cache", ""));
        return c !== "" ? c : root.cacheHome + "/ryogami";
    }

    // Ryoku: bumped whenever the desktop's wallpaper changes, so stills that are
    // rewritten in place (Ryogami's live frame) reload.
    property int revision: 0
    // Ryoku: the shared wallpaper, from the shell daemon.
    readonly property string currentPath: Ryoku.Session.wallpaper
    readonly property bool currentIsVideo: Ryoku.Session.wallIsVideo
    // Ryoku: what to show for the current wallpaper: the file, or Ryogami's
    // live still for a clip.
    readonly property string currentStill: root.currentIsVideo ? Ryoku.Session.livePoster : root.currentPath

    // Ryoku: Ryogami draws every output; nothing registers an engine.
    property var engines: ({})

    readonly property var screenWallpaperPaths: {
        let map = {};
        let shared = root.expandTilde(root.outputs["*"] && root.outputs["*"].path) || root.currentPath;
        for (let i = 0; i < Quickshell.screens.length; i++) {
            let name = Quickshell.screens[i].name;
            let own = root.expandTilde(root.outputs[name] && root.outputs[name].path);
            let p = own || shared;
            if (p) map[name] = p;
        }
        return map;
    }
    readonly property var screenWallpapers: {
        let map = {};
        let paths = root.screenWallpaperPaths;
        for (let k in paths) map[k] = root.baseName(paths[k]);
        return map;
    }

    // Ryoku: Ryogami's wallpaper folder (paths.wallpaper), else its default.
    readonly property string wallpaperDir: {
        let fromRyogami = root.expandTilde(root.lookup(root.ryogamiConfig, "paths.wallpaper", ""));
        return fromRyogami || Quickshell.env("WALLPAPER_DIR") || (Caching.xdgPicturesDir + "/Wallpapers");
    }

    function setWallpaperDir(dir) {
        let path = root.expandTilde(String(dir || "").trim());
        if (path === root.wallpaperDir) return;
        Quickshell.execDetached(["ryogami", "settings", "set", "paths.wallpaper", path]);
    }

    // Ryoku: Ryogami's random rotation stands in for the carousel. Its interval
    // runs from 5 seconds to a day, so the week upstream allows is capped there.
    readonly property int carouselMinInterval: 10
    readonly property int carouselMaxInterval: 86400
    readonly property int carouselDefaultInterval: 1800

    function clampCarouselInterval(value): int {
        let n = Math.round(Number(value));
        if (isNaN(n)) return root.carouselDefaultInterval;
        return Math.max(root.carouselMinInterval, Math.min(root.carouselMaxInterval, n));
    }

    readonly property bool carouselEnabled: root.lookup(root.ryogamiConfig, "general.randomRotate", false) === true
    readonly property int carouselInterval: root.clampCarouselInterval(root.lookup(root.ryogamiConfig, "general.randomInterval", 300))

    function setCarouselEnabled(enabled) {
        Quickshell.execDetached(["ryogami", "settings", "set", "general.randomRotate", enabled ? "true" : "false"]);
    }

    function setCarouselInterval(seconds) {
        Quickshell.execDetached(["ryogami", "settings", "set", "general.randomInterval", String(root.clampCarouselInterval(seconds))]);
    }

    readonly property var pickerStyles: ["classic", "grid", "gallery"]
    readonly property string pickerStyle: {
        let v = (typeof Config !== "undefined") ? Config.getSetting("wallpaperPicker.style", "classic") : "classic";
        return root.pickerStyles.indexOf(v) !== -1 ? v : "classic";
    }

    readonly property var transitionIds: ["fade", "wipe", "circle", "swipe", "paint", "wave", "blinds", "clock", "hex", "ink"]
    readonly property var transitionModes: ["random", "custom"]
    readonly property var wipeOrientations: ["random", "horizontal", "vertical"]
    readonly property var circleOrigins: ["random", "center"]
    readonly property var swipeDirections: ["left", "right", "top", "bottom", "top_left", "top_right", "bottom_left", "bottom_right"]
    readonly property var defaultTransitionSettings: ({
        "mode": "random",
        "pool": ["fade", "wipe", "circle", "swipe", "paint", "wave", "blinds", "clock", "hex", "ink"],
        "effects": {
            "fade": { "duration": 1000 },
            "wipe": { "duration": 1600, "orientation": "random" },
            "circle": { "duration": 1600, "origin": "random" },
            "swipe": { "duration": 1600, "direction": "random" },
            "paint": { "duration": 2400 },
            "wave": { "duration": 1800, "direction": "random" },
            "blinds": { "duration": 1600, "orientation": "random" },
            "clock": { "duration": 1800, "origin": "center" },
            "hex": { "duration": 2000, "size": 80 },
            "ink": { "duration": 3000 }
        }
    })

    function transitionSettings(): var {
        let d = root.defaultTransitionSettings;
        let s = (typeof Config !== "undefined") ? Config.getSetting("wallpaperTransition", {}) : {};
        if (!s || typeof s !== "object") s = {};
        let effects = {};
        for (let i = 0; i < root.transitionIds.length; i++) {
            let id = root.transitionIds[i];
            effects[id] = Object.assign({}, d.effects[id], (s.effects && typeof s.effects[id] === "object") ? s.effects[id] : {});
        }
        let single = s.mode === "single" && root.transitionIds.indexOf(s.type) !== -1;
        let pool = single ? [s.type] : (Array.isArray(s.pool) ? s.pool.filter(id => root.transitionIds.indexOf(id) !== -1) : d.pool.slice());
        if (pool.length === 0) pool = d.pool.slice();
        return {
            "mode": single ? "custom" : (root.transitionModes.indexOf(s.mode) !== -1 ? s.mode : d.mode),
            "pool": pool,
            "effects": effects
        };
    }

    function resolveTransition(typeIndex: int): var {
        let s = root.transitionSettings();
        let id;
        if (typeIndex >= 0 && typeIndex < root.transitionIds.length) {
            id = root.transitionIds[typeIndex];
        } else {
            let candidates = s.mode === "custom" ? s.pool : root.transitionIds;
            id = candidates[Math.floor(Math.random() * candidates.length)];
        }
        let fx = s.effects[id];
        let duration = Number(fx.duration);
        let dirIdx = root.swipeDirections.indexOf(fx.direction);
        let hexSize = Number(fx.size);
        return {
            "type": root.transitionIds.indexOf(id),
            "duration": isNaN(duration) ? root.defaultTransitionSettings.effects[id].duration : Math.max(100, Math.min(10000, Math.round(duration))),
            "vertical": fx.orientation === "vertical" || (fx.orientation !== "horizontal" && Math.random() < 0.5),
            "direction": dirIdx >= 0 ? dirIdx : Math.floor(Math.random() * root.swipeDirections.length),
            "centered": fx.origin === "center",
            "hexSize": isNaN(hexSize) ? root.defaultTransitionSettings.effects.hex.size : Math.max(20, Math.min(240, Math.round(hexSize)))
        };
    }

    // Ryoku: the Ryogami transition that draws each of upstream's effects
    // (a skwd shader or one of Ryogami's reveal presets). Wipe orientation and
    // circle origin pick between two of them; the other options have no
    // Ryogami counterpart.
    function ryogamiShader(fx): string {
        switch (fx.type) {
        case 0: return "crossfade";
        case 1: return fx.vertical ? "dream_curtain" : "diagonal_silk";
        case 2: return fx.centered ? "iris_open" : "wander_iris";
        case 3: return "directional";
        case 4: return "ink-splash";
        case 5: return "liquid_ribbon";
        case 6: return "shutter_sweep";
        case 7: return "polar-function";
        case 8: return "voronoi-shatter";
        case 9: return "inkwell-drop";
        }
        return "random";
    }

    // Ryoku: upstream's engine read the transition argument this way
    // (a type index, or "circle[:x:y]"; anything else is the settings' pick).
    function transitionKeys(transition): string {
        let chosenType = -1;
        if (typeof transition === "number" && transition >= 0) {
            chosenType = transition;
        } else if (typeof transition === "string") {
            let name = transition.split(":")[0];
            chosenType = root.transitionIds.indexOf(name);
        }
        let fx = root.resolveTransition(chosenType);
        return JSON.stringify({
            "transition.enabled": true,
            "transition.shader": root.ryogamiShader(fx),
            "transition.durationMs": fx.duration
        });
    }

    // Ryoku: "all" is every output, which Ryogami names "*", and so is the only monitor:
    // setting it by name leaves "*" on the old picture, which Ryoku's blur and colours read.
    function ryogamiScreen(screenName) {
        return (!screenName || screenName === "all" || Quickshell.screens.length < 2) ? "*" : String(screenName);
    }

    function setWallpaper(screenName: string, path: string, transition: string): void {
        if (!path) return;
        root.wallpaperChanged(screenName, path, transition ? transition : "fade");
        Quickshell.execDetached(["sh", "-c", "ryogami settings set \"$1\" >/dev/null 2>&1; exec ryogami wallpaper set --screen \"$2\" \"$3\"",
            "ryogami-set", root.transitionKeys(transition), root.ryogamiScreen(screenName), String(path)]);
    }

    // Ryoku: a file from outside Ryogami's library (the bundled wallpaper, a
    // downloaded search result) is copied into it and set (`wallpaper import`);
    // importing it again for another output reuses the copy.
    function importWallpaper(screenNames, path: string, transition: string): void {
        if (!path) return;
        let screens = Array.isArray(screenNames) ? screenNames : [screenNames];
        let args = ["sh", "-c",
            "ryogami settings set \"$1\" >/dev/null 2>&1; f=\"$2\"; shift 2; for s in \"$@\"; do ryogami wallpaper import --screen \"$s\" \"$f\" || exit 1; done",
            "ryogami-import", root.transitionKeys(transition), String(path)];
        for (let i = 0; i < screens.length; i++) {
            args.push(root.ryogamiScreen(screens[i]));
            root.wallpaperChanged(screens[i], path, transition ? transition : "fade");
        }
        // Ryoku: one picture for every output goes to "*", as below.
        if (screens.length >= Quickshell.screens.length) args.splice(args.length - screens.length, screens.length, "*");
        Quickshell.execDetached(args);
    }

    function getWallpaper(screenName: string): string {
        if (!screenName || screenName === "") {
            return root.baseName(root.currentPath);
        }
        return root.screenWallpapers[screenName] || root.baseName(root.currentPath);
    }

    function getWallpaperPath(screenName: string): string {
        if (!screenName || screenName === "") {
            return root.currentPath;
        }
        return root.screenWallpaperPaths[screenName] || root.currentPath;
    }

    // Ryoku: the still for a screen's wallpaper (Ryogami's live frame for a clip).
    function snapshotPath(screenName: string): string {
        let p = root.getWallpaperPath(screenName);
        return root.isVideoPath(p) ? Ryoku.Session.livePoster : p;
    }

    // Ryoku: Ryogami pauses and resumes clips itself (its playback settings).
    function setPlayback(screenName: string, state: string): void {
        root.playbackChanged(screenName, state);
    }

    // Ryoku: an output goes back to the shared wallpaper.
    function clearWallpaper(screenName: string): void {
        root.wallpaperCleared(screenName);
        if (screenName && screenName !== "all")
            Quickshell.execDetached(["ryogami", "wallpaper", "unassign", "--screen", String(screenName)]);
    }

    // Ryoku: Ryogami picks the random wallpaper from its library.
    function shuffle(screenName: string, transition: string): void {
        let argv = ["ryogami", "wallpaper", "random"];
        if (screenName && screenName !== "all") argv.push("--screen", String(screenName));
        Quickshell.execDetached(["sh", "-c", "ryogami settings set \"$1\" >/dev/null 2>&1; shift; exec \"$@\"",
            "ryogami-random", root.transitionKeys(transition)].concat(argv));
    }

    function expandTilde(path) {
        if (!path) return "";
        path = String(path);
        if (path === "~") return root.home;
        if (path.startsWith("~/")) return root.home + path.substring(1);
        return path;
    }

    function baseName(path) {
        if (!path) return "";
        let s = String(path);
        let slash = s.lastIndexOf("/");
        return slash === -1 ? s : s.substring(slash + 1);
    }

    function isVideoPath(path) {
        let p = String(path || "").toLowerCase();
        return p.endsWith(".mp4") || p.endsWith(".mkv") || p.endsWith(".mov") || p.endsWith(".webm");
    }

    // Ryogami stores keys nested by their dots; a flat key wins if present.
    function lookup(obj, key, fallbackValue) {
        if (!obj || typeof obj !== "object") return fallbackValue;
        if (Object.prototype.hasOwnProperty.call(obj, key) && obj[key] !== null && obj[key] !== undefined) return obj[key];
        let parts = key.split(".");
        let cur = obj;
        for (let i = 0; i < parts.length; i++) {
            if (!cur || typeof cur !== "object" || !Object.prototype.hasOwnProperty.call(cur, parts[i])) return fallbackValue;
            cur = cur[parts[i]];
        }
        return (cur === null || cur === undefined) ? fallbackValue : cur;
    }

    function parseJson(text) {
        try {
            let v = JSON.parse(String(text || "{}"));
            return (v && typeof v === "object") ? v : {};
        } catch (e) {
            return {};
        }
    }

    // Ryoku: upstream's engine kept the History filter's list on every change;
    // Ryogami applies now, so the change it reports is recorded here.
    Connections {
        target: Ryoku.Session
        function onWallpaperChanged() {
            root.revision++;
            root.recordHistory(Ryoku.Session.wallpaper);
        }
    }

    function recordHistory(path) {
        let name = root.baseName(path);
        if (!name) return;
        let histFile = Caching.getCacheDir("wallpaper") + "/history.txt";
        Quickshell.execDetached(["bash", "-c",
            "HIST=\"$1\"; if [ -f \"$HIST\" ]; then grep -v -F -x -- \"$2\" \"$HIST\" > \"$HIST.tmp\" 2>/dev/null || true; printf '%s\\n' \"$2\" | cat - \"$HIST.tmp\" > \"$HIST\"; rm -f \"$HIST.tmp\"; else printf '%s\\n' \"$2\" > \"$HIST\"; fi",
            "_", histFile, name]);
    }

    FileView {
        id: ryogamiConfigFile
        path: root.configHome + "/ryoku/ryogami.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.ryogamiConfig = root.parseJson(text())
        onLoadFailed: root.ryogamiConfig = ({})
    }

    FileView {
        id: outputsFile
        path: root.ryogamiCacheDir + "/outputs.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.outputs = root.parseJson(text())
        onLoadFailed: root.outputs = ({})
    }

    // Ryoku: renamed from upstream's "wallpaper" target, which Ryoku's shell
    // instance shares with other wallpaper pickers.
    IpcHandler {
        target: "python-wallpaper"

        function setWallpaper(screenName: string, path: string, transition: string): void {
            root.setWallpaper(screenName, path, transition);
        }

        function getWallpaper(screenName: string): string {
            return root.getWallpaper(screenName);
        }

        function getWallpaperPath(screenName: string): string {
            return root.getWallpaperPath(screenName);
        }

        function setPlayback(screenName: string, state: string): void {
            root.setPlayback(screenName, state);
        }

        function clearWallpaper(screenName: string): void {
            root.clearWallpaper(screenName);
        }
    }
}
