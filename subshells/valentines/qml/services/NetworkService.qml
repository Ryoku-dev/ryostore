/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: net

    property bool wifiEnabled: true
    property bool connected: false
    property string connectionType: "none"
    property string ssid: ""
    property int signalStrength: 0
    property string ethernetName: ""

    property var networks: []
    property bool scanning: false
    property string busySsid: ""
    property string errorText: ""

    readonly property string icon: {
        if (!connected) return wifiEnabled ? "wifi_off" : "airplanemode_active";
        if (connectionType === "ethernet") return "lan";
        if (signalStrength >= 70) return "wifi";
        if (signalStrength >= 35) return "network_wifi_2_bar";
        return "network_wifi_1_bar";
    }

    readonly property string subtitle: {
        if (!wifiEnabled && !connected) return "Off";
        if (connectionType === "ethernet") return ssid.length > 0 ? ssid : "Wired";
        if (connected && ssid.length > 0) return ssid;
        return "Not connected";
    }

    function refresh() {
        if (!probeProc.running) probeProc.running = true;
    }

    function scanNetworks(rescan) {
        if (scanProc.running) return;
        errorText = "";
        scanning = true;
        var flag = rescan ? "yes" : "auto";
        scanProc.command = ["sh", "-c",
            "printf '__SAVED__\\n'; nmcli -t -f NAME,TYPE con show 2>/dev/null; " +
            "printf '__WIFI__\\n'; nmcli -t -f ACTIVE,SIGNAL,SECURITY,SSID dev wifi list --rescan " + flag + " 2>/dev/null"
        ];
        scanProc.running = true;
    }

    function toggleWifi() {
        var next = wifiEnabled ? "off" : "on";
        wifiEnabled = !wifiEnabled;
        if (!wifiEnabled) networks = [];
        Quickshell.execDetached(["nmcli", "radio", "wifi", next]);
        refreshDelay.restart();
    }

    function setWifiEnabled(on) {
        if (wifiEnabled === Boolean(on)) return;
        toggleWifi();
    }

    function connectWifi(targetSsid, password) {
        if (!targetSsid || targetSsid.length === 0 || actionProc.running) return;
        errorText = "";
        busySsid = targetSsid;
        if (password && password.length > 0) {
            actionProc.command = ["nmcli", "dev", "wifi", "connect", targetSsid, "password", password];
        } else {

            actionProc.command = ["sh", "-c", "nmcli con up \"$1\" 2>/dev/null || nmcli dev wifi connect \"$1\"", "_", targetSsid];
        }
        actionProc.running = true;
    }

    function disconnectWifi(targetSsid) {
        if (actionProc.running) return;
        errorText = "";
        busySsid = targetSsid || ssid;
        if (targetSsid && targetSsid.length > 0) {
            actionProc.command = ["nmcli", "con", "down", targetSsid];
        } else {
            actionProc.command = ["sh", "-c", "dev=$(nmcli -t -f DEVICE,TYPE dev | awk -F: '$2==\"wifi\"{print $1; exit}'); [ -n \"$dev\" ] && nmcli dev disconnect \"$dev\""];
        }
        actionProc.running = true;
    }

    function _signalIcon(sig) {
        if (sig >= 75) return "wifi";
        if (sig >= 45) return "network_wifi_3_bar";
        if (sig >= 20) return "network_wifi_2_bar";
        return "network_wifi_1_bar";
    }

    readonly property Timer _refreshDelay: Timer {
        id: refreshDelay
        interval: 950
        onTriggered: {
            net.refresh();
            if (net.wifiEnabled) net.scanNetworks(false);
        }
    }

    Component.onCompleted: refresh()

    readonly property Timer _poll: Timer {
        interval: 8000
        running: Runtime.controlCenterOpen
        repeat: true
        triggeredOnStart: true
        onTriggered: net.refresh()
    }

    readonly property Process _probeProc: Process {
        id: probeProc
        command: ["sh", "-c", "printf 'WIFI=%s\n' \"$(nmcli -t -f WIFI g 2>/dev/null)\"; nmcli -t -f TYPE,STATE,CONNECTION dev 2>/dev/null; nmcli -t -f ACTIVE,SIGNAL,SSID dev wifi 2>/dev/null | grep '^yes:' | head -n 1"]
        property string buf: ""
        stdout: SplitParser { splitMarker: ""; onRead: d => { probeProc.buf += d; } }
        onExited: (code) => {
            if (code === 0) {
                var lines = probeProc.buf.split("\n");
                var eth = "";
                var wifiConn = "";
                var sig = 0;
                for (var i = 0; i < lines.length; ++i) {
                    var ln = lines[i].trim();
                    if (ln.indexOf("WIFI=") === 0) {
                        net.wifiEnabled = ln.slice(5) === "enabled";
                    } else if (ln.indexOf("ethernet:connected:") === 0) {
                        eth = ln.slice("ethernet:connected:".length);
                    } else if (ln.indexOf("wifi:connected:") === 0) {
                        wifiConn = ln.slice("wifi:connected:".length);
                    } else if (ln.indexOf("yes:") === 0) {
                        var parts = ln.split(":");
                        if (parts.length >= 3) {
                            sig = parseInt(parts[1], 10) || 0;
                            if (parts[2].length > 0) wifiConn = parts.slice(2).join(":");
                        }
                    }
                }
                net.ethernetName = eth;
                if (eth.length > 0) {
                    net.connected = true;
                    net.connectionType = "ethernet";
                    net.ssid = eth;
                    net.signalStrength = 100;
                } else if (wifiConn.length > 0) {
                    net.connected = true;
                    net.connectionType = "wifi";
                    net.ssid = wifiConn;
                    net.signalStrength = sig;
                } else {
                    net.connected = false;
                    net.connectionType = "none";
                    net.ssid = "";
                    net.signalStrength = 0;
                }
            }
            probeProc.buf = "";
        }
    }

    readonly property Process _scanProc: Process {
        id: scanProc
        property string buf: ""
        stdout: SplitParser { splitMarker: ""; onRead: d => { scanProc.buf += d; } }
        onExited: () => {
            net.scanning = false;
            var lines = scanProc.buf.split("\n");
            var mode = "";
            var savedMap = {};
            var bySsid = {};
            for (var i = 0; i < lines.length; ++i) {
                var ln = lines[i].trim();
                if (ln === "__SAVED__") { mode = "saved"; continue; }
                if (ln === "__WIFI__") { mode = "wifi"; continue; }
                if (ln.length === 0) continue;
                if (mode === "saved") {
                    var idx = ln.lastIndexOf(":");
                    if (idx > 0 && ln.slice(idx + 1).indexOf("wireless") >= 0) {
                        savedMap[ln.slice(0, idx)] = true;
                    }
                } else if (mode === "wifi") {
                    var parts = ln.split(":");
                    if (parts.length < 4) continue;
                    var active = parts[0] === "yes";
                    var sig = parseInt(parts[1], 10) || 0;
                    var sec = parts[2] || "";
                    var name = parts.slice(3).join(":").trim();
                    if (name.length === 0) continue;
                    var prev = bySsid[name];
                    if (!prev || active || sig > prev.signal) {
                        bySsid[name] = {
                            ssid: name,
                            signal: sig,
                            security: sec,
                            secured: sec.length > 0 && sec !== "--",
                            active: active,
                            saved: Boolean(savedMap[name]),
                            icon: net._signalIcon(sig)
                        };
                    }
                }
            }
            var out = [];
            for (var k in bySsid) out.push(bySsid[k]);
            out.sort(function(a, b) {
                if (a.active !== b.active) return a.active ? -1 : 1;
                if (a.saved !== b.saved) return a.saved ? -1 : 1;
                return b.signal - a.signal;
            });
            net.networks = out;
            scanProc.buf = "";
        }
    }

    readonly property Process _actionProc: Process {
        id: actionProc
        property string errBuf: ""
        stderr: SplitParser { splitMarker: ""; onRead: d => { actionProc.errBuf += d; } }
        onExited: (code) => {
            net.busySsid = "";
            if (code !== 0) {
                var msg = actionProc.errBuf.trim().split("\n")[0] || "Connection failed";
                net.errorText = msg.replace(/^Error:\s*/i, "");
            } else {
                net.errorText = "";
            }
            actionProc.errBuf = "";
            net.refresh();
            net.scanNetworks(false);
        }
    }
}
