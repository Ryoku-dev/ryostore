pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// Live spectrum, 16 bands, 0..1. Read only while music plays and something
// on screen draws it. Inside Ryoku it comes from the shell's shared audio
// analysis; on its own, or if that cannot load, from a cava process.
Singleton {
    id: root

    property int watchers: 0
    // The bar's ornaments react only where someone sees them: not in game
    // mode and not behind full-screen windows (a panel still asks).
    // Something to listen to: a player, or, while a panel asks, a game.
    readonly property bool heard: Media.playing || (root.watchers > 0 && Games.sounding !== null)
    readonly property bool wanted: !ShellState.retired && root.heard && ((Settings.o.reaction !== "off" && !ShellState.quiet && !ShellState.covered) || root.watchers > 0)

    readonly property bool bridged: Host.inRyoku
    readonly property var levels: root.bridged ? Host.ryoku.levels : root.ownLevels
    readonly property bool available: root.bridged || root.ownAvailable

    function watch(on) {
        root.watchers = Math.max(0, root.watchers + (on ? 1 : -1));
    }

    // Inside Ryoku: claim the shell's feed only while something wants it.
    Binding {
        when: Host.inRyoku
        target: Host.ryoku
        property: "audioWanted"
        value: root.wanted
    }

    // ── On its own: a cava process.
    readonly property bool useOwn: ShellState.standalone || Host.failed
    property var ownLevels: []
    property bool ownAvailable: true

    // As many readings a second as the bar draws frames (Settings → Motion,
    // 30 unless set); a new rate applies from the next start.
    readonly property int rate: Math.max(20, Math.min(60, Settings.o.ambientFps))
    readonly property string config: ["[general]", "framerate = " + root.rate, "bars = 16", "autosens = 1", "[output]", "method = raw", "raw_target = /dev/stdout", "data_format = ascii", "ascii_max_range = 1000", "channels = mono", "mono_option = average", "[smoothing]", "noise_reduction = 30"].join("\n")

    property int falls: 0
    Timer {
        id: rest
        interval: 2000
    }
    Process {
        id: proc
        running: root.useOwn && root.wanted && root.ownAvailable && !rest.running
        property real since: 0
        onStarted: proc.since = Date.now()
        command: ["sh", "-c", "command -v cava >/dev/null || exit 127; f=\"${XDG_RUNTIME_DIR:-/tmp}/sparkfrost-cava.conf\"; printf '%s\\n' \"$1\" > \"$f\" && exec cava -p \"$f\"", "sh", root.config]
        stdout: SplitParser {
            onRead: data => {
                const out = [];
                for (const p of data.split(";")) {
                    if (p === "")
                        continue;
                    const v = Number(p);
                    if (isFinite(v))
                        out.push(Math.min(1, v / 1000));
                }
                if (out.length > 0)
                    root.ownLevels = out;
            }
        }
        onExited: (exitCode, exitStatus) => {
            root.ownLevels = [];
            if (exitCode === 127)
                root.ownAvailable = false;
            // It fell (the sound server restarted): again, a few times.
            else if (root.useOwn && root.wanted) {
                root.falls = Date.now() - proc.since > 30000 ? 1 : root.falls + 1;
                if (root.falls <= 5)
                    rest.restart();
            }
        }
    }
}
