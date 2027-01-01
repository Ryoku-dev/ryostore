pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../services/EqPresets.js" as Presets

// Every user choice, saved to ~/.config/sparkfrost/settings.json.
// Edits to the file on disk are picked up live, and changes made in the
// settings window are written back a quarter of a second after the last
// one: dragging a slider writes the file once, not dozens of times a
// second. Writes are atomic (a new file put in place), so a crash never
// leaves half a file.
Singleton {
    id: root

    readonly property string dir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/sparkfrost"
    readonly property string path: root.dir + "/settings.json"
    property alias o: adapter

    // The presets themselves are in services/EqPresets.js.
    readonly property list<real> eqFrequencies: [31, 63, 125, 250, 500, 1000, 2000, 4000, 8000, 16000]

    // What each setting is before you touch it, noted before the file is
    // read: reading a file leaves alone whatever the file does not name.
    property var defaults: ({})
    // What is going on now rather than a choice: never taken from a copy.
    readonly property var live: ["eqEnabled", "eqRestoreSink", "eqGamePreset", "eqBeforeGame", "gameByUs", "dndByStream", "healthTold", "waveMoved", "starMoved", "guide", "updateTold", "mpKeys"]
    // Of these, the ones that hold only for the moment they were written in.
    readonly property var passing: ["eqEnabled", "eqRestoreSink", "gameByUs", "dndByStream"]
    // Yours alone: left out of a file made to be given away.
    readonly property var personal: ["ghName", "ghPic", "meBanner", "newsOwn", "newsWords", "ntKinds", "profileName", "avatar", "banner", "avatarFrame", "bannerFrame", "recentPicDirs", "bio", "profileId", "profileRows", "shortcuts", "titleTag", "ribbon", "ribbonTag", "tags", "tagCurrent", "tagExtra", "city", "latitude", "longitude", "wallpaper", "wallMotionPath", "wallPicks", "panelArt", "alarmFile", "alarmSound", "ntSound", "weFolder", "hiddenDrives", "programArt", "gameGenres", "launcherPins", "dockPins", "dockPinned", "dockBefore", "launcherUses", "eqLayers", "volLock", "editionBefore", "themeBefore", "mpKeys", "skyBirthday", "launcherWays", "wgClockAt", "wgGitAt", "wgNewsAt", "wgMeAt", "aiOwn", "aiHidden", "aiLast", "aiAuto"]

    function snapshot() {
        const out = {};
        for (const k in adapter)
            if (typeof adapter[k] !== "function" && k !== "objectName")
                out[k] = adapter[k];
        return JSON.parse(JSON.stringify(out));
    }
    // One value, only if it is of the kind the setting holds.
    function fits(key, value) {
        const was = root.defaults[key];
        if (value === null || value === undefined || typeof value !== typeof was || Array.isArray(value) !== Array.isArray(was))
            return false;
        if (typeof value === "number")
            return isFinite(value);
        if (Array.isArray(value) && was.length > 0 && typeof was[0] === "number")
            return value.length === was.length && value.every(v => typeof v === "number" && isFinite(v));
        return true;
    }
    // Put on the choices in `from`. What it does not name goes back to the
    // default with `whole`, and stays yours without it.
    function put(from, whole) {
        let changed = 0;
        for (const k of Object.keys(root.defaults)) {
            if (root.live.includes(k))
                continue;
            // The highest volume under a PIN changes only with the PIN.
            if (adapter.volLock !== "" && (k === "volCap" || k === "volLock"))
                continue;
            const has = Object.prototype.hasOwnProperty.call(from, k) && root.fits(k, from[k]);
            if (!has && !whole)
                continue;
            const next = has ? from[k] : root.defaults[k];
            if (JSON.stringify(adapter[k]) === JSON.stringify(next))
                continue;
            adapter[k] = JSON.parse(JSON.stringify(next));
            changed++;
        }
        root.migrate();
        root.writeNow();
        return changed;
    }
    function reset() {
        root.put({}, true);
    }

    Component.onCompleted: {
        root.defaults = root.snapshot();
        Quickshell.execDetached(["mkdir", "-p", root.dir]);
    }

    // Choices saved by older versions, in today's terms: the competitive,
    // battle royale, tactical and hero shooter presets became "shooter",
    // and a named preset plays its curve as it is today (the values can
    // change from one version to the next); only "custom" keeps yours.
    function migrate() {
        // Lists of things, whatever the file held.
        for (const k of ["tags", "frames", "themes", "shortcuts"]) {
            const good = Array.from(adapter[k] ?? []).filter(t => t && typeof t === "object");
            if (good.length !== adapter[k]?.length)
                adapter[k] = good;
        }
        // Ten numbers, whatever the file held.
        for (const k of ["eqGains", "eqCustom"]) {
            const g = adapter[k];
            if (!g || g.length !== root.eqFrequencies.length)
                adapter[k] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
        }
        const old = ["competitive", "battleRoyale", "tactical", "hero"];
        if (old.includes(adapter.eqPreset))
            adapter.eqPreset = "shooter";
        // Once: the bar's first two reactions gave way to the themed wave
        // (0.8.0). Both can be picked again and then stay.
        if (!adapter.starMoved) {
            adapter.starMoved = true;
            if (adapter.starLook === "gold")
                adapter.starLook = "auto";
            else if (adapter.starLook === "ice" && adapter.colorMode !== "theme")
                adapter.starLook = "accent";
        }
        if (!adapter.waveMoved) {
            adapter.waveMoved = true;
            if (adapter.reaction === "stardust" || adapter.reaction === "wave")
                adapter.reaction = "scene";
        }
        // The tag the Ryoku edition used to add (before 0.47.0), if it was
        // never changed, gives way to the edition's own.
        const auto = (adapter.tags ?? []).find(t => t.id === "ryoku");
        if (auto && !("scene" in auto) && auto.tone === "sun" && auto.shape === "cut" && auto.outline === 70 && auto.glow === 30 && auto.caps && (auto.text ?? "") === "" && (auto.ink ?? "") === "" && (auto.size ?? 100) === 100) {
            adapter.tags = adapter.tags.filter(t => t !== auto && t.id !== "ryoku");
            if (adapter.tagCurrent === "ryoku")
                adapter.tagCurrent = "";
        }
        const p = Presets.byKey(adapter.eqPreset);
        if (p && p.gains) {
            const g = Array.from(adapter.eqGains);
            if (g.length !== p.gains.length || p.gains.some((v, i) => Math.abs(v - (Number(g[i]) || 0)) > 1e-9))
                adapter.eqGains = p.gains.slice();
        }
        const kinds = adapter.gameGenres ?? {};
        if (Object.keys(kinds).some(k => old.includes(kinds[k]))) {
            const next = {};
            for (const k of Object.keys(kinds))
                next[k] = old.includes(kinds[k]) ? "shooter" : kinds[k];
            adapter.gameGenres = next;
        }
    }

    Timer {
        id: firstWrite
        interval: 400
        onTriggered: {
            // A new file has nothing to move from.
            adapter.waveMoved = true;
            adapter.starMoved = true;
            // Someone new: the guide comes up once.
            adapter.guide = "wait";
            root.whole = true;
            root.writeNow();
        }
    }

    // Our own write comes back as a change of the file. It is not read
    // again: that would hand every setting to the whole shell once more.
    // Written by a view of its own (`out`): one with the adapter reads back
    // what it wrote once it is on the disk, and a choice made in those few
    // milliseconds went back to what it was.
    property real lastWrite: 0
    property string lastText: ""
    property bool lost: false
    function writeNow() {
        saveLater.stop();
        // Left behind: the file belongs to the shell that took over.
        if (ShellState.retired || root.mending || root.unread || !root.whole)
            return;
        root.lastWrite = Date.now();
        const all = root.snapshot(), sorted = {};
        for (const k of Object.keys(all).sort())
            sorted[k] = all[k];
        root.lastText = JSON.stringify(sorted, null, 4) + "\n";
        out.setText(root.lastText);
    }
    // Before the shell restarts on purpose, so the last change is kept.
    function flush() {
        if (saveLater.running)
            root.writeNow();
    }
    Timer {
        id: saveLater
        interval: 250
        onTriggered: root.writeNow()
    }
    Component.onDestruction: {
        try {
            root.flush();
        } catch (e) {}
    }

    // An editor empties the file before it writes; read it once it is whole.
    Timer {
        id: settle
        interval: 150
        onTriggered: {
            if (ShellState.retired)
                return;
            file.reload();
            root.watchAnew();
        }
    }
    Connections {
        target: ShellState
        function onRetiredChanged() {
            if (!ShellState.retired)
                settle.restart();
        }
    }
    // Our own write put another file in the place of the watched one.
    function watchAnew() {
        file.watchChanges = false;
        file.watchChanges = true;
    }
    // Somebody else's change. `file` passes over a file that is again as it
    // last read it (a copy put back by hand), so each value is looked at.
    // From a copy (`old`), what was going on then is left out.
    function adopt(text, old) {
        let from = null;
        try {
            from = JSON.parse(text);
        } catch (e) {}
        if (!from || typeof from !== "object" || Array.isArray(from))
            return false;
        // What does not fit has been taken by the view already.
        for (const k of Object.keys(root.defaults))
            if (typeof root.defaults[k] === "object" && Object.prototype.hasOwnProperty.call(from, k) && !root.fits(k, from[k]))
                adapter[k] = JSON.parse(JSON.stringify(root.defaults[k]));
        for (const k of Object.keys(root.defaults))
            if (!(old && root.passing.includes(k)) && Object.prototype.hasOwnProperty.call(from, k) && root.fits(k, from[k]) && JSON.stringify(adapter[k]) !== JSON.stringify(from[k]))
                adapter[k] = from[k];
        return true;
    }
    // The file cannot be read at the start (a comma too many, cut short when
    // the power went): writing now would put the first values in its place.
    // It is kept beside as settings.broken.json, the newest copy that can be
    // read comes back, and nothing is written until then.
    property bool whole: false
    property bool mending: false
    // It is there and would not open (no right to read it, a disk that
    // fails): it is tried again, and not written over meanwhile.
    property bool unread: false
    Timer {
        interval: 5000
        repeat: true
        running: root.unread && !ShellState.retired
        onTriggered: file.reload()
    }
    Process {
        id: mend
        command: ["sh", "-c", '[ -s "$1" ] && cp -p "$1" "$2/settings.broken.json" && echo kept; printf "\\036"; ls -1 "$2/backups" 2>/dev/null | grep -E "^[0-9]{8}-[0-9]{6}-(mine|day|before)\\.json$" | sort -r | head -n 8 | while read -r n; do cat "$2/backups/$n"; printf "\\036"; done', "sh", root.path, root.dir]
        stdout: StdioCollector {
            id: copies
            onStreamFinished: {
                // The file itself was put right meanwhile.
                if (root.whole) {
                    root.mending = false;
                    saveLater.restart();
                    return;
                }
                const parts = copies.text.split("\u001e");
                mended.kept = parts[0].trim() === "kept";
                const back = parts.slice(1).some(t => root.adopt(t, true));
                root.whole = true;
                root.mending = false;
                root.migrate();
                saveLater.restart();
                mended.body = back ? "cfgBack" : "cfgFirst";
                mended.start();
            }
        }
    }
    // Once the desktop is there to show it.
    Timer {
        id: mended
        property string body: ""
        property bool kept: false
        interval: 6000
        onTriggered: Quickshell.execDetached(["notify-send", "-a", "SparkFrost", "-i", "dialog-warning", I18n.t("cfgBroken"), I18n.t(mended.body) + (mended.kept ? " " + I18n.t("cfgKept") : "")])
    }
    FileView {
        id: out
        path: root.path
        preload: false
        printErrors: false
        onSaved: root.lost = false
        onSaveFailed: {
            again.restart();
            if (!root.lost)
                Quickshell.execDetached(["notify-send", "-a", "SparkFrost", "-i", "dialog-warning", I18n.t("cfgNoSave"), I18n.t("cfgNoSaveWhy")]);
            root.lost = true;
        }
    }
    // A full disk, a file that may not be written: again, a little later.
    Timer {
        id: again
        interval: 60000
        onTriggered: root.writeNow()
    }
    // A change right after our own write may be ours or not: looked at once
    // that write is over.
    Timer {
        id: peekLater
        interval: 600
        onTriggered: peek.reload()
    }
    FileView {
        id: peek
        path: root.path
        preload: false
        printErrors: false
        onLoaded: if (!ShellState.retired && !root.lost && Date.now() - root.lastWrite > 400 && !saveLater.running && peek.text() !== root.lastText)
            settle.restart()
    }
    FileView {
        id: file
        path: root.path
        watchChanges: true
        printErrors: false
        onFileChanged: {
            if (Date.now() - root.lastWrite > 400)
                settle.restart();
            else {
                Qt.callLater(root.watchAnew);
                peekLater.restart();
            }
        }
        onAdapterUpdated: saveLater.restart()
        onLoaded: {
            root.unread = false;
            firstWrite.stop();
            if (root.adopt(file.text())) {
                root.whole = true;
                root.mending = false;
                root.migrate();
            } else if (!root.whole && !root.mending) {
                root.mending = true;
                mend.running = true;
            }
        }
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                firstWrite.restart();
            root.unread = error !== FileViewError.FileNotFound;
        }

        JsonAdapter {
            id: adapter

            property string language: "auto"
            // The first-run guide: "wait" to come up, "done" once seen.
            property string guide: ""
            property string font: ""

            // Appearance
            property real transparency: 45
            property int blur: 20
            property bool hyprBlur: true
            property real frost: 20
            property string accent: "ice"
            // Where the colours come from: "theme", "mine" or "wallpaper"
            // (Theme.qml), and the ones picked for each edition.
            // "dark" | "light" | "auto": as Ryoku (or the system) is now.
            // "dark" | "light" | "custom" (the four below) | "auto" (as light
            // as the wallpaper, in its hue)
            property string lightMode: "dark"
            property bool lookDay: false
            // -100 … 100, 0 as it was drawn
            property int lookBright: 0
            property int lookWarm: 0
            property int lookContrast: 0
            property string colorMode: "theme"
            // { wallpaper: { main, metal, plate } } (WallAccent.qml)
            property var wallPicks: ({})
            property string myIce: "#9be7eb"
            property string myIceMetal: "#d7c396"
            property string myIcePlate: "#182028"
            property string myRyoku: "#e2342a"
            property string myRyokuMetal: "#bdb09d"
            property string myRyokuPlate: "#12110f"
            // The colour for accent "custom", as #rrggbb.
            property string accentCustom: "#9be7eb"
            property string wallpaper: ""
            // A moving wallpaper SparkFrost draws itself (GIF or animated
            // WebP; a still picture works too), behind every window. Off:
            // your wallpaper tool keeps the desktop.
            property bool wallMotion: false
            property string wallMotionPath: ""
            property string wallMotionFit: "cover"   // "cover" | "contain"
            // A picture or GIF behind the panels' glass, and how much of it
            // shows through (0..100).
            property string panelArt: ""
            property real panelArtOpacity: 30

            // Bar: "line" (resonance line), "band" (Terminal band) or
            // "shards" (crystal shards).
            // The look as a whole (Editions.qml), and what it replaced.
            property string edition: "sparkfrost"
            property var editionBefore: ({})
            property string barStyle: "line"
            property bool showSeconds: false
            // Each new minute, a brief light behind the time.
            property bool clockFlourish: true
            property bool clock24: true
            property bool statCpu: true
            property bool statTemp: true
            property bool statRam: true
            property bool statGpu: true
            property bool statNet: true
            property bool statBattery: true
            property string tempSensor: "cpu"
            // The drives in the bar (SSD, NVMe, HDD), each with how full it
            // is; named by kind ("kind") or by their own name ("name").
            // hiddenDrives: the ones left out, by device name ("sdb").
            property bool statDrives: true
            property string driveLabel: "kind"
            property list<string> hiddenDrives: []
            // How much of the wallpaper's palette the whole shell takes when
            // the accent comes from the wallpaper (0..100).
            property real paletteFollow: 70
            // The tray: programs that keep running in the background
            // (Vesktop, Steam, …), listed in a small panel off the bar.
            property bool trayButton: true
            // The AI button (services/Ai.qml), programs added by hand
            // ({app} or {name, cmd}), ones taken out of the list, and what may
            // go on unasked: "ask" nothing, "look" what only reads, "most" all
            // but the risky (AiAsk.js).
            property bool barAi: true
            property bool barAiPct: true
            property var aiOwn: []
            property list<string> aiHidden: []
            property string aiLast: ""
            property string aiAuto: "ask"
            property bool trayPassive: true

            // The Terminal star at the left of the bar (Settings → Bar →
            // Star). Its look: "auto" (with the colours), "gold", "ice", "silver",
            // "accent" (the theme's colour) or "aurora" (drifting hues).
            property string starLook: "auto"
            property int starSize: 40
            property bool starDisc: true
            // "both", "dots" (the ring of fine dots), "line" or "none".
            property string starRings: "both"
            property bool starTails: true
            // Sparks circling the star, 0..8 (0 also stops the light
            // running round the dots).
            property int starMotes: 4
            property real starGlow: 70
            // How fast everything turns, in % of the usual pace; the
            // workspaces follow it too.
            property real starSpeed: 100
            property bool starGlint: true
            property bool starMusic: true
            // The workspaces next to it. wsLook: "auto" (as the bar style
            // has it), "stars" or "tabs".
            property string wsLook: "auto"
            // Shown even when empty: 1 to this one.
            property int wsMin: 6
            // "arabic", "roman", "kanji" or "none".
            property string wsNumerals: "arabic"
            property string skyMode: "auto"
            // The weather in the engraved bar's sky, and the sky alive in game mode.
            property bool skyWeather: true
            property bool gameSky: true
            // Whether Ryoku's game mode was turned on by SparkFrost.
            property bool gameByUs: false
            // "auto" by the calendar, spring, summer, autumn, winter or off.
            property string skySeason: "auto"
            // The moon in its true phase ("auto") or always a "crescent";
            // mist round sunrise; special days, and your own as "MM-DD".
            property string skyMoon: "auto"
            property bool skyMist: true
            property bool skyDays: true
            property string skyBirthday: ""
            // A dot under each workspace for every window on it.
            property bool wsWindows: true
            // The program's icon in place of the star.
            property bool wsApps: false
            // A comet's tail along the thread when you switch.
            property bool wsTrail: true
            // A light travelling along the thread now and then.
            property bool wsFlow: true
            property bool wsTwinkle: true
            // The thread glows on the beat.
            property bool wsMusic: true

            // Sound reaction and equalizer
            property string reaction: "scene"
            // The equalizer picture's edges: "auto", "frame", "wave", "none".
            property string artEdge: "auto"
            // The theme of the sound's wave, on the bar and in the panels:
            // ice, aurora, ember or astral.
            property string waveTheme: "ice"
            // The bar's night sky and the threads of light, percent.
            property real barSky: 100
            property real barEnds: 100
            property bool barIce: true
            property bool barIceSheet: true
            property bool barIcicles: true
            property bool barCrystals: true
            property bool barJoin: true
            property bool waveMoved: false
            // "gold" used to follow the colours; that is "auto" now.
            property bool starMoved: false
            property real ambience: 60
            property bool lightSweep: true
            property bool wsNumbers: true
            property real sensitivity: 100
            property real smoothing: 60
            // How large the whole shell is, in percent; brighter small text and
            // stronger lines; panels nothing shows through.
            property int uiScale: 100
            property bool highContrast: false
            property bool solidPanels: false
            // The volume and brightness plate: "auto" is on, except inside
            // Ryoku, which may have its own.
            property string osd: "auto"                 // "auto" | "on" | "off"
            property string osdPlace: "bottom"          // "bottom" | "top"
            // Streaming mode (common/Privacy.qml), by hand and by itself while
            // the screen is shared; dndByStream: it turned Do Not Disturb on.
            property bool streaming: false
            property bool streamAuto: false
            property bool dndByStream: false
            // On its own, SparkFrost locks with lock.qml.
            property bool lockOwn: false
            // After unlocking, the lock screen breaks open or is cut down, and
            // your name stands on the desktop for a moment.
            property bool lockBreak: true
            property bool lockName: true
            // What plays by its program's name only: no title, artist, site or
            // cover, anywhere the shell shows it (services/Media.qml).
            property bool mediaHideTitles: false
            property bool eqEnabled: false
            property string eqPreset: "flat"
            // A recognized game plays its kind's preset; when it closes the
            // preset you had comes back (unless you picked another meanwhile).
            property bool eqGameAuto: true
            // A live level meter for each program in the mixer and the
            // control center. Each meter is a capture stream; Quickshell
            // 0.3.2 has crashed when many of them come and go, so they are
            // off unless turned on.
            property bool peakMeters: false
            // Find the page of a browser's song in its history (WebArt.qml).
            property bool webCovers: false
            // The words of the song (services/Lyrics.qml), for browser titles
            // too, moved in time (ms), and a line of them on the screen:
            // "off", "desktop" (behind the windows) or "top".
            property bool lyrics: true
            property bool lyricsWeb: false
            // Read what is written on a video lrclib does not know.
            property bool lyricsRead: true
            property int lyricsShift: 0
            property string lyricsLine: "off"
            property int lyricsSize: 30
            property string eqGamePreset: ""     // the one a game put on
            property string eqBeforeGame: ""     // yours, to come back to
            // "var", not list<real>: Quickshell before 0.3 writes a list of
            // numbers as null, and the curve would be gone at the next start.
            property var eqGains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
            // Your own curve, the "custom" preset.
            property var eqCustom: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
            // The kind of game you set for a game, by Steam id or name:
            // { "3513350": "rpg" }. Unset games use what GameList.js knows.
            property var gameGenres: ({})
            property string eqRestoreSink: ""
            // Your own picture or GIF for a program that sends none (a game,
            // a call), by program: { "discord": "/path/to/picture.gif" }.
            property var programArt: ({})
            // The layer for each device the equalizer plays into, added to any
            // preset, by device (sink) name: "off", "headphones", "nova7" or
            // "speakers". A device without one gets what its name suggests.
            // See docs/egalizator-jocuri.md.
            property var eqLayers: ({})
            // Nova 7: half of the AutoEq correction under every preset.
            property bool eqNovaFix: false
            // Speakers on a desk: -2 dB at 125 and 250 Hz.
            property bool eqDeskDip: false
            // More bass as the volume goes down from the level where it
            // sounds right (eqLoudRef, the volume in dB, 0 = 100%).
            property bool eqLoudness: false
            property real eqLoudRef: -12

            // Hearing (WHO-ITU H.870): a weekly sound dose estimated from what
            // plays and how loud the device is at full scale.
            property bool hearOn: true
            property string hearMode: "adult"        // "adult" | "sensitive"
            property real hearMaxSpl: 100           // dB(A) of a full-scale signal at 100%
            // The highest volume allowed (1 = none) and, when locked, the hash
            // of the PIN that unlocks it.
            property real volCap: 1
            property string volLock: ""

            // Game mode: on by itself while a game's window is open, and
            // what it turns off besides the shell's own motion.
            property bool gameAuto: true
            property bool gameHyprFx: true
            property bool gameDnd: true
            property bool gameHideBar: false
            property string gameStats: "slow"        // "slow" | "off"

            // Motion
            property real animSpeed: 100
            property bool openingStar: true
            property bool motion: true
            // Frames per second of the ambient layer (stardust, twinkle).
            property int ambientFps: 30
            // Panel plates (Settings → Animations): the effects that play
            // when a panel opens, how fast, and the beam that passes now
            // and then.
            // The living scene behind panels (Scene.qml), 0 to 150 %.
            property bool scenes: true
            // The bar's figures in small ring gauges.
            property bool statDials: true
            // Size of the figures and of the icons at the bar's right end, %.
            property int statSize: 100
            property int statusSize: 100
            // The engraved bar's sky takes all the free room; off, it is as wide
            // on both sides of the clock.
            property bool skyFill: true
            // A mountain and a red gate in it.
            property bool skyScene: true
            // Between the bar's groups: "auto" (the sound while something plays,
            // else the landscape), "land", "sound" or "both".
            property string barScene: "auto"
            // The stars that move to the sound, kept while another is shown.
            property string starMode: "constellation"
            // The waves: a colour of their own ("" is the theme's), their
            // height in percent, and ice that grows with the cold outside.
            property string waveColor: ""
            property int waveSize: 100
            property bool iceCold: true
            // The branch in the "theme"'s colours or the "wallpaper"'s.
            property string skyBranch: "wallpaper"
            // The size of its clouds, branch, leaves, birds, %.
            property int skySize: 130
            // The focused window's title, after the workspaces.
            property bool barTitle: false
            property real sceneStars: 100
            property real sceneOrbits: 100
            property real sceneHaze: 100
            property bool plateFlare: true
            property bool plateGrow: true
            property bool plateRunners: true
            property real plateOpenSpeed: 100
            property real sweepEvery: 21
            property real sweepStrength: 100
            property string sweepColor: ""
            property real plateRim: 100
            // The ambient layer stands still after a minute with no input,
            // and while every screen shows a window full screen.
            property bool idleRest: true
            // 30 frames a second while the computer is busy.
            property bool easeOff: true
            // The last stability finding told as a notification (Health),
            // so a Qt mismatch is told once and not at every start.
            property string healthTold: ""
            // New versions (services/Updates.qml): "auto" | "tell" | "off".
            property string updates: "tell"
            property string updateTold: ""

            // Identity, shown in the Terminal menu. Empty means a default:
            // the account name, ~/.face, a generated banner.
            property string profileName: ""
            property string avatar: ""
            property string banner: ""
            // How each picture sits in its frame: the point of the picture
            // (0..1) at the middle, and how much it is enlarged.
            property var avatarFrame: ({
                    x: 0.5,
                    y: 0.5,
                    zoom: 1
                })
            property var bannerFrame: ({
                    x: 0.5,
                    y: 0.5,
                    zoom: 1
                })
            // Folders pictures were last chosen from, newest first (5).
            property list<string> recentPicDirs: []
            property string titleTag: ""
            property string tagTone: "ice"
            // The tag workshop: your tags (Tags.qml) and the one in use;
            // "" is the edition's own, "plain" the bare capsule in tagTone.
            property var tags: []
            property string tagCurrent: ""
            // The profile's frames (Frames.qml); "" is the classic one.
            property var frames: []
            property string frameCurrent: ""
            property real avatarSize: 92
            // What drifts over the banner, how much, and its shaded edges.
            property string bannerFx: "none"
            // Where Wallpaper Engine's wallpapers are; "" finds them by itself.
            property string weFolder: ""
            // The launcher (launcher/): where it opens, how big, how its
            // icons sit, the pane at the right, games, how dark the screen
            // behind it goes, and the web search ("none" for no web).
            // "full": the season and the weather of the bar in it, ink (or
            // ice) running down from the bar to open it. "simple": a quiet
            // plate that fades in.
            property string launcherStyle: "full"       // "full" | "simple"
            property string launcherOpening: "flow"     // "flow" (another each time) | "run" | "curtain" | "sides" | "strokes" | "drops" | "fade"
            property real launcherOpenSpeed: 100
            property bool launcherSky: true
            property real launcherFall: 70
            property string launcherHome: "tiles"       // "tiles" | "rows"
            property bool launcherShelf: true
            // How each program is opened (Ways.js), by its id.
            property var launcherWays: ({})
            property string launcherPlace: "middle"     // "middle" | "top"
            property string launcherSize: "normal"      // "compact" | "normal" | "large"
            property string launcherIcons: "medal"      // "medal" | "box" | "plain"
            property bool launcherLead: true
            property bool launcherGames: true
            // Hikari, Ryoku's game launcher, starts the games it knows.
            property bool hikari: true
            property real launcherDim: 35
            property string launcherWeb: "duckduckgo"
            // The dock (dock/). Inside Ryoku all but the first and the last
            // two are Ryoku's own dock settings (services/Docked.qml).
            property bool dock: false
            property string dockEdge: "bottom"          // "bottom" | "left" | "right"
            property real dockSize: 44
            property bool dockHide: false
            property bool dockEmpty: false              // stays where nothing is open
            property bool dockMagnify: true
            property var dockPins: []
            property bool dockPinned: false
            property var dockBefore: ({})
            // Favourites, and what was opened how often (only here, only if
            // it may learn).
            property var launcherPins: []
            property bool launcherLearn: true
            // Open windows by their program's name, never by their title.
            property bool launcherHideTitles: false
            // On the wallpaper page the chosen one moves, when it can.
            property bool wallsMove: true
            property var launcherUses: ({})
            // The launcher's page of copied things (services/Copied.qml).
            property bool clipKeep: false
            // How long each game was played (services/Played.qml).
            property bool gameLog: true
            // Looks saved by name, and the one before the last put on
            // (common/Themes.qml).
            property var themes: []
            // Themes leave the colours (wallpaper, your own) as they are.
            property bool themeKeep: false
            property var themeBefore: ({})
            property real bannerFxAmount: 60
            property real bannerShade: 0
            // Tags shown beside the one in use, by id; and the saved tag the
            // ribbon under the portrait is drawn as ("" the edition's own).
            property list<string> tagExtra: []
            property string ribbonTag: ""
            // Your workshop tag in the control centre and on the lock screen.
            property bool tagCentre: false
            property bool tagLock: false
            // Ryoku's card in place of the portrait, inside Ryoku.
            property bool ryokuCard: false
            property string ribbon: ""
            property string bio: ""
            property string profileId: ""
            property var profileRows: [
                {
                    "label": "",
                    "value": "{uptime}"
                },
                {
                    "label": "",
                    "value": "{kernel}"
                }
            ]
            // Shortcuts in the Terminal grid: an icon, a label and either a
            // SparkFrost action ("settings", "cc", "media", "calendar",
            // "network", "lock", "power") or a shell command.
            property var shortcuts: [
                {
                    "icon": "terminal",
                    "label": "Terminal",
                    "run": "terminal"
                },
                {
                    "icon": "folder",
                    "label": "",
                    "run": "xdg-open ~"
                },
                {
                    "icon": "music",
                    "label": "",
                    "run": "media"
                },
                {
                    "icon": "cloudSun",
                    "label": "",
                    "run": "calendar"
                },
                {
                    "icon": "gear",
                    "label": "",
                    "run": "settings"
                },
                {
                    "icon": "lock",
                    "label": "",
                    "run": "lock"
                }
            ]

            // On the desktop, under the windows (desktop/Widgets.qml): off at
            // first. Where each stands: "output across down", in shares of the
            // room left; "" is its first place.
            property bool wgClock: false
            property bool wgGit: false
            property bool wgNews: false
            property bool wgMe: false
            property string wgClockShape: "day"         // "day" | "dial" | "plate"
            property int wgSize: 100                    // per cent, 70..160
            property string wgClockAt: ""
            property string wgGitAt: ""
            property string wgNewsAt: ""
            property string wgMeAt: ""
            // The banner with the drawer: "" is the profile's, and how high
            // up in it to look; what comes out first.
            property string meBanner: ""
            property int meBannerY: 50
            property string meFrame: "auto"
            property string meFirst: "notes"            // notes news git sites last
            property string meLast: "notes"
            // GitHub: the name to show without the gh program; public only.
            property string ghName: ""
            property string ghPic: ""                   // "" is GitHub's own
            property string ghFrame: "auto"             // see Frames.forCard
            // News: which of NewsFeeds are read, and addresses of your own.
            property list<string> newsFrom: ["ryoku", "arch"]
            property list<string> newsOwn: []
            property list<string> newsWords: []         // what makes one special
            property bool newsPics: true
            // To be told of them (services/Alerts.qml): which ("review": 0 no,
            // 1 a card, 2 with a sound), and when.
            property bool ntOn: false
            property var ntKinds: ({})
            property string ntWhen: "always"            // "always" | "hours"
            property int ntFrom: 9                      // o'clock
            property int ntTo: 22
            property string ntDays: "0123456"           // Sunday is 0
            property int ntEvery: 15                    // minutes between two looks
            property string ntSound: "soft"             // see Sounds
            property int ntVolume: 50
            // The player over everything, games too (desktop/PlayerOver.qml).
            property bool mpOn: false
            property bool mpSong: false                 // comes at a new song
            property string mpSide: "right"             // "right" | "left"
            property int mpStay: 6                      // seconds, 0 stays
            property list<string> mpButtons: ["shuffle", "loop", "volume", "players"]
            property var mpKeys: ({})                   // action → keys, inside Ryoku

            // Weather
            // Empty: the city of this computer's time zone (Weather.guess).
            property string city: ""
            property real latitude: 45
            property real longitude: 0
            property string units: "c"

            // System
            property bool dnd: false
            property bool notifServer: true
            property string popSide: "right"            // "right" | "left" | "center"
            property int popStay: 5                     // seconds
            property bool popEffect: true
            // Every open window (SUPER + Tab)
            property bool winEffect: true               // comes and goes as ink or ice
            property bool winShots: true                // the windows' own pictures
            property bool winLive: true                 // the picked one moves
            property real winDim: 78                    // 40..95, how dark behind them
            // The power menu
            property bool powerEffect: true
            property bool powerAsk: true
            property real powerDim: 72
            property list<string> powerSkip: []
            property string alarmSound: "auto"          // see Sounds
            property string alarmFile: ""
            property int alarmVolume: 70
            property bool alarmRise: false              // from nothing to full in half a minute
            property int alarmSnooze: 5                 // minutes
            property int alarmLength: 2                 // minutes
        }
    }
}
