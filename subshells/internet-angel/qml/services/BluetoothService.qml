/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: bt

    property bool powered: false
    property bool scanning: false
    property bool busy: false
    property string connectedName: ""
    property var devices: []
    property string statusMessage: ""

    function refresh() {
        if (!_listProc.running) {
            busy = true;
            _listProc.command = [
                "sh", "-c",
                "command -v bluetoothctl >/dev/null || { echo 'NO_BT'; exit 0; }; "
                + "bluetoothctl show 2>/dev/null | awk '/Powered:/{print \"POWER:\"$2}'; "
                + "bluetoothctl devices Connected 2>/dev/null | sed 's/^Device /CONN:/'; "
                + "bluetoothctl devices 2>/dev/null | sed 's/^Device /DEV:/'"
            ];
            _listProc.running = true;
        }
    }

    function togglePower() {
        var next = powered ? "off" : "on";
        powered = !powered;
        statusMessage = powered ? "Powering Bluetooth on..." : "Bluetooth off";
        if (!_actionProc.running) {
            _actionProc.command = ["bluetoothctl", "power", next];
            _actionProc.running = true;
        }
    }

    function scan() {
        if (scanning || _scanProc.running) return;
        scanning = true;
        statusMessage = "Scanning for devices (5s)...";
        _scanProc.running = true;
    }

    function toggleConnect(mac, currentlyConnected) {
        if (!mac || _actionProc.running) return;
        busy = true;
        statusMessage = (currentlyConnected ? "Disconnecting " : "Connecting ") + mac + "...";
        _actionProc.command = ["bluetoothctl", currentlyConnected ? "disconnect" : "connect", mac];
        _actionProc.running = true;
    }

    readonly property Process _listProc: Process {
        stdout: StdioCollector {
            onStreamFinished: {
                bt.busy = false;
                var lines = (this.text || "").split("\n");
                var connSet = {};
                var out = [];
                var firstConn = "";
                for (var i = 0; i < lines.length; ++i) {
                    var ln = lines[i].trim();
                    if (ln.length === 0) continue;
                    if (ln === "NO_BT") {
                        bt.statusMessage = "bluetoothctl not available";
                        bt.devices = [];
                        return;
                    }
                    if (ln.indexOf("POWER:") === 0) {
                        bt.powered = ln.slice(6).trim().toLowerCase() === "yes";
                    } else if (ln.indexOf("CONN:") === 0) {
                        var restC = ln.slice(5).trim();
                        var spC = restC.indexOf(" ");
                        if (spC > 0) {
                            var macC = restC.slice(0, spC);
                            var nameC = restC.slice(spC + 1).trim();
                            connSet[macC] = true;
                            if (firstConn.length === 0) firstConn = nameC;
                        }
                    } else if (ln.indexOf("DEV:") === 0) {
                        var restD = ln.slice(4).trim();
                        var spD = restD.indexOf(" ");
                        if (spD > 0) {
                            var macD = restD.slice(0, spD);
                            var nameD = restD.slice(spD + 1).trim();
                            out.push({ mac: macD, name: nameD || macD, connected: !!connSet[macD] });
                        }
                    }
                }
                out.sort(function(a, b) {
                    if (a.connected !== b.connected) return a.connected ? -1 : 1;
                    return a.name.localeCompare(b.name);
                });
                bt.connectedName = firstConn;
                bt.devices = out;
            }
        }
    }

    readonly property Process _scanProc: Process {
        command: ["sh", "-c", "bluetoothctl --timeout 5 scan on >/dev/null 2>&1 || true"]
        stdout: StdioCollector {
            onStreamFinished: {
                bt.scanning = false;
                bt.statusMessage = "";
                bt.refresh();
            }
        }
    }

    readonly property Process _actionProc: Process {
        stdout: StdioCollector {
            onStreamFinished: {
                bt.busy = false;
                bt.statusMessage = "";
                bt.refresh();
            }
        }
        stderr: StdioCollector {
            onStreamFinished: {
                var err = (this.text || "").trim();
                if (err.length > 0) bt.statusMessage = err.split("\n")[0];
            }
        }
    }
}
