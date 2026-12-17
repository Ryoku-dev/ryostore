/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "Tonal.js" as Tonal

Singleton {
    id: palette

    property string mode: "black-pink"
    property string customSeed: Tonal.DefaultSeed
    property bool customBlackWall: true
    property string coverSeed: ""
    property string matugenSeed: ""

    readonly property bool useBlackWall: {
        if (mode === "black-pink") return true;
        if (mode === "custom") return customBlackWall;
        return false;
    }

    readonly property string activeSeed: {
        if (mode === "matugen" && matugenSeed.length >= 4) return matugenSeed;
        if (mode === "cover" && coverSeed.length >= 4) return coverSeed;
        if (mode === "custom" && customSeed.length >= 4) return customSeed;
        return Tonal.DefaultSeed;
    }

    readonly property var _scheme: Tonal.scheme(activeSeed, useBlackWall)

    readonly property color background: _scheme.background
    readonly property color surface: _scheme.surface
    readonly property color surface2: _scheme.surface2
    readonly property color skeleton: _scheme.skeleton
    readonly property color primary: _scheme.primary
    readonly property color textOnPrimary: _scheme.onPrimary
    readonly property color container: _scheme.container
    readonly property color textOnContainer: _scheme.onContainer
    readonly property color glassVeil: _scheme.glassVeil
    readonly property color glassFill: _scheme.glassFill
    readonly property color mediaGlassVeil: _scheme.mediaGlassVeil
    readonly property color mediaGlassFill: _scheme.mediaGlassFill
    readonly property color glassLens: _scheme.glassLens
    readonly property color washFloor: _scheme.washFloor
    readonly property color washHigh: _scheme.washHigh
    readonly property color washMid: _scheme.washMid
    readonly property color washLow: _scheme.washLow
    readonly property color chrome: _scheme.chrome

    readonly property color text: "#FFFFFFFF"
    readonly property color text2: "#ADFFFFFF"
    readonly property color text3: "#75FFFFFF"
    readonly property color textOnLight: "#FF14110F"
    readonly property color hairline: "#1CFFFFFF"
    readonly property color glassEdge: "#24FFFFFF"
    readonly property color glassSpecular: "#66FFFFFF"
    readonly property color glassSheen: "#1AFFFFFF"
    readonly property color tape: "#78EDE4D3"
    readonly property color paper: "#FFE2D9C7"
    readonly property color paperLight: "#FFF4EEE2"
    readonly property color paperShade: "#FF8C8475"
    readonly property color fill: "#1BFFFFFF"
    readonly property color fillStrong: "#2BFFFFFF"
    readonly property color hover: "#11FFFFFF"
    readonly property color coverScrim: "#85000000"
    readonly property color danger: "#FFFF5A5F"
    readonly property color success: "#FF3DD68C"
    readonly property color accentFallback: "#FFD9D9DE"

    signal seedRepainted(string newSeed)
    onActiveSeedChanged: seedRepainted(activeSeed)

    readonly property string _ryokuColorsPath: (Quickshell.env("XDG_CACHE_HOME")
        || (Quickshell.env("HOME") + "/.cache")) + "/ryoku/colors.json"

    FileView {
        path: palette._ryokuColorsPath
        blockLoading: true
        watchChanges: true
        printErrors: false
        onLoaded: palette._parseMatugenJson(text())
        onFileChanged: reload()
    }

    Process {
        id: matugenProc
        property string buffer: ""
        stdout: SplitParser {
            splitMarker: ""
            onRead: data => { matugenProc.buffer += data; }
        }
        onExited: (code) => {
            if (code === 0 && matugenProc.buffer.length > 0) {
                palette._parseMatugenCliJson(matugenProc.buffer);
            }
            matugenProc.buffer = "";
        }
    }

    function extractMatugenFromImage(imagePath) {
        if (!imagePath || imagePath.length === 0) return;
        var clean = String(imagePath).replace(/^file:\/\//, "");
        if (matugenProc.running) matugenProc.running = false;
        matugenProc.buffer = "";
        matugenProc.command = ["matugen", "image", clean, "-j", "hex"];
        matugenProc.running = true;
    }

    function _parseMatugenJson(raw) {
        try {
            var d = JSON.parse(raw || "{}");
            var seed = d.primary || d.surfaceTint || d.color10 || "";
            if (typeof seed === "string" && seed.indexOf("#") === 0) {
                palette.matugenSeed = seed;
            }
        } catch (e) {}
    }

    function _parseMatugenCliJson(raw) {
        try {
            var d = JSON.parse(raw || "{}");
            var dark = d.colors && (d.colors.dark || d.colors);
            var seed = (dark && (dark.primary || dark.source_color)) || d.source_color || "";
            if (typeof seed === "string" && seed.indexOf("#") === 0) {
                palette.matugenSeed = seed;
            }
        } catch (e) {}
    }

    function withAlpha(col, a) {
        return Qt.rgba(col.r, col.g, col.b, a);
    }

    function previewScheme(seedHex, blackWall) {
        return Tonal.scheme(seedHex, blackWall);
    }
}
