import QtQuick
import shell.services as Shell

// SparkFrost's one link to the Ryoku shell it runs in. Host.qml loads it only
// there; standing alone, SparkFrost never imports shell.services.
//
// It reaches four things the shell already owns, so SparkFrost does not run
// a second copy of any of them:
// - the audio analysis (one in-process cava feed every bar shares), folded
//   down to the sixteen bands SparkFrost draws;
// - the notification server and its history;
// - the quick toggles: Do Not Disturb, night light and game mode;
// - starting programs and ending the session, for the launcher.
QtObject {
    id: root

    // ── Audio
    property bool audioWanted: false
    readonly property int bands: 16

    readonly property var levels: {
        const src = Shell.AudioBars.levels;
        const n = src ? src.length : 0;
        if (n === 0 || Shell.AudioBars.silent)
            return [];
        const out = [];
        for (let b = 0; b < root.bands; b++) {
            const from = Math.floor(b * n / root.bands);
            const to = Math.max(from + 1, Math.floor((b + 1) * n / root.bands));
            let sum = 0;
            for (let i = from; i < to; i++)
                sum += src[i];
            out.push(Math.max(0, Math.min(1, sum / (to - from))));
        }
        return out;
    }

    onAudioWantedChanged: Shell.AudioBars.setActive(root, root.audioWanted)
    Component.onCompleted: Shell.AudioBars.setActive(root, root.audioWanted)
    Component.onDestruction: Shell.AudioBars.setActive(root, false)

    // Whether Ryoku still wears a SparkFrost bar, this copy's or a newer one's.
    readonly property bool ours: (Shell.Shells?.active ?? "sparkfrost") === "sparkfrost"

    // ── Notifications, oldest first like SparkFrost's own list
    readonly property var notifications: (Shell.Notifs.history ?? []).slice().reverse()

    // The ones Ryoku would show now, newest first. It has already held back
    // what Do Not Disturb and its game mode hold back.
    readonly property var popups: Shell.Notifs.popups ?? []
    function removePopup(n) {
        Shell.Notifs.removePopup(n);
    }

    function dismiss(n) {
        Shell.Notifs.dismiss(n);
    }
    function clearAll() {
        Shell.Notifs.clearAll();
    }

    // ── Quick toggles
    readonly property bool dnd: Shell.Toggles.dnd
    readonly property bool nightOn: Shell.Toggles.nightOn
    readonly property bool gameMode: Shell.Toggles.gameMode

    function toggleDnd() {
        Shell.Toggles.toggleDnd();
    }
    function toggleNight() {
        Shell.Toggles.toggleNight();
    }
    function toggleGame() {
        Shell.Toggles.toggleGame();
    }

    // ── What waits to be updated, as Ryoku itself counts it: its own
    // changes and the system's packages, by what the user asked it to count.
    readonly property int newRyoku: Shell.Updates?.notifyRyoku && Shell.Updates?.ryokuAvailable ? Shell.Updates?.ryokuPending ?? 0 : 0
    readonly property int newSystem: Shell.Updates?.notifySystem ? Shell.Updates?.systemPending ?? 0 : 0
    function lookForNew() {
        if (typeof Shell.Updates?.check === "function")
            Shell.Updates.check();
    }

    // ── For the launcher: Ryoku starts programs in your own terminal and
    // clear of the shell, and ends the session its own way. Each says
    // whether this Ryoku can.
    function launch(entry, action) {
        if (typeof Shell.AppLaunch?.run !== "function")
            return false;
        Shell.AppLaunch.run(entry, action);
        return true;
    }
    function overview(output) {
        Shell.ShellState.requestSurface?.("overview", output, undefined);
    }
    function powerMenu(output) {
        Shell.ShellState.requestSurface?.("power", output, undefined);
    }
    function session(verb) {
        if (typeof Shell.SessionActions?.run !== "function")
            return false;
        Shell.SessionActions.run(verb);
        return true;
    }
}
