/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: bt

    property bool powered: false
    property string connectedDevice: ""
    property var devices: []
    property bool scanning: false
    property string busyMac: ""
    property string statusMessage: ""

    readonly property string icon: powered ? (connectedDevice.length > 0 ? "bluetooth_connected" : "bluetooth") : "bluetooth_disabled"
    readonly property string subtitle: !powered ? "Off" : (connectedDevice.length > 0 ? connectedDevice : "On")

    function refresh() {
        if (!probeProc.running) probeProc.running = true;
    }

    function refreshDevices() {
        if (!devicesProc.running) devicesProc.running = true;
    }

    function toggle() {
        var next = powered ? "off" : "on";
        powered = !powered;
        if (!powered) {
            connectedDevice = "";
            scanning = false;
        }
        Quickshell.execDetached(["bluetoothctl", "power", next]);
        delayRefresh.restart();
    }

    function setPowered(on) {
        if (powered === Boolean(on)) return;
        toggle();
    }

    function startScan() {
        if (!powered) {
            setPowered(true);
            scanAfterPower.restart();
            return;
        }
        if (scanProc.running) return;
        scanning = true;
        statusMessage = "Scanning for devices…";
        scanProc.running = true;
        scanPollTimer.restart();
    }

    function stopScan() {
        if (scanProc.running) scanProc.running = false;
        scanning = false;
        scanPollTimer.stop();
        statusMessage = "";
    }

    function toggleConnect(dev) {
        if (!dev || !dev.mac) return;
        if (actionProc.running) return;
        busyMac = dev.mac;
        statusMessage = (dev.connected ? "Disconnecting " : "Connecting ") + dev.name + "…";
        if (dev.connected) {
            actionProc.command = ["bluetoothctl", "disconnect", dev.mac];
        } else if (dev.paired) {
            actionProc.command = ["bluetoothctl", "connect", dev.mac];
        } else {
            actionProc.command = ["sh", "-c", "bluetoothctl pair \"$1\" && bluetoothctl trust \"$1\" && bluetoothctl connect \"$1\"", "_", dev.mac];
        }
        actionProc.running = true;
    }

    function _iconFor(btIcon, name) {
        var s = (String(btIcon || "") + " " + String(name || "")).toLowerCase();
        if (s.indexOf("headset") >= 0 || s.indexOf("headphone") >= 0 || s.indexOf("earbud") >= 0 || s.indexOf("buds") >= 0 || s.indexOf("pods") >= 0 || s.indexOf("mm45") >= 0 || s.indexOf("audio") >= 0) return "headphones";
        if (s.indexOf("speaker") >= 0) return "speaker";
        if (s.indexOf("keyboard") >= 0) return "keyboard";
        if (s.indexOf("mouse") >= 0) return "mouse";
        if (s.indexOf("phone") >= 0 || s.indexOf("iphone") >= 0 || s.indexOf("pixel") >= 0 || s.indexOf("galaxy") >= 0) return "smartphone";
        if (s.indexOf("controller") >= 0 || s.indexOf("gamepad") >= 0 || s.indexOf("xbox") >= 0 || s.indexOf("dualsense") >= 0) return "sports_esports";
        return "bluetooth";
    }

    readonly property Timer _delayRefresh: Timer {
        id: delayRefresh
        interval: 900
        onTriggered: {
            bt.refresh();
            bt.refreshDevices();
        }
    }

    readonly property Timer _scanAfterPower: Timer {
        id: scanAfterPower
        interval: 1000
        onTriggered: bt.startScan()
    }

    readonly property Timer _scanPollTimer: Timer {
        id: scanPollTimer
        interval: 2200
        repeat: true
        onTriggered: bt.refreshDevices()
    }

    Component.onCompleted: refresh()

    readonly property Timer _poll: Timer {
        interval: 8000
        running: Runtime.controlCenterOpen
        repeat: true
        triggeredOnStart: true
        onTriggered: bt.refresh()
    }

    readonly property Process _probeProc: Process {
        id: probeProc
        command: ["sh", "-c", "bluetoothctl show 2>/dev/null | grep -q 'Powered: yes' && echo 'ON' || echo 'OFF'; bluetoothctl devices Connected 2>/dev/null | head -n 1"]
        property string buf: ""
        stdout: SplitParser { splitMarker: ""; onRead: d => { probeProc.buf += d; } }
        onExited: (code) => {
            if (code === 0) {
                var lines = probeProc.buf.trim().split("\n");
                bt.powered = lines.length > 0 && lines[0].trim() === "ON";
                if (lines.length > 1 && lines[1].indexOf("Device ") === 0) {
                    var parts = lines[1].split(" ");
                    bt.connectedDevice = parts.slice(2).join(" ");
                } else {
                    bt.connectedDevice = "";
                }
            }
            probeProc.buf = "";
        }
    }

    readonly property Process _devicesProc: Process {
        id: devicesProc
        command: ["sh", "-c",
            "bluetoothctl devices 2>/dev/null | while read -r _ mac name; do " +
            "[ -z \"$mac\" ] && continue; " +
            "info=$(bluetoothctl info \"$mac\" 2>/dev/null); " +
            "conn=$(printf '%s' \"$info\" | grep -q 'Connected: yes' && echo 1 || echo 0); " +
            "pair=$(printf '%s' \"$info\" | grep -q 'Paired: yes' && echo 1 || echo 0); " +
            "icon=$(printf '%s' \"$info\" | awk -F': ' '/Icon:/{print $2; exit}'); " +
            "batt=$(printf '%s' \"$info\" | sed -n 's/.*Battery Percentage:.*(\\([0-9]*\\)).*/\\1/p' | head -n 1); " +
            "printf '%s\\t%s\\t%s\\t%s\\t%s\\t%s\\n' \"$mac\" \"$name\" \"$conn\" \"$pair\" \"$batt\" \"$icon\"; " +
            "done"
        ]
        property string buf: ""
        stdout: SplitParser { splitMarker: ""; onRead: d => { devicesProc.buf += d; } }
        onExited: () => {
            var lines = devicesProc.buf.trim().split("\n");
            var list = [];
            var firstConn = "";
            for (var i = 0; i < lines.length; ++i) {
                var ln = lines[i].trim();
                if (ln.length === 0) continue;
                var p = ln.split("\t");
                if (p.length < 4) continue;
                var mac = p[0].trim();
                var name = (p[1] || mac).trim();
                var conn = p[2] === "1";
                var pair = p[3] === "1";
                var batt = (p.length > 4 && p[4].length > 0) ? parseInt(p[4], 10) : -1;
                var btIcon = p.length > 5 ? p[5] : "";
                if (conn && firstConn.length === 0) firstConn = name;
                list.push({
                    mac: mac,
                    name: name,
                    connected: conn,
                    paired: pair,
                    battery: isNaN(batt) ? -1 : batt,
                    icon: bt._iconFor(btIcon, name)
                });
            }

            list.sort(function(a, b) {
                if (a.connected !== b.connected) return a.connected ? -1 : 1;
                if (a.paired !== b.paired) return a.paired ? -1 : 1;
                return a.name.localeCompare(b.name);
            });
            bt.devices = list;
            if (bt.powered) bt.connectedDevice = firstConn;
            devicesProc.buf = "";
        }
    }

    readonly property Process _scanProc: Process {
        id: scanProc
        command: ["bluetoothctl", "--timeout", "9", "scan", "on"]
        onExited: () => {
            bt.scanning = false;
            scanPollTimer.stop();
            bt.statusMessage = "";
            bt.refreshDevices();
        }
    }

    readonly property Process _actionProc: Process {
        id: actionProc
        property string errBuf: ""
        stderr: SplitParser { splitMarker: ""; onRead: d => { actionProc.errBuf += d; } }
        onExited: (code) => {
            bt.busyMac = "";
            bt.statusMessage = code === 0 ? "" : "Couldn't reach device";
            actionProc.errBuf = "";
            bt.refresh();
            bt.refreshDevices();
        }
    }
}
