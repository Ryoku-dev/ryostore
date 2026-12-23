/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: net

    property bool wifiEnabled: true
    property string activeSsid: ""
    property var networks: []
    property bool busy: false
    property string statusMessage: ""

    function refresh() {
        if (!_listProc.running) {
            busy = true;
            _listProc.command = [
                "sh", "-c",
                "command -v nmcli >/dev/null || { echo 'NO_NMCLI'; exit 0; }; "
                + "echo \"RADIO:$(nmcli radio wifi 2>/dev/null)\"; "
                + "nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY dev wifi list --rescan no 2>/dev/null | head -n 30"
            ];
            _listProc.running = true;
        }
    }

    function rescan() {
        if (!_listProc.running) {
            busy = true;
            statusMessage = "Scanning Wi-Fi...";
            _listProc.command = [
                "sh", "-c",
                "command -v nmcli >/dev/null || { echo 'NO_NMCLI'; exit 0; }; "
                + "echo \"RADIO:$(nmcli radio wifi 2>/dev/null)\"; "
                + "nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY dev wifi list --rescan yes 2>/dev/null | head -n 30"
            ];
            _listProc.running = true;
        }
    }

    function toggleWifi() {
        var next = wifiEnabled ? "off" : "on";
        wifiEnabled = !wifiEnabled;
        statusMessage = wifiEnabled ? "Enabling Wi-Fi..." : "Wi-Fi turned off";
        if (!_actionProc.running) {
            _actionProc.command = ["nmcli", "radio", "wifi", next];
            _actionProc.running = true;
        }
    }

    function connectNetwork(ssid, password) {
        if (!ssid || _actionProc.running) return;
        busy = true;
        statusMessage = "Connecting to " + ssid + "...";
        if (password && password.length > 0) {
            _actionProc.command = ["nmcli", "dev", "wifi", "connect", ssid, "password", password];
        } else {
            _actionProc.command = ["nmcli", "dev", "wifi", "connect", ssid];
        }
        _actionProc.running = true;
    }

    function disconnectActive() {
        if (_actionProc.running) return;
        busy = true;
        statusMessage = "Disconnecting...";
        _actionProc.command = ["sh", "-c", "dev=$(nmcli -t -f DEVICE,TYPE,STATE dev | awk -F: '$2==\"wifi\" && $3==\"connected\"{print $1; exit}'); [ -n \"$dev\" ] && nmcli dev disconnect \"$dev\""];
        _actionProc.running = true;
    }

    readonly property Process _listProc: Process {
        stdout: StdioCollector {
            onStreamFinished: {
                net.busy = false;
                var lines = (this.text || "").split("\n");
                var seen = {};
                var out = [];
                var active = "";
                for (var i = 0; i < lines.length; ++i) {
                    var ln = lines[i].trim();
                    if (ln.length === 0) continue;
                    if (ln === "NO_NMCLI") {
                        net.statusMessage = "nmcli not available";
                        net.networks = [];
                        return;
                    }
                    if (ln.indexOf("RADIO:") === 0) {
                        net.wifiEnabled = ln.slice(6).trim().toLowerCase() === "enabled";
                        continue;
                    }
                    var parts = ln.split(":");
                    if (parts.length < 3) continue;
                    var inUse = parts[0] === "*";
                    var ssid = parts[1].trim();
                    var sig = Math.max(0, Math.min(100, Number(parts[2]) || 0));
                    var sec = parts.length >= 4 ? parts[3].trim() : "";
                    if (ssid.length === 0 || seen[ssid]) continue;
                    seen[ssid] = true;
                    if (inUse) active = ssid;
                    out.push({ ssid: ssid, signal: sig, security: sec, active: inUse });
                }
                out.sort(function(a, b) {
                    if (a.active !== b.active) return a.active ? -1 : 1;
                    return b.signal - a.signal;
                });
                net.activeSsid = active;
                net.networks = out;
                if (net.statusMessage === "Scanning Wi-Fi...") net.statusMessage = "";
            }
        }
    }

    readonly property Process _actionProc: Process {
        stdout: StdioCollector {
            onStreamFinished: {
                net.busy = false;
                var out = (this.text || "").trim();
                if (out.length > 0) net.statusMessage = out.split("\n")[0];
                net.refresh();
            }
        }
        stderr: StdioCollector {
            onStreamFinished: {
                var err = (this.text || "").trim();
                if (err.length > 0) net.statusMessage = err.split("\n")[0];
            }
        }
    }
}
