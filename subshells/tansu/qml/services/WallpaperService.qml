pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import "."
import "../modules/common"

// Ryoku adapter for upstream's WallpaperService. Ryogami owns and draws the
// desktop wallpaper on Ryoku (with its own transitions), so a pick here is handed
// to it (`ryogami wallpaper set [--screen NAME] PATH`) and what is on screen is
// read back from Ryoku (Session.wallpaper). Upstream's WallpaperLayer, first-frame
// extraction and thumbnail generation are not used: Ryogami's library index
// supplies the thumbnails and a video's still.
//
// The lockscreen half is Tansu's own, as upstream (only Tansu's lockscreen draws
// it): with Settings -> Desktop -> Wallpaper -> Separate Lockscreen Wallpaper off
// the lockscreen shows the desktop's wallpaper (Ryoku has no lock wallpaper of its
// own); on, it shows its own picks, kept in Tansu's state folder. The lockscreen's
// transition looks (ring, star, blocks...) are upstream's settings, unchanged.
//
//   WallpaperService.setWallpaper("/path/to/image.png")            every monitor
//   WallpaperService.setWallpaper("/path/to/image.png", "DP-1")    one monitor (per-monitor mode)
//   WallpaperService.setLockWallpaper(...)                          the same for the lockscreen
//
//   qs ipc call tansu-wallpaper random | set PATH | get | ...
Singleton {
    id: root

    // ===== what is on each monitor =====
    readonly property bool perMonitor: SettingsService.flag("wallpaper.perMonitor")

    // The wallpaper Ryogami shows (the last one it set for every monitor).
    readonly property string defaultPath: Ryoku.Session.wallpaper

    // monitor name -> the wallpaper picked here for that monitor, while the
    // per-monitor mode is on. Replaced whole on every change, so bindings update.
    property var screenPaths: ({})

    // The path this file last handed to Ryogami for every monitor; a change of
    // Session.wallpaper to anything else came from elsewhere (Super+W, a schedule).
    property string lastSet: ""

    onDefaultPathChanged: {
        if (root.defaultPath !== "" && root.defaultPath !== root.lastSet
                && !Object.keys(root.screenPaths).some(k => root.screenPaths[k] === root.defaultPath))
            root.forgetScreenPicks()
    }

    function forgetScreenPicks() {
        if (Object.keys(root.screenPaths).length === 0)
            return
        root.screenPaths = ({})
        screensSaver.saveAll()
    }

    // Kept for upstream's API: a monitor without a pick shows the default, so
    // there is nothing to pin.
    function pinMissing() {
    }

    readonly property var screenNames: Quickshell.screens.map(s => s.name)

    // The wallpaper a monitor shows right now ("" until `ready`).
    function pathFor(name) {
        if (!root.ready)
            return ""
        if (root.perMonitor && name && root.screenPaths[name])
            return root.screenPaths[name]
        return root.defaultPath
    }

    // True once the saved picks have been read back and the settings are in.
    property bool restoring: true
    readonly property bool ready: !root.restoring && SettingsService.loaded

    // The monitor whose wallpaper stands for "the" wallpaper.
    readonly property string themeScreen: Quickshell.screens.length > 0 ? Quickshell.screens[0].name : ""

    readonly property string currentPath: root.pathFor(root.themeScreen)

    // Turning "One wallpaper per monitor" off: the main monitor's pick becomes the
    // wallpaper of every monitor.
    function adoptMain() {
        const p = root.screenPaths[root.themeScreen]
        if (!p || p === root.defaultPath)
            return
        root.applyWallpaper(p, "")
    }

    function setPerMonitor(on) {
        if (!on) {
            root.adoptMain()
            root.adoptMainLock()
        }
        SettingsService.set("wallpaper.perMonitor", !!on)
    }

    onPerMonitorChanged: {
        if (root.restoring)
            return
        if (!root.perMonitor) {
            root.adoptMain()
            root.adoptMainLock()
            root.forgetScreenPicks()
            root.forgetLockScreenPicks()
        }
    }

    onReadyChanged: {
        if (!root.ready)
            return
        if (!root.perMonitor) {
            root.forgetScreenPicks()
            root.forgetLockScreenPicks()
        }
        if (root.separateLock)
            root.seedLock()
    }

    // ===== the lockscreen's own wallpaper =====
    readonly property bool separateLock: SettingsService.flag("wallpaper.separateLock")

    // The lockscreen's wallpaper for every monitor that has none of its own.
    property string lockDefaultPath: ""

    // monitor name -> the lockscreen wallpaper of that monitor (per-monitor mode).
    property var lockScreenPaths: ({})

    function forgetLockScreenPicks() {
        if (Object.keys(root.lockScreenPaths).length === 0)
            return
        root.lockScreenPaths = ({})
        lockScreensSaver.saveAll()
    }

    // The wallpaper the lockscreen shows on a monitor right now: the desktop's with
    // the option off; its own pick, else its own default, else the desktop's, on.
    function lockPathFor(name) {
        if (!root.ready)
            return ""
        if (!root.separateLock)
            return root.pathFor(name)
        if (root.perMonitor && name && root.lockScreenPaths[name])
            return root.lockScreenPaths[name]
        return root.lockDefaultPath !== "" ? root.lockDefaultPath : root.pathFor(name)
    }

    readonly property string lockCurrentPath: root.lockPathFor(root.themeScreen)

    // Turning the option on must not change what the lockscreen shows: the first
    // time, it takes the desktop's current wallpaper as its own.
    function seedLock() {
        if (!root.ready || root.lockDefaultPath !== "")
            return
        const base = root.pathFor(root.themeScreen)
        if (!base)
            return
        root.lockDefaultPath = base
        lockSaver.save(base)
        if (root.perMonitor) {
            const picks = {}
            for (const s of Quickshell.screens)
                picks[s.name] = root.pathFor(s.name)
            root.lockScreenPaths = picks
            lockScreensSaver.saveAll()
        }
    }

    function adoptMainLock() {
        const p = root.lockScreenPaths[root.themeScreen]
        if (!p || p === root.lockDefaultPath)
            return
        root.lockDefaultPath = p
        lockSaver.save(p)
    }

    function setSeparateLock(on) {
        if (on)
            root.seedLock()
        SettingsService.set("wallpaper.separateLock", !!on)
    }

    onSeparateLockChanged: {
        if (!root.restoring && root.separateLock)
            root.seedLock()
    }

    // ===== the lockscreen's transition (upstream's settings) =====
    property int transitionDuration: 900
    property int transitionEasing: Easing.InOutQuad

    readonly property string transitionSetting: {
        const s = SettingsService.get("wallpaper.transition")
        return s === "sekaiSweep" ? "sekaiRing" : s
    }

    readonly property var randomStyles: ["sekaiRing", "star", "sekaiIris", "sekaiFlash", "diagonalBlocks"]
    property string switchStyleRolled: "sekaiRing"
    property double switchRolledAt: 0
    property string lockStyleRolled: "sekaiRing"

    // The style the lock plays: the chosen style, or with "random" the one
    // rollLockStyle() last picked.
    property string transitionStyle: root.transitionSetting === "random"
        ? root.lockStyleRolled : root.transitionSetting

    function pickRandomStyle(avoid) {
        const list = root.randomStyles.filter(s => s !== avoid)
        return list[Math.floor(Math.random() * list.length)]
    }

    function styleForSwitch() {
        if (root.transitionSetting !== "random")
            return root.transitionSetting
        const now = Date.now()
        if (now - root.switchRolledAt > 400) {
            root.switchStyleRolled = root.pickRandomStyle(root.switchStyleRolled)
            root.switchRolledAt = now
        }
        return root.switchStyleRolled
    }

    function rollLockStyle() {
        if (root.transitionSetting === "random")
            root.lockStyleRolled = root.pickRandomStyle(root.lockStyleRolled)
    }

    // sekaiRing tuning
    property int ringDuration: SettingsService.get("wallpaper.duration")
    property int ringVariant: 0
    property real ringDistortion: 1.0
    property real ringColorIntensity: 1.0
    property real ringSpeed: 1.0
    property real ringWidth: 0.44
    property vector2d ringCenter: Qt.vector2d(0.5, 0.5)

    // star tuning
    property real starThickness: 0.2
    property real starPointLength: 3.0
    property real starCurvature: 1.0
    property real starColorIntensity: 1.0
    property real starElastic: 1.0
    property real starSpin: 0.5
    property vector2d starCenter: Qt.vector2d(0.5, 0.5)

    // diagonalBlocks tuning
    property vector2d blocksDirection: Qt.vector2d(-1, -1)
    property real blocksBandThickness: 0.2
    property real blocksBlockSize: 0.34
    property real blocksStagger: 1.0

    function transitionMsFor(style) {
        if (style === "sekaiIris")
            return 2000
        if (style === "sekaiRing" || style === "star" || style === "diagonalBlocks")
            return root.ringDuration
        return root.transitionDuration
    }

    function transitionLinearFor(style) {
        return style === "sekaiIris" || style === "sekaiRing"
            || style === "star" || style === "diagonalBlocks"
    }

    // The compiled lockscreen shader pair for a style: shaders/<stem>.frag.qsb.
    function lockShaderStemFor(style) {
        switch (style) {
        case "sekaiIris": return "sekai_iris_lock"
        case "sekaiRing": return "sekai_ring_lock"
        case "star": return "sekai_star_lock"
        case "diagonalBlocks": return "sekai_blocks_lock"
        case "sekaiFlash": return "sekai_flash_lock"
        default: return "fade_lock"
        }
    }

    // ===== desktop widgets over a live wallpaper =====
    // A widget window moves to the Bottom layer and back for a moment, so it is
    // mapped again over a wallpaper surface that appeared after it.
    property bool restacking: false
    property bool restackingLow: false

    function restackWidgets() {
        root.restacking = true
        root.restackingLow = true
        restackLowOff.restart()
        restackOff.restart()
    }

    Timer {
        id: restackLowOff
        interval: 70
        onTriggered: root.restackingLow = false
    }

    Timer {
        id: restackOff
        interval: 150
        onTriggered: root.restacking = false
    }

    // ===== signals =====
    signal transitionStarted(string from, string to)

    property string themeSeen: ""

    onCurrentPathChanged: {
        const from = root.themeSeen
        root.themeSeen = root.currentPath
        if (root.currentPath !== "")
            root.transitionStarted(from, root.currentPath)
    }

    // ===== Ryogami's library: types, thumbnails, video stills =====
    readonly property string indexPath: (Quickshell.env("XDG_CACHE_HOME")
        || (Quickshell.env("HOME") + "/.cache")) + "/ryogami/wallpaper/index.json"

    // path -> { type, thumb, thumbSm }
    property var library: ({})

    FileView {
        id: indexFile
        path: root.indexPath
        watchChanges: true
        printErrors: false
        onFileChanged: indexFile.reload()
        onLoaded: root.readIndex(indexFile.text())
    }

    function readIndex(text) {
        let data = {}
        try {
            // Ryogami saves its own paths with the home folder as ~.
            const home = JSON.stringify(Quickshell.env("HOME") + "/").slice(0, -1)
            data = JSON.parse(text.replace(/"~\//g, () => home))
        } catch (e) {
            return
        }
        const next = {}
        for (const key in data) {
            const v = data[key]
            if (!v || !v.path)
                continue
            next[v.path] = { type: v.type || "", thumb: v.thumb || "", thumbSm: v.thumb_sm || "" }
        }
        root.library = next
    }

    function isVideo(path) {
        const rec = root.library[path]
        if (rec && rec.type !== "")
            return rec.type === "video"
        return /\.(mp4|webm|mkv|mov|avi)$/i.test(path || "")
    }

    // A picture for `path`: itself, or for a video Ryogami's still of it (Ryoku's
    // live poster for the one on screen).
    function imageFor(path) {
        if (!path)
            return ""
        if (!root.isVideo(path))
            return path
        const rec = root.library[path]
        if (rec && rec.thumb !== "")
            return rec.thumb
        return path === Ryoku.Session.wallpaper ? Ryoku.Session.livePoster : ""
    }

    readonly property string imagePath: root.imageFor(root.currentPath)

    function imagePathFor(name) {
        return root.imageFor(root.pathFor(name))
    }

    function lockImagePathFor(name) {
        return root.imageFor(root.lockPathFor(name))
    }

    // Ryogami plays a video wallpaper itself; nothing in Tansu plays one.
    function videoFor(name) {
        return false
    }

    // What a card in the picker should load: Ryogami's small thumbnail when it has
    // one, else the picture itself. A video with no thumbnail has nothing to show.
    function thumbUrl(path) {
        if (!path)
            return ""
        const rec = root.library[path]
        if (rec) {
            const t = rec.thumbSm !== "" ? rec.thumbSm : rec.thumb
            if (t !== "")
                return "file://" + t
        }
        return root.isVideo(path) ? "" : "file://" + path
    }

    // Ryogami makes and keeps the thumbnails; these read its index again.
    function scanThumbs() {
        indexFile.reload()
    }

    function clearThumbCache() {
        indexFile.reload()
    }

    // ===== applying =====
    function setWallpaper(path, screenName) {
        if (!path || path.length === 0)
            return
        root.applyWallpaper(path, (root.perMonitor && screenName) ? screenName : "")
    }

    // First-run fallback: only when Ryoku shows no wallpaper at all.
    function ensureDefault(path) {
        if (root.defaultPath !== "" || !path)
            return
        root.applyWallpaper(path, "")
    }

    // target "" = every monitor, else one monitor's name.
    function applyWallpaper(path, target) {
        if (!root.perMonitor)
            target = ""
        if (target === "") {
            root.lastSet = path
            Quickshell.execDetached(["ryogami", "wallpaper", "set", path])
            root.forgetScreenPicks()
            HookService.emit("wallpaper", [path, ""])
            return
        }
        if (root.screenPaths[target] === path)
            return
        const next = Object.assign({}, root.screenPaths)
        next[target] = path
        root.screenPaths = next
        screensSaver.saveAll()
        Quickshell.execDetached(["ryogami", "wallpaper", "set", "--screen", target, path])
        HookService.emit("wallpaper", [path, target])
    }

    function setLockWallpaper(path, screenName) {
        if (!path || path.length === 0)
            return
        root.applyLockWallpaper(path, (root.perMonitor && screenName) ? screenName : "")
    }

    // target "" = every monitor, else one monitor's name.
    function applyLockWallpaper(path, target) {
        if (!root.ready)
            return
        if (!root.perMonitor)
            target = ""
        root.seedLock()
        if (target === "") {
            if (path !== root.lockDefaultPath) {
                root.lockDefaultPath = path
                lockSaver.save(path)
            }
            root.forgetLockScreenPicks()
            HookService.emit("lockWallpaper", [path, ""])
            return
        }
        if (root.lockScreenPaths[target] === path)
            return
        const next = Object.assign({}, root.lockScreenPaths)
        next[target] = path
        root.lockScreenPaths = next
        lockScreensSaver.saveAll()
        HookService.emit("lockWallpaper", [path, target])
    }

    // ===== persistence (the per-monitor and lockscreen picks) =====
    readonly property string script: Directories.script("state/wallpaper-state.sh")

    Process {
        running: true
        command: ["sh", root.script, "loadscreens"]
        stdout: StdioCollector {
            onStreamFinished: {
                const next = {}
                for (const line of text.split("\n")) {
                    const i = line.indexOf("\t")
                    if (i <= 0)
                        continue
                    const path = line.slice(i + 1)
                    if (path.length > 0)
                        next[line.slice(0, i)] = path
                }
                root.screenPaths = next
                lockLoader.running = true
            }
        }
    }

    Process {
        id: lockLoader
        command: ["sh", root.script, "loadlock"]
        stdout: StdioCollector {
            onStreamFinished: {
                const path = text.trim()
                if (path.length > 0)
                    root.lockDefaultPath = path
                lockScreensLoader.running = true
            }
        }
    }

    Process {
        id: lockScreensLoader
        command: ["sh", root.script, "loadlockscreens"]
        stdout: StdioCollector {
            onStreamFinished: {
                const next = {}
                for (const line of text.split("\n")) {
                    const i = line.indexOf("\t")
                    if (i <= 0)
                        continue
                    const path = line.slice(i + 1)
                    if (path.length > 0)
                        next[line.slice(0, i)] = path
                }
                root.lockScreenPaths = next
                root.restoring = false
            }
        }
    }

    // Each writes the whole map as it is at that moment, so one pending flag is
    // enough.
    Process {
        id: screensSaver

        property bool pending: false

        function saveAll() {
            if (screensSaver.running) {
                screensSaver.pending = true
                return
            }
            screensSaver.pending = false
            const args = ["sh", root.script, "savescreens"]
            for (const name of Object.keys(root.screenPaths))
                args.push(name, root.screenPaths[name])
            screensSaver.exec(args)
        }

        onExited: {
            if (screensSaver.pending)
                screensSaver.saveAll()
        }
    }

    Process {
        id: lockSaver

        property string pending: ""

        function save(path) {
            if (lockSaver.running) {
                lockSaver.pending = path
                return
            }
            lockSaver.pending = ""
            lockSaver.exec(["sh", root.script, "savelock", path])
        }

        onExited: {
            if (lockSaver.pending !== "") {
                const path = lockSaver.pending
                lockSaver.pending = ""
                lockSaver.exec(["sh", root.script, "savelock", path])
            }
        }
    }

    Process {
        id: lockScreensSaver

        property bool pending: false

        function saveAll() {
            if (lockScreensSaver.running) {
                lockScreensSaver.pending = true
                return
            }
            lockScreensSaver.pending = false
            const args = ["sh", root.script, "savelockscreens"]
            for (const name of Object.keys(root.lockScreenPaths))
                args.push(name, root.lockScreenPaths[name])
            lockScreensSaver.exec(args)
        }

        onExited: {
            if (lockScreensSaver.pending)
                lockScreensSaver.saveAll()
        }
    }

    // ===== the folder =====
    // Ryogami's wallpaper library: <Pictures>/Wallpapers. The picker lists it and
    // Wallhaven downloads land in it, so they are in Ryogami's library too. The
    // folder itself is chosen in Ryogami.
    readonly property string defaultDirectory: (Quickshell.env("XDG_PICTURES_DIR")
        || (Quickshell.env("HOME") + "/Pictures")) + "/Wallpapers"
    readonly property string customDirectory: ""
    readonly property bool customFolder: false
    readonly property string directory: root.defaultDirectory

    readonly property string directoryUrl: "file://" + root.directory.split("/").map(encodeURIComponent).join("/")

    // The folder for people: ~ for the home folder.
    readonly property string directoryShort: {
        const home = Quickshell.env("HOME")
        const d = root.directory
        if (home !== "" && d === home)
            return "~"
        return (home !== "" && d.indexOf(home + "/") === 0) ? "~" + d.slice(home.length) : d
    }

    // The library folder is Ryogami's setting: these open Ryogami, where it is chosen.
    readonly property bool folderPicking: false

    function resetFolder() {
    }

    function pickFolder(reopen) {
        Quickshell.execDetached(["ryogami", "wallpaper", "ui"])
    }

    // A random wallpaper from Ryogami's library, never the one already on screen.
    //   random()        every monitor (each its own with the per-monitor mode on)
    //   random("DP-1")  that monitor only (per-monitor mode)
    function random(screenName) {
        if (root.perMonitor && screenName) {
            Quickshell.execDetached(["ryogami", "wallpaper", "random", "--screen", screenName])
            return
        }
        if (root.perMonitor) {
            for (const s of Quickshell.screens)
                Quickshell.execDetached(["ryogami", "wallpaper", "random", "--screen", s.name])
            return
        }
        Quickshell.execDetached(["ryogami", "wallpaper", "random"])
    }

    // Every N minutes (Settings -> Desktop -> Wallpaper -> Random wallpaper).
    Timer {
        interval: Math.max(1, SettingsService.get("wallpaper.randomMinutes")) * 60 * 1000
        running: SettingsService.get("wallpaper.randomMinutes") > 0 && !root.restoring
        repeat: true
        onTriggered: root.random("")
    }

    IpcHandler {
        target: "tansu-wallpaper"

        function random(): void {
            root.random("")
        }

        function set(path: string): void {
            root.setWallpaper(path)
        }

        function get(): string {
            return root.currentPath
        }

        function setmonitor(monitor: string, path: string): void {
            root.setWallpaper(path, monitor)
        }

        function getmonitor(monitor: string): string {
            return root.pathFor(monitor)
        }

        function randommonitor(monitor: string): void {
            root.random(monitor)
        }

        function monitors(): string {
            return Quickshell.screens.map(s => s.name + "\t" + root.pathFor(s.name)).join("\n")
        }

        function getfolder(): string {
            return root.directory
        }

        function setlock(path: string): void {
            root.setLockWallpaper(path)
        }

        function getlock(): string {
            return root.lockCurrentPath
        }

        function setlockmonitor(monitor: string, path: string): void {
            root.setLockWallpaper(path, monitor)
        }

        function getlockmonitor(monitor: string): string {
            return root.lockPathFor(monitor)
        }
    }
}
