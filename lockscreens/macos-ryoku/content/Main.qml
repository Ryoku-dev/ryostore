import QtCore
import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Qt5Compat.GraphicalEffects
import SddmComponents 2.0
import "i18n"

// macOS Ryoku — macOS-structured lockscreen & SDDM greeter adapted to Ryoku's
// live Material palette, desktop wallpaper, and configured typography.
// Quickshell-free so it works identically in both the in-session Wayland lock
// and the SDDM sign-in screen.
Rectangle {
    id: root

    width: Screen.width
    height: Screen.height
    color: root.colBg

    // Responsive scale relative to 945p baseline (~1.14x at 1080p, ~1.52x at 1440p)
    // for delicate macOS proportions across display sizes.
    readonly property real s: Math.max(0.75, Math.min(2.0, Math.min(width / 1680, height / 945)))

    // Runtime environment flags
    readonly property bool isQuickshell: typeof sddm === "undefined" || sddm.hostName === undefined
    readonly property bool isSessionLock: (typeof sddm !== "undefined") && sddm.fingerprintHint === true
    readonly property bool clockAwake: root.isSessionLock || Window.active

    // Bound by lock_shell.qml and sddm-host/Main.qml
    property bool clock24h: true
    property var clockLocale: Qt.locale()

    // ── Ryoku 3-layer palette chain (named scheme -> live wallpaper -> fallback) ──
    property var wallPalette: ({})
    property var namedScheme: null
    property bool matchWallpaper: true
    property string shellFontFamily: ""
    property string shellMonoFamily: ""
    property string liveWallpaperPath: ""
    property string avatarSource: ""

    readonly property string themeModeHint: (typeof config !== "undefined" && config.themeMode) ? ("" + config.themeMode) : "dark"
    readonly property bool confirmPower: (typeof config === "undefined" || config.confirmPower === undefined)
        ? true
        : (config.confirmPower !== false && ("" + config.confirmPower).toLowerCase() !== "false")
    readonly property real scrimStrength: {
        if (typeof config !== "undefined" && config.scrimOpacity !== undefined) {
            var v = parseFloat(config.scrimOpacity);
            if (!isNaN(v))
                return Math.max(0.0, Math.min(0.75, v));
        }
        return 0.22;
    }
    readonly property int bgBlurRadius: {
        if (typeof config !== "undefined" && config.blurRadius !== undefined) {
            var b = parseInt(config.blurRadius, 10);
            if (!isNaN(b))
                return Math.max(0, Math.min(128, b));
        }
        return 42;
    }

    readonly property bool isLight: {
        var surf = "";
        if (root.namedScheme && root.usable(root.namedScheme.surface))
            surf = root.namedScheme.surface;
        else if (root.matchWallpaper && root.usable(root.wallPalette.surface))
            surf = root.wallPalette.surface;
        if (root.usable(surf))
            return root.hexLum(surf) > 0.45;
        return root.themeModeHint === "light";
    }

    // Compiled fallbacks matching Ryoku's organic dark/light Material roles
    readonly property color colBg: root.role("surfaceContainerLowest", root.role("background", root.isLight ? "#ecece6" : "#0d0f0c"))
    readonly property color colSurface: root.role("surface", root.isLight ? "#f4f4ee" : "#131411")
    readonly property color colSurfaceLow: root.role("surfaceContainerLow", root.isLight ? "#eeeee8" : "#1b1c19")
    readonly property color colSurfaceMid: root.role("surfaceContainer", root.isLight ? "#e6e7e0" : "#1f201d")
    readonly property color colSurfaceHigh: root.role("surfaceContainerHigh", root.isLight ? "#dcded6" : "#292a27")
    readonly property color colSurfaceTop: root.role("surfaceContainerHighest", root.isLight ? "#d2d5cc" : "#343532")
    readonly property color colOnSurface: root.role("onSurface", root.isLight ? "#1a1c18" : "#e4e2de")
    readonly property color colOnSurfaceVar: root.role("onSurfaceVariant", root.isLight ? "#444840" : "#c4c8bd")
    readonly property color colPrimary: root.role("primary", root.isLight ? "#386a1f" : "#b7cda6")
    readonly property color colOnPrimary: root.role("onPrimary", root.isLight ? "#ffffff" : "#23351a")
    readonly property color colPrimaryContainer: root.role("primaryContainer", root.isLight ? "#d4e8c4" : "#283a1e")
    readonly property color colOnPrimaryContainer: root.role("onPrimaryContainer", root.isLight ? "#12210b" : "#b6cca5")
    readonly property color colSecondary: root.role("secondary", root.isLight ? "#55624c" : "#c1c9b7")
    readonly property color colOutline: root.role("outline", root.isLight ? "#74796d" : "#8e9288")
    readonly property color colOutlineVar: root.role("outlineVariant", root.isLight ? "#c3c8bb" : "#444840")
    readonly property color colError: root.role("error", root.isLight ? "#ba1a1a" : "#ffb4ab")
    readonly property color colScrim: root.role("scrim", "#000000")

    // Derived frosted glass tokens
    readonly property color glassFill: Qt.rgba(root.colSurfaceMid.r, root.colSurfaceMid.g, root.colSurfaceMid.b, root.isLight ? 0.62 : 0.62)
    readonly property color glassFillHover: Qt.rgba(root.colSurfaceHigh.r, root.colSurfaceHigh.g, root.colSurfaceHigh.b, root.isLight ? 0.78 : 0.78)
    readonly property color pillFill: Qt.rgba(root.colSurfaceHigh.r, root.colSurfaceHigh.g, root.colSurfaceHigh.b, root.isLight ? 0.68 : 0.64)
    readonly property color glassBorder: Qt.rgba(root.colOnSurface.r, root.colOnSurface.g, root.colOnSurface.b, root.isLight ? 0.16 : 0.18)
    readonly property color glassSheen: Qt.rgba(root.colOnSurface.r, root.colOnSurface.g, root.colOnSurface.b, root.isLight ? 0.22 : 0.10)
    readonly property color textHalo: root.isLight ? Qt.rgba(1, 1, 1, 0.55) : Qt.rgba(0, 0, 0, 0.62)

    // Typography (follows Ryoku shell.json fontFamily, defaulting to Space Grotesk)
    readonly property string uiFont: root.shellFontFamily.length > 0 ? root.shellFontFamily : "Space Grotesk"
    readonly property string monoFont: root.shellMonoFamily.length > 0 ? root.shellMonoFamily : "JetBrainsMono Nerd Font"

    // ── Auth & Security Key / Fingerprint state ─────────────────────────────
    property int sessionIndex: (typeof sessionModel !== "undefined" && sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0
    property int userIndex: (typeof userModel !== "undefined" && userModel.lastIndex >= 0) ? userModel.lastIndex : 0
    property real uiOpacity: 0
    property bool authenticating: false
    property bool showHintPopover: false
    property string errorText: ""
    property string authInfo: ""
    property string armedPowerAction: "" // "" | "poweroff" | "reboot"

    // Fingerprint (in-session shim)
    readonly property bool fpVisible: (typeof sddm !== "undefined") && sddm.fingerprintHint === true && sddm.fingerprintReady === true
    readonly property string fpState: typeof sddm !== "undefined" ? (sddm.fingerprintState || "idle") : "idle"

    // Security key (in-session shim)
    readonly property bool lockKeyPrompts: typeof sddm !== "undefined" && sddm.keyPrompts === true
    readonly property string lockKeyState: lockKeyPrompts ? (sddm.keyState || "off") : "off"
    readonly property bool isPinMode: root.lockKeyState === "pin"
    readonly property string lockKeyToggleLabel: {
        if (root.lockKeyState === "pin" || root.lockKeyState === "verifying")
            return I18n.tr("Use Password");
        if (root.lockKeyState === "off" && root.lockKeyPrompts && sddm.keyReady && sddm.keyPasswordMode)
            return I18n.tr("Use Security Key");
        return "";
    }

    // Live system status (top-right macOS corner)
    property date now: new Date()
    property string kbLayoutLabel: "U.S."
    property bool capsOn: false
    property string netKind: "none" // "wifi" | "wired" | "none"
    property int wifiStrength: 100
    property bool hasBattery: false
    property int batteryPercent: 100
    property bool batteryCharging: false

    readonly property string displayName: {
        if (userHelper.currentItem && userHelper.currentItem.uName.length > 0)
            return root.titleCase(userHelper.currentItem.uName);
        if (typeof userModel !== "undefined" && userModel.lastUser)
            return root.titleCase(userModel.lastUser);
        return "User";
    }
    readonly property string loginName: {
        if (userHelper.currentItem && userHelper.currentItem.uLogin.length > 0)
            return userHelper.currentItem.uLogin;
        if (typeof userModel !== "undefined" && userModel.lastUser)
            return userModel.lastUser;
        return "user";
    }
    readonly property string avatarInitials: {
        var parts = root.displayName.trim().split(/\s+/);
        if (parts.length >= 2)
            return (parts[0].charAt(0) + parts[parts.length - 1].charAt(0)).toUpperCase();
        return root.displayName.length > 0 ? root.displayName.charAt(0).toUpperCase() : "R";
    }
    readonly property string hostLabel: (typeof sddm !== "undefined" && sddm.hostName) ? sddm.hostName : "ryoku"
    readonly property string sessionLabel: (sessionHelper.currentItem && sessionHelper.currentItem.sName) ? sessionHelper.currentItem.sName : I18n.tr("Session")

    readonly property string formattedTime: {
        var fmt = root.clock24h ? "HH:mm" : "h:mm";
        return Qt.formatTime(root.now, fmt);
    }

    readonly property string passwordPlaceholder: {
        if (root.isPinMode)
            return I18n.tr("Security Key PIN");
        return I18n.tr("Enter Password");
    }

    readonly property string subHintText: {
        if (root.errorText.length > 0)
            return root.errorText;
        if (root.lockKeyState === "pin")
            return I18n.tr("Security Key PIN");
        if (root.lockKeyState === "verifying")
            return I18n.tr("Touch your security key");
        if (root.lockKeyState === "touch")
            return I18n.tr("Touch Key or Enter Password");
        if (root.authInfo.length > 0)
            return root.authInfo;
        if (root.capsOn)
            return I18n.tr("Caps Lock is on");
        if (root.fpVisible) {
            if (root.fpState === "success")
                return I18n.tr("Unlocked");
            if (root.fpState === "fail")
                return I18n.tr("Not recognized");
            if (root.fpState === "scanning")
                return I18n.tr("Reading\u2026");
            return I18n.tr("Touch Sensor or Enter Password");
        }
        return I18n.tr("Press Enter to unlock");
    }

    // ── Helper functions ────────────────────────────────────────────────────
    function usable(v) {
        return typeof v === "string" && v.length > 0;
    }

    function titleCase(str) {
        if (!str)
            return "";
        return str.replace(/\b\w/g, function(ch) { return ch.toUpperCase(); });
    }

    function _readFile(path) {
        if (!path)
            return "";
        var xhr = new XMLHttpRequest();
        try {
            xhr.open("GET", "file://" + path, false);
            xhr.send();
            if (xhr.status === 200 || xhr.status === 0)
                return xhr.responseText || "";
        } catch (e) {}
        return "";
    }

    function _fileExists(path) {
        if (!path)
            return false;
        var xhr = new XMLHttpRequest();
        try {
            xhr.open("GET", "file://" + path, false);
            xhr.send();
            if ((xhr.status === 200 || xhr.status === 0) && xhr.responseText && xhr.responseText.length > 0)
                return true;
        } catch (e) {}
        return false;
    }

    function _homeDir() {
        try {
            var h = StandardPaths.writableLocation(StandardPaths.HomeLocation);
            if (h && ("" + h).length > 0) {
                var clean = ("" + h).replace(/^file:\/\//, "");
                if (clean !== "/var/lib/sddm" && clean !== "/")
                    return clean;
            }
        } catch (e) {}
        // Derive from theme path if installed at ~/.local/share/qylock/themes/<id>/Main.qml
        var resolved = Qt.resolvedUrl("../../../../..").toString().replace(/\/$/, "");
        if (resolved.indexOf("file:///home/") === 0)
            return resolved.replace(/^file:\/\//, "");
        if (typeof userModel !== "undefined") {
            try {
                if (userModel.count > 0) {
                    var item = userModel.get(root.userIndex);
                    if (item && item.homeDir)
                        return item.homeDir;
                }
            } catch (e2) {}
            if (userModel.lastUser)
                return "/home/" + userModel.lastUser;
        }
        return "";
    }

    function role(key, fallback) {
        if (root.namedScheme && root.usable(root.namedScheme[key]))
            return root.namedScheme[key];
        if (root.matchWallpaper && root.usable(root.wallPalette[key]))
            return root.wallPalette[key];
        return fallback;
    }

    function hexLum(hex) {
        function chan(i) {
            var c = parseInt(hex.substr(i, 2), 16) / 255;
            return c <= 0.03928 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4);
        }
        if (!root.usable(hex) || hex.charAt(0) !== "#" || hex.length < 7)
            return 0;
        return 0.2126 * chan(1) + 0.7152 * chan(3) + 0.0722 * chan(5);
    }

    function refreshPaletteAndConfig() {
        var home = root._homeDir();
        if (!home)
            return;

        // 1. Live wallpaper palette (~/.cache/ryoku/colors.json)
        try {
            var rawColors = root._readFile(home + "/.cache/ryoku/colors.json");
            root.wallPalette = rawColors.length > 0 ? (JSON.parse(rawColors) || {}) : {};
        } catch (e1) {
            root.wallPalette = ({});
        }

        // 2. Shell settings (~/.config/ryoku/shell.json)
        var parsedScheme = null;
        try {
            var rawShell = root._readFile(home + "/.config/ryoku/shell.json");
            if (rawShell.length > 0) {
                var so = JSON.parse(rawShell);
                if (so && typeof so.themePalette === "object" && so.themePalette !== null)
                    parsedScheme = so.themePalette;
                if (so && typeof so.fontFamily === "string" && so.fontFamily.length > 0)
                    root.shellFontFamily = so.fontFamily;
                if (so && so.inir && so.inir.appearance && so.inir.appearance.typography
                        && typeof so.inir.appearance.typography.monospaceFont === "string"
                        && so.inir.appearance.typography.monospaceFont.length > 0) {
                    root.shellMonoFamily = so.inir.appearance.typography.monospaceFont;
                }
            }
        } catch (e2) {
            parsedScheme = null;
        }
        root.namedScheme = parsedScheme;

        // 3. Follow-wallpaper toggle (~/.config/ryoku/theme.json)
        try {
            var rawTheme = root._readFile(home + "/.config/ryoku/theme.json");
            var to = rawTheme.length > 0 ? JSON.parse(rawTheme) : null;
            root.matchWallpaper = (to && typeof to.followWallpaper === "boolean") ? to.followWallpaper : true;
        } catch (e3) {
            root.matchWallpaper = true;
        }

        // 4. Live wallpaper path (unless explicitly overridden in theme.conf)
        var cfgBg = (typeof config !== "undefined" && config.background) ? ("" + config.background).trim() : "";
        if (cfgBg.length > 0 && cfgBg !== "bg.png") {
            root.liveWallpaperPath = cfgBg.charAt(0) === "/" ? ("file://" + cfgBg) : cfgBg;
        } else {
            var wp = root._readFile(home + "/.local/state/ryoku-wallpaper").trim();
            if (wp.length > 0) {
                var low = wp.toLowerCase();
                if (low.endsWith(".mp4") || low.endsWith(".webm") || low.endsWith(".mkv") || low.endsWith(".mov")) {
                    var poster = home + "/.local/state/ryoku-live-frame.png";
                    root.liveWallpaperPath = root._fileExists(poster) ? ("file://" + poster) : "";
                } else {
                    root.liveWallpaperPath = "file://" + wp;
                }
            }
        }

        // 5. User avatar probe (userModel.icon -> ~/.face -> ~/.face.icon -> AccountsService)
        var candidate = "";
        if (userHelper.currentItem && userHelper.currentItem.uIcon && userHelper.currentItem.uIcon.length > 0) {
            var ic = userHelper.currentItem.uIcon;
            if (ic.indexOf("file://") === 0)
                candidate = ic;
            else if (ic.charAt(0) === "/" && root._fileExists(ic))
                candidate = "file://" + ic;
        }
        if (candidate.length === 0) {
            var probes = [
                home + "/.face",
                home + "/.face.icon",
                "/var/lib/AccountsService/icons/" + root.loginName
            ];
            for (var i = 0; i < probes.length; i++) {
                if (root._fileExists(probes[i])) {
                    candidate = "file://" + probes[i];
                    break;
                }
            }
        }
        root.avatarSource = candidate;
    }

    function refreshSystemStatus() {
        // Keyboard lock keys
        if (typeof keyboard !== "undefined")
            root.capsOn = keyboard.capsLock === true;

        // Keyboard layout (from xorg 00-keyboard.conf)
        var kbConf = root._readFile("/etc/X11/xorg.conf.d/00-keyboard.conf");
        if (kbConf.length > 0) {
            var m = kbConf.match(/Option\s+"XkbLayout"\s+"([^"]+)"/i);
            if (m && m[1]) {
                var first = m[1].split(",")[0].trim().toLowerCase();
                if (first === "us")
                    root.kbLayoutLabel = "U.S.";
                else if (first.length > 0)
                    root.kbLayoutLabel = first.toUpperCase();
            }
        }

        // Network state via /proc/net/route + /proc/net/wireless
        var routeTxt = root._readFile("/proc/net/route");
        var defaultIface = "";
        if (routeTxt.length > 0) {
            var rLines = routeTxt.split("\n");
            for (var r = 1; r < rLines.length; r++) {
                var cols = rLines[r].trim().split(/\s+/);
                if (cols.length >= 2 && cols[1] === "00000000") {
                    defaultIface = cols[0];
                    break;
                }
            }
        }
        var wifiTxt = root._readFile("/proc/net/wireless");
        var wifiFound = false;
        var wifiPct = 100;
        if (wifiTxt.length > 0) {
            var wLines = wifiTxt.split("\n");
            for (var w = 2; w < wLines.length; w++) {
                var wl = wLines[w].trim();
                if (wl.length === 0)
                    continue;
                var wCols = wl.split(/\s+/);
                var wIface = wCols[0].replace(":", "");
                if (defaultIface === "" || wIface === defaultIface) {
                    wifiFound = true;
                    var link = parseFloat(wCols[2]);
                    if (!isNaN(link))
                        wifiPct = Math.max(0, Math.min(100, Math.round((link / 70.0) * 100)));
                    break;
                }
            }
        }
        if (wifiFound || defaultIface.indexOf("wl") === 0) {
            root.netKind = "wifi";
            root.wifiStrength = wifiPct;
        } else if (defaultIface.length > 0) {
            root.netKind = "wired";
        } else {
            root.netKind = "none";
        }

        // Battery state (only visible on devices with a real battery)
        var bats = ["BAT0", "BAT1", "CMB0", "BATT"];
        var foundBat = false;
        for (var b = 0; b < bats.length; b++) {
            var capStr = root._readFile("/sys/class/power_supply/" + bats[b] + "/capacity").trim();
            if (capStr.length > 0) {
                var cap = parseInt(capStr, 10);
                if (!isNaN(cap)) {
                    root.hasBattery = true;
                    root.batteryPercent = Math.max(0, Math.min(100, cap));
                    var st = root._readFile("/sys/class/power_supply/" + bats[b] + "/status").trim().toLowerCase();
                    root.batteryCharging = (st === "charging" || st === "full");
                    foundBat = true;
                    break;
                }
            }
        }
        if (!foundBat)
            root.hasBattery = false;
    }

    function preferredSessionIndex() {
        if (typeof sessionModel === "undefined")
            return 0;
        var want = (typeof sessionModel.desktopName === "string") ? sessionModel.desktopName : "";
        var exact = -1, loose = -1;
        for (var i = 0; i < sessionScan.count; i++) {
            var it = sessionScan.itemAt(i);
            if (!it)
                continue;
            var low = (it.sName || "").toLowerCase();
            if (low.indexOf("uwsm") >= 0)
                continue;
            if (want !== "" && low === want)
                exact = i;
            else if (want !== "" && low.indexOf(want) >= 0 && loose < 0)
                loose = i;
        }
        if (exact >= 0)
            return exact;
        if (loose >= 0)
            return loose;
        return (sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0;
    }

    function doLogin() {
        if (root.authenticating)
            return;
        if (passInput.text.length === 0) {
            passInput.forceActiveFocus();
            return;
        }
        root.authenticating = true;
        root.errorText = "";
        root.authInfo = "";
        root.showHintPopover = false;
        var uname = root.loginName;
        if (typeof sddm !== "undefined") {
            if (root.isPinMode && typeof sddm.loginKeyPin === "function")
                sddm.loginKeyPin(uname, passInput.text);
            else
                sddm.login(uname, passInput.text, root.sessionIndex);
        }
        authWatchdog.restart();
    }

    function handlePower(action) {
        if (action === "suspend") {
            root.armedPowerAction = "";
            powerArmTimer.stop();
            if (typeof sddm !== "undefined" && typeof sddm.suspend === "function")
                sddm.suspend();
            return;
        }
        if (root.confirmPower && root.armedPowerAction !== action) {
            root.armedPowerAction = action;
            powerArmTimer.restart();
            return;
        }
        root.armedPowerAction = "";
        powerArmTimer.stop();
        if (typeof sddm !== "undefined") {
            if (action === "reboot")
                sddm.reboot();
            else if (action === "poweroff")
                sddm.powerOff();
        }
    }

    Component.onCompleted: {
        root.refreshPaletteAndConfig();
        root.refreshSystemStatus();
        if (typeof keyboard !== "undefined")
            keyboard.numLock = true;
        if (typeof sddm !== "undefined" && sddm.fingerprintHint === true)
            sddm.keyPrompts = true;
        if (typeof sessionModel !== "undefined")
            root.sessionIndex = root.preferredSessionIndex();
        if (!root.isSessionLock)
            revealAnim.start();
    }

    // ── Hidden helpers & timers ─────────────────────────────────────────────
    ListView {
        id: userHelper
        width: 1; height: 1; opacity: 0; z: -100
        currentIndex: root.userIndex
        model: typeof userModel !== "undefined" ? userModel : null
        delegate: Item {
            property string uName: model.realName || model.name || ""
            property string uLogin: model.name || ""
            property string uIcon: model.icon || ""
        }
    }

    ListView {
        id: sessionHelper
        width: 1; height: 1; opacity: 0; z: -100
        currentIndex: root.sessionIndex
        model: typeof sessionModel !== "undefined" ? sessionModel : null
        delegate: Item {
            property string sName: model.name || ""
        }
    }

    Item {
        visible: false
        Repeater {
            id: sessionScan
            model: typeof sessionModel !== "undefined" ? sessionModel : null
            delegate: Item {
                property string sName: model.name || ""
            }
        }
    }

    Timer {
        interval: 1000
        running: root.clockAwake
        repeat: true
        onTriggered: {
            root.now = new Date();
            if (typeof keyboard !== "undefined")
                root.capsOn = keyboard.capsLock === true;
        }
    }

    Timer {
        interval: 3000
        running: root.clockAwake
        repeat: true
        onTriggered: {
            root.refreshPaletteAndConfig();
            root.refreshSystemStatus();
        }
    }

    Timer {
        id: focusTimer
        interval: 180
        running: true
        onTriggered: passInput.forceActiveFocus()
    }

    Timer {
        id: errorClearTimer
        interval: 3200
        onTriggered: root.errorText = ""
    }

    Timer {
        id: powerArmTimer
        interval: 3500
        onTriggered: root.armedPowerAction = ""
    }

    Timer {
        id: authWatchdog
        interval: 8000
        onTriggered: {
            root.authenticating = false;
            passInput.text = "";
            passInput.forceActiveFocus();
        }
    }

    NumberAnimation {
        id: revealAnim
        target: root
        property: "uiOpacity"
        to: 1.0
        duration: 320
        easing.type: Easing.OutCubic
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: passwordRowTranslate; property: "x"; to: 10 * root.s; duration: 48; easing.type: Easing.OutQuad }
        NumberAnimation { target: passwordRowTranslate; property: "x"; to: -10 * root.s; duration: 48; easing.type: Easing.InOutQuad }
        NumberAnimation { target: passwordRowTranslate; property: "x"; to: 7 * root.s; duration: 45; easing.type: Easing.InOutQuad }
        NumberAnimation { target: passwordRowTranslate; property: "x"; to: -5 * root.s; duration: 42; easing.type: Easing.InOutQuad }
        NumberAnimation { target: passwordRowTranslate; property: "x"; to: 0; duration: 40; easing.type: Easing.OutQuad }
    }

    Connections {
        target: typeof sddm !== "undefined" ? sddm : null
        ignoreUnknownSignals: true

        function onSurfaceRevealed() {
            revealAnim.start();
            passInput.forceActiveFocus();
        }

        function onLoginSucceeded() {
            authWatchdog.stop();
            root.authenticating = false;
            root.errorText = "";
        }

        function onLoginFailed() {
            authWatchdog.stop();
            root.authenticating = false;
            root.authInfo = "";
            root.errorText = I18n.tr("Incorrect password");
            passInput.text = "";
            passInput.forceActiveFocus();
            shakeAnim.restart();
            errorClearTimer.restart();
        }

        function onKeyTimedOut() {
            authWatchdog.stop();
            root.authenticating = false;
            passInput.text = "";
            passInput.forceActiveFocus();
        }

        function onInformationMessage(message) {
            root.authInfo = message || "";
            passInput.forceActiveFocus();
        }

        function onErrorMessage(message) {
            root.errorText = message || I18n.tr("Incorrect password");
            errorClearTimer.restart();
        }
    }

    // Keep pointer visible & refocus password field on background click
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.ArrowCursor
        z: 5
        onClicked: {
            root.showHintPopover = false;
            root.armedPowerAction = "";
            powerArmTimer.stop();
            passInput.forceActiveFocus();
        }
    }

    // ── 1. Full-Bleed Wallpaper Backdrop + Adaptive Ryoku Scrim ─────────────
    Rectangle {
        anchors.fill: parent
        z: 0
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.colSurfaceHigh }
            GradientStop { position: 0.55; color: root.colSurface }
            GradientStop { position: 1.0; color: root.colBg }
        }
    }

    // Subtle tonal bloom when no wallpaper image is loaded (SDDM greeter fallback)
    Canvas {
        id: fallbackBackdrop
        anchors.fill: parent
        z: 1
        visible: wallpaperImg.status !== Image.Ready
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            var g1 = ctx.createRadialGradient(width * 0.5, height * 0.42, 0, width * 0.5, height * 0.42, Math.max(width, height) * 0.62);
            g1.addColorStop(0.0, "" + Qt.rgba(root.colPrimary.r, root.colPrimary.g, root.colPrimary.b, root.isLight ? 0.28 : 0.24));
            g1.addColorStop(0.45, "" + Qt.rgba(root.colPrimaryContainer.r, root.colPrimaryContainer.g, root.colPrimaryContainer.b, root.isLight ? 0.16 : 0.22));
            g1.addColorStop(1.0, "transparent");
            ctx.fillStyle = g1;
            ctx.fillRect(0, 0, width, height);

            var g2 = ctx.createRadialGradient(width * 0.18, height * 0.85, 0, width * 0.18, height * 0.85, Math.max(width, height) * 0.48);
            g2.addColorStop(0.0, "" + Qt.rgba(root.colSecondary.r, root.colSecondary.g, root.colSecondary.b, root.isLight ? 0.16 : 0.12));
            g2.addColorStop(1.0, "transparent");
            ctx.fillStyle = g2;
            ctx.fillRect(0, 0, width, height);
        }
        Connections {
            target: root
            function onColPrimaryChanged() { fallbackBackdrop.requestPaint(); }
            function onColSecondaryChanged() { fallbackBackdrop.requestPaint(); }
        }
    }

    Item {
        id: wallpaperLayer
        anchors.fill: parent
        z: 2
        clip: true
        visible: wallpaperImg.status === Image.Ready

        Image {
            id: wallpaperImg
            anchors.fill: parent
            anchors.margins: root.bgBlurRadius > 0 ? -Math.ceil(root.bgBlurRadius * 0.5) : 0
            source: root.liveWallpaperPath
            fillMode: Image.PreserveAspectCrop
            smooth: true
            asynchronous: true
            cache: false
            visible: status === Image.Ready
            layer.enabled: root.bgBlurRadius > 0 && status === Image.Ready
            layer.smooth: true
            layer.effect: MultiEffect {
                blurEnabled: true
                blur: 1.0
                blurMax: Math.max(2, root.bgBlurRadius)
                autoPaddingEnabled: false
            }
        }
    }

    // Uniform soft scrim for reliable contrast over any wallpaper
    Rectangle {
        anchors.fill: parent
        z: 3
        color: root.isLight ? root.colSurface : root.colScrim
        opacity: wallpaperImg.status === Image.Ready ? root.scrimStrength : 0.0
    }

    // Subtle top & bottom edge legibility gradients (keeps top-right bar and
    // bottom power labels readable even on bright sky/snow wallpapers)
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 92 * root.s
        z: 4
        visible: wallpaperImg.status === Image.Ready
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(root.colScrim.r, root.colScrim.g, root.colScrim.b, root.isLight ? 0.14 : 0.42) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    Rectangle {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 150 * root.s
        z: 4
        visible: wallpaperImg.status === Image.Ready
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 1.0; color: Qt.rgba(root.colScrim.r, root.colScrim.g, root.colScrim.b, root.isLight ? 0.16 : 0.48) }
        }
    }

    // ── 2. Top-Left Session Chip (Greeter-only when >1 sessions available) ──
    Rectangle {
        id: sessionChip
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.topMargin: 13 * root.s
        anchors.leftMargin: 20 * root.s
        z: 10
        visible: !root.isSessionLock && typeof sessionModel !== "undefined" && sessionModel.rowCount() > 1
        opacity: root.uiOpacity
        height: 22 * root.s
        width: sessionChipText.implicitWidth + 18 * root.s
        radius: height / 2
        color: sessionChipMa.containsMouse ? root.glassFillHover : root.glassFill
        border.width: 1
        border.color: sessionChipMa.containsMouse ? root.colPrimary : root.glassBorder

        Text {
            id: sessionChipText
            anchors.centerIn: parent
            text: root.sessionLabel
            color: root.colOnSurface
            font.family: root.uiFont
            font.pixelSize: 10 * root.s
            font.weight: Font.Medium
        }

        MouseArea {
            id: sessionChipMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (typeof sessionModel !== "undefined" && sessionModel.rowCount() > 0)
                    root.sessionIndex = (root.sessionIndex + 1) % sessionModel.rowCount();
            }
        }
    }

    // ── 3. Top-Right Status Bar (macOS layout: Layout · Net · Battery · Time) ─
    Row {
        id: topRightStatus
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 14 * root.s
        anchors.rightMargin: 22 * root.s
        spacing: 12 * root.s
        z: 10
        opacity: root.uiOpacity

        // Caps Lock badge (shown only when active)
        Rectangle {
            visible: root.capsOn
            anchors.verticalCenter: parent.verticalCenter
            height: 16 * root.s
            width: capsText.implicitWidth + 10 * root.s
            radius: 4 * root.s
            color: Qt.rgba(root.colPrimary.r, root.colPrimary.g, root.colPrimary.b, 0.24)
            border.width: 1
            border.color: root.colPrimary

            Text {
                id: capsText
                anchors.centerIn: parent
                text: "⇪"
                color: root.colPrimary
                font.family: root.uiFont
                font.pixelSize: 9.5 * root.s
                font.weight: Font.DemiBold
            }
        }

        // Keyboard layout text + miniature keycap flag icon (matching macOS "U.S. [⌨]")
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5 * root.s

            Item {
                width: kbLabel.implicitWidth
                height: kbLabel.implicitHeight
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    x: 0; y: 1
                    text: root.kbLayoutLabel
                    color: root.textHalo
                    font.family: root.uiFont
                    font.pixelSize: 10.5 * root.s
                    font.weight: Font.Medium
                }
                Text {
                    id: kbLabel
                    text: root.kbLayoutLabel
                    color: root.colOnSurface
                    font.family: root.uiFont
                    font.pixelSize: 10.5 * root.s
                    font.weight: Font.Medium
                }
            }

            Canvas {
                id: kbGlyph
                width: 13 * root.s
                height: 10 * root.s
                anchors.verticalCenter: parent.verticalCenter
                antialiasing: true
                property color strokeCol: root.colOnSurface
                onStrokeColChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    ctx.scale(width / 16, height / 12);
                    ctx.strokeStyle = "" + strokeCol;
                    ctx.fillStyle = "" + strokeCol;
                    ctx.lineWidth = 1.4;
                    ctx.beginPath();
                    ctx.roundedRect(1, 1, 14, 10, 2, 2);
                    ctx.stroke();
                    // Minimal keycap dots
                    ctx.fillRect(3.5, 4, 2, 1.5);
                    ctx.fillRect(7, 4, 2, 1.5);
                    ctx.fillRect(10.5, 4, 2, 1.5);
                    ctx.fillRect(4.5, 7.2, 7, 1.4);
                }
            }
        }

        // Network icon (Wi-Fi arcs or Wired link)
        Canvas {
            id: netGlyph
            width: 14 * root.s
            height: 12 * root.s
            anchors.verticalCenter: parent.verticalCenter
            antialiasing: true
            property string kind: root.netKind
            property color inkCol: root.netKind === "none" ? root.colOnSurfaceVar : root.colOnSurface
            onKindChanged: requestPaint()
            onInkColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.scale(width / 16, height / 14);
                ctx.strokeStyle = "" + inkCol;
                ctx.fillStyle = "" + inkCol;
                ctx.lineCap = "round";

                if (kind === "wired") {
                    // Clean minimal wired network node icon
                    ctx.lineWidth = 1.5;
                    ctx.beginPath();
                    ctx.roundedRect(2, 2, 12, 8.5, 2, 2);
                    ctx.stroke();
                    ctx.beginPath();
                    ctx.moveTo(5.5, 10.5);
                    ctx.lineTo(5.5, 12.8);
                    ctx.moveTo(10.5, 10.5);
                    ctx.lineTo(10.5, 12.8);
                    ctx.moveTo(4, 12.8);
                    ctx.lineTo(12, 12.8);
                    ctx.stroke();
                } else {
                    // Classic macOS Wi-Fi waves
                    ctx.globalAlpha = kind === "none" ? 0.45 : 1.0;
                    ctx.lineWidth = 1.6;
                    ctx.beginPath();
                    ctx.arc(8, 11.5, 8.2, Math.PI * 1.24, Math.PI * 1.76);
                    ctx.stroke();
                    ctx.beginPath();
                    ctx.arc(8, 11.5, 5.2, Math.PI * 1.24, Math.PI * 1.76);
                    ctx.stroke();
                    ctx.beginPath();
                    ctx.arc(8, 11.5, 1.35, 0, Math.PI * 2);
                    ctx.fill();
                    if (kind === "none") {
                        ctx.globalAlpha = 0.85;
                        ctx.lineWidth = 1.5;
                        ctx.beginPath();
                        ctx.moveTo(2.5, 2.5);
                        ctx.lineTo(13.5, 12.5);
                        ctx.stroke();
                    }
                }
            }
        }

        // Battery indicator (only shown on laptops / systems with a battery)
        Row {
            visible: root.hasBattery
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4 * root.s

            Canvas {
                id: batGlyph
                width: 20 * root.s
                height: 11 * root.s
                anchors.verticalCenter: parent.verticalCenter
                antialiasing: true
                property int pct: root.batteryPercent
                property bool charging: root.batteryCharging
                property color inkCol: root.colOnSurface
                property color accentCol: root.colPrimary
                property color errCol: root.colError
                onPctChanged: requestPaint()
                onChargingChanged: requestPaint()
                onInkColChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    ctx.scale(width / 24, height / 13);
                    ctx.strokeStyle = "" + inkCol;
                    ctx.lineWidth = 1.35;
                    ctx.beginPath();
                    ctx.roundedRect(1, 1.5, 19.5, 10, 2.5, 2.5);
                    ctx.stroke();
                    // Terminal nub
                    ctx.fillStyle = "" + inkCol;
                    ctx.beginPath();
                    ctx.roundedRect(21.5, 4.3, 1.7, 4.4, 0.8, 0.8);
                    ctx.fill();
                    // Fill bar
                    var fillW = Math.max(1.5, (15.5 * pct) / 100.0);
                    ctx.fillStyle = charging ? ("" + accentCol) : (pct <= 15 ? ("" + errCol) : ("" + inkCol));
                    ctx.beginPath();
                    ctx.roundedRect(3, 3.5, fillW, 6, 1.2, 1.2);
                    ctx.fill();
                }
            }
        }

        // Time readout (e.g. "09:42" or "2:54")
        Item {
            width: topClockText.implicitWidth
            height: topClockText.implicitHeight
            anchors.verticalCenter: parent.verticalCenter

            Text {
                x: 0; y: 1
                text: root.formattedTime
                color: root.textHalo
                font.family: root.uiFont
                font.pixelSize: 10.8 * root.s
                font.weight: Font.Medium
            }
            Text {
                id: topClockText
                text: root.formattedTime
                color: root.colOnSurface
                font.family: root.uiFont
                font.pixelSize: 10.8 * root.s
                font.weight: Font.Medium
            }
        }
    }

    // ── 4. Center macOS Login Cluster ───────────────────────────────────────
    Column {
        id: centerCluster
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -20 * root.s
        spacing: 0
        z: 10
        opacity: root.uiOpacity

        // 4a. Circular User Avatar
        Item {
            id: avatarFrame
            width: 78 * root.s
            height: 78 * root.s
            anchors.horizontalCenter: parent.horizontalCenter

            // Soft ambient shadow beneath avatar
            Rectangle {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 4 * root.s
                width: parent.width + 6 * root.s
                height: parent.height + 6 * root.s
                radius: width / 2
                color: root.colScrim
                opacity: root.isLight ? 0.14 : 0.36
            }

            // Fallback avatar disc (Ryoku organic editorial emblem)
            Rectangle {
                id: avatarFallback
                anchors.fill: parent
                radius: width / 2
                visible: avatarImg.status !== Image.Ready
                gradient: Gradient {
                    GradientStop { position: 0.0; color: root.colPrimaryContainer }
                    GradientStop { position: 1.0; color: root.colSurfaceMid }
                }

                // Subtle sunset/horizon geometric motif echoing the macOS avatar silhouette in Ryoku tones
                Canvas {
                    anchors.fill: parent
                    antialiasing: true
                    property color c1: root.colPrimary
                    property color c2: root.colSurface
                    property color c3: root.colSecondary
                    onC1Changed: requestPaint()
                    onC2Changed: requestPaint()
                    onC3Changed: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.reset();
                        var r = width / 2;
                        ctx.save();
                        ctx.beginPath();
                        ctx.arc(r, r, r, 0, Math.PI * 2);
                        ctx.clip();

                        // Upper primary glow disc
                        var sky = ctx.createLinearGradient(0, 0, 0, height * 0.65);
                        sky.addColorStop(0.0, "" + Qt.rgba(c1.r, c1.g, c1.b, 0.85));
                        sky.addColorStop(1.0, "" + Qt.rgba(c3.r, c3.g, c3.b, 0.35));
                        ctx.fillStyle = sky;
                        ctx.fillRect(0, 0, width, height * 0.62);

                        // Layered ridge silhouette
                        ctx.fillStyle = "" + Qt.rgba(c2.r, c2.g, c2.b, 0.92);
                        ctx.beginPath();
                        ctx.moveTo(0, height * 0.58);
                        ctx.quadraticCurveTo(width * 0.28, height * 0.44, width * 0.56, height * 0.54);
                        ctx.quadraticCurveTo(width * 0.80, height * 0.62, width, height * 0.50);
                        ctx.lineTo(width, height);
                        ctx.lineTo(0, height);
                        ctx.closePath();
                        ctx.fill();

                        // Subtle lower horizon sheen
                        ctx.fillStyle = "" + Qt.rgba(c1.r, c1.g, c1.b, 0.22);
                        ctx.beginPath();
                        ctx.moveTo(0, height * 0.78);
                        ctx.quadraticCurveTo(width * 0.5, height * 0.71, width, height * 0.78);
                        ctx.lineTo(width, height);
                        ctx.lineTo(0, height);
                        ctx.closePath();
                        ctx.fill();

                        ctx.restore();
                    }
                }

                // Crisp monogram overlay
                Text {
                    anchors.centerIn: parent
                    text: root.avatarInitials
                    color: root.colOnSurface
                    font.family: root.uiFont
                    font.pixelSize: 28 * root.s
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1 * root.s
                }
            }

            // Real user avatar photo (masked to a perfect circle)
            Item {
                anchors.fill: parent
                visible: avatarImg.status === Image.Ready

                Image {
                    id: avatarImg
                    anchors.fill: parent
                    source: root.avatarSource
                    fillMode: Image.PreserveAspectCrop
                    smooth: true
                    asynchronous: true
                    visible: false
                }

                Rectangle {
                    id: avatarMask
                    anchors.fill: parent
                    radius: width / 2
                    visible: false
                }

                OpacityMask {
                    anchors.fill: parent
                    source: avatarImg
                    maskSource: avatarMask
                }
            }

            // Crisp outer hairline ring
            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: "transparent"
                border.width: avatarMa.containsMouse ? 2 * root.s : 1.2 * root.s
                border.color: avatarMa.containsMouse ? root.colPrimary : root.glassBorder

                Behavior on border.color { ColorAnimation { duration: 160 } }
            }

            MouseArea {
                id: avatarMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: (typeof userModel !== "undefined" && userModel.rowCount() > 1) ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    if (typeof userModel !== "undefined" && userModel.rowCount() > 1) {
                        root.userIndex = (root.userIndex + 1) % userModel.rowCount();
                        root.refreshPaletteAndConfig();
                    }
                    passInput.forceActiveFocus();
                }
            }
        }

        Item { width: 1; height: 14 * root.s }

        // 4b. User Display Name
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(320 * root.s, userNameText.implicitWidth)
            height: userNameText.implicitHeight

            Text {
                x: 0; y: 1.5 * root.s
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: root.displayName
                color: root.textHalo
                font.family: root.uiFont
                font.pixelSize: 16.5 * root.s
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                id: userNameText
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: root.displayName
                color: root.colOnSurface
                font.family: root.uiFont
                font.pixelSize: 16.5 * root.s
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
        }

        Item { width: 1; height: 13 * root.s }

        // 4c. macOS Password Row: [ (×)  (   Enter Password   )  (? / →) ]
        Row {
            id: passwordRow
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8 * root.s
            transform: Translate { id: passwordRowTranslate; x: 0 }

            // Left circular button: Cancel / Clear (×)
            Rectangle {
                id: cancelBtn
                width: 22 * root.s
                height: 22 * root.s
                radius: width / 2
                anchors.verticalCenter: parent.verticalCenter
                color: cancelMa.containsMouse ? root.glassFillHover : root.glassFill
                border.width: 1
                border.color: cancelMa.containsMouse ? root.colPrimary : root.glassBorder
                opacity: (passInput.text.length > 0 || root.isPinMode || cancelMa.containsMouse) ? 0.96 : 0.72

                Behavior on opacity { NumberAnimation { duration: 150 } }
                Behavior on border.color { ColorAnimation { duration: 150 } }

                Canvas {
                    anchors.centerIn: parent
                    width: 10 * root.s
                    height: 10 * root.s
                    antialiasing: true
                    property color inkCol: cancelMa.containsMouse ? root.colOnSurface : root.colOnSurfaceVar
                    onInkColChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.reset();
                        ctx.scale(width / 12, height / 12);
                        ctx.strokeStyle = "" + inkCol;
                        ctx.lineWidth = 1.55;
                        ctx.lineCap = "round";
                        ctx.beginPath();
                        ctx.moveTo(3, 3);
                        ctx.lineTo(9, 9);
                        ctx.moveTo(9, 3);
                        ctx.lineTo(3, 9);
                        ctx.stroke();
                    }
                }

                MouseArea {
                    id: cancelMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        passInput.text = "";
                        root.errorText = "";
                        root.showHintPopover = false;
                        if (root.isPinMode && typeof sddm !== "undefined" && typeof sddm.usePassword === "function")
                            sddm.usePassword();
                        passInput.forceActiveFocus();
                    }
                }
            }

            // Center frosted password pill
            Rectangle {
                id: passwordPill
                width: 164 * root.s
                height: 26 * root.s
                radius: height / 2
                anchors.verticalCenter: parent.verticalCenter
                color: root.pillFill
                border.width: 1.15
                border.color: {
                    if (root.errorText.length > 0)
                        return root.colError;
                    if (passInput.activeFocus)
                        return Qt.rgba(root.colPrimary.r, root.colPrimary.g, root.colPrimary.b, 0.85);
                    return root.glassBorder;
                }

                Behavior on border.color { ColorAnimation { duration: 160 } }

                // Subtle top-edge inner sheen (matches Ryoku island.sheen & macOS glass)
                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: parent.radius * 0.6
                    anchors.rightMargin: parent.radius * 0.6
                    anchors.topMargin: 1
                    height: 1
                    color: root.glassSheen
                }

                TextInput {
                    id: passInput
                    anchors.fill: parent
                    anchors.leftMargin: 13 * root.s
                    anchors.rightMargin: 13 * root.s
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    passwordCharacter: "\u2022"
                    color: root.colOnSurface
                    selectionColor: Qt.rgba(root.colPrimary.r, root.colPrimary.g, root.colPrimary.b, 0.35)
                    selectedTextColor: root.colOnSurface
                    font.family: root.uiFont
                    font.pixelSize: 11 * root.s
                    font.letterSpacing: text.length > 0 ? 1.8 * root.s : 0
                    focus: true
                    clip: true
                    cursorVisible: false
                    enabled: !root.authenticating

                    Keys.onReturnPressed: root.doLogin()
                    Keys.onEnterPressed: root.doLogin()
                    Keys.onEscapePressed: {
                        passInput.text = "";
                        root.errorText = "";
                        root.showHintPopover = false;
                        root.armedPowerAction = "";
                    }

                    // Placeholder ("Enter Password")
                    Text {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.passwordPlaceholder
                        color: root.colOnSurfaceVar
                        font.family: root.uiFont
                        font.pixelSize: 10.5 * root.s
                        font.weight: Font.Normal
                        elide: Text.ElideRight
                        opacity: passInput.text.length === 0 ? 0.78 : 0.0
                        Behavior on opacity { NumberAnimation { duration: 140 } }
                    }

                    // Crisp blinking Ryoku-accent caret
                    Rectangle {
                        id: caret
                        width: 1.5 * root.s
                        height: 13 * root.s
                        radius: 1
                        color: root.colPrimary
                        anchors.verticalCenter: parent.verticalCenter
                        x: Math.min(parent.width - width, Math.max(0, passInput.cursorRectangle.x))
                        visible: passInput.activeFocus && !root.authenticating

                        SequentialAnimation {
                            loops: Animation.Infinite
                            running: caret.visible
                            NumberAnimation { target: caret; property: "opacity"; from: 1.0; to: 0.15; duration: 480; easing.type: Easing.InOutSine }
                            NumberAnimation { target: caret; property: "opacity"; from: 0.15; to: 1.0; duration: 480; easing.type: Easing.InOutSine }
                        }
                    }

                    cursorDelegate: Item { width: 0; height: 0 }
                }
            }

            // Right circular button: (?) Hint when empty, (→) Submit in Ryoku primary when typing
            Rectangle {
                id: rightActionBtn
                readonly property bool isSubmit: passInput.text.length > 0
                width: 22 * root.s
                height: 22 * root.s
                radius: width / 2
                anchors.verticalCenter: parent.verticalCenter
                color: {
                    if (isSubmit)
                        return rightActionMa.containsMouse ? Qt.lighter(root.colPrimary, 1.08) : root.colPrimary;
                    return (rightActionMa.containsMouse || root.showHintPopover) ? root.glassFillHover : root.glassFill;
                }
                border.width: 1
                border.color: {
                    if (isSubmit)
                        return root.colPrimary;
                    return (rightActionMa.containsMouse || root.showHintPopover) ? root.colPrimary : root.glassBorder;
                }
                opacity: (isSubmit || rightActionMa.containsMouse || root.showHintPopover) ? 1.0 : 0.78

                Behavior on color { ColorAnimation { duration: 150 } }
                Behavior on border.color { ColorAnimation { duration: 150 } }
                Behavior on opacity { NumberAnimation { duration: 150 } }

                // Submit arrow (→) when password has text
                Canvas {
                    anchors.centerIn: parent
                    width: 11 * root.s
                    height: 11 * root.s
                    visible: rightActionBtn.isSubmit
                    antialiasing: true
                    property color inkCol: root.colOnPrimary
                    onInkColChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.reset();
                        ctx.scale(width / 12, height / 12);
                        ctx.strokeStyle = "" + inkCol;
                        ctx.lineWidth = 1.75;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(2.5, 6);
                        ctx.lineTo(9.5, 6);
                        ctx.moveTo(6.3, 2.8);
                        ctx.lineTo(9.5, 6);
                        ctx.lineTo(6.3, 9.2);
                        ctx.stroke();
                    }
                }

                // Question mark (?) when empty (exact macOS layout)
                Text {
                    anchors.centerIn: parent
                    visible: !rightActionBtn.isSubmit
                    text: "?"
                    color: (rightActionMa.containsMouse || root.showHintPopover) ? root.colOnSurface : root.colOnSurfaceVar
                    font.family: root.uiFont
                    font.pixelSize: 11 * root.s
                    font.weight: Font.Medium
                }

                MouseArea {
                    id: rightActionMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (rightActionBtn.isSubmit) {
                            root.doLogin();
                        } else {
                            root.showHintPopover = !root.showHintPopover;
                            passInput.forceActiveFocus();
                        }
                    }
                }
            }
        }

        Item { width: 1; height: 9 * root.s }

        // 4d. Subtitle Hint ("Touch Sensor or Enter Password" / "Enter Password" / Error)
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(340 * root.s, hintText.implicitWidth)
            height: hintText.implicitHeight

            Text {
                x: 0; y: 1
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: root.subHintText
                color: root.textHalo
                font.family: root.uiFont
                font.pixelSize: 9.5 * root.s
                font.weight: Font.Normal
                elide: Text.ElideRight
            }

            Text {
                id: hintText
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: root.subHintText
                color: root.errorText.length > 0 ? root.colError
                    : (root.capsOn || root.isPinMode || root.fpState === "scanning" ? root.colPrimary : root.colOnSurface)
                opacity: root.errorText.length > 0 ? 1.0 : 0.84
                font.family: root.uiFont
                font.pixelSize: 9.5 * root.s
                font.weight: root.errorText.length > 0 ? Font.Medium : Font.Normal
                elide: Text.ElideRight
            }
        }

        // 4e. Optional Security Key mode switch pill (only when a FIDO2 key is enrolled)
        Item {
            width: 1
            height: root.lockKeyToggleLabel.length > 0 ? 10 * root.s : 0
            visible: root.lockKeyToggleLabel.length > 0
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.lockKeyToggleLabel.length > 0
            height: 22 * root.s
            width: keyToggleText.implicitWidth + 18 * root.s
            radius: height / 2
            color: keyToggleMa.containsMouse ? root.glassFillHover : root.glassFill
            border.width: 1
            border.color: keyToggleMa.containsMouse ? root.colPrimary : root.glassBorder

            Text {
                id: keyToggleText
                anchors.centerIn: parent
                text: root.lockKeyToggleLabel
                color: root.colPrimary
                font.family: root.uiFont
                font.pixelSize: 9.5 * root.s
                font.weight: Font.Medium
            }

            MouseArea {
                id: keyToggleMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (typeof sddm === "undefined")
                        return;
                    if (root.lockKeyState === "pin" || root.lockKeyState === "verifying") {
                        if (typeof sddm.usePassword === "function")
                            sddm.usePassword();
                    } else if (typeof sddm.useKey === "function") {
                        sddm.useKey();
                    }
                    passInput.text = "";
                    passInput.forceActiveFocus();
                }
            }
        }

        // 4f. Compact Info Popover (toggled by the (?) circle button)
        Item {
            width: 1
            height: root.showHintPopover ? 10 * root.s : 0
            visible: root.showHintPopover
        }

        Rectangle {
            id: infoPopover
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.showHintPopover
            width: Math.max(210 * root.s, infoCol.implicitWidth + 24 * root.s)
            height: infoCol.implicitHeight + 16 * root.s
            radius: 10 * root.s
            color: Qt.rgba(root.colSurfaceMid.r, root.colSurfaceMid.g, root.colSurfaceMid.b, 0.86)
            border.width: 1
            border.color: root.glassBorder

            Column {
                id: infoCol
                anchors.centerIn: parent
                spacing: 4 * root.s

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.loginName + "@" + root.hostLabel + "  \u00b7  " + root.sessionLabel
                    color: root.colOnSurface
                    font.family: root.monoFont
                    font.pixelSize: 9 * root.s
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: I18n.tr("Layout") + ": " + root.kbLayoutLabel + "  \u00b7  Ctrl+Alt+Space"
                    color: root.colOnSurfaceVar
                    font.family: root.monoFont
                    font.pixelSize: 8.5 * root.s
                }
            }
        }
    }

    // ── 5. Bottom-Center Power Actions (Shut Down · Restart · Sleep) ────────
    Row {
        id: powerRow
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 32 * root.s
        spacing: 40 * root.s
        z: 10
        opacity: root.uiOpacity

        // 5a. Shut Down (left, matching reference)
        Column {
            id: shutdownCol
            spacing: 6 * root.s
            readonly property bool armed: root.armedPowerAction === "poweroff"

            Rectangle {
                id: shutdownCircle
                width: 31 * root.s
                height: 31 * root.s
                radius: width / 2
                anchors.horizontalCenter: parent.horizontalCenter
                color: shutdownCol.armed
                    ? Qt.rgba(root.colError.r, root.colError.g, root.colError.b, 0.28)
                    : (shutdownMa.containsMouse ? root.glassFillHover : root.glassFill)
                border.width: 1.1
                border.color: shutdownCol.armed
                    ? root.colError
                    : (shutdownMa.containsMouse ? root.colPrimary : root.glassBorder)
                scale: shutdownMa.pressed ? 0.93 : 1.0

                Behavior on color { ColorAnimation { duration: 150 } }
                Behavior on border.color { ColorAnimation { duration: 150 } }
                Behavior on scale { NumberAnimation { duration: 90 } }

                Canvas {
                    anchors.centerIn: parent
                    width: 16 * root.s
                    height: 16 * root.s
                    antialiasing: true
                    property color inkCol: shutdownCol.armed ? root.colError : root.colOnSurface
                    onInkColChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.reset();
                        ctx.scale(width / 20, height / 20);
                        ctx.strokeStyle = "" + inkCol;
                        ctx.lineWidth = 1.85;
                        ctx.lineCap = "round";
                        // Power arc
                        ctx.beginPath();
                        ctx.arc(10, 10.6, 6.2, -Math.PI * 0.28, Math.PI * 1.28);
                        ctx.stroke();
                        // Power stem
                        ctx.beginPath();
                        ctx.moveTo(10, 3.0);
                        ctx.lineTo(10, 9.2);
                        ctx.stroke();
                    }
                }

                MouseArea {
                    id: shutdownMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.handlePower("poweroff")
                }
            }

            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: shutdownLbl.implicitWidth
                height: shutdownLbl.implicitHeight

                Text {
                    x: 0; y: 1
                    text: shutdownCol.armed ? I18n.tr("Confirm?") : I18n.tr("Shut Down")
                    color: root.textHalo
                    font.family: root.uiFont
                    font.pixelSize: 9.5 * root.s
                    font.weight: Font.Medium
                }
                Text {
                    id: shutdownLbl
                    text: shutdownCol.armed ? I18n.tr("Confirm?") : I18n.tr("Shut Down")
                    color: shutdownCol.armed ? root.colError : root.colOnSurface
                    opacity: shutdownMa.containsMouse || shutdownCol.armed ? 1.0 : 0.86
                    font.family: root.uiFont
                    font.pixelSize: 9.5 * root.s
                    font.weight: Font.Medium
                }
            }
        }

        // 5b. Restart (center, matching reference)
        Column {
            id: restartCol
            spacing: 6 * root.s
            readonly property bool armed: root.armedPowerAction === "reboot"

            Rectangle {
                id: restartCircle
                width: 31 * root.s
                height: 31 * root.s
                radius: width / 2
                anchors.horizontalCenter: parent.horizontalCenter
                color: restartCol.armed
                    ? Qt.rgba(root.colPrimary.r, root.colPrimary.g, root.colPrimary.b, 0.28)
                    : (restartMa.containsMouse ? root.glassFillHover : root.glassFill)
                border.width: 1.1
                border.color: restartCol.armed
                    ? root.colPrimary
                    : (restartMa.containsMouse ? root.colPrimary : root.glassBorder)
                scale: restartMa.pressed ? 0.93 : 1.0

                Behavior on color { ColorAnimation { duration: 150 } }
                Behavior on border.color { ColorAnimation { duration: 150 } }
                Behavior on scale { NumberAnimation { duration: 90 } }

                Canvas {
                    anchors.centerIn: parent
                    width: 16 * root.s
                    height: 16 * root.s
                    antialiasing: true
                    property color inkCol: restartCol.armed ? root.colPrimary : root.colOnSurface
                    onInkColChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.reset();
                        ctx.scale(width / 20, height / 20);
                        ctx.strokeStyle = "" + inkCol;
                        ctx.lineWidth = 1.85;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        // Clockwise circular arrow (macOS Restart glyph)
                        ctx.beginPath();
                        ctx.arc(10, 10.5, 5.8, -Math.PI * 0.48, Math.PI * 1.18);
                        ctx.stroke();
                        // Crisp arrowhead at top-right arc start
                        ctx.beginPath();
                        ctx.moveTo(9.8, 2.5);
                        ctx.lineTo(12.8, 4.9);
                        ctx.lineTo(9.5, 7.0);
                        ctx.stroke();
                    }
                }

                MouseArea {
                    id: restartMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.handlePower("reboot")
                }
            }

            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: restartLbl.implicitWidth
                height: restartLbl.implicitHeight

                Text {
                    x: 0; y: 1
                    text: restartCol.armed ? I18n.tr("Confirm?") : I18n.tr("Restart")
                    color: root.textHalo
                    font.family: root.uiFont
                    font.pixelSize: 9.5 * root.s
                    font.weight: Font.Medium
                }
                Text {
                    id: restartLbl
                    text: restartCol.armed ? I18n.tr("Confirm?") : I18n.tr("Restart")
                    color: restartCol.armed ? root.colPrimary : root.colOnSurface
                    opacity: restartMa.containsMouse || restartCol.armed ? 1.0 : 0.86
                    font.family: root.uiFont
                    font.pixelSize: 9.5 * root.s
                    font.weight: Font.Medium
                }
            }
        }

        // 5c. Sleep (right, matching reference)
        Column {
            spacing: 6 * root.s

            Rectangle {
                id: sleepCircle
                width: 31 * root.s
                height: 31 * root.s
                radius: width / 2
                anchors.horizontalCenter: parent.horizontalCenter
                color: sleepMa.containsMouse ? root.glassFillHover : root.glassFill
                border.width: 1.1
                border.color: sleepMa.containsMouse ? root.colPrimary : root.glassBorder
                scale: sleepMa.pressed ? 0.93 : 1.0

                Behavior on color { ColorAnimation { duration: 150 } }
                Behavior on border.color { ColorAnimation { duration: 150 } }
                Behavior on scale { NumberAnimation { duration: 90 } }

                Canvas {
                    anchors.centerIn: parent
                    width: 16 * root.s
                    height: 16 * root.s
                    antialiasing: true
                    property color inkCol: root.colOnSurface
                    onInkColChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.reset();
                        ctx.scale(width / 20, height / 20);
                        ctx.strokeStyle = "" + inkCol;
                        ctx.lineWidth = 1.85;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        // Clean crescent moon
                        ctx.beginPath();
                        ctx.moveTo(12.8, 3.6);
                        ctx.bezierCurveTo(6.8, 4.2, 3.5, 9.6, 5.2, 14.3);
                        ctx.bezierCurveTo(6.9, 18.4, 13.0, 18.6, 16.2, 14.6);
                        ctx.bezierCurveTo(12.2, 15.6, 8.9, 12.8, 9.4, 8.6);
                        ctx.bezierCurveTo(9.7, 6.4, 11.1, 4.6, 12.8, 3.6);
                        ctx.closePath();
                        ctx.stroke();
                    }
                }

                MouseArea {
                    id: sleepMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.handlePower("suspend")
                }
            }

            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: sleepLbl.implicitWidth
                height: sleepLbl.implicitHeight

                Text {
                    x: 0; y: 1
                    text: I18n.tr("Sleep")
                    color: root.textHalo
                    font.family: root.uiFont
                    font.pixelSize: 9.5 * root.s
                    font.weight: Font.Medium
                }
                Text {
                    id: sleepLbl
                    text: I18n.tr("Sleep")
                    color: root.colOnSurface
                    opacity: sleepMa.containsMouse ? 1.0 : 0.86
                    font.family: root.uiFont
                    font.pixelSize: 9.5 * root.s
                    font.weight: Font.Medium
                }
            }
        }
    }
}
