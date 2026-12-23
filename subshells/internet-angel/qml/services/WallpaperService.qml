/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: wp

    property string hostWallpaperInput: ""
    property string hostLivePoster: ""
    property string resolvedWallpaper: ""
    property string itemDir: ""
    property string resolverScript: ""
    property string scannerScript: ""
    property var hostApplyWallpaper: null

    property bool scanning: false
    property var userWallpapers: [] // [{ name, path, thumbPath, isLive }]

    readonly property int staticCount: {
        var c = 0;
        for (var i = 0; i < userWallpapers.length; ++i)
            if (userWallpapers[i] && !userWallpapers[i].isLive) c += 1;
        return c;
    }

    readonly property int liveCount: {
        var c = 0;
        for (var i = 0; i < userWallpapers.length; ++i)
            if (userWallpapers[i] && userWallpapers[i].isLive) c += 1;
        return c;
    }

    readonly property var bundledWallpapers: [
        { name: "Windose 20 Classic Grid", file: "FHDbg.png", tag: "Grid" },
        { name: "Windose 20 Overdose", file: "FHDbg_dot_non.png", tag: "Overdose" },
        { name: "Kyouizon Matrix", file: "kyouizon_bg_001.png", tag: "Matrix" },
        { name: "Kyouizon Glitch", file: "kyouizon_bg_002.png", tag: "Glitch" },
        { name: "Windose 20 Boot", file: "bg_boot_en.png", tag: "Boot" }
    ]

    function bundledUrl(filename) {
        return Qt.resolvedUrl("../assets/backgrounds/" + filename);
    }

    function bundledAbsolutePath(filename) {
        if (itemDir.length > 0) return itemDir + "/qml/assets/backgrounds/" + filename;
        var u = String(Qt.resolvedUrl("../assets/backgrounds/" + filename));
        return decodeURIComponent(u.replace(/^file:\/\//, ""));
    }

    function _effectiveScanner() {
        if (scannerScript.length > 0) return scannerScript;
        if (itemDir.length > 0) return itemDir + "/bin/scan-wallpapers.sh";
        return decodeURIComponent(String(Qt.resolvedUrl("../../bin/scan-wallpapers.sh")).replace(/^file:\/\//, ""));
    }

    function applyWallpaper(path) {
        var clean = String(path || "").replace(/^file:\/\//, "");
        if (clean.length === 0) return;
        resolvedWallpaper = clean;
        if (hostApplyWallpaper) {
            hostApplyWallpaper(clean);
        } else {
            Quickshell.execDetached(["sh", "-c",
                "command -v ryogami >/dev/null && ryogami wallpaper set \"$1\" || "
                + "(command -v swww >/dev/null && swww img \"$1\")",
                "sh", clean
            ]);
        }
    }

    function refreshUserWallpapers() {
        if (_scanProc.running) return;
        scanning = true;
        _scanProc.command = ["sh", _effectiveScanner(), Settings.wallpaperDir || "", hostWallpaperInput || resolvedWallpaper || ""];
        _scanProc.running = true;
    }

    function resolveBackdropWallpaper() {
        if (resolverScript.length > 0 && hostWallpaperInput.length > 0 && !_resolveProc.running) {
            _resolveProc.command = ["sh", resolverScript, hostWallpaperInput, hostLivePoster];
            _resolveProc.running = true;
        }
    }

    readonly property Process _resolveProc: Process {
        stdout: StdioCollector {
            onStreamFinished: {
                var line = (this.text || "").trim().split("\n")[0];
                if (line && line.length > 0) wp.resolvedWallpaper = line;
            }
        }
    }

    readonly property Process _scanProc: Process {
        stdout: StdioCollector {
            onStreamFinished: {
                wp.scanning = false;
                var lines = (this.text || "").split("\n");
                var seen = {};
                var out = [];
                for (var i = 0; i < lines.length; ++i) {
                    var ln = lines[i];
                    if (!ln || ln.trim().length === 0) continue;
                    var parts = ln.split("\t");
                    if (parts.length < 3) continue;
                    var kind = parts[0].trim();
                    var name = parts[1].trim();
                    var fullPath = parts[2].trim();
                    var thumbPath = parts.length >= 4 ? parts[3].trim() : "";
                    if (fullPath.length === 0 || seen[fullPath]) continue;
                    seen[fullPath] = true;
                    out.push({
                        name: name || fullPath,
                        path: fullPath,
                        thumbPath: thumbPath,
                        isLive: kind === "live"
                    });
                }
                wp.userWallpapers = out;
            }
        }
    }
}
