pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import "EqPresets.js" as Presets
import "../common"

// 10-band equalizer as a PipeWire filter-chain sink ("SparkFrost EQ").
// While it is on, a small PipeWire instance runs the filter, the system
// output becomes the EQ sink, and the EQ plays into the device that was the
// output before. Gains change live through pw-cli; turning it off restores
// the old output. The EQ's node and the default output go through
// Quickshell's PipeWire binding, so no command output is parsed.
//
// The pre-amp (Presets.preampDb) gives every curve the same loudness and
// keeps the peak of the bands' sum from clipping, so a preset changes the
// colour of the sound, not its volume. "custom" is your own curve: moving a
// band starts it from what you hear, and it stays yours when you try other
// presets.
//
// How a change is heard. A PipeWire filter forgets what it was ringing with
// whenever its gain changes, and that is the click; more, smaller steps only
// click more often. So the EQ runs two whole chains side by side, each
// behind its own level, and a change never touches the one you hear: the
// silent chain takes the new gains in one command, rings in for 100 ms, then
// the two levels cross. A level is not a step either: it is made a signal
// and smoothed sample by sample (two one-pole filters, 8 ms each), so the
// crossing is a soft S of about 50 ms and nothing clicks. These are nodes
// every PipeWire since 1.0 has (PipeWire's own `ramp` node cannot be used:
// in its releases up to 1.6.12 at least it clamps all its settings to zero);
// one that cannot load them gets the plain chain, where a change is one
// command as it is. Either
// way at most about four changes a second reach the sound (a band being
// dragged is heard as it moves, its last place always), and the bars on the
// page move on their own time.
Singleton {
    id: root

    readonly property bool active: Settings.o.eqEnabled && !root.handed
    // Another desktop took SparkFrost's place: the sound went back to your
    // own output. The setting stays, so with SparkFrost the EQ comes back.
    property bool handed: false
    readonly property list<real> gains: Settings.o.eqGains
    property bool running: false
    property bool failed: false
    property string target: ""
    readonly property string sinkName: "effect_input.sparkfrost_eq"
    // The newest EQ sink: an older one can only be a leftover (see the chain).
    readonly property var node: root.running ? Pipewire.nodes.values.filter(n => n.name === root.sinkName).reduce((best, n) => (!best || n.id > best.id) ? n : best, null) : null
    readonly property int nodeId: root.node?.id ?? -1
    // The filter's other end, its playback stream: the changes go there.
    // Sent to the sink, PipeWire answers with a "Props" that carries the
    // filter's controls but no volume, and Quickshell reads that as volume 0
    // (the bar and the control center showed 0 while it played at 100).
    readonly property var outNode: root.running ? Pipewire.nodes.values.filter(n => n.name === "effect_output.sparkfrost_eq").reduce((best, n) => (!best || n.id > best.id) ? n : best, null) : null
    readonly property int controlId: root.outNode?.id ?? root.nodeId

    // The crossing graph failed to load once: the plain chain from then on.
    // `crossing` is what the running filter was built with.
    property bool plain: false
    property bool crossing: false
    readonly property int settleMs: 100
    readonly property int crossMs: 150
    // The smoothing of a level: two one-pole filters of 8 ms (at 48 kHz).
    readonly property real pole: Math.exp(-1 / (0.008 * 48000))

    function sinkNamed(name) {
        return Pipewire.nodes.values.find(n => n.name === name && n.isSink && !n.isStream) ?? null;
    }

    function setEnabled(on) {
        if (on === Settings.o.eqEnabled)
            return;
        if (on) {
            root.failed = false;
            root.tries = 0;
            const sink = Pipewire.defaultAudioSink?.name ?? "";
            root.target = sink.startsWith("effect_input.sparkfrost") ? Settings.o.eqRestoreSink : sink;
            Settings.o.eqRestoreSink = root.target;
            Settings.o.eqEnabled = true;
        } else {
            Settings.o.eqEnabled = false;
            root.restore();
        }
    }

    // Back to the output the EQ was playing into.
    function restore() {
        const name = Settings.o.eqRestoreSink;
        if (name === "")
            return;
        const n = root.sinkNamed(name);
        if (n)
            Pipewire.preferredDefaultAudioSink = n;
        else
            Quickshell.execDetached(["pactl", "set-default-sink", name]);
    }

    function setGain(band, value) {
        const g = Array.from(Settings.o.eqGains);
        g[band] = Math.round(value * 2) / 2;
        Settings.o.eqGains = g;
        Settings.o.eqCustom = g.slice();
        Settings.o.eqPreset = "custom";
    }

    function applyPreset(name) {
        const p = Presets.byKey(name);
        if (!p)
            return;
        const gains = p.key === "custom" ? Array.from(Settings.o.eqCustom) : p.gains;
        Settings.o.eqGains = gains.slice();
        Settings.o.eqPreset = name;
    }

    // Your curve back to flat.
    function resetCustom() {
        Settings.o.eqCustom = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
        if (Settings.o.eqPreset === "custom")
            Settings.o.eqGains = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
    }

    // ── The device the equalizer plays into, and its layer

    // With the EQ on, the device after it; otherwise the system output.
    readonly property string deviceName: Settings.o.eqEnabled ? (root.target || Settings.o.eqRestoreSink) : Audio.sinkName
    readonly property var device: root.sinkNamed(root.deviceName)
    readonly property string autoLayer: Presets.layerFor(root.deviceName, root.device?.description ?? "", root.device?.properties?.["device.form-factor"] ?? "")
    // Yours for this device if you chose one, else what its name suggests.
    readonly property string deviceLayer: Settings.o.eqLayers?.[root.deviceName] ?? root.autoLayer
    readonly property bool layerChosen: (Settings.o.eqLayers?.[root.deviceName] ?? "") !== ""
    readonly property var layerOpts: ({
            novaFix: Settings.o.eqNovaFix,
            deskDip: Settings.o.eqDeskDip,
            preset: Settings.o.eqPreset
        })
    readonly property int highpass: Presets.highpassOf(root.deviceLayer)
    function setLayer(layer) {
        const all = Object.assign({}, Settings.o.eqLayers ?? {});
        if (layer === "auto")
            delete all[root.deviceName];
        else
            all[root.deviceName] = layer;
        Settings.o.eqLayers = all;
    }
    function layeredOf(g) {
        return Presets.layered(g, root.deviceLayer, root.layerOpts);
    }
    SafeTracker {
        objects: root.device ? [root.device] : []
    }

    // ── Bass at low volume

    // The listening volume in dB (0 = 100%): the output's own, and with the
    // EQ on the device's after it. Quickshell's volume is the cubic one of
    // pavucontrol: the gain is its cube, 60·log10 in dB.
    readonly property real volumeDb: {
        const a = Audio.sink?.audio;
        // Muted counts as it was: the bass must not jump when it comes back.
        if (!a)
            return -Infinity;
        let db = 60 * Math.log10(Math.max(1e-4, a.volume));
        const d = root.device?.audio;
        if (Settings.o.eqEnabled && d && root.device !== Audio.sink)
            db += 60 * Math.log10(Math.max(1e-4, d.volume));
        return db;
    }
    readonly property real loudDb: Settings.o.eqLoudness ? Presets.loudnessDb(root.volumeDb, Settings.o.eqLoudRef) : 0
    // "It sounds right here": the volume of now becomes the reference.
    function setLoudReference() {
        Settings.o.eqLoudRef = isFinite(root.volumeDb) ? Math.round(root.volumeDb * 2) / 2 : 0;
    }

    // The curve as heard (the layer and the high-pass included; the bass at
    // low volume is not, since it only gives back what the volume took):
    // its peak, loudness and 2–5 kHz height, and the pre-amp from them.
    readonly property var shape: Presets.analyse(root.layeredOf(Settings.o.eqGains), {
        highpass: root.highpass
    })
    readonly property real preampDb: Presets.preampFrom(root.shape)
    readonly property bool harsh: Settings.o.eqPreset === "custom" && root.shape.presence > Presets.presenceLimit

    // What a chain plays, as one list: the ten layered gains, the high-pass
    // (Hz, 0 = none) and the bass at low volume (dB).
    function now() {
        const s = root.layeredOf(Settings.o.eqGains);
        s.push(root.highpass);
        s.push(root.loudDb);
        return s;
    }
    readonly property var goal: root.now()
    onGoalChanged: root.hear()
    // The pre-amp of a chain's list as the filter takes it: a factor, as
    // text, the same text every time for the same list.
    function level(s) {
        return Math.pow(10, Presets.preampDb(s.slice(0, 10), {
            highpass: s[10] ?? 0
        }) / 20).toFixed(5);
    }

    // ── The filter graph

    // A chain: the ten bands, the high-pass (0 Hz: no filter at all) and the
    // low shelf for the bass at low volume, in series.
    function bands(chain, s) {
        const f = Presets.frequencies, out = [];
        for (let i = 0; i < 10; i++)
            out.push(`{ type = builtin name = ${chain}_${i + 1} label = ${Presets.kindOf(i)} control = { "Freq" = ${f[i].toFixed(1)} "Q" = ${Presets.qOf(i).toFixed(2)} "Gain" = ${Number(s[i] ?? 0).toFixed(2)} } }`);
        // Q 0 is the plain Butterworth high-pass everywhere: PipeWire 1.6
        // takes 0 as its default Q of 0.707, while 1.0 reads a high-pass's
        // Q as a resonance in dB (0.707 there would lift 63 Hz back up).
        out.push(`{ type = builtin name = ${chain}_hp label = bq_highpass control = { "Freq" = ${Number(s[10] ?? 0).toFixed(1)} "Q" = 0.0 } }`);
        out.push(`{ type = builtin name = ${chain}_loud label = bq_lowshelf control = { "Freq" = ${Presets.loudFreq.toFixed(1)} "Q" = ${Presets.loudQ.toFixed(2)} "Gain" = ${Number(s[11] ?? 0).toFixed(2)} } }`);
        return out;
    }
    function series(chain) {
        const out = [];
        for (let i = 1; i < 10; i++)
            out.push(`{ output = "${chain}_${i}:Out" input = "${chain}_${i + 1}:In" }`);
        out.push(`{ output = "${chain}_10:Out" input = "${chain}_hp:In" }`);
        out.push(`{ output = "${chain}_hp:Out" input = "${chain}_loud:In" }`);
        return out;
    }

    // A chain's level as a signal: the input times 0 plus the level (a step
    // at most once a block), smoothed by two one-pole filters into a soft
    // S, by which the chain is multiplied.
    function leveller(chain, value) {
        const b0 = (1 - root.pole).toFixed(9), a1 = (-root.pole).toFixed(9);
        const pole = `label = bq_raw config = { coefficients = [ { rate = 48000, b0 = ${b0}, b1 = 0.0, b2 = 0.0, a0 = 1.0, a1 = ${a1}, a2 = 0.0 } ] } control = { "b0" = ${b0} "b1" = 0.0 "b2" = 0.0 "a0" = 1.0 "a1" = ${a1} "a2" = 0.0 }`;
        return [`{ type = builtin name = ${chain}_level label = linear control = { "Mult" = 0.0 "Add" = ${value} } }`, `{ type = builtin name = ${chain}_soft1 ${pole} }`, `{ type = builtin name = ${chain}_soft2 ${pole} }`, `{ type = builtin name = ${chain}_out label = mult }`];
    }
    function levelLinks(chain) {
        return [`{ output = "eq_in:Out" input = "${chain}_level:In" }`, `{ output = "${chain}_level:Out" input = "${chain}_soft1:In" }`, `{ output = "${chain}_soft1:Out" input = "${chain}_soft2:In" }`, `{ output = "${chain}_loud:Out" input = "${chain}_out:In 1" }`, `{ output = "${chain}_soft2:Out" input = "${chain}_out:In 2" }`];
    }

    // One chain behind a pre-amp; or, to cross, the input copied into chains
    // a and b, each multiplied by its own smoothed level, and the two added.
    // Chain a starts playing (rising from silence in a few tens of ms); b
    // waits silent with the same gains.
    function graph(g, cross) {
        if (!cross)
            return {
                nodes: [`{ type = builtin name = eq_pre label = mixer control = { "Gain 1" = ${root.level(g)} } }`].concat(root.bands("a", g)),
                links: [`{ output = "eq_pre:Out" input = "a_1:In" }`].concat(root.series("a")),
                input: "eq_pre:In 1",
                output: "a_loud:Out"
            };
        return {
            nodes: [`{ type = builtin name = eq_in label = copy }`].concat(root.bands("a", g), root.bands("b", g), root.leveller("a", root.level(g)), root.leveller("b", "0.0"), [`{ type = builtin name = eq_out label = mixer control = { "Gain 1" = 1.0 "Gain 2" = 1.0 } }`]),
            links: [`{ output = "eq_in:Out" input = "a_1:In" }`, `{ output = "eq_in:Out" input = "b_1:In" }`].concat(root.series("a"), root.series("b"), root.levelLinks("a"), root.levelLinks("b"), [`{ output = "a_out:Out" input = "eq_out:In 1" }`, `{ output = "b_out:Out" input = "eq_out:In 2" }`]),
            input: "eq_in:In",
            output: "eq_out:Out"
        };
    }

    function config(g, cross) {
        const gr = root.graph(g, cross);
        const target = root.target !== "" ? `target.object = "${root.target}"` : "";
        return `context.properties = { log.level = 0 }
context.spa-libs = { audio.convert.* = audioconvert/libspa-audioconvert support.* = support/libspa-support }
context.modules = [
  { name = libpipewire-module-rt flags = [ ifexists nofail ] }
  { name = libpipewire-module-protocol-native }
  { name = libpipewire-module-client-node }
  { name = libpipewire-module-adapter }
  { name = libpipewire-module-filter-chain
    args = {
      node.description = "SparkFrost EQ"
      media.name = "SparkFrost EQ"
      filter.graph = {
        nodes = [
          ${gr.nodes.join("\n          ")}
        ]
        links = [
          ${gr.links.join("\n          ")}
        ]
        inputs = [ "${gr.input}" ]
        outputs = [ "${gr.output}" ]
      }
      audio.channels = 2
      audio.position = [ FL FR ]
      capture.props = { node.name = "effect_input.sparkfrost_eq" media.class = Audio/Sink }
      playback.props = { node.name = "effect_output.sparkfrost_eq" node.passive = true ${target} }
    }
  }
]
`;
    }

    // The graph is built for the gains of the moment it starts.
    property var started: []
    property string conf: ""
    property real begun: 0
    property int tries: 0
    // Left behind (ShellState.retired), nothing here is touched: the filter
    // goes on under whoever took over, so the sound never breaks.
    // Unless another desktop altogether took over: then nothing of ours stays.
    Connections {
        target: ShellState
        function onLeaving() {
            if (!Host.dropped || !root.active)
                return;
            root.handed = true;
            root.restore();
        }
        function onRetiredChanged() {
            if (ShellState.retired) {
                watchdog.stop();
                settle.stop();
                pause.stop();
                root.busy = false;
                root.next = null;
            } else {
                resume.restart();
            }
        }
    }
    // Taken up again, once the settings have been read anew.
    Timer {
        id: resume
        interval: 800
        onTriggered: {
            if (root.handed)
                root.handed = false;
            else if (root.active && !chain.running)
                root.start();
            else
                root.hear();
        }
    }
    function start() {
        if (ShellState.retired)
            return;
        // The settings are read after this service is made.
        if (root.target === "" && Settings.o.eqRestoreSink !== "")
            root.target = Settings.o.eqRestoreSink;
        root.crossing = !root.plain;
        root.started = root.now();
        root.conf = root.config(root.started, root.crossing);
        root.begun = Date.now();
        chain.running = true;
    }
    // The settings come one by one, the switch before the gains and the
    // output: started at once it would know neither.
    function begin() {
        if (root.active && !chain.running)
            root.start();
    }
    onActiveChanged: {
        if (root.active) {
            Qt.callLater(root.begin);
        } else {
            chain.running = false;
            // A filter this shell kept from before (see the chain) is not
            // its own process: it is stopped by name.
            stopper.run(["sh", "-c", 'f="${XDG_RUNTIME_DIR:-/tmp}/sparkfrost-eq.conf"; pkill -f "^pipewire -c $f\\$"; true']);
        }
    }
    Cmd {
        id: stopper
    }

    // ── Hearing a change

    // The gains the sound has, or is crossing to; the next ones, waiting for
    // their turn (only the newest waits); and, of the two chains, which one
    // plays and the gains each holds.
    property var heard: null
    property var next: null
    property bool busy: false
    property int playing: 0
    property var held: [[], []]

    function same(a, b) {
        if (!a || !b || a.length !== b.length)
            return false;
        for (let i = 0; i < a.length; i++)
            if (Math.abs(a[i] - b[i]) > 1e-6)
                return false;
        return true;
    }

    function hear() {
        if (!root.running || root.nodeId < 0 || ShellState.retired)
            return;
        root.next = root.now();
        if (!root.busy)
            root.step();
    }

    function step() {
        const g = root.next;
        root.next = null;
        if (!g || root.same(g, root.heard))
            return;
        root.busy = true;
        root.heard = g;
        if (!root.crossing) {
            root.send([`"eq_pre:Gain 1" ${root.level(g)}`].concat(root.gainParams("a", g)));
            pause.interval = 200;
            pause.restart();
            return;
        }
        // The silent chain takes the gains (unless it holds them already,
        // still ringing true from before) and rings in before it is heard.
        const idle = 1 - root.playing;
        if (root.same(root.held[idle], g)) {
            settle.interval = 1;
        } else {
            root.send(root.gainParams(idle === 0 ? "a" : "b", g));
            const h = root.held.slice();
            h[idle] = g;
            root.held = h;
            settle.interval = root.settleMs;
        }
        settle.restart();
    }

    function gainParams(chain, s) {
        const out = [];
        for (let i = 0; i < 10; i++)
            out.push(`"${chain}_${i + 1}:Gain" ${Number(s[i] ?? 0).toFixed(2)}`);
        out.push(`"${chain}_hp:Freq" ${Number(s[10] ?? 0).toFixed(1)}`);
        out.push(`"${chain}_loud:Gain" ${Number(s[11] ?? 0).toFixed(2)}`);
        return out;
    }

    // One command: the filter applies all of it between two blocks of sound.
    function send(params) {
        const line = `{ params = [ ${params.join(" ")} ] }`;
        if (cli.running)
            cli.write(`set-param ${root.controlId} Props ${line}\n`);
        else
            Quickshell.execDetached(["pw-cli", "s", String(root.controlId), "Props", line]);
    }

    // The two levels cross in one command; the smoothing does the rest.
    Timer {
        id: settle
        onTriggered: {
            const from = root.playing, to = 1 - from;
            const name = ["a", "b"];
            root.send([`"${name[from]}_level:Add" 0.0`, `"${name[to]}_level:Add" ${root.level(root.held[to])}`]);
            root.playing = to;
            // Until the chain going quiet is below hearing (about 100 dB
            // down, and a block of sound more), it keeps its gains.
            pause.interval = root.crossMs;
            pause.restart();
        }
    }
    Timer {
        id: pause
        onTriggered: {
            root.busy = false;
            if (root.next)
                root.step();
        }
    }

    // One pw-cli for every change, fed on its input.
    Process {
        id: cli
        command: ["pw-cli"]
        stdinEnabled: true
        running: root.running && !ShellState.retired
    }

    // The filter is up: make it the output, and catch up with whatever
    // changed while it started. On a new node only: the binding above runs
    // again whenever PipeWire's node list changes (a program starts or
    // stops), with the same node.
    onNodeIdChanged: {
        if (root.nodeId < 0 || ShellState.retired)
            return;
        watchdog.stop();
        root.failed = false;
        Pipewire.preferredDefaultAudioSink = root.node;
        // Waits outside the shell, to give the output back if the shell is
        // ended (only one waits, however often this runs).
        Quickshell.execDetached(["sh", String(Qt.resolvedUrl("eq-guard.sh")).replace("file://", ""), "start", Settings.path]);
        settle.stop();
        pause.stop();
        root.busy = false;
        root.next = null;
        root.heard = root.started;
        root.playing = 0;
        root.held = [root.started, root.started];
        // A filter kept from before may hold other gains or play its other
        // chain: set all of it to what this shell believes, in one command
        // (a filter just started holds these already, so nothing moves).
        if (root.crossing)
            root.send(root.gainParams("a", root.started).concat(root.gainParams("b", root.started)).concat([`"a_level:Add" ${root.level(root.started)}`, `"b_level:Add" 0.0`]));
        else
            root.send([`"eq_pre:Gain 1" ${root.level(root.started)}`].concat(root.gainParams("a", root.started)));
        root.hear();
    }


    // It cannot run here: the sound goes back where it was.
    onFailedChanged: if (root.failed && root.active && !ShellState.retired)
        root.restore()

    // No EQ node a few seconds after the start: the filter did not load.
    Timer {
        id: watchdog
        interval: 4000
        onTriggered: {
            if (root.running && !root.node)
                root.failed = true;
        }
    }

    Process {
        id: chain
        // The filter runs as its own small PipeWire process. One the shell
        // lost (a crash) keeps running with its sink. When it was built with
        // this very graph it is kept: this process only waits on it, and the
        // sound never leaves the EQ sink. Stopping and starting the filter
        // moves every playing program off the sink and back, and Quickshell
        // 0.3.2 has crashed in that churn, right after its own restart.
        // Otherwise every earlier one stops first (a second sink of the same
        // name would take the changes meant for this one).
        command: ["sh", "-c", 'f="${XDG_RUNTIME_DIR:-/tmp}/sparkfrost-eq.conf"; p=$(pgrep -f "^pipewire -c $f\\$" | head -1); ' + 'if [ -n "$p" ] && printf "%s" "$1" | cmp -s - "$f"; then exec tail --pid="$p" -f /dev/null; fi; ' + 'pkill -f "^pipewire -c $f\\$"; printf "%s" "$1" > "$f" && exec pipewire -c "$f"', "sh", root.conf]
        onRunningChanged: {
            root.running = running;
            if (running)
                watchdog.restart();
            else {
                settle.stop();
                pause.stop();
                root.busy = false;
            }
        }
        onExited: (exitCode, exitStatus) => {
            if (!root.active || ShellState.retired)
                return;
            // It played and ended by itself (PipeWire restarted, or one kept
            // from an earlier shell fell): once more.
            if (exitCode === 0) {
                if (Date.now() - root.begun > 10000)
                    root.tries = 0;
                root.tries += 1;
                if (root.tries < 4)
                    resume.restart();
                else
                    root.failed = true;
                return;
            }
            // A PipeWire too old for the crossing graph: the plain chain.
            if (root.crossing) {
                root.plain = true;
                Qt.callLater(root.start);
            } else {
                root.failed = true;
            }
        }
    }

    // ── The game's own preset
    // With eqGameAuto, a recognized game plays its kind's preset; when it
    // closes, the preset you had comes back, unless you chose another one
    // while it ran.
    readonly property string gamePreset: Settings.o.eqGameAuto && Games.present ? Games.genre : ""
    onGamePresetChanged: root.followGame()
    function followGame() {
        if (ShellState.retired)
            return;
        const want = root.gamePreset;
        if (want !== "" && Presets.byKey(want)) {
            if (Settings.o.eqGamePreset === "")
                Settings.o.eqBeforeGame = Settings.o.eqPreset;
            // The one it plays already, or another you picked over it since.
            if (Settings.o.eqPreset !== want && Settings.o.eqGamePreset !== want)
                root.applyPreset(want);
            Settings.o.eqGamePreset = want;
        } else if (Settings.o.eqGamePreset !== "") {
            if (Settings.o.eqPreset === Settings.o.eqGamePreset && Settings.o.eqBeforeGame !== "")
                root.applyPreset(Settings.o.eqBeforeGame);
            Settings.o.eqGamePreset = "";
            Settings.o.eqBeforeGame = "";
        }
    }
    // Windows are listed a moment after the shell starts: a game that ended
    // while the shell was down gives your preset back only after that.
    Timer {
        interval: 4000
        running: true
        onTriggered: root.followGame()
    }

    // Quickshell leaves a process running when the shell is reloaded or
    // another bar style takes over: this one stops with the shell.
    // On a reload the filter is left running: the next shell finds the same
    // graph and keeps it (see the chain), so the sound does not move off the
    // EQ sink and back. Turning the EQ off still stops it.

    Component.onCompleted: {
        // A crash while the EQ was on leaves the output pointing at it.
        if (Settings.o.eqEnabled && Settings.o.eqRestoreSink !== "")
            root.target = Settings.o.eqRestoreSink;
        Qt.callLater(root.begin);
    }
}
