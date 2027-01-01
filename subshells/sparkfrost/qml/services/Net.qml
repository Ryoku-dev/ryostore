pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// NetworkManager state through nmcli (or what the kernel says without it),
// link speed from sysfs, DNS presets and a small speed test against Cloudflare.
Singleton {
    id: root

    property string device: ""
    property string type: ""        // "ethernet" | "wifi" | ""
    property string connection: ""
    property bool connected: false
    property string ip: ""
    property string gateway: ""
    property string ssid: ""
    property int signal: 0
    property int linkSpeed: 0       // Mbit/s
    property bool wifiEnabled: true
    // A Wi-Fi card exists (a desktop on a cable often has none).
    property bool hasWifi: false
    // Tunnels that are up: Tailscale, WireGuard, VPNs. Names only.
    property var vpns: []
    property string dnsProvider: "dhcp"   // dhcp | cloudflare | google | quad9 | custom
    property string dnsServers: ""

    property bool testing: false
    property string testStep: ""    // ping | down | up | done | error
    property real ping: 0           // ms
    property real down: 0           // Mbit/s
    property real up: 0             // Mbit/s

    property int watchers: 0
    readonly property var dnsPresets6: ({
            "cloudflare": "2606:4700:4700::1111 2606:4700:4700::1001",
            "google": "2001:4860:4860::8888 2001:4860:4860::8844",
            "quad9": "2620:fe::fe 2620:fe::9"
        })
    readonly property var dnsPresets: ({
            "cloudflare": "1.1.1.1 1.0.0.1",
            "google": "8.8.8.8 8.8.4.4",
            "quad9": "9.9.9.9 149.112.112.112"
        })

    function watch(on) {
        root.watchers = Math.max(0, root.watchers + (on ? 1 : -1));
        if (on)
            root.refresh();
    }

    // nmcli -t escapes ':' inside values as '\:'
    function fields(line) {
        const out = [];
        let cur = "";
        for (let i = 0; i < line.length; i++) {
            const c = line[i];
            if (c === "\\" && i + 1 < line.length) {
                cur += line[++i];
            } else if (c === ":") {
                out.push(cur);
                cur = "";
            } else {
                cur += c;
            }
        }
        out.push(cur);
        return out;
    }

    // nmcli speaks the system's language; the words read here are English.
    function nm(...args) {
        return ["env", "-u", "LC_ALL", "-u", "LANGUAGE", "LC_MESSAGES=C", "nmcli"].concat(args);
    }
    // Without NetworkManager (systemd-networkd, iwd, connman, dhcpcd) the
    // kernel still says which way out it uses. Nothing is sent: `ip route
    // get` only looks the address up.
    property bool managed: true
    function plain() {
        kernel.run(["sh", "-c", "r=$(ip -4 route get 1.1.1.1 2>/dev/null | head -n1); [ -n \"$r\" ] || r=$(ip -6 route get 2606:4700:4700::1111 2>/dev/null | head -n1); echo \"$r\"; d=${r#* dev }; d=${d%% *}; [ -n \"$d\" ] && [ -d \"/sys/class/net/$d/wireless\" ] && { echo wifi; iw dev \"$d\" link 2>/dev/null; }; true"], text => {
            const lines = String(text).split("\n");
            const pick = word => (lines[0].match(new RegExp(" " + word + " (\\S+)")) ?? [])[1] ?? "";
            root.device = pick("dev");
            root.connected = root.device !== "" && root.device !== "lo";
            root.gateway = pick("via");
            root.ip = pick("src");
            root.type = !root.connected ? "" : lines[1] === "wifi" ? "wifi" : "ethernet";
            root.connection = "";
            const link = lines.slice(2).join("\n");
            root.ssid = (link.match(/SSID: (.+)/) ?? [])[1] ?? "";
            const dbm = Number((link.match(/signal: (-?\d+)/) ?? [])[1] ?? NaN);
            root.signal = isNaN(dbm) ? 0 : Math.max(0, Math.min(100, 2 * (dbm + 100)));
            speedFile.path = "/sys/class/net/" + (root.device || "lo") + "/speed";
            speedFile.reload();
            const s = Number(speedFile.text().trim());
            root.linkSpeed = s > 0 ? s : 0;
        });
    }

    function refresh() {
        devices.run(root.nm("-t", "-f", "DEVICE,TYPE,STATE,CONNECTION,CON-UUID", "device"), text => {
            if (String(text).trim() === "") {
                root.managed = false;
                root.plain();
                return;
            }
            root.managed = true;
            let found = null, wifiCard = false;
            const tunnels = [];
            for (const line of String(text).split("\n")) {
                const f = root.fields(line);
                if (f.length >= 4 && /^(tun|wireguard|vpn)$/.test(f[1]) && f[2].startsWith("connected"))
                    tunnels.push(f[0]);
                if (f.length >= 2 && f[1] === "wifi")
                    wifiCard = true;
                if (f.length < 4 || !/^(ethernet|wifi)$/.test(f[1]))
                    continue;
                if (f[2].startsWith("connected") && (!found || (found.type === "wifi" && f[1] === "ethernet")))
                    found = {
                        dev: f[0],
                        type: f[1],
                        // Two may have the same name.
                        conn: f[4] || f[3]
                    };
            }
            root.hasWifi = wifiCard;
            root.vpns = tunnels;
            root.connected = found !== null;
            root.device = found?.dev ?? "";
            root.type = found?.type ?? "";
            root.connection = found?.conn ?? "";
            if (found) {
                root.details();
            } else {
                root.ip = root.gateway = root.ssid = root.dnsServers = "";
                root.dnsProvider = "dhcp";
                root.signal = root.linkSpeed = 0;
            }
        });
        radio.run(root.nm("radio", "wifi"), text => root.wifiEnabled = String(text).trim() === "enabled");
    }

    function details() {
        // An answer about a connection that is gone meanwhile is not taken.
        const dev = root.device, conn = root.connection, gone = () => dev !== root.device || conn !== root.connection;
        info.run(root.nm("-t", "-f", "IP4.ADDRESS,IP4.GATEWAY", "device", "show", root.device), text => {
            if (gone())
                return;
            let ip = "", gateway = "";
            for (const line of String(text).split("\n")) {
                const f = root.fields(line);
                if (f[0] === "IP4.ADDRESS[1]")
                    ip = (f[1] ?? "").split("/")[0];
                if (f[0] === "IP4.GATEWAY")
                    gateway = f[1] ?? "";
            }
            root.ip = ip;
            root.gateway = gateway;
        });
        speedFile.path = "/sys/class/net/" + root.device + "/speed";
        speedFile.reload();
        const s = Number(speedFile.text().trim());
        root.linkSpeed = s > 0 ? s : 0;
        if (root.type === "wifi") {
            wifi.run(root.nm("-t", "-f", "IN-USE,SSID,SIGNAL,RATE", "device", "wifi", "list", "--rescan", "no"), text => {
                if (gone())
                    return;
                for (const line of String(text).split("\n")) {
                    const f = root.fields(line);
                    if (f[0] === "*") {
                        root.ssid = f[1];
                        root.signal = Number(f[2]);
                        root.linkSpeed = parseInt(f[3]) || root.linkSpeed;
                    }
                }
            });
        }
        dns.run(root.nm("-t", "-f", "ipv4.dns,ipv4.ignore-auto-dns", "connection", "show", root.connection), text => {
            if (gone())
                return;
            let servers = "", ignore = false;
            for (const line of String(text).split("\n")) {
                const f = root.fields(line);
                if (f[0] === "ipv4.dns")
                    servers = (f[1] ?? "").split(",").join(" ").trim();
                if (f[0] === "ipv4.ignore-auto-dns")
                    ignore = f[1] === "yes";
            }
            root.dnsServers = servers;
            if (!ignore || servers === "")
                root.dnsProvider = "dhcp";
            else {
                const hit = Object.keys(root.dnsPresets).find(k => root.dnsPresets[k] === servers);
                root.dnsProvider = hit ?? "custom";
            }
        });
    }

    // The addresses in what was typed, as nmcli wants them; "" when there is
    // none or one is wrong: without any, no name would be found at all.
    function dnsOf(text) {
        const all = String(text ?? "").split(/[\s,;]+/).filter(a => a !== "");
        const good = a => /^\d{1,3}(\.\d{1,3}){3}$/.test(a) && a.split(".").every(n => Number(n) <= 255) && !a.startsWith("0.");
        return all.length > 0 && all.every(good) ? all.join(" ") : "";
    }

    // provider: dhcp | cloudflare | google | quad9 | custom (with servers)
    function setDns(provider, custom) {
        if (root.connection === "")
            return;
        const servers = provider === "custom" ? root.dnsOf(custom) : (root.dnsPresets[provider] ?? "");
        if (servers === "" && provider !== "dhcp")
            return;
        const auto = provider === "dhcp", conn = root.connection, dev = root.device;
        const set = (v, list) => root.nm("connection", "modify", conn, v + ".dns", list, v + ".ignore-auto-dns", auto ? "no" : "yes");
        // IPv6 in a call of its own: where it is turned off, NetworkManager
        // refuses it, and the first one still holds.
        apply.run(set("ipv4", servers), () => apply6.run(set("ipv6", root.dnsPresets6[provider] ?? ""), () => reapply.run(root.nm("device", "reapply", dev), () => root.details())));
    }

    function setWifi(on) {
        if (root.managed)
            flip.run(root.nm("radio", "wifi", on ? "on" : "off"), () => root.refresh());
    }

    function speedTest() {
        if (root.testing)
            return;
        root.testing = true;
        root.ping = 0;
        root.down = 0;
        root.up = 0;
        root.testStep = "ping";
        test.run(["curl", "-s", "-o", "/dev/null", "-w", "%{time_namelookup} %{time_connect}", "--max-time", "10", "https://speed.cloudflare.com/__down?bytes=0"], t => {
            const [asked, there] = String(t).split(" ").map(Number);
            root.ping = there > 0 ? Math.max(0, there - asked) * 1000 : 0;
            root.testStep = "down";
            test.run(["curl", "-s", "-o", "/dev/null", "-w", "%{speed_download}", "--max-time", "15", "https://speed.cloudflare.com/__down?bytes=25000000"], d => {
                root.down = Number(d) * 8 / 1e6;
                root.testStep = "up";
                test.run(["sh", "-c", "head -c 8000000 /dev/zero | curl -s -o /dev/null -w '%{speed_upload}' --max-time 15 --data-binary @- https://speed.cloudflare.com/__up"], u => {
                    root.up = Number(u) * 8 / 1e6;
                    root.testStep = (root.down > 0 || root.up > 0) ? "done" : "error";
                    root.testing = false;
                });
            });
        });
    }

    function openSettings() {
        const tui = Session.inTerminal(["nmtui"]);
        // KDE has its own page, COSMIC and GNOME theirs; then the editor.
        Quickshell.execDetached(["sh", "-c", "case \":$XDG_CURRENT_DESKTOP:\" in *:KDE:*) command -v systemsettings >/dev/null && exec systemsettings kcm_networkmanagement;; *:COSMIC:*) command -v cosmic-settings >/dev/null && exec cosmic-settings network;; esac; command -v nm-connection-editor >/dev/null && exec nm-connection-editor; exec \"$@\"", "sh"].concat(tui));
    }

    Cmd {
        id: devices
    }
    Cmd {
        id: kernel
    }
    Cmd {
        id: radio
    }
    Cmd {
        id: flip
    }
    Cmd {
        id: info
    }
    Cmd {
        id: wifi
    }
    Cmd {
        id: dns
    }
    Cmd {
        id: apply
    }
    Cmd {
        id: apply6
    }
    Cmd {
        id: reapply
    }
    Cmd {
        id: test
    }
    FileView {
        id: speedFile
        printErrors: false
        // Read on the spot: the path has just changed and reload() alone
        // would still give the old device's speed, or nothing.
        blockAllReads: true
    }

    // NetworkManager says when anything changes (a cable, a network, a
    // VPN); a burst of lines becomes one refresh a moment later.
    Process {
        id: monitor
        // Without NetworkManager the kernel's own news: links and addresses.
        // It says nothing for hours, so it would outlive a shell that is
        // killed: setpriv has it end with the shell.
        command: ["sh", "-c", 'command -v setpriv >/dev/null && exec setpriv --pdeathsig TERM "$@"; exec "$@"', "sh"].concat(root.managed ? root.nm("monitor") : ["ip", "monitor", "link", "address", "route"])
        running: true
        stdout: SplitParser {
            onRead: _ => changed.restart()
        }
        // NetworkManager restarted (or nmcli is missing): listen again a
        // little later, waiting longer each time it ends at once, and stop
        // after eight in a row.
        onExited: {
            if (ShellState.retired)
                return;
            const ranFor = Date.now() - root.monitorSince;
            root.monitorWait = ranFor > 60000 ? 5000 : Math.min(300000, root.monitorWait * 2);
            root.monitorFails = ranFor > 60000 ? 0 : root.monitorFails + 1;
            // No NetworkManager here: opening the network panel tries again.
            if (root.monitorFails < 8) {
                relisten.interval = root.monitorWait;
                relisten.restart();
            }
        }
        onRunningChanged: if (monitor.running)
            root.monitorSince = Date.now()
    }
    property real monitorSince: Date.now()
    property int monitorWait: 2500
    property int monitorFails: 0
    Connections {
        target: ShellState
        function onRetiredChanged() {
            monitor.running = !ShellState.retired;
            if (!ShellState.retired)
                root.refresh();
        }
        function onOpenPanelChanged() {
            if (ShellState.openPanel === "network" && !monitor.running && root.monitorFails >= 8) {
                root.monitorFails = 0;
                root.monitorWait = 2500;
                monitor.running = true;
            }
        }
    }
    Timer {
        id: relisten
        onTriggered: {
            if (ShellState.retired)
                return;
            monitor.running = true;
            root.refresh();
        }
    }
    Timer {
        id: changed
        interval: 700
        onTriggered: root.refresh()
    }

    // The monitor reports every change of state. Only a Wi-Fi signal moves
    // without a word, so with no panel open just Wi-Fi is asked again, once
    // a minute while someone sees the bar; a panel asks every 5 s.
    Timer {
        interval: root.watchers > 0 ? 5000 : 60000
        repeat: true
        running: root.watchers > 0 || (root.type === "wifi" && !ShellState.quiet && !AmbientClock.resting)
        onTriggered: root.refresh()
    }
    Component.onCompleted: root.refresh()
}
