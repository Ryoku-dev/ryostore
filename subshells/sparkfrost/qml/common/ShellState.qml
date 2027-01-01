pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// Which panel is open, on which screen, and under which bar item.
Singleton {
    id: root

    // "" | "cc" | "media" | "network" | "thermals" | "storage" | "gpu" | "calendar"
    property string openPanel: ""
    // Counts the asks to play a whole day in the engraved bar (SkyClock.qml).
    property int skyShow: 0
    // And the asks to play the end of the lock screen (desktop/Welcome.qml).
    property int welcomeShow: 0
    // And the asks to play its four seasons.
    property int yearShow: 0
    // A weather code to show in that sky for a while (Settings → Bar), or -1.
    property int skyTry: -1
    function trySky(code) {
        root.skyTry = code;
        skyTryEnd.restart();
    }
    Timer {
        id: skyTryEnd
        interval: 15000
        onTriggered: root.skyTry = -1
    }
    // A special day to show in it for a while (Daylight.FEASTS), or "".
    property string skyDay: ""
    function tryDay(day) {
        root.skyDay = day;
        skyDayEnd.restart();
    }
    Timer {
        id: skyDayEnd
        interval: 20000
        onTriggered: root.skyDay = ""
    }
    property var panelScreen: null
    property real anchorX: 0
    // Where the open panel stands across its screen, unscaled: from, to, of.
    property var panelSpan: null
    // The screen the page of all windows is open on; the dock there steps aside.
    property string windowsOn: ""
    property bool settingsOpen: false
    // The first-run guide (guide/).
    property bool guideOpen: false
    // Settings step aside while the system's file picker is open: they sit
    // on a layer above every window and hold the keyboard, so the picker
    // would open underneath them, out of reach.
    property bool settingsAside: false
    property var settingsScreen: null
    property string settingsTab: "appearance"
    // Pages that are now part of another.
    readonly property var settingsMoved: ({
            language: "region",
            weather: "region"
        })
    // The section each page was left on (SettingsPage.qml).
    property var settingsPart: ({})
    // Sections shown whole (SettingsSection.qml).
    property var settingsMore: ({})
    // A section to go to on that page ("secTags"), once.
    property string settingsAt: ""
    // Bumped by the panel host at every opening and every switch between
    // panels; the panels' contents replay their entrance on it.
    property int panelEpoch: 0
    // A panel's contents outlive its closing (the next opening is instant),
    // so whatever runs on its own inside one (meters, scans, the wave's
    // clock) checks this.
    readonly property bool panelOpen: root.openPanel !== ""
    // The sound panel's page: "play" (now playing), "mix" (mixer) or "eq".
    property string soundTab: "play"
    // Game mode, as the shell's own work sees it (services/GameMode.qml
    // sets it): no endless motion (Theme.live is false), no sound analysis
    // for the bar, pictures stand still and the readings slow down. What a
    // panel you open needs still runs while it is open.
    // The page of all open windows, asked for from inside the shell.
    signal windowsAsked(string output)
    // The power menu; Ryoku opens the one you chose there.
    signal powerAsked(string output)
    // The launcher, on its own; Ryoku opens its own way.
    signal launcherAsked(string output)
    property bool quiet: false
    // How many notifications there were when the control center last closed:
    // the ones above that count are new.
    property int notifSeen: 0

    // The bar windows of every screen.
    property var barWindows: []
    // SparkFrost normally runs as a Ryoku bar style, inside the Ryoku shell,
    // which owns notifications, the compositor settings and the audio feed.
    // shell.qml turns this on when SparkFrost runs on its own (qs -p). It
    // starts off so nothing that Ryoku owns is touched, not even for the
    // first frame.
    property bool standalone: false

    // The output in focus and the command that names the wallpaper, both
    // kept up to date by Compositor (services), which knows the compositor.
    property string focusedOutput: ""
    property string wallpaperProbe: ""
    // A window full screen on every screen: no bar can be seen.
    property bool covered: false
    // The outputs whose bar is under a full screen window: nothing moves there
    // (unless a panel is open over it).
    property var coveredOutputs: []
    // Something plays (Media keeps it up to date).
    property bool playing: false
    // The player over everything is out (services/MiniPlayer.qml).
    property bool playerOpen: false
    // The computer is busy, or on its battery (services/Load.qml).
    property bool easing: false

    // The screen is being shared (services/ShareWatch.qml).
    property bool sharing: false

    // Started by run.sh after repeated falls (or with --safe): no endless
    // effects and no living scenes, so whatever broke has less to break.
    readonly property bool safe: Quickshell.env("SPARKFROST_SAFE") === "1"

    // A screen unplugged with a panel or the settings open on it: the panel
    // closes, the settings move to a screen that is still there.
    Connections {
        target: Quickshell
        function onScreensChanged() {
            const here = Array.from(Quickshell.screens);
            if (root.openPanel !== "" && !here.includes(root.panelScreen))
                root.openPanel = "";
            if (root.settingsOpen && !here.includes(root.settingsScreen)) {
                if (here.length > 0)
                    root.settingsScreen = root.focusedScreen();
                else
                    root.settingsOpen = false;
            }
        }
    }

    function focusedScreen() {
        const name = root.focusedOutput;
        const screens = Quickshell.screens;
        for (let i = 0; i < screens.length; i++) {
            if (screens[i].name === name)
                return screens[i];
        }
        return screens.length > 0 ? screens[0] : null;
    }

    readonly property var panels: ["cc", "media", "network", "thermals", "storage", "gpu", "calendar", "terminal", "tray", "battery", "ai"]
    function toggle(name, screen, x) {
        if (!root.panels.includes(name)) {
            console.warn("SparkFrost: no panel called " + name + "; there are: " + root.panels.join(", "));
            return;
        }
        const target = screen ?? root.focusedScreen();
        if (root.openPanel === name && root.panelScreen === target) {
            root.openPanel = "";
            return;
        }
        // On another screen: this one closes first, or it would be built there.
        if (root.openPanel !== "" && root.panelScreen !== target)
            root.openPanel = "";
        root.panelScreen = target;
        root.anchorX = x ?? -1;
        root.openPanel = name;
    }

    // The pointer rests on what opens a panel: it is built now, a little at a
    // time, and there is nothing left to wait for at the click. Sweeping
    // along the bar builds nothing.
    signal expected(string name, var screen)
    property string soonName: ""
    property var soonScreen: null
    function expect(name, screen, on) {
        if (!on) {
            // Only its own: the next one along may have been asked for first.
            if (root.soonName === name && root.soonScreen === (screen ?? null))
                soon.stop();
            return;
        }
        root.soonName = name;
        root.soonScreen = screen ?? null;
        if (!root.quiet)
            soon.restart();
    }
    Timer {
        id: soon
        interval: 45
        onTriggered: root.expected(root.soonName, root.soonScreen)
    }

    function close() {
        root.openPanel = "";
    }

    // The sound panel on a given page; from another panel it opens in place.
    function openSound(tab, screen, x) {
        root.soundTab = tab;
        const at = screen ?? root.panelScreen;
        if (root.openPanel !== "media" || root.panelScreen !== at)
            root.toggle("media", at, x ?? -1);
    }

    function openSettings(tab, section) {
        root.openPanel = "";
        root.settingsAt = section ?? "";
        if (tab)
            root.settingsTab = root.settingsMoved[tab] ?? tab;
        root.settingsScreen = root.focusedScreen();
        // A file window they stepped aside for may have been forgotten.
        root.settingsAside = false;
        root.settingsOpen = true;
    }

    // One full-screen surface at a time: the launcher, the windows, the
    // wallpapers and the power menu each leave when another comes up.
    signal fronted(var who)

    function closeAll() {
        root.openPanel = "";
        root.settingsOpen = false;
    }

    // Inside Ryoku this shell can be left behind while Ryoku goes on: another
    // bar takes its place, or a newer version of SparkFrost is installed (it
    // loads beside this one). Qt never lets go of the services then, so with
    // no bar and no launcher for a few seconds they stop by themselves: no
    // programs, no timers, nothing written. Taken up again, all of it goes on.
    // With every screen gone (a monitor off) it only waits.
    property var hosts: []
    property bool taken: false
    property bool retired: false
    // Just before `retired`. A newer SparkFrost may be the one taking over,
    // and then all goes on under it: Host.dropped tells the two apart.
    signal leaving
    readonly property bool left: root.taken && !root.standalone && root.barWindows.length === 0 && root.hosts.length === 0 && Quickshell.screens.length > 0
    onLeftChanged: {
        if (root.left) {
            retire.restart();
        } else {
            retire.stop();
            root.retired = false;
        }
    }
    Timer {
        id: retire
        interval: 3000
        onTriggered: {
            root.closeAll();
            // The last moment in which what we changed can be put back.
            root.leaving();
            root.retired = true;
        }
    }
    function host(who, on) {
        root.hosts = root.hosts.filter(h => h !== who).concat(on ? [who] : []);
        if (on)
            root.taken = true;
    }

    function registerBar(win) {
        root.taken = true;
        if (!root.barWindows.includes(win))
            root.barWindows = [...root.barWindows, win];
    }
    function unregisterBar(win) {
        root.barWindows = root.barWindows.filter(w => w !== win);
    }
}
