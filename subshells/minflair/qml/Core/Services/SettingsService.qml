import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons as RyokuUi
import shell.services as Ryoku
import "../"
pragma Singleton

// Ryoku adapter for minflair's SettingsService. Upstream kept its preferences
// in ~/.cache/quickshell/settings_prefs.json through shell heredocs and pushed
// fonts, cursor and scale to every app with python helpers. In Ryoku:
// - minflair's own preferences live in ~/.config/ryoku/subshells/minflair/
//   settings.json, the file Hub's Subshell settings page edits (store "item");
//   external edits are picked up live;
// - the GitHub token stays out of that file, in github-token beside it,
//   written with mode 0600 through stdin so it never reaches a command line;
// - fonts, cursor, terminal font, keyboard layouts and output scale are read
//   from Ryoku, which owns them (Hub > Appearance and Devices);
// - the first run copies the legacy file's values into the new file only when
//   the new file does not exist yet; the legacy file is left untouched.
Item {
    id: settingsService

    property bool settingsLoaded: false
    property int clipboardMaxItems: 100
    readonly property var enabledKbLayouts: RyokuUi.Wm.keyboardLayouts
    property string githubUsername: ""
    property string githubToken: ""
    property string musicPlayer: "none"
    property string musicPlayerCommand: ""
    // The browser comes from Hub > Apps > Default apps; an empty choice means
    // the system default, which is all the launcher needs.
    readonly property var availableBrowsers: []
    property string launcherBrowser: ""
    readonly property bool isSettingsLoading: !settingsLoaded
    property string quoteCategory: "All"
    readonly property string fontFamily: Ryoku.Theme.designFont("Geist")
    // Upstream's font scale resized every app; Hub owns text size now, so
    // minflair keeps its authored sizes.
    readonly property real fontScale: 1
    readonly property string kittyFontFamily: Ryoku.Config.terminalFontFamily
    readonly property real hyprScale: RyokuUi.Wm.outputScale(RyokuUi.Wm.focusedOutput)
    property bool clock24h: true
    property bool clockSeconds: false
    property bool clockShowDate: true
    readonly property string cursorTheme: Quickshell.env("XCURSOR_THEME") || ""
    readonly property int cursorSize: Number(Quickshell.env("XCURSOR_SIZE")) || Constants.size2Xl
    property string barStyle: "convex"
    // The bar entry registers itself while it is loaded. Island and Convex
    // draw the focus and bar widgets inside the bar only while the minflair
    // bar is on screen; with another bar they open as standalone windows.
    property int barRefs: 0
    readonly property bool barPresent: barRefs > 0
    readonly property bool barIslandMode: barPresent && barStyle === "island"
    readonly property bool barConvexMode: barPresent && barStyle === "convex"
    property string islandRightMode: "auto"
    property bool islandShowWorkspaces: false
    property bool islandShowTray: false
    property bool islandSinglePill: false
    readonly property int barWidgetHeight: 28
    property int numberOfWorkspaces: 10

    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/ryoku/subshells/minflair"
    readonly property string legacyPath: Quickshell.env("HOME") + "/.cache/quickshell/settings_prefs.json"
    // A FileView that is not preloaded ignores reload() until it has loaded
    // once, so the legacy file is read by giving it its path.
    property bool readLegacy: false
    readonly property var ownKeys: ["clipboardMaxItems", "githubUsername", "musicPlayer", "musicPlayerCommand", "launcherBrowser", "quoteCategory", "clock24h", "clockSeconds", "clockShowDate", "barStyle", "islandRightMode", "islandShowWorkspaces", "islandShowTray", "islandSinglePill", "numberOfWorkspaces"]
    readonly property var lookKeys: ["enableAnimations", "animationSpeedFactor", "hyprShadow", "hyprShadowRange", "hyprShadowRenderPower", "wpResizeMode", "wpCropGravity"]
    property bool _applying: false

    function registerBar() {
        barRefs += 1;
    }

    function unregisterBar() {
        barRefs = Math.max(0, barRefs - 1);
    }

    function hubOpen(page) {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", page]);
    }

    function saveSettings() {
        if (settingsLoaded)
            saveTimer.restart();

    }

    function load() {
        if (!settingsLoaded)
            prefsFile.reload();

    }

    function applyCursor(theme, size) {
        hubOpen("fonts-icons");
    }

    function applyFont(font, size) {
        hubOpen("fonts-icons");
    }

    function applyKittyFont(family) {
        hubOpen("terminal");
    }

    function syncLauncherBrowser() {
    }

    function snapshot() {
        let data = {
        };
        for (let k of ownKeys) data[k] = settingsService[k]
        data.enableAnimations = HyprlandService.userAnimations;
        data.animationSpeedFactor = HyprlandService.animationSpeedFactor;
        data.hyprShadow = HyprlandService.userShadow;
        data.hyprShadowRange = HyprlandService.hyprShadowRange;
        data.hyprShadowRenderPower = HyprlandService.hyprShadowRenderPower;
        data.wpResizeMode = HyprlandService.wpResizeMode;
        data.wpCropGravity = HyprlandService.wpCropGravity;
        return data;
    }

    function applyPrefs(prefs) {
        if (!prefs || typeof prefs !== "object")
            return ;

        _applying = true;
        for (let k of ownKeys) {
            if (prefs[k] !== undefined && prefs[k] !== null && typeof prefs[k] === typeof settingsService[k])
                settingsService[k] = prefs[k];

        }
        if (settingsService.barStyle !== "island")
            settingsService.barStyle = "convex";

        if (typeof prefs.enableAnimations === "boolean")
            HyprlandService.userAnimations = prefs.enableAnimations;

        if (typeof prefs.animationSpeedFactor === "number")
            HyprlandService.animationSpeedFactor = prefs.animationSpeedFactor;

        if (typeof prefs.hyprShadow === "boolean")
            HyprlandService.userShadow = prefs.hyprShadow;

        if (typeof prefs.hyprShadowRange === "number")
            HyprlandService.hyprShadowRange = prefs.hyprShadowRange;

        if (typeof prefs.hyprShadowRenderPower === "number")
            HyprlandService.hyprShadowRenderPower = prefs.hyprShadowRenderPower;

        if (typeof prefs.wpResizeMode === "string")
            HyprlandService.wpResizeMode = prefs.wpResizeMode;

        if (typeof prefs.wpCropGravity === "string")
            HyprlandService.wpCropGravity = prefs.wpCropGravity;

        _applying = false;
    }

    function parse(text) {
        try {
            return JSON.parse(text);
        } catch (e) {
            console.warn("minflair: settings file is not valid JSON, keeping defaults: " + e);
            return null;
        }
    }

    function finishLoad() {
        if (settingsLoaded)
            return ;

        settingsLoaded = true;
    }

    function writeToken(token) {
        tokenWriter.pending = token;
        if (!tokenWriter.running)
            tokenWriter.running = true;

    }

    onClipboardMaxItemsChanged: saveSettings()
    onGithubUsernameChanged: saveSettings()
    onGithubTokenChanged: {
        if (settingsLoaded && !_applying && githubToken !== tokenFile.loadedToken)
            writeToken(githubToken);

    }
    onMusicPlayerChanged: saveSettings()
    onMusicPlayerCommandChanged: saveSettings()
    onLauncherBrowserChanged: saveSettings()
    onQuoteCategoryChanged: saveSettings()
    onClock24hChanged: saveSettings()
    onClockSecondsChanged: saveSettings()
    onClockShowDateChanged: saveSettings()
    onBarStyleChanged: saveSettings()
    onIslandRightModeChanged: saveSettings()
    onIslandShowWorkspacesChanged: saveSettings()
    onIslandShowTrayChanged: saveSettings()
    onIslandSinglePillChanged: saveSettings()
    onNumberOfWorkspacesChanged: saveSettings()

    Timer {
        id: saveTimer

        interval: 500
        repeat: false
        onTriggered: {
            if (settingsService._applying)
                return ;

            prefsFile.setText(JSON.stringify(settingsService.snapshot(), null, 2) + "\n");
        }
    }

    FileView {
        id: prefsFile

        path: settingsService.configDir + "/settings.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            settingsService.applyPrefs(settingsService.parse(text()));
            settingsService.finishLoad();
        }
        onLoadFailed: (error) => {
            if (error === FileViewError.FileNotFound && !settingsService.settingsLoaded)
                settingsService.readLegacy = true;
            else
                settingsService.finishLoad();
        }
    }

    // Read once, only when the new file is missing. Its values are applied and
    // written to the new file; the legacy file is never modified.
    FileView {
        id: legacyFile

        path: settingsService.readLegacy ? settingsService.legacyPath : ""
        printErrors: false
        onLoaded: {
            const prefs = settingsService.parse(text());
            settingsService.applyPrefs(prefs);
            if (prefs && typeof prefs.githubToken === "string" && prefs.githubToken !== "") {
                settingsService.githubToken = prefs.githubToken;
                settingsService.writeToken(prefs.githubToken);
            }
            settingsService.finishLoad();
            prefsFile.setText(JSON.stringify(settingsService.snapshot(), null, 2) + "\n");
        }
        onLoadFailed: settingsService.finishLoad()
    }

    FileView {
        id: tokenFile

        property string loadedToken: ""

        path: settingsService.configDir + "/github-token"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            loadedToken = text().trim();
            settingsService._applying = true;
            settingsService.githubToken = loadedToken;
            settingsService._applying = false;
        }
    }

    // umask 077 applies to the temporary file too, so the token is never
    // readable by another user; the value arrives on stdin.
    Process {
        id: tokenWriter

        property string pending: ""

        command: ["sh", "-c", "umask 077 && mkdir -p \"$1\" && cat > \"$1/github-token.tmp\" && mv -f \"$1/github-token.tmp\" \"$1/github-token\"", "minflair-token", settingsService.configDir]
        stdinEnabled: true
        onStarted: {
            write(pending);
            stdinEnabled = false;
        }
        onExited: stdinEnabled = true
    }

}
