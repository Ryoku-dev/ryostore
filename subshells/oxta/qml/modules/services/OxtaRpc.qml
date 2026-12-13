pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import shell.services as Ryoku

// The Ryoku sources behind BackendService. Ambxst's QML asked its Go daemon for
// these methods and topics; each entry answers in the daemon's JSON shape from
// a Ryoku service, so the clients that call BackendService stay as upstream
// wrote them. Methods with no Ryoku source answer with an error naming the
// gap; methods not in this table are refused by BackendService.
Singleton {
    id: root

    // ---- topics: the daemon services Ambxst subscribes to ----------------------

    // A known topic with no Ryoku source never publishes: `notify` carried the
    // `ambxst notify` CLI, which Ryoku does not ship.
    readonly property var topics: ["caffeine", "gamemode", "nightlight", "powerprofile",
        "network", "systemmonitor", "clipboard", "notify"]

    // The current state of a topic, as the daemon's first event after subscribing.
    function snapshot(topic) {
        switch (topic) {
        case "caffeine": return [["caffeine.state", root.caffeineState()]];
        case "gamemode": return [["gamemode.state", root.gamemodeState()]];
        case "nightlight": return [["nightlight.state", root.nightlightState()]];
        case "powerprofile": return [["powerprofile.state", root.powerprofileState()]];
        case "network": return [["network.state", root.networkState()]];
        case "systemmonitor": return [["systemmonitor.static", root.systemStatic()], ["systemmonitor", root.systemSample()]];
        default: return [];
        }
    }

    // Topics a live subscriber is listening to; Sysinfo and the clipboard
    // reader only run while someone watches.
    property var watched: ({})
    function setWatched(topic, on) {
        const next = Object.assign({}, root.watched);
        next[topic] = on;
        root.watched = next;
        if (topic === "systemmonitor") {
            Ryoku.Sysinfo.setActive("oxta-systemmonitor", on);
            Ryoku.StatsFeed.setActive("oxta-systemmonitor", on);
        }
        if (topic === "clipboard" && on)
            Ryoku.Clipboard.wake();
    }

    function publish(topic, event, data) {
        BackendService.publish(topic, event, data);
    }

    function caffeineState() { return { inhibit: Ryoku.Flags.keepAwake === true }; }
    function gamemodeState() { return { enabled: Ryoku.Flags.gameMode === true }; }
    function nightlightState() { return { active: Ryoku.Nightlight.on === true, temp: Ryoku.Nightlight.temperature }; }
    function powerprofileState() {
        return {
            available: Ryoku.PowerProfiles.available,
            backend: Ryoku.PowerProfiles.available ? "power-profiles-daemon" : "",
            profile: Ryoku.PowerProfiles.profile,
            profiles: Ryoku.PowerProfiles.profiles
        };
    }

    function networkState() {
        const wifi = Ryoku.Network.wifi || {};
        const connectivity = String(wifi.connectivity || "Disconnected").toLowerCase();
        let status = "disconnected";
        if (wifi.enabled !== true)
            status = "disabled";
        else if (connectivity.indexOf("connecting") >= 0)
            status = "connecting";
        else if (connectivity.indexOf("limited") >= 0 || connectivity.indexOf("portal") >= 0)
            status = "limited";
        else if (connectivity.indexOf("connected") >= 0 && connectivity.indexOf("dis") < 0)
            status = "connected";
        return {
            wifi: wifi.present === true,
            ethernet: Ryoku.Network.wired?.present === true
                && String(Ryoku.Network.wired.connectivity || "").toLowerCase() === "connected",
            wifi_enabled: wifi.enabled === true,
            wifi_status: status,
            network_name: wifi.ssid || "",
            strength: wifi.strength || 0
        };
    }

    function accessPoints() {
        return (Ryoku.Network.accessPoints || []).map(ap => ({
            ssid: ap.ssid || "",
            bssid: ap.bssid || "",
            frequency: ap.frequency || 0,
            strength: ap.strength || 0,
            security: ap.security || "",
            active: ap.active === true,
            saved: ap.saved === true
        }));
    }

    function systemStatic() {
        const monitor = Ryoku.Sysinfo.monitor;
        return {
            cpu_model: monitor.cpuName || "",
            gpu_names: Ryoku.StatsFeed.gpuAvailable ? ["GPU"] : [],
            gpu_vendors: Ryoku.StatsFeed.gpuAvailable ? [""] : [],
            gpu_count: Ryoku.StatsFeed.gpuAvailable ? 1 : 0,
            disk_types: ({})
        };
    }

    function systemSample() {
        const monitor = Ryoku.Sysinfo.monitor;
        const kib = 1024 * 1024; // GiB -> KiB, the daemon's RAM unit
        const total = Math.round((monitor.memoryTotalGiB || 0) * kib);
        const used = Math.round((monitor.memoryUsedGiB || 0) * kib);
        const diskTotal = Ryoku.StatsFeed.diskTotalGiB || 0;
        return {
            cpu: { usage: monitor.cpuPercent || 0, temp: monitor.cpuTempAvailable ? Math.round(monitor.cpuTemp) : -1 },
            ram: { usage: monitor.memoryPercent || 0, total: total, used: used, available: Math.max(0, total - used) },
            disk: { usage: diskTotal > 0 ? { "/": 100 * (Ryoku.StatsFeed.diskUsedGiB || 0) / diskTotal } : ({}) },
            gpu: Ryoku.StatsFeed.gpuAvailable
                ? { usages: [Ryoku.StatsFeed.gpuPct || 0], temps: [Math.round(Ryoku.StatsFeed.gpuTempC || 0)] }
                : { usages: [], temps: [] }
        };
    }

    // The daemon's weather.get payload (open-meteo's shape, Celsius) from Ryoku Weather.
    function weatherPayload() {
        const w = Ryoku.Weather;
        if (!w.available)
            return { error: w.errorText || "Ryoku weather is " + w.status };
        const current = w.current;
        // Ryoku publishes the reading in the user's unit; tempC is the reference.
        const celsius = typeof current.tempC === "number" ? current.tempC : current.temp;
        const fahrenheit = Math.abs(current.temp - Math.round(celsius)) > 1;
        const toC = v => fahrenheit ? (v - 32) * 5 / 9 : v;
        const today = new Date();
        const iso = offset => {
            const d = new Date(today.getFullYear(), today.getMonth(), today.getDate() + offset);
            const p = n => (n < 10 ? "0" : "") + n;
            return d.getFullYear() + "-" + p(d.getMonth() + 1) + "-" + p(d.getDate());
        };
        const days = w.daily || [];
        return {
            current_weather: {
                temperature: celsius,
                weathercode: current.code,
                windspeed: current.windValue || 0,
                is_day: current.isDay ? 1 : 0
            },
            daily: {
                time: days.map((d, i) => iso(i)),
                weathercode: days.map(d => d.code),
                temperature_2m_max: days.map(d => toC(d.hi)),
                temperature_2m_min: days.map(d => toC(d.lo)),
                sunrise: days.map((d, i) => iso(i) + "T" + (i === 0 ? (current.sunrise || "") : "")),
                sunset: days.map((d, i) => iso(i) + "T" + (i === 0 ? (current.sunset || "") : ""))
            }
        };
    }

    function clipboardList() {
        return (Ryoku.Clipboard.entries || []).map(e => ({
            id: e.id,
            preview: e.preview || "",
            mime_type: e.mime || "",
            is_image: e.kind === "image" ? 1 : 0,
            content_hash: String(e.id),
            size: e.size || 0,
            created_at: e.at || 0,
            pinned: e.starred === true ? 1 : 0,
            alias: "",
            display_index: null,
            thumb: e.thumb || ""
        }));
    }

    function clipboardEntry(id) {
        return (Ryoku.Clipboard.entries || []).find(e => String(e.id) === String(id)) ?? null;
    }

    function gap(method, why) {
        return "0xta: " + method + " has no Ryoku source (" + why + ")";
    }

    // Network connects answer when Ryoku's daemon replies.
    property var pendingConnects: ({})
    Connections {
        target: Ryoku.Network
        function onReplied(id, ok, error) {
            const reply = root.pendingConnects[id];
            if (!reply)
                return;
            delete root.pendingConnects[id];
            reply(ok ? { success: true } : null, ok ? "" : (error || "connect failed"));
        }
    }

    // ---- the method table --------------------------------------------------------
    // Each entry: (params, reply) where reply(result, error).
    readonly property var methods: ({
        "caffeine.get": (p, reply) => reply(root.caffeineState()),
        "caffeine.set": (p, reply) => { Ryoku.Flags.keepAwake = p.inhibit === true; reply(root.caffeineState()); },

        "gamemode.get": (p, reply) => reply(root.gamemodeState()),
        "gamemode.set": (p, reply) => { Ryoku.Flags.gameMode = p.enabled === true; reply(root.gamemodeState()); },
        "gamemode.toggle": (p, reply) => { Ryoku.Flags.gameMode = !Ryoku.Flags.gameMode; reply(root.gamemodeState()); },

        "nightlight.get": (p, reply) => reply(root.nightlightState()),
        "nightlight.toggle": (p, reply) => { Ryoku.Nightlight.toggle(); reply(root.nightlightState()); },
        "nightlight.set": (p, reply) => {
            if (p.temp !== undefined)
                Ryoku.Nightlight.setTemperature(Number(p.temp));
            if (p.enabled !== undefined)
                Ryoku.Nightlight.setEnabled(p.enabled === true, Ryoku.Nightlight.temperature);
            reply(root.nightlightState());
        },

        "powerprofile.current": (p, reply) => reply(root.powerprofileState()),
        "powerprofile.available": (p, reply) => reply(root.powerprofileState()),
        "powerprofile.set": (p, reply) => { Ryoku.PowerProfiles.setProfile(String(p.profile || "")); reply(root.powerprofileState()); },

        "network.status": (p, reply) => reply(root.networkState()),
        "network.networks": (p, reply) => reply(root.accessPoints()),
        "network.enable": (p, reply) => { Ryoku.Network.setWifiEnabled(p.enabled === true); reply(root.networkState()); },
        "network.disconnect": (p, reply) => { Ryoku.Network.disconnectWifi(); reply({ success: true }); },
        "network.connect": (p, reply) => {
            const ssid = String(p.ssid || "");
            const ap = root.accessPoints().find(a => a.ssid === ssid);
            const secured = ap && ap.security !== "" && ap.security !== "--";
            if (!p.password && secured && !ap.saved) {
                reply({ need_password: true });
                return;
            }
            const id = Ryoku.Network.connectWifi(ssid, String(p.password || ""), ap ? ap.bssid : "", false);
            const next = Object.assign({}, root.pendingConnects);
            next[id] = reply;
            root.pendingConnects = next;
        },

        "systemmonitor.configure": (p, reply) => reply({ ok: true }),

        "weather.get": (p, reply) => reply(root.weatherPayload()),

        "clipboard.list": (p, reply) => reply(root.clipboardList()),
        "clipboard.getContent": (p, reply) => {
            const entry = root.clipboardEntry(p.id);
            if (!entry)
                reply(null, "0xta: clipboard entry " + p.id + " is gone");
            else
                reply({ content: entry.preview || "" }); // Ryoku frames carry the preview text only
        },
        "clipboard.copy": (p, reply) => { Ryoku.Clipboard.copy(Number(p.id)); reply({ ok: true }); },
        "clipboard.delete": (p, reply) => { Ryoku.Clipboard.del(Number(p.id)); reply({ ok: true }); },
        "clipboard.clear": (p, reply) => { Ryoku.Clipboard.clear(); reply({ ok: true }); },
        "clipboard.togglePin": (p, reply) => {
            const entry = root.clipboardEntry(p.id);
            if (!entry) {
                reply(null, "0xta: clipboard entry " + p.id + " is gone");
                return;
            }
            Ryoku.Clipboard.star(Number(p.id), entry.starred !== true);
            reply({ pinned: entry.starred !== true });
        },
        "clipboard.imagePath": (p, reply) => {
            const entry = root.clipboardEntry(p.id);
            if (!entry || !entry.thumb)
                reply(null, root.gap("clipboard.imagePath", "no picture for this entry"));
            else
                reply({ path: entry.thumb });
        },
        "clipboard.copyText": (p, reply) => { Quickshell.clipboardText = String(p.text ?? ""); reply({ ok: true }); },
        "clipboard.setAlias": (p, reply) => reply(null, root.gap("clipboard.setAlias", "Ryoku's history has no aliases")),
        "clipboard.reorder": (p, reply) => reply(null, root.gap("clipboard.reorder", "Ryoku's history keeps arrival order")),
        "clipboard.swap": (p, reply) => reply(null, root.gap("clipboard.swap", "Ryoku's history keeps arrival order")),
        "clipboard.dataUrl": (p, reply) => reply(null, root.gap("clipboard.dataUrl", "use clipboard.imagePath")),
        "clipboard.copyFile": (p, reply) => reply(null, root.gap("clipboard.copyFile", "Ryoku copies history entries only")),
        "clipboard.liveMimes": (p, reply) => reply(null, root.gap("clipboard.liveMimes", "the AI assistant is not ported")),
        "clipboard.liveContent": (p, reply) => reply(null, root.gap("clipboard.liveContent", "the AI assistant is not ported")),
        "clipboard.setTmpMode": (p, reply) => reply(null, root.gap("clipboard.setTmpMode", "Ryoku's clipboard daemon owns storage")),
        "clipboard.emojiType": (p, reply) => {
            Quickshell.clipboardText = String(p.emoji ?? "");
            reply(null, root.gap("clipboard.emojiType", "copied; Ryoku does not type into other windows"));
        },
        "linkpreview.fetch": (p, reply) => reply({ error: root.gap("linkpreview.fetch", "no link-preview service"), url: p.url })
    })

    // ---- feeds ----------------------------------------------------------------------
    Connections {
        target: Ryoku.Flags
        function onKeepAwakeChanged() { root.publish("caffeine", "caffeine.state", root.caffeineState()); }
        function onGameModeChanged() { root.publish("gamemode", "gamemode.state", root.gamemodeState()); }
    }
    Connections {
        target: Ryoku.Nightlight
        function onOnChanged() { root.publish("nightlight", "nightlight.state", root.nightlightState()); }
        function onTemperatureChanged() { root.publish("nightlight", "nightlight.state", root.nightlightState()); }
    }
    Connections {
        target: Ryoku.PowerProfiles
        function onProfileChanged() { root.publish("powerprofile", "powerprofile.state", root.powerprofileState()); }
        function onProfilesChanged() { root.publish("powerprofile", "powerprofile.state", root.powerprofileState()); }
    }
    Connections {
        target: Ryoku.Network
        function onWifiChanged() { root.publish("network", "network.state", root.networkState()); }
        function onWiredChanged() { root.publish("network", "network.state", root.networkState()); }
    }
    Connections {
        target: Ryoku.Clipboard
        enabled: root.watched["clipboard"] === true
        function onEntriesChanged() { root.publish("clipboard", "clipboard.refresh", {}); }
    }
    Timer {
        interval: 1500
        repeat: true
        running: root.watched["systemmonitor"] === true
        onTriggered: root.publish("systemmonitor", "systemmonitor", root.systemSample())
    }
}
