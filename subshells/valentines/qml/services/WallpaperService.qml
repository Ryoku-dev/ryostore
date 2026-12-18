/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../theme"

Singleton {
    id: wallSvc

    property var wallpapers: []
    property string currentWallpaper: Settings.currentWallpaper
    property string hostWallpaperInput: ""
    property string hostLivePoster: ""
    property string resolverScript: decodeURIComponent(String(Qt.resolvedUrl("../../bin/resolve-wallpaper.sh")).replace(/^file:\/\//, ""))
    property string resolvedWallpaper: ""
    property var hostApplyWallpaper: null

    readonly property string _effectiveInput: hostWallpaperInput.length > 0 ? hostWallpaperInput : currentWallpaper

    on_EffectiveInputChanged: resolveBackdropWallpaper()
    onHostLivePosterChanged: resolveBackdropWallpaper()
    onResolverScriptChanged: resolveBackdropWallpaper()
    Component.onCompleted: resolveBackdropWallpaper()

    function resolveBackdropWallpaper() {
        if (resolveProc.running) resolveProc.running = false;
        if (!resolverScript || resolverScript.length === 0) return;
        resolveProc.buf = "";
        resolveProc.command = ["sh", resolverScript, _effectiveInput || "", hostLivePoster || ""];
        resolveProc.running = true;
    }

    function scan() {
        if (scanProc.running) return;
        var dir = Settings.wallpaperDir;
        var home = Quickshell.env("HOME") || "";
        scanProc.buf = "";
        scanProc.command = [
            "sh", "-c",
            "for d in \"$1\" \"$2/Wallpapers\" \"$2/Pictures/Wallpapers\" \"$2/.local/share/wallpapers\" \"/usr/share/ryoku/wallpapers\"; do " +
            "  if [ -d \"$d\" ]; then find \"$d\" -maxdepth 2 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\) 2>/dev/null; fi; " +
            "done | sort -u | head -n 80",
            "--", dir, home
        ];
        scanProc.running = true;
    }

    function applyWallpaper(path) {
        if (!path || path.length === 0) return;
        currentWallpaper = path;
        Settings.currentWallpaper = path;
        if (typeof hostApplyWallpaper === "function") {
            hostApplyWallpaper(path);
        } else if (Runtime.isRyoku) {
            Quickshell.execDetached(["ryogami", "wallpaper", "set", path]);
        } else {
            Quickshell.execDetached([
                "sh", "-c",
                "if command -v swww >/dev/null 2>&1; then swww img \"$1\" --transition-type grow --transition-duration 0.7; " +
                "elif command -v swaybg >/dev/null 2>&1; then pkill -x swaybg 2>/dev/null; swaybg -i \"$1\" -m fill & " +
                "elif command -v ryogami >/dev/null 2>&1; then ryogami wallpaper set \"$1\"; fi",
                "--", path
            ]);
        }
        resolveBackdropWallpaper();
        if (Settings.colorMode === "matugen") {
            ValenPalette.extractMatugenFromImage(path);
        }
    }

    readonly property Process _resolveProc: Process {
        id: resolveProc
        property string buf: ""
        stdout: SplitParser { splitMarker: ""; onRead: d => { resolveProc.buf += d; } }
        onExited: (code) => {
            var line = resolveProc.buf.trim().split("\n")[0] || "";
            if (line.length > 0) {
                wallSvc.resolvedWallpaper = line;
            }
            resolveProc.buf = "";
        }
    }

    readonly property Process _scanProc: Process {
        id: scanProc
        property string buf: ""
        stdout: SplitParser { splitMarker: ""; onRead: d => { scanProc.buf += d; } }
        onExited: (code) => {
            if (code === 0) {
                var lines = scanProc.buf.trim().split("\n").filter(function(l) { return l.trim().length > 0; });
                wallSvc.wallpapers = lines;
            }
            scanProc.buf = "";
        }
    }
}
