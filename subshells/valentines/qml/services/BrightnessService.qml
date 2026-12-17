/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: brightness

    property bool available: false
    property real level: 1.0

    function refresh() {
        if (!readProc.running) readProc.running = true;
    }

    function setBrightness(frac, showOsd) {
        var clamped = Math.max(0.02, Math.min(1.0, frac));
        level = clamped;
        var pct = Math.round(clamped * 100) + "%";
        Quickshell.execDetached(["brightnessctl", "set", pct]);
        if (showOsd !== false) {
            Runtime.showOsd("brightness", clamped, false, pct);
        }
    }

    readonly property Process _readProc: Process {
        id: readProc
        running: true
        command: ["sh", "-c", "brightnessctl -m 2>/dev/null | head -n 1"]
        stdout: SplitParser {
            onRead: (line) => {
                var parts = String(line || "").trim().split(",");
                if (parts.length >= 4) {
                    var pct = parseFloat(parts[3]);
                    if (!isNaN(pct)) {
                        brightness.available = true;
                        brightness.level = Math.max(0, Math.min(1, pct / 100.0));
                    }
                }
            }
        }
    }
}
