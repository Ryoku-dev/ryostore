pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import "../common"

// The mixer: every program playing sound, with its own volume and the
// device it plays on; the output and input devices; moving one program to
// another device. Volumes and the default devices go through Quickshell's
// PipeWire binding. A move sets the program's target in PipeWire's default
// metadata, as pavucontrol does through pipewire-pulse, and WirePlumber
// re-links it; clearing the target lets it follow the default again.
//
// Nothing is bound while no view shows the mixer (use(true) / use(false)).
Singleton {
    id: root

    property int users: 0
    // On as soon as a view asks; off only a while after the last one goes,
    // so flipping through panels does not bind and unbind every PipeWire
    // node each time. Quickshell 0.3.2 crashed once on that churn (a node's
    // info arriving while the control center opened and closed in a second).
    property bool active: false
    // The per-program meters start only once the mixer has been on for a
    // moment: a panel opened and closed at once never creates them. Each is
    // a capture stream of its own, so they are off unless Settings → Sound
    // → Level meters turns them on.
    property bool metersOn: false

    readonly property var nodes: Pipewire.nodes.values
    readonly property var sinks: root.nodes.filter(n => n.audio && n.isSink && !n.isStream)
    readonly property var sources: root.nodes.filter(n => n.audio && !n.isSink && !n.isStream && !String(n.name).endsWith(".monitor"))
    // Programs that play. Quickshell counts a playing program as a sink
    // (AudioOutStream) and a recording one (cava, a call's microphone) as a
    // source, so isSink is what tells them apart.
    readonly property var streams: root.nodes.filter(n => n.audio && n.isStream && n.isSink && !root.isOwn(n))
    // The same, one for each program: a call opens a sound of its own for
    // every voice that comes or goes, and a browser one for every tab, but it
    // is one program, with one volume. The keys, in the order they came; a
    // view shows mainOf(key) and the rest follow it.
    readonly property var groups: {
        const all = Object.create(null);
        for (const n of root.streams) {
            // It has not said yet whose it is: a moment later.
            if (!root.waited[n.id] && Object.keys(n.properties ?? {}).length === 0)
                continue;
            const k = root.groupKey(n);
            (all[k] = all[k] ?? []).push(n);
        }
        return all;
    }
    property var waited: ({})
    property var programs: []
    // key → the node that stands for the program, kept as long as it lives:
    // the sound of somebody leaving does not take its place.
    property var mains: ({})
    onGroupsChanged: {
        const now = Object.keys(root.groups), mains = {};
        for (const k of now) {
            const list = root.groups[k], old = root.mains[k];
            mains[k] = list.includes(old) ? old : list[0];
        }
        root.mains = mains;
        const kept = {};
        for (const n of root.streams)
            if (root.followed[n.id])
                kept[n.id] = true;
        root.followed = kept;
        // What it says of itself may come a moment after it does.
        late.tries = 0;
        late.restart();
        const next = root.programs.filter(k => now.includes(k)).concat(now.filter(k => !root.programs.includes(k)));
        if (next.join("\n") !== root.programs.join("\n"))
            root.programs = next;
    }
    Timer {
        id: late
        interval: 250
        property int tries: 0
        onTriggered: {
            if (!root.active)
                return;
            const mute = root.streams.filter(n => !root.waited[n.id] && Object.keys(n.properties ?? {}).length === 0);
            if (mute.length > 0) {
                const next = {};
                for (const n of root.streams)
                    if (root.waited[n.id] || mute.includes(n))
                        next[n.id] = true;
                root.waited = next;
            }
            // Those already there when you look stay as they are.
            if (!root.settled) {
                root.streams.forEach(n => root.followed[n.id] = true);
                root.settled = true;
                return;
            }
            Object.keys(root.groups).forEach(k => root.groups[k].forEach(n => root.follow(n, root.mains[k])));
            // Some say how loud they are only later.
            if (late.tries < 8 && root.streams.some(n => !root.followed[n.id] && !((n.audio?.volumes?.length ?? 0) > 0))) {
                late.tries++;
                late.restart();
            }
        }
    }
    function mainOf(key) {
        return root.mains[key] ?? null;
    }
    function groupOf(n) {
        const list = root.groups[root.groupKey(n)];
        return list?.includes(n) ? list : n ? [n] : [];
    }
    // What runs many programs (Wine, Java, Python, Electron) says nothing by
    // its own name; there the program's does.
    function groupKey(n) {
        const p = n?.properties ?? {};
        const bin = String(p["application.process.binary"] ?? "").toLowerCase(), name = String(p["application.name"] ?? "").toLowerCase();
        if (bin !== "" && !/^(wine.*|proton.*|java|python[\d.]*|electron\d*|node|mono|sh|bash|pw-.*|gst-.*|aplay|paplay)$/.test(bin))
            return bin;
        // Several programs on one Electron that all say they are Chromium.
        if (/^electron\d*$/.test(bin) && /^(chromium.*|chrome|electron)?$/.test(name))
            return bin + " " + String(p["application.process.id"] ?? name);
        return (bin + " " + name).trim() || String(n?.name ?? "");
    }
    // One that joins comes in as loud as the program is, once; the two you
    // find apart when you first look stay so until you move them.
    // By PipeWire's number, and let go with the sound. Not a WeakSet: Qt
    // 6.12 reads the ones already collected and brings the shell down.
    property var followed: ({})
    property bool settled: false
    function follow(n, main) {
        if (n === main || root.followed[n.id] || !n.audio || !main.audio || !((n.audio.volumes?.length ?? 0) > 0) || !((main.audio.volumes?.length ?? 0) > 0))
            return;
        root.followed[n.id] = true;
        if (Math.abs(n.audio.volume - main.audio.volume) > 0.005)
            n.audio.volume = main.audio.volume;
        if (n.audio.muted !== main.audio.muted)
            n.audio.muted = main.audio.muted;
    }
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    // Stream → the device it plays on now, from the live links.
    property var routes: new Map()

    // Per-program meters load from here; a Quickshell without peak
    // monitors fails this one file and the mixer simply shows no meters.
    readonly property url peakUrl: Qt.resolvedUrl("PeakTap.qml")

    function use(on) {
        root.users = Math.max(0, root.users + (on ? 1 : -1));
        if (root.users > 0) {
            letGo.stop();
            root.active = true;
        } else {
            letGo.restart();
        }
    }

    Timer {
        id: letGo
        interval: 2500
        onTriggered: if (root.users === 0)
            root.active = false
    }
    onActiveChanged: {
        root.settled = false;
        if (root.active) {
            late.restart();
            meterDelay.restart();
        } else {
            meterDelay.stop();
            root.metersOn = false;
        }
    }
    // Turning the meters on or off in the settings takes effect at once.
    readonly property bool metersWanted: Settings.o.peakMeters
    onMetersWantedChanged: root.metersOn = root.metersWanted && root.active && root.users > 0
    Timer {
        id: meterDelay
        interval: 700
        onTriggered: root.metersOn = root.active && root.users > 0 && Settings.o.peakMeters
    }

    // SparkFrost's own equalizer output is plumbing, not a program.
    // The shell's own streams are not programs: the EQ's output, and the
    // level meters Quickshell opens (the hearing dose, the reactive effects),
    // which PipeWire lists as "Quickshell Peak Detect" recordings.
    function isOwn(n) {
        const name = String(n?.name ?? "");
        return name.startsWith("effect_output.sparkfrost") || String(n?.properties?.["application.name"] ?? "") === "Quickshell Peak Detect" || (name === "quickshell" && String(n?.properties?.["media.name"] ?? "") === "Peak detect");
    }

    // An output device never above the highest volume (Hearing.qml); a
    // program's own volume is relative to its device and stays free.
    function setVolume(n, v) {
        if (!n?.audio)
            return;
        const top = n.isSink && !n.isStream ? Audio.maxVolume : 1.5, to = Math.max(0, Math.min(top, v));
        for (const one of n.isStream ? root.groupOf(n) : [n])
            if (one.audio) {
                one.audio.muted = false;
                one.audio.volume = to;
            }
    }
    function toggleMute(n) {
        if (!n?.audio)
            return;
        const to = !n.audio.muted;
        for (const one of n.isStream ? root.groupOf(n) : [n])
            if (one.audio)
                one.audio.muted = to;
    }
    function setDefaultSink(n) {
        if (n)
            Pipewire.preferredDefaultAudioSink = n;
    }
    function setDefaultSource(n) {
        if (n)
            Pipewire.preferredDefaultAudioSource = n;
    }

    // Send one program to a device; null lets it follow the default again.
    function move(stream, device) {
        root.groupOf(stream).forEach(n => root.moveOne(n, device));
    }
    function moveOne(stream, device) {
        if (!stream)
            return;
        const id = String(stream.id);
        if (!device) {
            Quickshell.execDetached(["sh", "-c", "pw-metadata -n default -d \"$1\" target.object >/dev/null; pw-metadata -n default -d \"$1\" target.node >/dev/null", "sh", id]);
            return;
        }
        const serial = device.properties?.["object.serial"];
        if (serial !== undefined && serial !== null && String(serial) !== "")
            Quickshell.execDetached(["sh", "-c", "pw-metadata -n default -d \"$1\" target.node >/dev/null 2>&1; exec pw-metadata -n default \"$1\" target.object \"$2\" Spa:Id", "sh", id, String(serial)]);
        else
            Quickshell.execDetached(["sh", "-c", "pw-metadata -n default -d \"$1\" target.node >/dev/null 2>&1; exec pw-metadata -n default \"$1\" target.object \"$2\"", "sh", id, String(device.name)]);
    }

    // The name a program's own picture is kept under.
    function programKey(n) {
        const p = n?.properties ?? {};
        return String(p["application.process.binary"] || p["application.name"] || n?.name || "").toLowerCase();
    }
    // The picture or GIF you chose for a program, as a URL, or "".
    function customArt(n) {
        const path = String(Settings.o.programArt?.[root.programKey(n)] ?? "");
        if (path === "")
            return "";
        return path.startsWith("/") ? "file://" + path.split("/").map(encodeURIComponent).join("/") : path;
    }
    function hasCustomArt(n) {
        return root.customArt(n) !== "";
    }
    // Keep a picture for a program; "" forgets it.
    function setCustomArt(n, path) {
        const key = root.programKey(n);
        if (key === "")
            return;
        const all = Object.assign({}, Settings.o.programArt ?? {});
        if (path === "")
            delete all[key];
        else
            all[key] = path;
        Settings.o.programArt = all;
    }

    function routeOf(stream) {
        return stream ? (root.routes.get(stream) ?? null) : null;
    }

    // Some programs name their sound after a library (Discord says
    // "WEBRTC VoiceEngine"); then the program's own file name says more.
    function appName(n) {
        const p = n?.properties ?? {};
        const name = String(p["application.name"] ?? "");
        const bin = String(p["application.process.binary"] ?? "");
        const vague = name === "" || /^(webrtc ?voiceengine|alsa plug-in|audio ?stream|playback|output|pulseaudio|pipewire)/i.test(name);
        return (vague ? (bin || name) : name) || n?.description || n?.nickname || n?.name || I18n.t("program");
    }
    // What the program is playing, when it says (a song, a tab, a file).
    function mediaName(n) {
        const p = n?.properties ?? {};
        const m = String(p["media.name"] ?? "");
        const app = root.appName(n);
        if (Privacy.media || m === "" || m === app || /^(playback|play ?stream|audio ?stream|output|audio|webrtc.*)$/i.test(m))
            return "";
        return m;
    }
    function appIcon(n) {
        const p = n?.properties ?? {};
        const tries = [p["application.icon-name"], p["application.process.binary"], String(p["application.name"] ?? "").toLowerCase()];
        for (const name of tries) {
            if (!name)
                continue;
            const path = Quickshell.iconPath(String(name), true);
            if (path)
                return path;
        }
        return "";
    }

    // Bluetooth gear is often named after its owner.
    function deviceName(n) {
        if (Privacy.on && String(n?.name ?? "").startsWith("bluez"))
            return "Bluetooth";
        return n?.description || n?.nickname || n?.name || "";
    }
    // Short enough for a chip: drops the words every card repeats.
    function shortName(n) {
        let s = root.deviceName(n);
        s = s.replace(/High Definition Audio Controller/i, "HDA").replace(/\bHD Audio Controller\b/i, "HDA").replace(/\b(Analog|Digital) Stereo\b/i, "").replace(/\b(Analog|Digital) Surround [0-9.]+\b/i, "").replace(/\bStereo\b/i, "").replace(/\s+/g, " ").trim();
        if (s === "")
            s = root.deviceName(n);
        return s.length > 26 ? s.slice(0, 25).trim() + "…" : s;
    }
    function kind(n) {
        const p = n?.properties ?? {};
        const name = String(n?.name ?? "").toLowerCase();
        const ff = String(p["device.form-factor"] ?? "").toLowerCase();
        const bus = String(p["device.bus"] ?? p["device.api"] ?? "").toLowerCase();
        if (name.startsWith("effect_input.sparkfrost"))
            return "eq";
        if (name.startsWith("bluez") || bus.includes("blue"))
            return "bluetooth";
        if (ff === "headphone" || ff === "headset" || name.includes("headphone") || name.includes("headset"))
            return "headphones";
        if (name.includes("hdmi") || name.includes("displayport") || ff === "tv")
            return "screen";
        return n?.isSink ? "speaker" : "mic";
    }
    function kindIcon(n) {
        return ({
                "eq": "equalizer",
                "bluetooth": "bluetooth",
                "headphones": "headphones",
                "screen": "monitor",
                "speaker": "speaker",
                "mic": "mic"
            })[root.kind(n)] ?? "speaker";
    }

    function refreshRoutes() {
        const r = new Map();
        for (let i = 0; i < trackers.count; i++) {
            const t = trackers.objectAt(i);
            if (!t?.node)
                continue;
            const groups = t.linkGroups;
            for (let j = 0; j < (groups?.length ?? 0); j++) {
                const g = groups[j];
                if (g?.source && g.target === t.node)
                    r.set(g.source, t.node);
            }
        }
        root.routes = r;
    }

    // Every audio node while the mixer is on. Whether a node carries audio
    // is known before it is bound; the lists above also read properties
    // that only binding fills in, and feeding them back here made a binding
    // loop (seen in the log right before the PipeWire crashes).
    SafeTracker {
        objects: root.active ? root.nodes.filter(n => n.audio) : []
    }

    // Quickshell follows a node's links on the side it receives on, so what
    // plays where is read from the devices, not from the programs.
    Instantiator {
        id: trackers
        model: root.active ? root.sinks : []
        onObjectAdded: root.refreshRoutes()
        onObjectRemoved: root.refreshRoutes()

        delegate: PwNodeLinkTracker {
            required property var modelData
            node: modelData
            onLinkGroupsChanged: root.refreshRoutes()
        }
    }
}
