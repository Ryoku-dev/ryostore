pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import "SunetBands.js" as Bands
import "../common"

// The sound the music cards' progress lines follow: its own cava,
// listening to the monitor of the device the shown player plays on (a
// player can play on the headset while the speakers are the default). It
// runs only while a line is on screen (the Redare page, the control
// center's card) and the player plays; a pause or closing the panel ends
// it. Without cava a line still shows its quiet light, and the log says
// once why.
Singleton {
    id: root

    // Lines on screen (use(true) while one shows, use(false) after).
    property int users: 0
    readonly property bool shown: root.users > 0
    readonly property bool wanted: root.shown && Media.playing && !root.missing

    // The newest frame's bands, 0..1 with the gains applied; null when none
    // came lately. The bar smooths them itself, frame by frame.
    property var raw: null
    property real lastFrame: 0
    readonly property bool running: proc.running

    // The monitor to listen to: of the device the player's sound goes to,
    // found through the mixer's links, else of the default device.
    readonly property var playerStreams: {
        const p = Media.player;
        if (!p || !Mixer.active)
            return [];
        return Mixer.streams.filter(s => Media.playerFor(s) === p);
    }
    readonly property var playerDevices: root.playerStreams.map(s => Mixer.routeOf(s)?.name ?? "")
    readonly property string defaultDevice: Mixer.sink?.name ?? ""
    readonly property string chosen: Bands.pickDevice(root.playerDevices, root.defaultDevice)
    // Through a filter, as the equalizer: its sink's monitor is silent, so
    // listen at the device its output plays into.
    readonly property string viaName: Bands.filterOutput(root.chosen)
    readonly property PwNode viaNode: root.viaName !== "" ? (Pipewire.nodes.values.find(n => n.name === root.viaName) ?? null) : null
    readonly property string viaDevice: {
        const to = Mixer.routeOf(root.viaNode)?.name ?? "";
        if (to !== "")
            return to;
        return root.chosen === Eq.sinkName ? (Eq.target ?? "") : "";
    }
    readonly property string device: root.viaName !== "" && root.viaDevice !== "" ? root.viaDevice : root.chosen
    readonly property string source: Bands.monitorOf(root.device)
    readonly property string sourceReason: {
        const who = Media.player?.identity || "the player";
        const via = root.device !== root.chosen ? " (after " + root.chosen + ")" : "";
        if (root.playerDevices.some(d => d !== ""))
            return "the device " + who + " plays on" + via;
        if (root.defaultDevice === "")
            return "cava's default (no device known)";
        return "the default device" + via + " (" + (root.playerStreams.length > 0 ? "the stream of " + who + " is not linked yet" : "no stream of " + who + " found") + ")";
    }
    // What the running cava listens to.
    property string listening: ""

    property string told: ""
    property bool missing: false
    property bool warned: false
    property string lastError: ""
    property bool stopping: false
    readonly property bool debug: {
        const v = String(Quickshell.env("SPARKFROST_DEBUG_SUNET") ?? "");
        return v !== "" && v !== "0";
    }
    readonly property string path: Settings.dir + "/cava-sunet.conf"

    // The played part's history of the last song shown, so that closing and
    // opening the panel keeps it.
    property string historyKey: ""
    property var history: null
    function keep(key, snaps) {
        root.historyKey = key;
        root.history = snaps ? snaps.slice() : null;
    }
    function recall(key) {
        return key === root.historyKey ? root.history : null;
    }

    function use(on) {
        root.users = Math.max(0, root.users + (on ? 1 : -1));
        Mixer.use(on);
    }
    // The bands to draw now: none when cava is quiet for a quarter second.
    function bands() {
        return root.raw !== null && Date.now() - root.lastFrame < 250 ? root.raw : null;
    }

    function frame(line) {
        const levels = Bands.parse(line, Bands.BARS);
        if (!levels)
            return;
        root.raw = Bands.bands(levels, Bands.GAINS);
        root.lastFrame = Date.now();
        retry.interval = 3000;
    }

    function start() {
        if (proc.running || !root.wanted)
            return;
        root.listening = root.source;
        proc.command = ["sh", "-c", "mkdir -p \"${1%/*}\" && printf '%s' \"$2\" > \"$1\" && exec cava -p \"$1\"", "sh", root.path, Bands.config(root.listening)];
        proc.running = true;
        // Said once per device, not at every pause or retry.
        if (root.listening !== root.told) {
            root.told = root.listening;
            console.info("SparkFrost Redare: cava listens to " + root.listening + ", " + root.sourceReason);
        }
    }
    function stop() {
        if (!proc.running)
            return;
        root.stopping = true;
        proc.running = false;
    }
    function apply() {
        if (root.wanted && !proc.running)
            root.start();
        else if (!root.wanted && proc.running)
            root.stop();
    }
    function warnOnce(text) {
        if (root.warned)
            return;
        root.warned = true;
        console.warn("SparkFrost Redare: " + text);
    }

    // Starts a moment after it is wanted, once the mixer knows the links.
    onWantedChanged: {
        if (root.wanted)
            settle.restart();
        else
            root.apply();
    }
    Timer {
        id: settle
        interval: 250
        onTriggered: root.apply()
    }
    // A player moved to another device, or another player shown: listen
    // there, once the links have settled.
    onSourceChanged: {
        if (proc.running && root.source !== root.listening)
            moved.restart();
    }

    Timer {
        id: moved
        interval: 400
        onTriggered: {
            if (proc.running && root.source !== root.listening)
                root.stop();
        }
    }
    // After cava stopped on its own, try again later, waiting twice as long
    // each time it fails (up to a minute) until it runs again.
    Timer {
        id: retry
        interval: 3000
        onTriggered: {
            root.apply();
            retry.interval = Math.min(60000, retry.interval * 2);
        }
    }

    Process {
        id: proc
        stdout: SplitParser {
            onRead: data => root.frame(data)
        }
        stderr: SplitParser {
            onRead: data => root.lastError = data
        }
        onExited: (exitCode, exitStatus) => {
            root.raw = null;
            const asked = root.stopping;
            root.stopping = false;
            if (exitCode === 127) {
                root.missing = true;
                root.warnOnce("cava is not installed; the progress bar shows its quiet light. Install cava to make it follow the music.");
                return;
            }
            if (!asked && root.wanted) {
                root.warnOnce("cava stopped (exit code " + exitCode + (root.lastError !== "" ? ": " + root.lastError : "") + "); trying again now and then while the bar is shown.");
                retry.restart();
                return;
            }
            // Stopped to listen elsewhere, or no longer wanted.
            Qt.callLater(root.apply);
        }
    }
}
