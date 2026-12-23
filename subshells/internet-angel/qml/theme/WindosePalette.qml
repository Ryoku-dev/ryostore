/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: pal

    // Atmosphere mode: "classic" | "evening" | "night" | "darkness" | "wallpaper" | "wallpaper-dark"
    property string mode: "classic"

    // Live wallpaper-derived Matugen/Ryoku palette tokens (loaded from ~/.cache/ryoku/colors.json)
    property color wallPrimary: "#4D23CF"
    property color wallSecondary: "#EAA0E8"
    property color wallTertiary: "#90F4E4"
    property color wallBg: "#120E1A"
    property color wallContainer: "#2C2242"
    property color wallError: "#E83B7B"

    readonly property bool isWallpaperMode: mode === "wallpaper" || mode === "wallpaper-dark"
    readonly property bool isDarkMode: mode === "night" || mode === "darkness" || mode === "wallpaper-dark"

    function _mix(c1, c2, t) {
        var a = Qt.color(c1);
        var b = Qt.color(c2);
        return Qt.rgba(
            a.r + (b.r - a.r) * t,
            a.g + (b.g - a.g) * t,
            a.b + (b.b - a.b) * t,
            1.0
        );
    }

    function _parseColorsJson(raw) {
        try {
            var d = JSON.parse(raw || "{}");
            var p = d.primary || d.color10 || d.color4 || "";
            var s = d.secondary || d.color11 || d.color5 || p;
            var t = d.tertiary || d.color14 || d.color6 || s;
            var bg = d.background || d.surface || d.color0 || "";
            var cont = d.primaryContainer || d.surfaceContainerHigh || d.color8 || "";
            var err = d.error || d.color1 || "";
            if (typeof p === "string" && p.indexOf("#") === 0) wallPrimary = p;
            if (typeof s === "string" && s.indexOf("#") === 0) wallSecondary = s;
            if (typeof t === "string" && t.indexOf("#") === 0) wallTertiary = t;
            if (typeof bg === "string" && bg.indexOf("#") === 0) wallBg = bg;
            if (typeof cont === "string" && cont.indexOf("#") === 0) wallContainer = cont;
            if (typeof err === "string" && err.indexOf("#") === 0) wallError = err;
        } catch (e) {}
    }

    readonly property string _ryokuColorsPath: (Quickshell.env("XDG_CACHE_HOME")
        || ((Quickshell.env("HOME") || "") + "/.cache")) + "/ryoku/colors.json"

    readonly property FileView _colorsFile: FileView {
        path: pal._ryokuColorsPath
        blockLoading: false
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: pal._parseColorsJson(text())
    }

    property int _reloadStep: 0
    readonly property Timer _reloadTimer: Timer {
        interval: 450
        repeat: false
        onTriggered: {
            pal.reloadColors();
            if (pal._reloadStep === 1) {
                pal._reloadStep = 2;
                interval = 1100;
                restart();
            } else {
                pal._reloadStep = 0;
            }
        }
    }

    function reloadColors() {
        _colorsFile.reload();
    }

    function scheduleColorReload() {
        reloadColors();
        _reloadStep = 1;
        _reloadTimer.interval = 450;
        _reloadTimer.restart();
    }

    Component.onCompleted: reloadColors()

    // Derived wallpaper-themed light & dark Windose tokens (all cohesive with wallPrimary — no random complementary pink!)
    readonly property color _wallLightInk: _mix(wallPrimary, "#120B2B", 0.52)
    readonly property color _wallLightFrame: _mix(wallPrimary, "#FFFFFF", 0.48)
    readonly property color _wallLightTitle: _mix(wallPrimary, "#FFFFFF", 0.76)
    readonly property color _wallLightPaper: _mix(wallPrimary, "#FFFFFF", 0.95)
    readonly property color _wallLightTaskbar: _mix(wallPrimary, "#FFFFFF", 0.84)
    readonly property color _wallLightPill: _mix(wallPrimary, "#FFFFFF", 0.22)

    readonly property color _wallDarkPaper: _mix(wallBg, "#0B0812", 0.25)
    readonly property color _wallDarkTaskbar: _mix(wallBg, wallPrimary, 0.16)
    readonly property color _wallDarkFrame: _mix(wallPrimary, wallBg, 0.58)
    readonly property color _wallDarkTitle: _mix(wallPrimary, wallBg, 0.72)

    // Exact forensically sampled Windose 20 palette (plus live wallpaper modes!)
    readonly property color ink: mode === "wallpaper" ? _wallLightInk
        : (mode === "wallpaper-dark" ? wallPrimary
        : (mode === "darkness" ? "#FF66C4"
        : (mode === "night" ? "#52E6FF" : "#4D23CF")))

    readonly property color inkDeep: mode === "wallpaper" ? _mix(wallPrimary, "#0D0524", 0.72)
        : (mode === "wallpaper-dark" ? _mix(wallPrimary, "#FFFFFF", 0.45)
        : (mode === "darkness" ? "#FFB8E6"
        : (mode === "night" ? "#C5F7FF" : "#2A1178")))

    readonly property color inkMuted: mode === "wallpaper" ? _mix(_wallLightInk, "#FFFFFF", 0.35)
        : (mode === "wallpaper-dark" ? _mix(wallSecondary, "#FFFFFF", 0.20)
        : (mode === "darkness" ? "#B86AA0"
        : (mode === "night" ? "#8E9BD6" : "#7B63B8")))

    readonly property color shadow: isWallpaperMode ? Qt.rgba(ink.r, ink.g, ink.b, 0.55)
        : (mode === "darkness" ? "#99FF2E93"
        : (mode === "night" ? "#9952E6FF" : "#804D23CF"))

    readonly property color frameActive: mode === "wallpaper" ? _wallLightFrame
        : (mode === "wallpaper-dark" ? _wallDarkFrame
        : (mode === "darkness" ? "#3A1638"
        : (mode === "night" ? "#2E2359"
        : (mode === "evening" ? "#F7C8A8" : "#90F4E4"))))

    readonly property color frameInactive: isDarkMode ? "#2A2438" : "#E3E3E3"

    readonly property color titleActive: mode === "wallpaper" ? _wallLightTitle
        : (mode === "wallpaper-dark" ? _wallDarkTitle
        : (mode === "darkness" ? "#5C1B4E"
        : (mode === "night" ? "#3D2B78"
        : (mode === "evening" ? "#F5B5D5" : "#F0D1F1"))))

    readonly property color titleInactive: isDarkMode ? "#252033" : "#E3E3E3"

    readonly property color paper: mode === "wallpaper" ? _wallLightPaper
        : (mode === "wallpaper-dark" ? _wallDarkPaper
        : (mode === "darkness" ? "#160B1A"
        : (mode === "night" ? "#1B142E" : "#FFF8FF")))

    readonly property color paperAlt: mode === "wallpaper" ? _mix(wallPrimary, "#FFFFFF", 0.90)
        : (mode === "wallpaper-dark" ? _mix(wallBg, wallPrimary, 0.08)
        : (mode === "darkness" ? "#211128"
        : (mode === "night" ? "#231A3D" : "#FDF2FE")))

    readonly property color statusPill: mode === "wallpaper" ? _wallLightPill
        : (mode === "wallpaper-dark" ? wallSecondary
        : (mode === "darkness" ? "#FF47A3"
        : (mode === "night" ? "#B36BFF" : "#EAA0E8")))

    readonly property color taskbarFace: mode === "wallpaper" ? _wallLightTaskbar
        : (mode === "wallpaper-dark" ? _wallDarkTaskbar
        : (mode === "darkness" ? "#26122E"
        : (mode === "night" ? "#241B40" : "#F7E1FB")))

    readonly property color taskbarHover: mode === "wallpaper" ? _mix(wallPrimary, "#FFFFFF", 0.84)
        : (mode === "wallpaper-dark" ? _mix(wallBg, wallPrimary, 0.24)
        : (mode === "darkness" ? "#3A1B45"
        : (mode === "night" ? "#34275C" : "#FFEBFF")))

    readonly property color taskbarActiveTab: mode === "wallpaper" ? "#FFFFFF"
        : (mode === "wallpaper-dark" ? _mix(wallBg, wallPrimary, 0.30)
        : (mode === "darkness" ? "#451E52"
        : (mode === "night" ? "#3A2C66" : "#FFFFFF")))

    readonly property color bevelLight: isDarkMode ? _mix(ink, "#FFFFFF", 0.15) : "#FFFFFF"
    readonly property color bevelSoft: isDarkMode ? _mix(ink, wallBg, 0.45) : "#FDF2FE"
    readonly property color bevelDark: isDarkMode ? "#120A21" : _mix(ink, "#FFFFFF", 0.25)
    readonly property color bevelDeep: "#160A3C"

    readonly property color disabledFace: isDarkMode ? "#1E182B" : "#F2ECF3"
    readonly property color disabledLight: isDarkMode ? "#2D2540" : "#E2D8F0"

    readonly property color menuSelected: mode === "wallpaper" ? _wallLightInk
        : (mode === "wallpaper-dark" ? wallPrimary
        : (mode === "darkness" ? "#FF47A3"
        : (mode === "night" ? "#52E6FF" : "#4D23CF")))

    readonly property color textOnSelected: (mode === "night" || mode === "wallpaper-dark") ? "#120A21" : "#FFFFFF"

    readonly property color sidebarTop: isWallpaperMode ? _mix(wallPrimary, "#FFFFFF", 0.15)
        : (mode === "darkness" ? "#7D1E5F" : "#947DD6")
    readonly property color sidebarMid: isWallpaperMode ? wallPrimary
        : (mode === "darkness" ? "#521242" : "#6B59D6")
    readonly property color sidebarBot: isWallpaperMode ? _mix(wallPrimary, "#0D0524", 0.45)
        : (mode === "darkness" ? "#2B0826" : "#5234CE")

    readonly property color toastBg: mode === "wallpaper" ? _mix(wallPrimary, "#FFFFFF", 0.78)
        : (isDarkMode ? _mix(wallBg, wallPrimary, 0.22) : "#CDECFD")
    readonly property color badgeAlert: "#FAFF8D"
    readonly property color badgeInk: "#4D23CF"

    readonly property color jineBg: mode === "wallpaper" ? _mix(wallPrimary, "#FFFFFF", 0.58)
        : (mode === "wallpaper-dark" ? _mix(wallBg, wallPrimary, 0.28)
        : (mode === "darkness" ? "#38143B"
        : (mode === "night" ? "#2E1C4A" : "#EE98EE")))
    readonly property color jineCloud: mode === "darkness" ? "#4D1D52"
        : (mode === "night" ? "#3F2763" : "#EDB5DF")
    readonly property color jineBubbleAme: isDarkMode ? "#263659" : "#CDECFD"
    readonly property color jineBubbleUser: isDarkMode ? "#286643" : "#6CE26C"
    readonly property color jineBubbleChoice: isDarkMode ? "#3B2D59" : "#C8B6D8"
    readonly property color jineScrollBtn: "#9093FF"
    readonly property color jineScrollBorder: "#13296E"

    readonly property color graphTrack: isDarkMode ? "#352654" : _mix(ink, "#FFFFFF", 0.72)
    readonly property color graphFill: isWallpaperMode ? wallPrimary
        : (mode === "darkness" ? "#FF66C4" : "#5EB8E5")
    readonly property color graphFillAlt: "#EAA0E8"

    readonly property color inputBg: isDarkMode ? "#120B1F" : "#FFFFFF"
    readonly property color inputBorder: ink
    readonly property color inputInnerShadow: isDarkMode ? "#24193D" : "#D8CCE6"

    readonly property color wallpaperBase: "#F9E3FF"
    readonly property color wallpaperMotif: "#CDECFD"
    readonly property color loginCard: "#A58DE6"
    readonly property color loginCardDeep: "#9C6CE6"

    readonly property color danger: isWallpaperMode ? wallError : "#E83B7B"
    readonly property color liveRed: "#FF2E63"
    readonly property color okGreen: "#2DB857"
    readonly property color warnYellow: "#FAFF8D"

    // Start button 4-pane Windose logo colors
    readonly property color startMagenta: "#D94CB4"
    readonly property color startGreen: "#83C669"
    readonly property color startCyan: "#52FFFF"
    readonly property color startYellow: "#F4DA61"
}
