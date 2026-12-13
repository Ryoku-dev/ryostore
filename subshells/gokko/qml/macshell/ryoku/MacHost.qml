pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import shell.services as Ryoku
import Ryoku.Ui.Singletons as Ui

// The desktop-wide jobs MacShell used to do itself, handed to their Ryoku
// owners: session actions (no systemctl), the wallpaper (Ryogami), Night
// Shift, Keep Awake and Do Not Disturb (shared Ryoku state), forgetting a
// network (Ryoku's network service) or a device (BlueZ, as Ryoku's own
// Bluetooth menus do), updates (Hub) and screen recording (Ryoku's recorder,
// in place of MacBar's wf-recorder), Game Mode (Ryoku's Game Mode), the
// Energy Mode (Ryoku's power profiles), the light/dark/auto appearance (Gokko's
// light and dark themes through Ryoku) and the UI sounds MacShell synthesizes.
Singleton {
    // Gokko's themes: each MacShell accent is the store preset gokko-<accent>, with
    // -light for Light. Choosing Light or Dark (Dock Preferences, the Dark Mode menu
    // item, the Control Center tile) or an accent applies the matching one to the
    // whole desktop through Ryoku, which keeps "Restore my previous look"; Auto stays
    // MacShell's own. An accent that is none of the eight keeps blue's theme.
    readonly property var accentThemes: ({ "#0a84ff": "blue", "#bf5af2": "purple", "#ff375f": "pink", "#ff453a": "red",
        "#ff9f0a": "orange", "#ffd60a": "yellow", "#30d158": "green", "#8e8e93": "graphite" })

    // The accent of the Gokko theme Ryoku applied last (the shells index's
    // lookApplied), "" while another look or none is applied. Runtime holds the
    // Dock's and Menu Bar's accent to it, so the swatch picked shows once Ryoku
    // applied it and Light or Dark keeps it.
    readonly property string appliedAccent: {
        const applied = Ryoku.Shells.index ? Ryoku.Shells.index.lookApplied : null;
        const match = applied && applied.item === "gokko" ? /^gokko-([a-z]+)(-light)?$/.exec(String(applied.preset || "")) : null;
        return match ? Object.keys(accentThemes).find(hex => accentThemes[hex] === match[1]) || "" : "";
    }

    function applyTheme(accent, light) {
        const name = accentThemes[String(accent).toLowerCase()] || "blue";
        const applied = Ryoku.Shells.index ? Ryoku.Shells.index.lookApplied : null;
        if (applied && applied.item === "gokko" && String(applied.preset || "") === "gokko-" + name + (light ? "-light" : ""))
            return;
        Quickshell.execDetached(["ryoku-shell", "shells", "apply", "gokko", "gokko-" + name + (light ? "-light" : "")]);
    }

    // win is the Dock or the Menu Bar; both keep accent, darkMode and
    // setAppearance, and the Menu Bar's setAppearance ends in followAppearance.
    function chooseAppearance(win, mode) {
        win.setAppearance(mode);
    }

    // The Menu Bar chose Light, Dark or Auto (MacShell wrote the GNOME colour
    // scheme here; Ryoku's theme owns it): apply the matching Gokko theme, and
    // keep Auto so the theme turns light at 7:00 and dark at 19:00 as MacShell's did.
    // The mode comes from the call: Runtime holds the bar's darkMode and
    // appearanceMode to Ryoku's, so they may already read the old look here.
    function followAppearance(bar, mode) {
        const auto = mode === "auto";
        if (appearanceJson.auto !== auto) {
            appearanceJson.auto = auto;
            appearanceFile.writeAdapter();
        }
        applyTheme(bar.accent, auto ? !autoIsDark() : mode === "light");
    }

    function chooseAccent(win, accent) {
        win.setLook("accent", accent);
        applyTheme(accent, !win.darkMode);
    }

    readonly property bool autoAppearance: appearanceJson.auto
    function autoIsDark() {
        const h = new Date().getHours();
        return h < 7 || h >= 19;
    }
    Timer {
        interval: 60000
        repeat: true
        triggeredOnStart: true
        running: appearanceJson.auto
        onTriggered: {
            if (Ryoku.Theme.dark !== autoIsDark())
                applyTheme(appliedAccent || "#0a84ff", !autoIsDark());
        }
    }
    FileView {
        id: appearanceFile
        path: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/gokko/appearance.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        JsonAdapter {
            id: appearanceJson
            property bool auto: false
        }
    }

    // Game Mode (Settings › Battery, the Control Center tile, `macshell-gaming`):
    // Ryoku's Game Mode turns its effects, polling and notifications down and
    // restores them, in place of macshell-gaming.sh editing Hyprland's options.
    function gameMode(on) {
        if (Ryoku.Flags.gameMode !== (on === true))
            Ryoku.Flags.gameMode = on === true;
    }

    // Settings › Battery › Energy Mode: Ryoku's power profiles, not powerprofilesctl.
    readonly property string powerProfile: Ryoku.PowerProfiles.profile
    function setPowerProfile(name) {
        if (name)
            Ryoku.PowerProfiles.setProfile(String(name));
    }

    // MacShell's UI sounds, synthesized once by its macshell-make-sounds.py and
    // shipped with Gokko (upstream wrote them to ~/.local/share/sounds/macshell).
    readonly property string soundDir: decodeURIComponent(String(Qt.resolvedUrl("sounds")).replace(/^file:\/\//, ""))

    // Ryoku's recorder holds every capture, wherever it was started; the clock
    // leaves pauses out.
    readonly property bool recording: Ryoku.Recorder.active
    readonly property int recordingSecs: Ryoku.Recorder.elapsedSec

    // a monitor name records that monitor, an empty one the whole desktop
    function startRecording(monitor) {
        Ryoku.Recorder.start(monitor ? ["--monitor", String(monitor)] : ["--fullscreen"]);
    }

    function stopRecording() {
        Ryoku.Recorder.stop();
    }

    // lock | suspend | logout | reboot | shutdown
    function session(action) {
        Ryoku.SessionActions.run(String(action));
    }

    // Unresolved pins may also name a program. Keep that fallback in the
    // same application scope as a resolved desktop entry.
    function launchEntry(entry, fallbackId) {
        if (entry) {
            Ryoku.AppLaunch.run(entry);
        } else if (fallbackId) {
            Ui.Spawn.runApp(["sh", "-c", 'gtk-launch "$1" 2>/dev/null || gtk-launch "$1.desktop" 2>/dev/null || exec "$1"', "sh", fallbackId],
                { label: fallbackId });
        }
    }

    readonly property string wallpaperDirectory: Ui.Paths.picturesDir + "/Wallpapers"

    function setWallpaper(path) {
        if (path)
            Quickshell.execDetached(["ryogami", "wallpaper", "set", String(path)]);
    }

    function nightLight(on, kelvin) {
        if (Ryoku.Nightlight.on !== (on === true))
            Ryoku.Nightlight.setEnabled(on === true, Number(kelvin) || Ryoku.Nightlight.temperature);
    }

    function keepAwake(on) {
        if (Ryoku.Flags.keepAwake !== (on === true))
            Ryoku.Flags.keepAwake = on === true;
    }

    function setDnd(on) {
        if (Ryoku.Flags.dnd !== (on === true))
            Ryoku.Flags.dnd = on === true;
    }

    function forgetWifi(ssid) {
        if (ssid)
            Ryoku.Network.forgetWifi(String(ssid));
    }

    function forgetDevice(address) {
        const wanted = String(address || "").toUpperCase();
        const devices = Bluetooth.devices.values;
        for (let i = 0; i < devices.length; i++) {
            if (String(devices[i].address).toUpperCase() === wanted) {
                devices[i].forget();
                return;
            }
        }
    }

    // Settings › Lock Screen › Sync wallpaper and picture: MacShell's greeter is
    // not shipped (it rewrites greetd's system config); Ryoku's login screen and
    // its look live in Ryoku Settings › Lock screen.
    function openLoginScreen() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "lock-screen"]);
    }

    function openUpdates() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "updates"]);
    }
}
