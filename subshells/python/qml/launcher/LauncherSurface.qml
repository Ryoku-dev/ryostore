import QtQuick
import shell.barkit as HyperionShape
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import ".."
import "../reusables"
import "../bar/faces/christmas"
import "actions.js" as LauncherActions
import "../quickactions/actions/CalculatorEngine.js" as MathEngine
import "."
import "./SearchProviders.js" as SearchProviders

ShellOverlayWindow {
    id: launcherWindow

    // Ryoku seam: as a launcher part this surface is hosted by the shell's
    // own launcher Scope (components/launcher/python/Main.qml), not
    // serpantinum's private LauncherController singleton: the Scope drives
    // visibility and the monitor, and the surface asks it to close.
    required property var host

    screen: host.hostScreen

    signal closeRequested()

    WlrLayershell.namespace: "qs-applauncher"
    overlayOpen: launcherWindow.isVisible
    exclusiveKeyboardFocus: true
    carveBarHole: true
    barHoleThickness: SurfaceRegistry.barInset
    dismissOnOutsideClick: true
    focusTarget: searchInput
    focusRetryInterval: 60
    maxFocusRetries: 4

    onOutsideClicked: closeLauncher()
    onEscapeDismissed: closeLauncher()

    function closeLauncher() {
        launcherWindow.closeRequested();
    }

    readonly property bool isVisible: host.hostVisible
    // The launcher contract reads the live query and result count.
    readonly property string query: searchInput.text
    readonly property int resultCount: appModel.count
    readonly property bool christmasRunning: Festive.decorations && launcherWindow.visible && container.animProgress > 0.01
    readonly property real panelRadius: container.dynamicCornerRadius
    readonly property real cornerTopLeft: bgCard.topLeftRadius
    readonly property real cornerTopRight: bgCard.topRightRadius
    readonly property real cornerBottomLeft: bgCard.bottomLeftRadius
    readonly property real cornerBottomRight: bgCard.bottomRightRadius
    property int configRevision: 0
    property bool appsLoaded: false
    property real introItems: 0.0
    property int currentTabIndex: 0

    readonly property var tabs: [
        { id: "apps", labelKey: "applauncher.tab_applications", fallback: "Applications", placeholderKey: "applauncher.placeholder", placeholderFallback: "Start with > for a command...", debounce: 80, run: q => launcherWindow.executeFilter(q) },
        { id: "files", labelKey: "applauncher.tab_files", fallback: "Files", placeholderKey: "applauncher.placeholder_files", placeholderFallback: "Search files or enter path...", debounce: 80, run: q => launcherWindow.executeFileSearch(q) },
        { id: "emojis", labelKey: "applauncher.tab_emojis", fallback: "Emojis", placeholderKey: "applauncher.placeholder_emojis", placeholderFallback: "Search emojis by name or keyword...", debounce: 60, run: q => launcherWindow.executeEmojiFilter(q) },
        { id: "windows", labelKey: "applauncher.tab_windows", fallback: "Windows", placeholderKey: "applauncher.placeholder_windows", placeholderFallback: "Search open windows...", debounce: 60, run: q => launcherWindow.executeWindowFilter(q) }
    ]

    readonly property var activeTab: tabs[currentTabIndex] || tabs[0]
    readonly property var tabTitles: {
        let _lang = (typeof I18n !== "undefined") ? I18n.currentLang : "";
        return tabs.map(t => (typeof I18n !== "undefined") ? I18n.t(t.labelKey, t.fallback) : t.fallback);
    }

    function runCurrentTabFilter(query) {
        let tab = tabs[currentTabIndex] || tabs[0];
        if (tab && typeof tab.run === "function") tab.run(query);
    }

    function scheduleCurrentTabFilter(query) {
        launcherWindow.pendingQuery = query;
        let tab = tabs[currentTabIndex] || tabs[0];
        filterDebounceTimer.interval = tab ? tab.debounce : 80;
        filterDebounceTimer.restart();
    }

    function saveLastTab() {
        if (lastTabWatcher.path !== "") {
            lastTabWatcher.setText(currentTabIndex + "\n");
        }
    }

    onCurrentTabIndexChanged: {
        saveLastTab();
        if (tabSwitch.currentIndex !== currentTabIndex) {
            tabSwitch.currentIndex = currentTabIndex;
        }
        if (currentTabIndex !== 2 && emojiBatchAnim.running) {
            emojiBatchAnim.running = false;
            lastEmojiQuery = "\0";
        }
        runCurrentTabFilter(searchInput.text);
        launcherWindow.grabInputFocus();
    }

    FileView {
        id: lastTabWatcher
        path: (typeof Caching !== "undefined" && typeof Caching.getCacheDir === "function") ? (Caching.getCacheDir("launcher") + "/last_tab.txt") : ""
        watchChanges: true
        blockLoading: true
        onFileChanged: reload()
        onLoaded: launcherWindow.applySavedTab()
    }

    function applySavedTab() {
        try {
            let val = lastTabWatcher.text().trim();
            if (val !== "") {
                let idx = parseInt(val);
                if (!isNaN(idx) && (idx >= 0 && idx <= 3)) {
                    launcherWindow.currentTabIndex = idx;
                    tabSwitch.currentIndex = idx;
                }
            }
        } catch(e) {}
    }

    function getItemProgress(idx) {
        if (introItems >= 1.0) return 1.0;
        if (introItems <= 0.0) return 0.0;
        let start = Math.min(idx, 10) * 0.04;
        let p = Math.min(1.0, Math.max(0.0, (introItems - start) / 0.42));
        if (p <= 0.0) return 0.0;
        if (p >= 1.0) return 1.0;
        let c1 = 0.85;
        let c3 = c1 + 1;
        return 1 + c3 * Math.pow(p - 1, 3) + c1 * Math.pow(p - 1, 2);
    }

    function getItemOpacity(idx) {
        if (introItems >= 1.0) return 1.0;
        if (introItems <= 0.0) return 0.0;
        let start = Math.min(idx, 10) * 0.04;
        let p = Math.min(1.0, Math.max(0.0, (introItems - start) / 0.28));
        return p;
    }

    function restartItemsIntro() {
        itemsIntroSequence.restart();
        introItems = 0.0;
    }

    SequentialAnimation {
        id: itemsIntroSequence
        running: false
        PauseAnimation { duration: 60 }
        NumberAnimation {
            target: launcherWindow
            property: "introItems"
            from: 0.0
            to: 1.0
            duration: 520
            easing.type: Easing.Linear
        }
    }

    Component.onCompleted: {
        if (smartRanking) {
            rankFetcher.running = true;
        }
        loadApps();
        appsLoaded = true;
        runCurrentTabFilter("");
    }

    Connections {
        target: (typeof Config !== "undefined") ? Config : null
        function onSettingsLoaded() {
            launcherWindow.closeLauncher();
            launcherWindow.configRevision++;
        }
    }

    Connections {
        target: (typeof I18n !== "undefined") ? I18n : null
        function onLanguageChanged() {
            if (launcherWindow.isVisible) {
                launcherWindow.loadApps();
                launcherWindow.runCurrentTabFilter(searchInput.text);
            } else {
                launcherWindow.appsLoaded = false;
            }
        }
    }

    Connections {
        target: (typeof DesktopEntries !== "undefined") ? DesktopEntries : null
        function onApplicationsChanged() {
            if (launcherWindow.isVisible) {
                launcherWindow.loadApps();
                if (launcherWindow.currentTabIndex === 0) {
                    launcherWindow.executeFilter(searchInput.text);
                }
            } else {
                launcherWindow.appsLoaded = false;
            }
        }
    }

    Connections {
        target: (typeof DesktopEntries !== "undefined" && DesktopEntries.applications) ? DesktopEntries.applications : null
        function onValuesChanged() {
            if (launcherWindow.isVisible) {
                launcherWindow.loadApps();
                if (launcherWindow.currentTabIndex === 0) {
                    launcherWindow.executeFilter(searchInput.text);
                }
            } else {
                launcherWindow.appsLoaded = false;
            }
        }
    }

    property var defaultLauncherSettings: ({
        "position": "top",
        "width": 600,
        "itemCount": 6,
        "terminalCommand": "kitty -e",
        "smartRanking": true,
        "searchProvider": "google",
        "appLayout": "list",
        "gridShowNames": true,
        "gridRows": 3,
        "gridColumns": 5
    })

    property var rawLauncherSettings: {
        let trackedRevision = configRevision;
        if (typeof Config !== "undefined" && Config.rawSettings && Config.rawSettings.launcher) {
            return Config.rawSettings.launcher;
        }
        if (typeof Config !== "undefined" && typeof Config.getSetting === "function") {
            return Config.getSetting("launcher", defaultLauncherSettings);
        }
        return defaultLauncherSettings;
    }

    property string launcherPosition: (rawLauncherSettings && rawLauncherSettings.position !== undefined) ? rawLauncherSettings.position : "top"
    property real customWidth: (rawLauncherSettings && rawLauncherSettings.width !== undefined && !isNaN(rawLauncherSettings.width) && rawLauncherSettings.width > 0) ? rawLauncherSettings.width : 600
    property int customItemCount: (rawLauncherSettings && rawLauncherSettings.itemCount !== undefined && !isNaN(rawLauncherSettings.itemCount) && rawLauncherSettings.itemCount > 0) ? rawLauncherSettings.itemCount : 6
    property string terminalCommand: (rawLauncherSettings && rawLauncherSettings.terminalCommand !== undefined) ? rawLauncherSettings.terminalCommand : "kitty -e"
    property string searchProvider: (rawLauncherSettings && rawLauncherSettings.searchProvider !== undefined) ? rawLauncherSettings.searchProvider : SearchProviders.DEFAULT_ID
    property bool smartRanking: (rawLauncherSettings && rawLauncherSettings.smartRanking !== undefined) ? rawLauncherSettings.smartRanking : true
    property string appLayout: (rawLauncherSettings && rawLauncherSettings.appLayout !== undefined) ? rawLauncherSettings.appLayout : "list"
    property bool gridShowNames: (rawLauncherSettings && rawLauncherSettings.gridShowNames !== undefined) ? rawLauncherSettings.gridShowNames : true
    property int gridRows: (rawLauncherSettings && rawLauncherSettings.gridRows !== undefined && !isNaN(rawLauncherSettings.gridRows) && rawLauncherSettings.gridRows > 0) ? rawLauncherSettings.gridRows : 3
    property int gridColumns: (rawLauncherSettings && rawLauncherSettings.gridColumns !== undefined && !isNaN(rawLauncherSettings.gridColumns) && rawLauncherSettings.gridColumns > 0) ? rawLauncherSettings.gridColumns : 5
    property bool specialQuery: false
    readonly property bool appGridActive: appLayout === "grid" && currentTabIndex === 0 && !specialQuery
    readonly property real appGridCellHeight: gridShowNames ? s(80) : s(60)

    onSmartRankingChanged: {
        if (launcherWindow.isVisible) {
            loadApps();
            if (launcherWindow.currentTabIndex === 0) {
                executeFilter(searchInput.text);
            }
        } else {
            launcherWindow.appsLoaded = false;
        }
    }

    readonly property string barStyle: SurfaceRegistry.barStyle
    readonly property string barPosition: SurfaceRegistry.barPosition
    readonly property bool barAutohide: SurfaceRegistry.barAutohide
    readonly property real barHeight: Math.round(s(SurfaceRegistry.barRawHeight))
    readonly property real barInset: SurfaceRegistry.barInset

    // Ryoku: a translucent bar does not read as a surface the launcher can
    // grow out of, so only a fully opaque solid/fill bar attaches it.
    readonly property real barOpacity: {
        let bar = SurfaceRegistry.barSettings;
        if (!bar || bar.opacity === undefined) return 1.0;
        let op = Number(bar.opacity);
        return op > 1.0 ? (op / 100.0) : op;
    }

    readonly property bool isBarAttachable: (SurfaceRegistry.isSolidBar || SurfaceRegistry.isFillBar) && Math.round(barOpacity * 100) >= 100
    readonly property bool barMatchesLauncher: isBarAttachable && (attachEdge === barPosition) && !isBarEffectivelyHidden

    property string attachEdge: launcherPosition
    property bool isSideAttached: attachEdge === "left" || attachEdge === "right"
    property bool isCentered: attachEdge === "center"

    onAttachEdgeChanged: {
        if (mountedReady) launcherWindow.closeLauncher();
    }

    onBarStyleChanged: {
        if (mountedReady) launcherWindow.closeLauncher();
    }

    onBarPositionChanged: {
        if (mountedReady) launcherWindow.closeLauncher();
    }

    property real cornerRadius: ThemeBackend.borderRadius <= 16 ? ThemeBackend.borderRadius * 2 : Math.min(32, 32 - 16 * Math.exp(-(ThemeBackend.borderRadius - 16) / 12))
    property real outerCornerRadius: cornerRadius

    property real baseLauncherWidth: s(customWidth)
    property real collapsedCenterHeight: s(110)

    property real targetLauncherHeight: {
        let headerH = s(36) + s(28) + s(8) + s(28);
        if (currentTabIndex === 2) {
            let totalRows = Math.ceil(emojiTargetCount / 5);
            if (totalRows <= 0) {
                return headerH;
            }
            return headerH + s(8) + (Math.min(totalRows, customItemCount) * s(60));
        }
        if (appGridActive) {
            let gridTotalRows = Math.ceil(appModel.count / gridColumns);
            if (gridTotalRows <= 0) {
                return headerH;
            }
            return headerH + s(8) + (Math.min(gridTotalRows, gridRows) * appGridCellHeight);
        }
        let count = Math.min(appModel.count, customItemCount);
        if (count <= 0) {
            return headerH;
        }
        return headerH + s(8) + (count * s(48));
    }

    property real animatedLauncherHeight: targetLauncherHeight
    Behavior on animatedLauncherHeight {
        NumberAnimation {
            duration: 250
            easing.type: Easing.OutCubic
        }
    }

    visible: launcherReveal.active

    property var allApps: []
    property var usageRanks: ({ "focus": {}, "launch": {}, "context": {} })
    property bool ranksLoaded: false
    property bool isKeyboardNav: false
    property string pendingQuery: ""

    function makeItem(kind, name, description, icon, fontIcon, score, payload) {
        return {
            kind: kind,
            payload: payload || "",
            name: name || "",
            description: description || "",
            icon: icon || "",
            fontIcon: fontIcon || "",
            score: score || 0
        };
    }

    // Ryoku seam: icons resolve through the shell's icon index (plain file://
    // URLs, "" when the theme lacks the name) rather than image://icon/, so a
    // missing icon falls back to the glyph badge.
    function iconSource(icon) {
        let ic = String(icon || "");
        if (ic === "") return "";
        if (ic.startsWith("file://") || ic.startsWith("image://") || ic.startsWith("http://") || ic.startsWith("https://")) return ic;
        if (ic.startsWith("/")) return "file://" + ic;
        return Ryoku.Icons.path(ic.replace(/\.(png|svg|xpm|ico)$/i, ""), true);
    }

    function grabInputFocus() {
        launcherWindow.acquireFocus();
    }

    Process {
        id: rankFetcher
        running: false
        command: ["python3", Qt.resolvedUrl("app_rank.py").toString().replace("file://", ""), "--rank"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    if (this.text && this.text.trim().length > 0) {
                        let firstRanks = !launcherWindow.ranksLoaded;
                        launcherWindow.usageRanks = JSON.parse(this.text);
                        launcherWindow.ranksLoaded = true;
                        if (firstRanks || !launcherWindow.isVisible || appModel.count === 0) {
                            launcherWindow.loadApps();
                            launcherWindow.appsLoaded = true;
                            if (launcherWindow.currentTabIndex === 0) {
                                launcherWindow.executeFilter(searchInput.text);
                            }
                        }
                    }
                } catch(e) {}
            }
        }
    }

    property string fileSearchScript: "import os, sys, json\nq = sys.argv[1] if len(sys.argv) > 1 else ''\nhome = os.path.expanduser('~')\nres = []\nif q.startswith('/') or q.startswith('~'):\n    p = os.path.expanduser(q)\n    d = p if (os.path.isdir(p) and (q.endswith('/') or q.endswith('\\\\'))) else (os.path.dirname(p) or home)\n    pref = '' if (os.path.isdir(p) and (q.endswith('/') or q.endswith('\\\\'))) else os.path.basename(p).lower()\n    if os.path.isdir(d):\n        try:\n            entries = sorted(os.listdir(d), key=lambda x: (not os.path.isdir(os.path.join(d, x)), x.lower()))\n            for item in entries:\n                if item.startswith('.') and not pref.startswith('.'):\n                    continue\n                if not pref or pref in item.lower():\n                    full = os.path.join(d, item)\n                    res.append({'name': item, 'path': full, 'isDir': os.path.isdir(full)})\n                    if len(res) >= 40: break\n        except Exception: pass\nelse:\n    s = q.lower().strip()\n    targets = [home, os.path.join(home, 'Desktop'), os.path.join(home, 'Documents'), os.path.join(home, 'Downloads'), os.path.join(home, 'Pictures'), os.path.join(home, 'Videos'), os.path.join(home, 'Music')]\n    seen = set()\n    for t in targets:\n        if not os.path.isdir(t): continue\n        try:\n            for root, dirs, files in os.walk(t):\n                rel = os.path.relpath(root, t)\n                if rel != '.' and rel.count(os.sep) >= 2:\n                    dirs.clear()\n                    continue\n                dirs[:] = [dr for dr in dirs if not dr.startswith('.') and dr not in ('node_modules', '.git', '.cache', 'target', 'build', '.local')]\n                if s:\n                    for dr in dirs:\n                        if s in dr.lower():\n                            full = os.path.join(root, dr)\n                            if full not in seen:\n                                seen.add(full)\n                                res.append({'name': dr, 'path': full, 'isDir': True})\n                                if len(res) >= 40: break\n                for fn in files:\n                    if fn.startswith('.'): continue\n                    if not s or s in fn.lower():\n                        full = os.path.join(root, fn)\n                        if full not in seen:\n                            seen.add(full)\n                            res.append({'name': fn, 'path': full, 'isDir': False})\n                            if len(res) >= 40: break\n                if len(res) >= 40: break\n        except Exception: pass\n        if len(res) >= 40: break\nprint(json.dumps(res[:40]))"

    Process {
        id: fileSearchProcess
        running: false
        command: []

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    if (this.text && this.text.trim().length > 0) {
                        let parsed = JSON.parse(this.text);
                        let items = [];
                        for (let i = 0; i < parsed.length; i++) {
                            let p = parsed[i];
                            items.push(launcherWindow.makeItem(
                                "file",
                                p.name,
                                p.path,
                                "",
                                launcherWindow.getFileFontIcon(p.name, p.isDir),
                                0,
                                p.path
                            ));
                        }
                        if (launcherWindow.currentTabIndex === 1) {
                            launcherWindow.applyModelItems(items);
                        }
                    } else if (launcherWindow.currentTabIndex === 1) {
                        launcherWindow.applyModelItems([]);
                    }
                } catch(e) {}
            }
        }
    }

    function getFileFontIcon(name, isDir) {
        if (isDir) return "󰉋";
        let ext = name.split(".").pop().toLowerCase();
        if (["png", "jpg", "jpeg", "webp", "gif", "svg"].indexOf(ext) !== -1) return "󰋩";
        if (["mp4", "mkv", "webm", "avi", "mov"].indexOf(ext) !== -1) return "󰕧";
        if (["mp3", "wav", "flac", "ogg", "m4a"].indexOf(ext) !== -1) return "󰎆";
        if (["zip", "tar", "gz", "xz", "7z", "rar", "bz2"].indexOf(ext) !== -1) return "󰛫";
        if (["pdf"].indexOf(ext) !== -1) return "󰈦";
        if (["js", "ts", "qml", "py", "sh", "rs", "c", "cpp", "h", "json", "html", "css", "nix"].indexOf(ext) !== -1) return "󰅩";
        if (["txt", "md", "doc", "docx", "odt"].indexOf(ext) !== -1) return "󰈙";
        return "󰈔";
    }

    Timer {
        id: keyboardNavTimer
        interval: 500
        repeat: false
        onTriggered: {
            launcherWindow.isKeyboardNav = false;
        }
    }

    Timer {
        id: filterDebounceTimer
        interval: 80
        repeat: false
        onTriggered: {
            launcherWindow.runCurrentTabFilter(launcherWindow.pendingQuery);
        }
    }

    function applyVisibleState() {
        if (isVisible) {
            launcherWindow.applySavedTab();
            tabSwitch.currentIndex = launcherWindow.currentTabIndex;
            restartItemsIntro();
            if (!launcherWindow.appsLoaded) {
                launcherWindow.loadApps();
                launcherWindow.appsLoaded = true;
            }
            if (searchInput.text !== "") {
                searchInput.clear();
            }
            filterDebounceTimer.stop();
            runCurrentTabFilter("");
            if (launcherWindow.smartRanking && !rankFetcher.running) {
                rankFetcher.running = true;
            }
            launcherWindow.acquireFocus();
        } else {
            if (emojiBatchAnim.running) {
                emojiBatchAnim.running = false;
                lastEmojiQuery = "\0";
            }
            itemsIntroSequence.stop();
            launcherWindow.appsLoaded = false;
            filterDebounceTimer.stop();
            launcherWindow.stopFocusAcquire();
            keyboardNavTimer.stop();
            if (fileSearchProcess.running) {
                fileSearchProcess.running = false;
            }
        }
    }

    onVisibleChanged: {
        if (!visible && !isVisible) {
            introItems = 0.0;
            appList.resetScroll();
            appGrid.resetScroll();
            emojiGrid.resetScroll();
            if (launcherWindow.smartRanking) {
                loadApps();
                executeFilter("");
            }
        }
    }

    onIsVisibleChanged: {
        if (mountedReady) applyVisibleState();
    }

    onMountedReadyChanged: {
        if (mountedReady && launcherWindow.isVisible) applyVisibleState();
    }

    function normalizeDecimalCommas(expr) {
        let out = "";
        let parens = [];
        for (let i = 0; i < expr.length; i++) {
            let ch = expr[i];
            if (ch === "(") {
                parens.push({ isPow: /pow\s*$/i.test(expr.substring(0, i)), commas: 0 });
            } else if (ch === ")") {
                parens.pop();
            } else if (ch === ",") {
                let top = parens.length > 0 ? parens[parens.length - 1] : null;
                if (top && top.isPow) {
                    if (++top.commas > 1) return null;
                    out += ch;
                    continue;
                }
                if (/\d/.test(expr[i - 1] || "") && /\d/.test(expr[i + 1] || "")) {
                    out += ".";
                    continue;
                }
                return null;
            }
            out += ch;
        }
        return out;
    }

    function evaluateMath(expr) {
        if (!expr) return null;
        let trimmed = expr.trim();
        if (trimmed.length === 0 || trimmed.startsWith(">")) return null;

        let normalized = normalizeDecimalCommas(trimmed);
        if (normalized === null) return null;

        return MathEngine.launcherResult(normalized);
    }

    function loadApps() {
        let arr = [];

        if (typeof DesktopEntries !== "undefined" && DesktopEntries.applications && DesktopEntries.applications.values) {
            let entries = DesktopEntries.applications.values;
            for (let i = 0; i < entries.length; i++) {
                let e = entries[i];
                if (e.noDisplay) continue;

                let score = 0;
                if (launcherWindow.smartRanking) {
                    let wmclassLower = (e.startupClass || "").toLowerCase();
                    let idLower = e.id.toLowerCase();
                    let baseName = idLower.endsWith(".desktop") ? idLower.slice(0, -8) : idLower;
                    let appNameLower = (e.name || "").toLowerCase();

                    let f_score = usageRanks.focus[wmclassLower] || 0;
                    if (f_score === 0) f_score = usageRanks.focus[baseName] || 0;
                    if (f_score === 0) f_score = usageRanks.focus[appNameLower] || 0;

                    let l_score = usageRanks.launch[e.name] || 0;

                    let c_score = (usageRanks.context && usageRanks.context[wmclassLower]) || 0;
                    if (c_score === 0) c_score = (usageRanks.context && usageRanks.context[baseName]) || 0;
                    if (c_score === 0) c_score = (usageRanks.context && usageRanks.context[appNameLower]) || 0;

                    score = f_score + l_score + (0.5 * c_score);
                }

                arr.push({
                    kind: "app",
                    payload: e.id,
                    name: e.name,
                    description: e.comment || "",
                    searchTerms: [e.genericName || ""].concat(e.keywords || []).join(" ").toLowerCase(),
                    icon: e.icon || "",
                    fontIcon: "",
                    score: score
                });
            }
        }

        let widgetList = (typeof LauncherActions !== "undefined" && LauncherActions.panelActions)
            ? LauncherActions.panelActions(typeof I18n !== "undefined" ? I18n : null)
            : [];

        for (let j = 0; j < widgetList.length; j++) {
            let w = widgetList[j];
            let wScore = 0;
            if (launcherWindow.smartRanking) {
                wScore = (usageRanks.launch && (usageRanks.launch[w.id] || usageRanks.launch[w.name] || usageRanks.launch["qs-widget-" + w.id])) || 0;
            }
            arr.push({
                kind: "widget",
                payload: w.id,
                name: w.name,
                description: w.description || "",
                searchTerms: "",
                icon: w.icon || "",
                fontIcon: w.fontIcon || "",
                score: wScore
            });
        }

        arr.sort(function(a, b) {
            if (launcherWindow.smartRanking && a.score !== b.score) {
                return b.score - a.score;
            }
            return a.name.localeCompare(b.name);
        });

        let unique = {};
        let finalArr = [];
        for (let i = 0; i < arr.length; i++) {
            if (!unique[arr[i].name]) {
                unique[arr[i].name] = true;
                finalArr.push(arr[i]);
            }
        }

        launcherWindow.allApps = finalArr;
    }

    ListModel {
        id: appModel
    }

    ListModel {
        id: emojiModel
    }

    property var emojiSearch: null
    property var emojiSearchComponent: null
    property bool emojiFilterPending: false
    property var pendingEmojiResults: []
    property int pendingEmojiCursor: 0
    property int emojiTargetCount: 0
    property string lastEmojiQuery: "\0"

    FrameAnimation {
        id: emojiBatchAnim
        running: false
        onTriggered: launcherWindow.pumpEmojiBatch()
    }

    function preloadEmojiSearch() {
        if (emojiSearch || emojiSearchComponent) return;
        let comp = Qt.createComponent(Qt.resolvedUrl("EmojiSearch.qml"), Component.Asynchronous);
        emojiSearchComponent = comp;
        if (comp.status === Component.Ready) {
            finishEmojiSearchLoad();
        } else if (comp.status === Component.Loading) {
            comp.statusChanged.connect(finishEmojiSearchLoad);
        } else {
            console.warn("Failed to load emoji search:", comp.errorString());
            emojiSearchComponent = null;
        }
    }

    function finishEmojiSearchLoad() {
        let comp = emojiSearchComponent;
        if (!comp) return;
        if (comp.status === Component.Ready) {
            if (!emojiSearch) {
                emojiSearch = comp.createObject(launcherWindow);
            }
            if (emojiFilterPending) {
                emojiFilterPending = false;
                if (launcherWindow.currentTabIndex === 2) {
                    executeEmojiFilter(searchInput.text);
                }
            }
        } else if (comp.status === Component.Error) {
            console.warn("Failed to load emoji search:", comp.errorString());
            emojiSearchComponent = null;
            emojiFilterPending = false;
        }
    }

    function ensureEmojiSearch() {
        if (!emojiSearch) {
            preloadEmojiSearch();
        }
        return emojiSearch;
    }

    function executeEmojiFilter(query) {
        launcherWindow.isKeyboardNav = false;
        if (keyboardNavTimer.running) keyboardNavTimer.stop();

        let normalizedQuery = query ? query.trim() : "";
        let search = ensureEmojiSearch();
        if (!search) {
            emojiFilterPending = true;
            return;
        }

        if (normalizedQuery === lastEmojiQuery && !emojiBatchAnim.running && emojiModel.count === emojiTargetCount) {
            emojiGrid.resetScroll();
            emojiGrid.currentIndex = emojiModel.count > 0 ? 0 : -1;
            return;
        }

        let results = search.search(normalizedQuery, 150);
        applyEmojiModelItems(results, normalizedQuery);
    }

    function pumpEmojiBatch() {
        let list = pendingEmojiResults;
        let total = list.length;
        let cursor = pendingEmojiCursor;
        if (cursor >= total) {
            emojiBatchAnim.running = false;
            return;
        }

        let visibleBudget = (customItemCount + 2) * 5;
        let chunkSize = cursor < visibleBudget ? 10 : 30;
        let end = Math.min(total, cursor + chunkSize);

        for (let i = cursor; i < end; i++) {
            let target = list[i];
            if (i < emojiModel.count) {
                let cur = emojiModel.get(i);
                if (cur.emoji !== target.emoji || cur.name !== target.name) {
                    emojiModel.set(i, {
                        emoji: target.emoji,
                        name: target.name
                    });
                }
            } else {
                emojiModel.append({
                    emoji: target.emoji,
                    name: target.name
                });
            }
        }

        pendingEmojiCursor = end;
        if (pendingEmojiCursor >= total) {
            emojiBatchAnim.running = false;
        }
    }

    function applyEmojiModelItems(filtered, normalizedQuery) {
        emojiBatchAnim.running = false;
        pendingEmojiResults = filtered;
        pendingEmojiCursor = 0;
        emojiTargetCount = filtered.length;
        lastEmojiQuery = normalizedQuery;

        if (emojiModel.count > filtered.length) {
            emojiModel.remove(filtered.length, emojiModel.count - filtered.length);
        }

        let visibleCount = customItemCount * 5;
        let immediateExisting = Math.min(emojiModel.count, Math.min(filtered.length, visibleCount));
        for (let i = 0; i < immediateExisting; i++) {
            let cur = emojiModel.get(i);
            let target = filtered[i];
            if (cur.emoji !== target.emoji || cur.name !== target.name) {
                emojiModel.set(i, {
                    emoji: target.emoji,
                    name: target.name
                });
            }
        }
        pendingEmojiCursor = immediateExisting;

        if (pendingEmojiCursor < filtered.length && pendingEmojiCursor < 10) {
            pumpEmojiBatch();
        }
        if (pendingEmojiCursor < filtered.length) {
            emojiBatchAnim.running = true;
        }

        emojiGrid.resetScroll();
        if (emojiModel.count > 0) {
            emojiGrid.currentIndex = 0;
        } else {
            emojiGrid.currentIndex = -1;
        }
    }

    function executeFileSearch(query) {
        launcherWindow.isKeyboardNav = false;
        if (keyboardNavTimer.running) keyboardNavTimer.stop();
        if (fileSearchProcess.running) {
            fileSearchProcess.running = false;
        }
        fileSearchProcess.command = ["python3", "-c", launcherWindow.fileSearchScript, query ? query.trim() : ""];
        fileSearchProcess.running = true;
    }

    readonly property bool windowsTabActive: isVisible && currentTabIndex === 3

    // Ryoku seam: upstream's WindowTracker is not shipped; the window
    // manager seam (Wm) reports every window and focuses one on either
    // compositor.
    Connections {
        target: launcherWindow.windowsTabActive ? Wm : null
        function onWindowsChanged() {
            let cur = (appList.currentIndex >= 0 && appList.currentIndex < appModel.count) ? appModel.get(appList.currentIndex) : null;
            let selected = (cur && cur.kind === "window") ? cur.payload : "";
            launcherWindow.executeWindowFilter(searchInput.text);
            if (selected === "") return;
            for (let i = 0; i < appModel.count; i++) {
                let it = appModel.get(i);
                if (it && it.kind === "window" && it.payload === selected) {
                    appList.currentIndex = i;
                    break;
                }
            }
        }
    }

    function workspaceLabel(ws) {
        if (ws === undefined || ws === null || ws === "") return "";
        let entry = Wm.workspaceById(String(ws)) || Wm.workspaceByName(String(ws));
        return entry && entry.name !== undefined && entry.name !== "" ? String(entry.name) : String(ws);
    }

    function workspaceOrder(ws) {
        let entry = Wm.workspaceById(String(ws)) || Wm.workspaceByName(String(ws));
        if (entry && typeof entry.index === "number") return entry.index;
        let n = parseInt(entry ? entry.name : ws);
        return isNaN(n) ? 0 : n;
    }

    function executeWindowFilter(query) {
        launcherWindow.isKeyboardNav = false;
        if (keyboardNavTimer.running) keyboardNavTimer.stop();

        let q = query ? query.toLowerCase().trim() : "";
        let wins = (Wm.windows || []).map(function(w, seq) {
            return { w: w, seq: seq, order: launcherWindow.workspaceOrder(w.workspace) };
        });
        wins.sort(function(a, b) {
            if (a.w.output !== b.w.output) return String(a.w.output).localeCompare(String(b.w.output));
            if (a.order !== b.order) return a.order - b.order;
            return a.seq - b.seq;
        });

        let items = [];
        for (let i = 0; i < wins.length; i++) {
            let w = wins[i].w;
            let entry = w.appId ? DesktopEntries.heuristicLookup(w.appId) : null;
            let appName = (entry && entry.name) ? entry.name : (w.appId || "");
            let title = w.title || appName;
            let wsLabel = launcherWindow.workspaceLabel(w.workspace);

            if (q.length > 0) {
                let hay = (title + " " + appName + " " + (w.appId || "") + " " + wsLabel).toLowerCase();
                if (!hay.includes(q) && !isSubsequence(q, title.toLowerCase())) continue;
            }

            let parts = [];
            if (appName && appName !== title) parts.push(appName);
            if (wsLabel) {
                parts.push(typeof I18n !== "undefined" ? I18n.t("applauncher.window_workspace", { ws: wsLabel }) : ("Workspace " + wsLabel));
            }
            if (w.output) parts.push(w.output);

            let icon = Ryoku.Icons.appIcon(w.appId || "");

            items.push(launcherWindow.makeItem(
                "window",
                title,
                parts.join(" · "),
                icon,
                icon ? "" : "󰖯",
                0,
                String(w.id)
            ));
        }

        applyModelItems(items);
    }

    function isSubsequence(sub, str) {
        let i = 0;
        let j = 0;
        while (i < sub.length && j < str.length) {
            if (sub[i] === str[j]) {
                i++;
            }
            j++;
        }
        return i === sub.length;
    }

    function applyModelItems(filtered) {
        let minCount = Math.min(appModel.count, filtered.length);
        for (let i = 0; i < minCount; i++) {
            let cur = appModel.get(i);
            let target = filtered[i];
            if (cur.kind !== target.kind
                || cur.payload !== target.payload
                || cur.name !== target.name
                || cur.description !== target.description
                || cur.icon !== target.icon
                || cur.fontIcon !== target.fontIcon
                || cur.score !== target.score) {
                appModel.set(i, target);
            }
        }

        if (appModel.count > filtered.length) {
            for (let i = appModel.count - 1; i >= filtered.length; i--) {
                appModel.remove(i);
            }
        } else if (appModel.count < filtered.length) {
            for (let i = appModel.count; i < filtered.length; i++) {
                appModel.append(filtered[i]);
            }
        }

        appList.resetScroll();
        appGrid.resetScroll();

        if (appModel.count > 0) {
            appList.currentIndex = 0;
        } else {
            appList.currentIndex = -1;
        }
    }

    function executeFilter(query) {
        launcherWindow.isKeyboardNav = false;
        if (keyboardNavTimer.running) keyboardNavTimer.stop();

        let rawTrimmed = query.trim();
        let q = query.toLowerCase().trim();
        let filtered = [];
        launcherWindow.specialQuery = rawTrimmed.startsWith(">") || rawTrimmed.startsWith("?");

        if (rawTrimmed.startsWith(">")) {
            let cmd = rawTrimmed.substring(1).trim();
            if (cmd.length > 0) {
                filtered.push(launcherWindow.makeItem(
                    "command",
                    "> " + cmd,
                    typeof I18n !== "undefined" ? I18n.t("applauncher.command_run", { cmd: cmd }) : ("Execute command: " + cmd),
                    "",
                    "󰆍",
                    10000000,
                    cmd
                ));
            } else {
                filtered.push(launcherWindow.makeItem(
                    "hint",
                    "> ...",
                    typeof I18n !== "undefined" ? I18n.t("applauncher.command_hint") : "Type a command to execute",
                    "",
                    "󰆍",
                    10000000,
                    ""
                ));
            }
        }

        if (rawTrimmed.startsWith("?")) {
            let term = rawTrimmed.substring(1).trim();
            let provider = SearchProviders.find(launcherWindow.searchProvider);
            filtered.push(launcherWindow.makeItem(
                term.length > 0 ? "search" : "hint",
                term.length > 0 ? "? " + term : "? ...",
                term.length > 0
                    ? (typeof I18n !== "undefined" ? I18n.t("applauncher.search_run", { provider: provider.name }) : ("Search " + provider.name))
                    : (typeof I18n !== "undefined" ? I18n.t("applauncher.search_hint", { provider: provider.name }) : "Type to search the web"),
                "",
                "󰖟",
                10000000,
                term.length > 0 ? SearchProviders.urlFor(launcherWindow.searchProvider, term) : ""
            ));
            applyModelItems(filtered);
            return;
        }

        let mathResult = evaluateMath(rawTrimmed);
        if (mathResult !== null) {
            launcherWindow.specialQuery = true;
            filtered.push(launcherWindow.makeItem(
                "calc",
                rawTrimmed + " = " + mathResult,
                typeof I18n !== "undefined" ? I18n.t("applauncher.calc_result") : "Calculation result (Enter to copy)",
                "",
                "󰃬",
                9000000,
                mathResult
            ));
        }

        for (let i = 0; i < allApps.length; i++) {
            let app = allApps[i];
            let nameLower = app.name ? app.name.toLowerCase() : "";
            let descLower = app.description ? app.description.toLowerCase() : "";
            let termsLower = app.searchTerms || "";

            let matchQuality = 0;
            let matches = false;

            if (q.length === 0) {
                matches = true;
            } else if (!rawTrimmed.startsWith(">")) {
                if (nameLower === q) {
                    matchQuality = 100000;
                    matches = true;
                } else if (nameLower.startsWith(q)) {
                    matchQuality = 50000;
                    matches = true;
                } else if (nameLower.includes(q)) {
                    matchQuality = 10000;
                    matches = true;
                } else if (descLower.includes(q)) {
                    matchQuality = 5000;
                    matches = true;
                } else if (termsLower.includes(q)) {
                    matchQuality = 3000;
                    matches = true;
                } else if (isSubsequence(q, nameLower)) {
                    matchQuality = 1000;
                    matches = true;
                }
            }

            if (matches) {
                filtered.push(launcherWindow.makeItem(
                    app.kind,
                    app.name,
                    app.description,
                    app.icon,
                    app.fontIcon || "",
                    app.score + matchQuality,
                    app.payload
                ));
            }
        }

        if (q.length > 0) {
            filtered.sort(function(a, b) {
                if (a.score !== b.score) {
                    return b.score - a.score;
                }
                return a.name.localeCompare(b.name);
            });
        }

        applyModelItems(filtered);
    }

    function activateIndex(index) {
        if (index < 0 || index >= appModel.count) return;
        let item = appModel.get(index);
        if (!item || item.kind === "hint") return;

        switch (item.kind) {
        case "file": {
            let script = "p=\"$1\"\n"
                + "if [ -d \"$p\" ]; then\n"
                + "  xdg-open \"$p\"\n"
                + "  exit 0\n"
                + "fi\n"
                + "mime=$(xdg-mime query filetype \"$p\" 2>/dev/null)\n"
                + "handler=\"\"\n"
                + "if [ -n \"$mime\" ]; then\n"
                + "  handler=$(xdg-mime query default \"$mime\" 2>/dev/null)\n"
                + "fi\n"
                + "if [ -n \"$handler\" ]; then\n"
                + "  xdg-open \"$p\" 2>/dev/null && exit 0\n"
                + "fi\n"
                + "if command -v nautilus >/dev/null 2>&1; then\n"
                + "  nautilus --select \"$p\" >/dev/null 2>&1 &\n"
                + "else\n"
                + "  xdg-open \"$(dirname \"$p\")\" >/dev/null 2>&1 &\n"
                + "fi";
            Spawn.runApp(["bash", "-c", script, "_", item.payload], { label: "file" });
            closeLauncher();
            return;
        }
        case "window": {
            if (item.payload) Wm.focusWindow(item.payload);
            closeLauncher();
            return;
        }
        case "search":
            if (item.payload) Spawn.runApp(["xdg-open", item.payload], { label: "browser" });
            closeLauncher();
            return;
        case "command":
            if (item.payload && item.payload.trim().length > 0) {
                let term = launcherWindow.terminalCommand ? launcherWindow.terminalCommand.trim() : "";
                let fullCmd = term !== "" ? (term + " " + item.payload) : item.payload;
                Spawn.runApp(["bash", "-c", fullCmd], { label: term.split(/\s+/)[0] || "terminal" });
            }
            closeLauncher();
            return;
        case "calc":
            Spawn.run(["wl-copy", "--", item.payload]);
            closeLauncher();
            return;
        case "widget":
            launchWidget(item.name, item.payload);
            return;
        default:
            launchApp(item.name, item.payload);
            return;
        }
    }

    function activateEmoji(index) {
        if (index < 0 || index >= emojiModel.count) return;
        let item = emojiModel.get(index);
        if (!item) return;
        Spawn.run(["wl-copy", "--", item.emoji]);
        closeLauncher();
    }

    function logLaunch(name) {
        Spawn.run(["python3", Qt.resolvedUrl("app_rank.py").toString().replace("file://", ""), "--log-launch", "--name", name]);
    }

    function launchWidget(widgetName, widgetTarget) {
        if (widgetTarget) {
            launcherWindow.logLaunch(widgetTarget);
        }
        if (widgetName && widgetName !== widgetTarget) {
            launcherWindow.logLaunch(widgetName);
        }
        closeLauncher();
        // The python stage router (also handles wallpaper/launcher hand-offs).
        Runtime.command("open", widgetTarget, "");
    }

    function launchApp(appName, desktopId) {
        let entry = DesktopEntries.byId(desktopId);
        if (entry) {
            Ryoku.AppLaunch.run(entry, null);
        }
        launcherWindow.logLaunch(appName);
        closeLauncher();
    }

    // Upstream draws the launcher from the shared surface field so it joins
    // the python bar; Ryoku can host this launcher under any bar style, so the
    // field is used only where the python bar publishes its shape on this
    // output. Elsewhere the card below paints itself in the launcher palette.
    readonly property bool pythonBarField: SurfaceRegistry.windowOf("bars", launcherWindow.screen ? launcherWindow.screen.name : "") !== null

    AttachedSurface {
        id: launcherSurface
        kind: "launcher"
        visible: launcherWindow.pythonBarField && container.animProgress > 0.001 && container.width > 0 && container.height > 0
        opacity: container.opacity
        color: ThemeBackend.liquidGlass ? "transparent" : ThemeBackend.dockLauncherBase
        rects: [{ x: container.x, y: container.y, w: container.width, h: container.height, r: [bgCard.topLeftRadius, bgCard.topRightRadius, bgCard.bottomRightRadius, bgCard.bottomLeftRadius] }]
        filletRadius: launcherWindow.isCentered ? 0 : container.dynamicCornerRadius
        attachTo: launcherWindow.barMatchesLauncher ? ["bar"] : []
        publishShape: launcherWindow.barMatchesLauncher
        edges: (launcherWindow.isCentered || launcherWindow.barMatchesLauncher) ? [] : [launcherWindow.attachEdge]
    }

    Item {
        id: container

        MouseArea {
            anchors.fill: parent
        }

        SpringProgress {
            id: launcherReveal
            open: launcherWindow.mountedReady && launcherWindow.isVisible
            openDuration: 520
            closeDuration: launcherWindow.isCentered ? 200 : 150
        }

        readonly property real animProgress: launcherReveal.value

        property real dynamicCornerRadius: Math.round(Math.max(0, Math.min(launcherWindow.outerCornerRadius, (launcherWindow.isSideAttached ? width : height) * 0.5)))

        x: {
            if (launcherWindow.attachEdge === "left") {
                return launcherWindow.barMatchesLauncher ? launcherWindow.barInset : 0;
            }
            if (launcherWindow.attachEdge === "right") {
                let offset = launcherWindow.barMatchesLauncher ? launcherWindow.barInset : 0;
                return (launcherWindow.width - offset) - width;
            }
            return Math.floor((launcherWindow.width - width) / 2);
        }

        y: {
            if (launcherWindow.attachEdge === "top") {
                return launcherWindow.barMatchesLauncher ? launcherWindow.barInset : 0;
            }
            if (launcherWindow.attachEdge === "bottom") {
                let offset = launcherWindow.barMatchesLauncher ? launcherWindow.barInset : 0;
                return (launcherWindow.height - offset) - height;
            }
            return Math.floor((launcherWindow.height - height) / 2);
        }

        width: launcherWindow.isSideAttached
               ? Math.round(launcherWindow.baseLauncherWidth * animProgress)
               : Math.round(launcherWindow.baseLauncherWidth)

        height: {
            if (launcherWindow.isCentered) {
                let baseH = launcherWindow.collapsedCenterHeight;
                let targetH = Math.max(baseH, launcherWindow.animatedLauncherHeight);
                return baseH + (targetH - baseH) * animProgress;
            }
            if (!launcherWindow.isSideAttached) {
                return launcherWindow.animatedLauncherHeight * animProgress;
            }
            return launcherWindow.animatedLauncherHeight;
        }

        opacity: launcherWindow.isCentered
                 ? Math.max(0.0, Math.min(1.0, animProgress * 1.5))
                 : ((launcherWindow.isVisible || animProgress > 0.001) ? 1.0 : 0.0)

        transformOrigin: Item.Center

        // Ryoku: the screen-edge fillets the surface field draws upstream.
        Item {
            anchors.fill: parent
            visible: !launcherWindow.pythonBarField

            Shape {
                visible: launcherWindow.attachEdge === "top" && container.dynamicCornerRadius > 0.5
                x: -container.dynamicCornerRadius
                y: 0
                width: container.dynamicCornerRadius
                height: container.dynamicCornerRadius
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: ThemeBackend.dockLauncherBase
                    strokeColor: "transparent"
                    startX: 0
                    startY: 0
                    PathLine { x: container.dynamicCornerRadius; y: 0 }
                    PathLine { x: container.dynamicCornerRadius; y: container.dynamicCornerRadius }
                    PathArc {
                        x: 0
                        y: 0
                        radiusX: container.dynamicCornerRadius
                        radiusY: container.dynamicCornerRadius
                        direction: PathArc.Counterclockwise
                    }
                }
            }

            Shape {
                visible: launcherWindow.attachEdge === "top" && container.dynamicCornerRadius > 0.5
                x: parent.width
                y: 0
                width: container.dynamicCornerRadius
                height: container.dynamicCornerRadius
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: ThemeBackend.dockLauncherBase
                    strokeColor: "transparent"
                    startX: container.dynamicCornerRadius
                    startY: 0
                    PathLine { x: 0; y: 0 }
                    PathLine { x: 0; y: container.dynamicCornerRadius }
                    PathArc {
                        x: container.dynamicCornerRadius
                        y: 0
                        radiusX: container.dynamicCornerRadius
                        radiusY: container.dynamicCornerRadius
                        direction: PathArc.Clockwise
                    }
                }
            }

            Shape {
                visible: launcherWindow.attachEdge === "bottom" && container.dynamicCornerRadius > 0.5
                x: -container.dynamicCornerRadius
                y: parent.height - container.dynamicCornerRadius
                width: container.dynamicCornerRadius
                height: container.dynamicCornerRadius
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: ThemeBackend.dockLauncherBase
                    strokeColor: "transparent"
                    startX: 0
                    startY: container.dynamicCornerRadius
                    PathLine { x: container.dynamicCornerRadius; y: container.dynamicCornerRadius }
                    PathLine { x: container.dynamicCornerRadius; y: 0 }
                    PathArc {
                        x: 0
                        y: container.dynamicCornerRadius
                        radiusX: container.dynamicCornerRadius
                        radiusY: container.dynamicCornerRadius
                        direction: PathArc.Clockwise
                    }
                }
            }

            Shape {
                visible: launcherWindow.attachEdge === "bottom" && container.dynamicCornerRadius > 0.5
                x: parent.width
                y: parent.height - container.dynamicCornerRadius
                width: container.dynamicCornerRadius
                height: container.dynamicCornerRadius
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: ThemeBackend.dockLauncherBase
                    strokeColor: "transparent"
                    startX: container.dynamicCornerRadius
                    startY: container.dynamicCornerRadius
                    PathLine { x: 0; y: container.dynamicCornerRadius }
                    PathLine { x: 0; y: 0 }
                    PathArc {
                        x: container.dynamicCornerRadius
                        y: container.dynamicCornerRadius
                        radiusX: container.dynamicCornerRadius
                        radiusY: container.dynamicCornerRadius
                        direction: PathArc.Counterclockwise
                    }
                }
            }

            Shape {
                visible: launcherWindow.attachEdge === "left" && container.dynamicCornerRadius > 0.5
                x: 0
                y: -container.dynamicCornerRadius
                width: container.dynamicCornerRadius
                height: container.dynamicCornerRadius
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: ThemeBackend.dockLauncherBase
                    strokeColor: "transparent"
                    startX: 0
                    startY: 0
                    PathLine { x: 0; y: container.dynamicCornerRadius }
                    PathLine { x: container.dynamicCornerRadius; y: container.dynamicCornerRadius }
                    PathArc {
                        x: 0
                        y: 0
                        radiusX: container.dynamicCornerRadius
                        radiusY: container.dynamicCornerRadius
                        direction: PathArc.Clockwise
                    }
                }
            }

            Shape {
                visible: launcherWindow.attachEdge === "left" && container.dynamicCornerRadius > 0.5
                x: 0
                y: parent.height
                width: container.dynamicCornerRadius
                height: container.dynamicCornerRadius
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: ThemeBackend.dockLauncherBase
                    strokeColor: "transparent"
                    startX: 0
                    startY: container.dynamicCornerRadius
                    PathLine { x: 0; y: 0 }
                    PathLine { x: container.dynamicCornerRadius; y: 0 }
                    PathArc {
                        x: 0
                        y: container.dynamicCornerRadius
                        radiusX: container.dynamicCornerRadius
                        radiusY: container.dynamicCornerRadius
                        direction: PathArc.Counterclockwise
                    }
                }
            }

            Shape {
                visible: launcherWindow.attachEdge === "right" && container.dynamicCornerRadius > 0.5
                x: parent.width - container.dynamicCornerRadius
                y: -container.dynamicCornerRadius
                width: container.dynamicCornerRadius
                height: container.dynamicCornerRadius
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: ThemeBackend.dockLauncherBase
                    strokeColor: "transparent"
                    startX: container.dynamicCornerRadius
                    startY: 0
                    PathLine { x: container.dynamicCornerRadius; y: container.dynamicCornerRadius }
                    PathLine { x: 0; y: container.dynamicCornerRadius }
                    PathArc {
                        x: container.dynamicCornerRadius
                        y: 0
                        radiusX: container.dynamicCornerRadius
                        radiusY: container.dynamicCornerRadius
                        direction: PathArc.Counterclockwise
                    }
                }
            }

            Shape {
                visible: launcherWindow.attachEdge === "right" && container.dynamicCornerRadius > 0.5
                x: parent.width - container.dynamicCornerRadius
                y: parent.height
                width: container.dynamicCornerRadius
                height: container.dynamicCornerRadius
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: ThemeBackend.dockLauncherBase
                    strokeColor: "transparent"
                    startX: container.dynamicCornerRadius
                    startY: container.dynamicCornerRadius
                    PathLine { x: container.dynamicCornerRadius; y: 0 }
                    PathLine { x: 0; y: 0 }
                    PathArc {
                        x: container.dynamicCornerRadius
                        y: container.dynamicCornerRadius
                        radiusX: container.dynamicCornerRadius
                        radiusY: container.dynamicCornerRadius
                        direction: PathArc.Clockwise
                    }
                }
            }
        }

        HyperionShape.StyleRect {
            id: bgCard
            anchors.fill: parent
            radius: container.dynamicCornerRadius
            readonly property bool flatCorners: !launcherWindow.isCentered
            topLeftRadius: (flatCorners && (launcherWindow.attachEdge === "top" || launcherWindow.attachEdge === "left")) ? 0 : container.dynamicCornerRadius
            topRightRadius: (flatCorners && (launcherWindow.attachEdge === "top" || launcherWindow.attachEdge === "right")) ? 0 : container.dynamicCornerRadius
            bottomLeftRadius: (flatCorners && (launcherWindow.attachEdge === "bottom" || launcherWindow.attachEdge === "left")) ? 0 : container.dynamicCornerRadius
            bottomRightRadius: (flatCorners && (launcherWindow.attachEdge === "bottom" || launcherWindow.attachEdge === "right")) ? 0 : container.dynamicCornerRadius
            color: launcherWindow.pythonBarField ? "transparent" : ThemeBackend.dockLauncherBase
            border.width: 0
            border.color: launcherWindow.isCentered ? Qt.alpha(ThemeBackend.dockLauncherSurface2, 0.6) : "transparent"
            clipContent: true


            readonly property var activeTabSegment: {
                let opts = tabSwitch.options;
                let count = opts ? opts.length : 0;
                let idx = tabSwitch.currentIndex;
                let totalW = tabSwitch.width;
                if (count <= 0 || idx < 0 || idx >= count || totalW <= 0) {
                    return { x: 0, w: 0 };
                }
                let alloc = tabSwitch.allocatedWidths;
                let hasAlloc = alloc && alloc.length === count;
                let segW = hasAlloc ? alloc[idx] : (totalW / count);
                let before = 0;
                for (let i = 0; i < idx; i++) {
                    before += hasAlloc ? alloc[i] : (totalW / count);
                }
                let segX = I18n.rtl ? Math.max(0, totalW - before - segW) : before;
                return { x: segX, w: segW };
            }

            Loader {
                id: christmasUnderLoader
                anchors.fill: parent
                z: 0
                active: Festive.decorations
                sourceComponent: Component {
                    LauncherChristmasUnder {
                        host: launcherWindow
                    }
                }
            }

            Loader {
                id: searchGlowLoader
                z: 1
                active: Festive.decorations
                visible: contentContainer.visible && searchInput.visible && contentContainer.height >= searchInput.height
                readonly property real cu: Math.max(0.5, searchInput.height / 36)
                width: searchInput.width + 48 * cu
                height: searchInput.height + 32 * cu
                x: contentContainer.x + searchInput.x + (searchInput.width - width) / 2
                y: contentContainer.y + searchInput.y + (searchInput.height - height) / 2
                sourceComponent: Component {
                    LauncherControlGlow {
                        anchors.fill: parent
                        targetWidth: searchInput.width
                        targetHeight: searchInput.height
                        padX: 48 * searchGlowLoader.cu
                        padY: 32 * searchGlowLoader.cu
                        tintColor: searchInput.hasFocus
                            ? Qt.tint(Festive.gold, Qt.rgba(Festive.red.r, Festive.red.g, Festive.red.b, 0.22))
                            : Festive.green
                        active: searchInput.hasFocus
                        running: launcherWindow.christmasRunning
                        peakAlpha: 0.38
                        midAlpha: 0.17
                    }
                }
            }

            Loader {
                id: switchGlowLoader
                z: 1
                active: Festive.decorations
                visible: contentContainer.visible && tabSwitch.visible && contentContainer.height >= (searchInput.height + tabSwitch.height + launcherWindow.s(8))
                readonly property real cu: Math.max(0.5, tabSwitch.height / 28)
                property real glideX: bgCard.activeTabSegment.x
                property real glideW: bgCard.activeTabSegment.w
                Behavior on glideX { NumberAnimation { duration: 250; easing.type: Easing.OutExpo } }
                Behavior on glideW { NumberAnimation { duration: 250; easing.type: Easing.OutExpo } }
                width: glideW + 44 * cu
                height: tabSwitch.height + 28 * cu
                x: contentContainer.x + tabSwitch.x + glideX - 22 * cu
                y: contentContainer.y + tabSwitch.y - 14 * cu
                sourceComponent: Component {
                    LauncherControlGlow {
                        anchors.fill: parent
                        targetWidth: switchGlowLoader.glideW
                        targetHeight: tabSwitch.height
                        padX: 44 * switchGlowLoader.cu
                        padY: 28 * switchGlowLoader.cu
                        tintColor: Qt.tint(Festive.green, Qt.rgba(Festive.gold.r, Festive.gold.g, Festive.gold.b, 0.28))
                        active: true
                        running: launcherWindow.christmasRunning
                        peakAlpha: 0.4
                        midAlpha: 0.18
                    }
                }
            }

            Item {
                id: contentContainer
                z: 2
                anchors.fill: parent
                anchors.margins: launcherWindow.s(14)
                visible: width > 0 && height > 0
                clip: true

                readonly property bool isSearchAtBottom: launcherWindow.attachEdge === "bottom"

                Input {
                    id: searchInput
                    z: 10
                    focus: true
                    Keys.priority: Keys.BeforeItem
                    anchors.left: parent.left
                    anchors.right: parent.right
                    y: contentContainer.isSearchAtBottom ? Math.max(0, parent.height - height) : 0
                    height: launcherWindow.s(36)

                    baseColor: Festive.decorations ? Qt.tint(ThemeBackend.dockLauncherSurface0, Qt.rgba(Festive.green.r, Festive.green.g, Festive.green.b, 0.16)) : ThemeBackend.dockLauncherSurface0
                    accentColor: Festive.decorations ? Festive.gold : ThemeBackend.dockLauncherAccent
                    textColor: ThemeBackend.dockLauncherText
                    subTextColor: ThemeBackend.dockLauncherSubtext0
                    borderColor: Festive.decorations ? Qt.alpha(Festive.gold, 0.45) : Qt.alpha(ThemeBackend.dockLauncherSurface2, 0.6)
                    cornerRadius: ThemeBackend.borderRadius
                    fontPixelSize: launcherWindow.s(12)
                    charSpacing: 1

                    placeholderText: {
                        let _lang = (typeof I18n !== "undefined") ? I18n.currentLang : "";
                        let t = launcherWindow.activeTab;
                        return typeof I18n !== "undefined" ? I18n.t(t.placeholderKey, t.placeholderFallback) : t.placeholderFallback;
                    }
                    showClearButton: true

                    onHasFocusChanged: {
                        if (!searchInput.hasFocus && launcherWindow.isVisible) {
                            if (launcherWindow.currentTabIndex === 2) {
                                emojiGrid.forceActiveFocus();
                            } else if (launcherWindow.appGridActive) {
                                appGrid.forceActiveFocus();
                            } else {
                                appList.forceActiveFocus();
                            }
                        }
                    }

                    onTextEdited: function(newText) {
                        launcherWindow.scheduleCurrentTabFilter(newText);
                    }
                    onCleared: {
                        launcherWindow.scheduleCurrentTabFilter("");
                    }

                    Keys.onTabPressed: function(event) {
                        launcherWindow.currentTabIndex = (launcherWindow.currentTabIndex + 1) % 4;
                        tabSwitch.currentIndex = launcherWindow.currentTabIndex;
                        event.accepted = true;
                    }
                    Keys.onBacktabPressed: function(event) {
                        launcherWindow.currentTabIndex = (launcherWindow.currentTabIndex + 3) % 4;
                        tabSwitch.currentIndex = launcherWindow.currentTabIndex;
                        event.accepted = true;
                    }
                    Keys.onDownPressed: function(event) {
                        launcherWindow.isKeyboardNav = true;
                        keyboardNavTimer.restart();
                        if (launcherWindow.currentTabIndex === 2) {
                            if (emojiGrid.currentIndex + 5 < emojiModel.count) {
                                emojiGrid.currentIndex += 5;
                            } else if (emojiGrid.currentIndex < emojiModel.count - 1) {
                                emojiGrid.currentIndex = emojiModel.count - 1;
                            }
                        } else if (launcherWindow.appGridActive) {
                            if (appList.currentIndex + launcherWindow.gridColumns < appModel.count) {
                                appList.currentIndex += launcherWindow.gridColumns;
                            } else if (appList.currentIndex < appModel.count - 1) {
                                appList.currentIndex = appModel.count - 1;
                            }
                        } else {
                            if (appList.currentIndex < appModel.count - 1) {
                                appList.currentIndex++;
                            }
                        }
                        event.accepted = true;
                    }
                    Keys.onUpPressed: function(event) {
                        launcherWindow.isKeyboardNav = true;
                        keyboardNavTimer.restart();
                        if (launcherWindow.currentTabIndex === 2) {
                            if (emojiGrid.currentIndex >= 5) {
                                emojiGrid.currentIndex -= 5;
                            }
                        } else if (launcherWindow.appGridActive) {
                            if (appList.currentIndex >= launcherWindow.gridColumns) {
                                appList.currentIndex -= launcherWindow.gridColumns;
                            }
                        } else {
                            if (appList.currentIndex > 0) {
                                appList.currentIndex--;
                            }
                        }
                        event.accepted = true;
                    }
                    Keys.onLeftPressed: function(event) {
                        if (launcherWindow.currentTabIndex === 2) {
                            launcherWindow.isKeyboardNav = true;
                            keyboardNavTimer.restart();
                            if (emojiGrid.currentIndex > 0) {
                                emojiGrid.currentIndex--;
                            }
                            event.accepted = true;
                        } else if (launcherWindow.appGridActive) {
                            launcherWindow.isKeyboardNav = true;
                            keyboardNavTimer.restart();
                            if (appList.currentIndex > 0) {
                                appList.currentIndex--;
                            }
                            event.accepted = true;
                        }
                    }
                    Keys.onRightPressed: function(event) {
                        if (launcherWindow.currentTabIndex === 2) {
                            launcherWindow.isKeyboardNav = true;
                            keyboardNavTimer.restart();
                            if (emojiGrid.currentIndex < emojiModel.count - 1) {
                                emojiGrid.currentIndex++;
                            }
                            event.accepted = true;
                        } else if (launcherWindow.appGridActive) {
                            launcherWindow.isKeyboardNav = true;
                            keyboardNavTimer.restart();
                            if (appList.currentIndex < appModel.count - 1) {
                                appList.currentIndex++;
                            }
                            event.accepted = true;
                        }
                    }
                    Keys.onReturnPressed: function(event) {
                        if (launcherWindow.currentTabIndex === 2) {
                            activateEmoji(emojiGrid.currentIndex);
                        } else {
                            activateIndex(appList.currentIndex);
                        }
                        event.accepted = true;
                    }
                    Keys.onEscapePressed: function(event) {
                        closeLauncher();
                        event.accepted = true;
                    }
                }

                Switch {
                    id: tabSwitch
                    z: 10
                    anchors.left: parent.left
                    anchors.right: parent.right
                    y: contentContainer.isSearchAtBottom
                       ? (searchInput.y - height - launcherWindow.s(8))
                       : (searchInput.y + searchInput.height + launcherWindow.s(8))
                    height: launcherWindow.s(28)
                    cornerRadius: ThemeBackend.borderRadius
                    fontPixelSize: launcherWindow.s(11)
                    baseColor: Festive.decorations ? Qt.tint(ThemeBackend.dockLauncherSurface0, Qt.rgba(Festive.red.r, Festive.red.g, Festive.red.b, 0.16)) : ThemeBackend.dockLauncherSurface0
                    accentColor: Festive.decorations ? Festive.green : ThemeBackend.dockLauncherAccent
                    textColor: ThemeBackend.dockLauncherText
                    activeTextColor: Festive.decorations ? Festive.cream : ThemeBackend.dockLauncherOnAccent
                    options: launcherWindow.tabTitles
                    currentIndex: launcherWindow.currentTabIndex
                    onValueChanged: function(index, value) {
                        launcherWindow.currentTabIndex = index;
                    }
                    onToggled: function(index) {
                        launcherWindow.currentTabIndex = index;
                    }
                }

                Item {
                    id: listContainer
                    z: 1
                    anchors.left: parent.left
                    anchors.right: parent.right
                    y: contentContainer.isSearchAtBottom ? 0 : (tabSwitch.y + tabSwitch.height + launcherWindow.s(8))
                    height: contentContainer.isSearchAtBottom
                            ? Math.max(0, tabSwitch.y - launcherWindow.s(8))
                            : Math.max(0, parent.height - y)
                    clip: true

                    opacity: launcherWindow.isCentered
                             ? Math.max(0.0, Math.min(1.0, (container.animProgress - 0.2) / 0.8))
                             : 1.0

                    NumberAnimation {
                        id: scrollAnim
                        target: appList
                        property: "contentY"
                        duration: 250
                        easing.type: Easing.OutCubic
                    }


                    ListView {
                        id: appList
                        anchors.fill: parent
                        visible: launcherWindow.currentTabIndex !== 2 && !launcherWindow.appGridActive
                        clip: true
                        model: appModel
                        spacing: launcherWindow.s(4)
                        currentIndex: 0
                        boundsBehavior: Flickable.StopAtBounds
                        cacheBuffer: launcherWindow.s(500)
                        highlightFollowsCurrentItem: false

                        Keys.forwardTo: [searchInput]

                        Keys.onPressed: function(event) {
                            if (event.text && event.text.length > 0 && event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter && event.key !== Qt.Key_Escape && event.key !== Qt.Key_Tab && event.key !== Qt.Key_Backtab) {
                                launcherWindow.grabInputFocus();
                                searchInput.text += event.text;
                                event.accepted = true;
                            }
                        }

                        function getItemY(idx) {
                            return idx * (launcherWindow.s(44) + spacing);
                        }

                        function resetScroll() {
                            scrollAnim.stop();
                            contentY = 0;
                        }

                        onContentYChanged: {
                            if (contentY < 0 && !moving && !flicking) {
                                contentY = 0;
                            }
                        }

                        function ensureVisible(idx, animated) {
                            if (idx < 0 || appModel.count === 0) return;
                            let itemH = launcherWindow.s(44);
                            let step = itemH + spacing;
                            let itemTop = idx * step;
                            let itemBottom = itemTop + itemH;

                            let curContentY = scrollAnim.running ? scrollAnim.to : contentY;
                            let totalH = Math.max(0, appModel.count * step - spacing);
                            let maxScroll = Math.max(0, totalH - height);
                            let newContentY = curContentY;

                            if (itemTop < curContentY) {
                                newContentY = itemTop;
                            } else if (itemBottom > curContentY + height) {
                                newContentY = itemBottom - height;
                            }

                            newContentY = Math.max(0, Math.min(maxScroll, newContentY));

                            if (Math.abs(newContentY - contentY) > 0.5) {
                                if (animated) {
                                    scrollAnim.stop();
                                    scrollAnim.from = contentY;
                                    scrollAnim.to = newContentY;
                                    scrollAnim.start();
                                } else {
                                    scrollAnim.stop();
                                    contentY = newContentY;
                                }
                            }
                        }

                        onCurrentIndexChanged: {
                            if (currentIndex >= 0) {
                                ensureVisible(currentIndex, launcherWindow.isKeyboardNav);
                            }
                        }

                        HyperionShape.StyleRect {
                            id: morphHighlight
                            parent: appList.contentItem
                            z: 0
                            visible: opacity > 0.001
                            opacity: (appList.count > 0 && appList.currentIndex >= 0)
                                     ? launcherWindow.getItemOpacity(appList.currentIndex)
                                     : 0.0
                            Behavior on opacity {
                                enabled: !itemsIntroSequence.running && launcherWindow.isVisible && launcherWindow.introItems >= 1.0
                                NumberAnimation {
                                    duration: 170
                                    easing.type: Easing.OutCubic
                                }
                            }
                            x: 0
                            width: appList.width
                            height: launcherWindow.s(44)
                            radius: ThemeBackend.borderRadius
                            color: Festive.decorations ? Festive.green : ThemeBackend.dockLauncherAccent

                            Loader {
                                anchors.fill: parent
                                active: Festive.decorations
                                sourceComponent: Component {
                                    LauncherHighlightDecor {
                                        u: launcherWindow.s(1)
                                        radius: morphHighlight.radius
                                        running: launcherWindow.christmasRunning
                                    }
                                }
                            }

                            property real targetY: (appList.currentIndex >= 0 && appModel.count > 0)
                                                   ? appList.getItemY(appList.currentIndex)
                                                   : 0
                            y: targetY

                            transform: Translate {
                                x: launcherWindow.s(-20) * (1.0 - launcherWindow.getItemProgress(appList.currentIndex))
                            }

                            Behavior on y {
                                enabled: launcherWindow.isKeyboardNav
                                NumberAnimation {
                                    duration: 250
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }

                        delegate: Item {
                            id: delegateRoot
                            width: ListView.view ? ListView.view.width : 0
                            height: launcherWindow.s(44)
                            clip: false
                            z: 1

                            property bool isSelected: index === appList.currentIndex

                            opacity: launcherWindow.getItemOpacity(index)
                            transform: Translate {
                                x: launcherWindow.s(-20) * (1.0 - launcherWindow.getItemProgress(index))
                            }

                            Item {
                                id: delegateContent
                                anchors.fill: parent

                                scale: ma.pressed ? 0.98 : 1.0
                                Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }

                                HyperionShape.StyleRect {
                                    anchors.fill: parent
                                    radius: ThemeBackend.borderRadius
                                    color: ThemeBackend.dockLauncherSurface0
                                    opacity: ma.containsMouse && !delegateRoot.isSelected ? 0.45 : 0
                                    Behavior on opacity { NumberAnimation { duration: 120; easing.type: Easing.OutSine } }
                                }

                                RowLayout {
                                    layoutDirection: I18n.layoutDirection
                                    anchors.fill: parent
                                    anchors.margins: launcherWindow.s(6)
                                    anchors.leftMargin: I18n.rtl ? launcherWindow.s(10) : (launcherWindow.s(10) + (delegateRoot.isSelected ? launcherWindow.s(2) : 0))
                                    anchors.rightMargin: I18n.rtl ? (launcherWindow.s(10) + (delegateRoot.isSelected ? launcherWindow.s(2) : 0)) : launcherWindow.s(10)
                                    spacing: launcherWindow.s(10)

                                    Behavior on anchors.leftMargin {
                                        NumberAnimation { duration: 250; easing.type: Easing.OutBack; easing.overshoot: 1.15 }
                                    }
                                    Behavior on anchors.rightMargin {
                                        NumberAnimation { duration: 250; easing.type: Easing.OutBack; easing.overshoot: 1.15 }
                                    }

                                    Item {
                                        id: delegateIconArea
                                        Layout.preferredWidth: launcherWindow.s(32)
                                        Layout.preferredHeight: launcherWindow.s(32)
                                        Layout.alignment: Qt.AlignVCenter

                                        readonly property real boxRadius: launcherWindow.s(8)
                                        readonly property real boxPadding: launcherWindow.s(4)

                                        HyperionShape.StyleRect {
                                            anchors.fill: parent
                                            anchors.topMargin: launcherWindow.s(1.5)
                                            anchors.bottomMargin: -launcherWindow.s(1.5)
                                            radius: parent.boxRadius
                                            color: Qt.rgba(0, 0, 0, 0.12)
                                        }

                                        HyperionShape.StyleRect {
                                            anchors.fill: parent
                                            radius: parent.boxRadius
                                            readonly property color tintSource: Festive.decorations ? Festive.gold : ThemeBackend.dockLauncherAccent
                                            color: delegateRoot.isSelected ? Qt.tint(ThemeBackend.dockLauncherSurface2, Qt.rgba(tintSource.r, tintSource.g, tintSource.b, 0.2)) : ThemeBackend.dockLauncherSurface2

                                            Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                        }

                                        HyperionShape.StyleRect {
                                            id: iconContainer
                                            anchors.fill: parent
                                            anchors.margins: parent.boxPadding
                                            radius: Math.max(0, parent.boxRadius - parent.boxPadding)
                                            color: "transparent"
                                            clipContent: true

                                            Image {
                                                id: delegateIcon
                                                anchors.fill: parent
                                                property bool failedLoad: false
                                                cache: false

                                                visible: (!model.fontIcon || model.fontIcon === "") && source !== "" && status === Image.Ready && !failedLoad && !AppMatcher.iconMissing(source)

                                                source: {
                                                    if (model.fontIcon && model.fontIcon !== "") return "";
                                                    return launcherWindow.iconSource(model.icon);
                                                }

                                                sourceSize: Qt.size(64, 64)
                                                fillMode: Image.PreserveAspectFit
                                                asynchronous: true
                                                smooth: true
                                                mipmap: true

                                                onStatusChanged: {
                                                    if (status === Image.Error) {
                                                        failedLoad = true;
                                                    }
                                                }
                                            }

                                            Text {
                                                id: delegateFontIcon
                                                anchors.centerIn: parent
                                                visible: !delegateIcon.visible
                                                text: {
                                                    if (model.fontIcon && model.fontIcon !== "") return model.fontIcon;
                                                    if (model.kind === "calc") return "󰃬";
                                                    if (model.kind === "command") return "󰆍";
                                                    return "󰵆";
                                                }
                                                font.family: ThemeBackend.iconFont
                                                font.pixelSize: launcherWindow.s(16)
                                                color: delegateRoot.isSelected ? (Festive.decorations ? Festive.gold : ThemeBackend.dockLauncherAccent) : ThemeBackend.dockLauncherSubtext0
                                                verticalAlignment: Text.AlignVCenter
                                                horizontalAlignment: Text.AlignHCenter

                                                Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                            }
                                        }

                                        Loader {
                                            z: 5
                                            active: Festive.decorations && delegateRoot.isSelected
                                            sourceComponent: Component {
                                                SantaHat {
                                                    u: launcherWindow.s(0.42)
                                                    swaying: launcherWindow.christmasRunning
                                                    baseRotation: I18n.rtl ? -16 : 16
                                                    x: I18n.rtl ? -width * 0.22 : delegateIconArea.width - width * 0.72
                                                    y: -launcherWindow.s(4.8)
                                                    enabled: false
                                                }
                                            }
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        Layout.alignment: Qt.AlignVCenter
                                        spacing: launcherWindow.s(1)

                                        Text {
                                            id: delegateText
                                            Layout.fillWidth: true
                                            text: model.name
                                            font.family: ThemeBackend.fontFamily
                                            font.pixelSize: launcherWindow.s(12)
                                            font.weight: delegateRoot.isSelected ? Font.Bold : Font.Medium
                                            color: delegateRoot.isSelected ? (Festive.decorations ? Festive.cream : ThemeBackend.dockLauncherOnAccent) : ThemeBackend.dockLauncherText
                                            horizontalAlignment: I18n.textAlignment
                                            elide: Text.ElideRight
                                            verticalAlignment: Text.AlignVCenter

                                            Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                        }

                                        Text {
                                            id: delegateDesc
                                            Layout.fillWidth: true
                                            visible: model.description !== undefined && model.description !== null && model.description !== ""
                                            text: model.description || ""
                                            font.family: ThemeBackend.fontFamily
                                            font.pixelSize: launcherWindow.s(10)
                                            font.weight: Font.Normal
                                            color: delegateRoot.isSelected ? (Festive.decorations ? Festive.cream : ThemeBackend.dockLauncherOnAccent) : ThemeBackend.dockLauncherSubtext0
                                            horizontalAlignment: I18n.textAlignment
                                            opacity: delegateRoot.isSelected ? 0.9 : 0.85
                                            elide: Text.ElideRight
                                            verticalAlignment: Text.AlignVCenter

                                            Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                        }
                                    }
                                }

                                MouseArea {
                                    id: ma
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        launcherWindow.isKeyboardNav = false;
                                        appList.currentIndex = index;
                                        activateIndex(index);
                                    }
                                }
                            }
                        }
                    }

                    GridView {
                        id: appGrid
                        anchors.fill: parent
                        visible: launcherWindow.appGridActive
                        clip: true
                        model: appModel
                        cellWidth: width / launcherWindow.gridColumns
                        cellHeight: launcherWindow.appGridCellHeight
                        currentIndex: -1
                        boundsBehavior: Flickable.StopAtBounds
                        cacheBuffer: launcherWindow.s(200)
                        highlightFollowsCurrentItem: false

                        readonly property int selectedIndex: appList.currentIndex

                        Keys.forwardTo: [searchInput]

                        Keys.onPressed: function(event) {
                            if (event.text && event.text.length > 0 && event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter && event.key !== Qt.Key_Escape && event.key !== Qt.Key_Tab && event.key !== Qt.Key_Backtab) {
                                launcherWindow.grabInputFocus();
                                searchInput.text += event.text;
                                event.accepted = true;
                            }
                        }

                        function resetScroll() {
                            appGridScrollAnim.stop();
                            contentY = 0;
                        }

                        onContentYChanged: {
                            if (contentY < 0 && !moving && !flicking) {
                                contentY = 0;
                            }
                        }

                        function ensureVisible(idx, animated) {
                            if (idx < 0 || appModel.count === 0) return;
                            let cols = launcherWindow.gridColumns;
                            let rowH = cellHeight;
                            let itemTop = Math.floor(idx / cols) * rowH;
                            let itemBottom = itemTop + rowH;

                            let curContentY = appGridScrollAnim.running ? appGridScrollAnim.to : contentY;
                            let totalH = Math.ceil(appModel.count / cols) * rowH;
                            let maxScroll = Math.max(0, totalH - height);
                            let newContentY = curContentY;

                            if (itemTop < curContentY) {
                                newContentY = itemTop;
                            } else if (itemBottom > curContentY + height) {
                                newContentY = itemBottom - height;
                            }

                            newContentY = Math.max(0, Math.min(maxScroll, newContentY));

                            if (Math.abs(newContentY - contentY) > 0.5) {
                                if (animated) {
                                    appGridScrollAnim.stop();
                                    appGridScrollAnim.from = contentY;
                                    appGridScrollAnim.to = newContentY;
                                    appGridScrollAnim.start();
                                } else {
                                    appGridScrollAnim.stop();
                                    contentY = newContentY;
                                }
                            }
                        }

                        onSelectedIndexChanged: {
                            if (visible && selectedIndex >= 0) {
                                ensureVisible(selectedIndex, launcherWindow.isKeyboardNav);
                            }
                        }

                        NumberAnimation {
                            id: appGridScrollAnim
                            target: appGrid
                            property: "contentY"
                            duration: 250
                            easing.type: Easing.OutCubic
                        }

                        delegate: Item {
                            id: appGridDelegateRoot
                            width: appGrid.cellWidth
                            height: appGrid.cellHeight
                            clip: false

                            readonly property bool isSelected: index === appGrid.selectedIndex

                            opacity: launcherWindow.getItemOpacity(Math.floor(index / launcherWindow.gridColumns))
                            transform: Translate {
                                y: launcherWindow.s(15) * (1.0 - launcherWindow.getItemProgress(Math.floor(index / launcherWindow.gridColumns)))
                            }

                            Item {
                                id: appGridDelegateContent
                                anchors.fill: parent
                                anchors.margins: launcherWindow.s(3)

                                scale: appGridMa.pressed ? 0.92 : (appGridDelegateRoot.isSelected ? 1.04 : (appGridMa.containsMouse ? 1.02 : 1.0))
                                Behavior on scale {
                                    NumberAnimation { duration: 160; easing.type: Easing.OutBack; easing.overshoot: 1.25 }
                                }

                                HyperionShape.StyleRect {
                                    anchors.fill: parent
                                    radius: ThemeBackend.borderRadius
                                    color: appGridDelegateRoot.isSelected
                                           ? (Festive.decorations ? Festive.green : ThemeBackend.dockLauncherAccent)
                                           : (appGridMa.containsMouse ? Qt.alpha(ThemeBackend.dockLauncherSurface1, 0.7) : Qt.alpha(ThemeBackend.dockLauncherSurface0, 0.45))

                                    Behavior on color {
                                        ColorAnimation { duration: 150; easing.type: Easing.OutCubic }
                                    }
                                }

                                Loader {
                                    z: 5
                                    active: Festive.decorations && appGridDelegateRoot.isSelected
                                    sourceComponent: Component {
                                        SantaHat {
                                            u: launcherWindow.s(0.42)
                                            swaying: launcherWindow.christmasRunning
                                            baseRotation: I18n.rtl ? -16 : 16
                                            x: I18n.rtl ? -width * 0.12 : appGridDelegateContent.width - width * 0.88
                                            y: -launcherWindow.s(2.4)
                                            enabled: false
                                        }
                                    }
                                }

                                Item {
                                    id: appGridIconArea
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.verticalCenter: launcherWindow.gridShowNames ? undefined : parent.verticalCenter
                                    anchors.top: launcherWindow.gridShowNames ? parent.top : undefined
                                    anchors.topMargin: launcherWindow.s(8)
                                    width: launcherWindow.s(36)
                                    height: launcherWindow.s(36)

                                    Image {
                                        id: appGridIcon
                                        anchors.fill: parent
                                        property bool failedLoad: false
                                        cache: false
                                        visible: (!model.fontIcon || model.fontIcon === "") && source !== "" && status === Image.Ready && !failedLoad && !AppMatcher.iconMissing(source)
                                        source: {
                                            if (model.fontIcon && model.fontIcon !== "") return "";
                                            return launcherWindow.iconSource(model.icon);
                                        }
                                        sourceSize: Qt.size(64, 64)
                                        fillMode: Image.PreserveAspectFit
                                        asynchronous: true
                                        smooth: true
                                        mipmap: true
                                        onStatusChanged: {
                                            if (status === Image.Error) {
                                                failedLoad = true;
                                            }
                                        }
                                    }

                                    Text {
                                        anchors.centerIn: parent
                                        visible: !appGridIcon.visible
                                        text: (model.fontIcon && model.fontIcon !== "") ? model.fontIcon : "󰵆"
                                        font.family: ThemeBackend.iconFont
                                        font.pixelSize: launcherWindow.s(22)
                                        color: appGridDelegateRoot.isSelected ? (Festive.decorations ? Festive.cream : ThemeBackend.dockLauncherOnAccent) : ThemeBackend.dockLauncherSubtext0
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }

                                Text {
                                    visible: launcherWindow.gridShowNames
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    anchors.leftMargin: launcherWindow.s(4)
                                    anchors.rightMargin: launcherWindow.s(4)
                                    anchors.bottomMargin: launcherWindow.s(6)
                                    text: model.name
                                    font.family: ThemeBackend.fontFamily
                                    font.pixelSize: launcherWindow.s(10)
                                    font.weight: appGridDelegateRoot.isSelected ? Font.Bold : Font.Medium
                                    color: appGridDelegateRoot.isSelected ? (Festive.decorations ? Festive.cream : ThemeBackend.dockLauncherOnAccent) : ThemeBackend.dockLauncherText
                                    elide: Text.ElideRight
                                    horizontalAlignment: Text.AlignHCenter
                                    maximumLineCount: 1

                                    Behavior on color {
                                        ColorAnimation { duration: 150; easing.type: Easing.OutCubic }
                                    }
                                }

                                MouseArea {
                                    id: appGridMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        launcherWindow.isKeyboardNav = false;
                                        appList.currentIndex = index;
                                        activateIndex(index);
                                    }
                                    onEntered: {
                                        if (!launcherWindow.isKeyboardNav) {
                                            appList.currentIndex = index;
                                        }
                                    }
                                }
                            }
                        }
                    }

                    GridView {
                        id: emojiGrid
                        anchors.fill: parent
                        visible: launcherWindow.currentTabIndex === 2
                        clip: true
                        model: emojiModel
                        cellWidth: width / 5
                        cellHeight: launcherWindow.s(60)
                        currentIndex: 0
                        boundsBehavior: Flickable.StopAtBounds
                        cacheBuffer: launcherWindow.s(120)
                        reuseItems: true
                        highlightFollowsCurrentItem: false

                        Keys.forwardTo: [searchInput]

                        Keys.onPressed: function(event) {
                            if (event.text && event.text.length > 0 && event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter && event.key !== Qt.Key_Escape && event.key !== Qt.Key_Tab && event.key !== Qt.Key_Backtab) {
                                launcherWindow.grabInputFocus();
                                searchInput.text += event.text;
                                event.accepted = true;
                            }
                        }

                        function resetScroll() {
                            emojiScrollAnim.stop();
                            contentY = 0;
                        }

                        onContentYChanged: {
                            if (contentY < 0 && !moving && !flicking) {
                                contentY = 0;
                            }
                        }

                        function ensureVisible(idx, animated) {
                            if (idx < 0 || emojiModel.count === 0) return;
                            let row = Math.floor(idx / 5);
                            let rowH = cellHeight;
                            let itemTop = row * rowH;
                            let itemBottom = itemTop + rowH;

                            let curContentY = emojiScrollAnim.running ? emojiScrollAnim.to : contentY;
                            let totalRows = Math.ceil(emojiModel.count / 5);
                            let totalH = Math.max(0, totalRows * rowH);
                            let maxScroll = Math.max(0, totalH - height);
                            let newContentY = curContentY;

                            if (itemTop < curContentY) {
                                newContentY = itemTop;
                            } else if (itemBottom > curContentY + height) {
                                newContentY = itemBottom - height;
                            }

                            newContentY = Math.max(0, Math.min(maxScroll, newContentY));

                            if (Math.abs(newContentY - contentY) > 0.5) {
                                if (animated) {
                                    emojiScrollAnim.stop();
                                    emojiScrollAnim.from = contentY;
                                    emojiScrollAnim.to = newContentY;
                                    emojiScrollAnim.start();
                                } else {
                                    emojiScrollAnim.stop();
                                    contentY = newContentY;
                                }
                            }
                        }

                        onCurrentIndexChanged: {
                            if (currentIndex >= 0) {
                                ensureVisible(currentIndex, launcherWindow.isKeyboardNav);
                            }
                        }

                        NumberAnimation {
                            id: emojiScrollAnim
                            target: emojiGrid
                            property: "contentY"
                            duration: 250
                            easing.type: Easing.OutCubic
                        }

                        delegate: Item {
                            id: emojiDelegateRoot
                            width: emojiGrid.cellWidth
                            height: emojiGrid.cellHeight
                            clip: false

                            readonly property bool isSelected: index === emojiGrid.currentIndex

                            opacity: launcherWindow.getItemOpacity(Math.floor(index / 5))
                            transform: Translate {
                                y: launcherWindow.s(15) * (1.0 - launcherWindow.getItemProgress(Math.floor(index / 5)))
                            }

                            Item {
                                id: emojiDelegateContent
                                anchors.fill: parent
                                anchors.margins: launcherWindow.s(3)

                                scale: emojiMa.pressed ? 0.92 : (emojiDelegateRoot.isSelected ? 1.04 : (emojiMa.containsMouse ? 1.02 : 1.0))
                                Behavior on scale {
                                    NumberAnimation { duration: 160; easing.type: Easing.OutBack; easing.overshoot: 1.25 }
                                }

                                HyperionShape.StyleRect {
                                    id: emojiBg
                                    anchors.fill: parent
                                    radius: ThemeBackend.borderRadius
                                    color: emojiDelegateRoot.isSelected
                                           ? (Festive.decorations ? Festive.green : ThemeBackend.dockLauncherAccent)
                                           : (emojiMa.containsMouse ? Qt.alpha(ThemeBackend.dockLauncherSurface1, 0.7) : Qt.alpha(ThemeBackend.dockLauncherSurface0, 0.45))

                                    Behavior on color {
                                        ColorAnimation { duration: 150; easing.type: Easing.OutCubic }
                                    }
                                }

                                Loader {
                                    z: 5
                                    active: Festive.decorations && emojiDelegateRoot.isSelected
                                    sourceComponent: Component {
                                        SantaHat {
                                            u: launcherWindow.s(0.42)
                                            swaying: launcherWindow.christmasRunning
                                            baseRotation: I18n.rtl ? -16 : 16
                                            x: I18n.rtl ? -width * 0.12 : emojiDelegateContent.width - width * 0.88
                                            y: -launcherWindow.s(2.4)
                                            enabled: false
                                        }
                                    }
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.top: parent.top
                                    anchors.bottom: emojiNameText.top
                                    anchors.topMargin: launcherWindow.s(4)
                                    anchors.bottomMargin: launcherWindow.s(1)
                                    text: model.emoji
                                    font.pixelSize: launcherWindow.s(22)
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }

                                Text {
                                    id: emojiNameText
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    anchors.leftMargin: launcherWindow.s(4)
                                    anchors.rightMargin: launcherWindow.s(4)
                                    anchors.bottomMargin: launcherWindow.s(4)
                                    text: model.name
                                    font.family: ThemeBackend.fontFamily
                                    font.pixelSize: launcherWindow.s(9)
                                    font.weight: emojiDelegateRoot.isSelected ? Font.Bold : Font.Normal
                                    color: emojiDelegateRoot.isSelected ? (Festive.decorations ? Festive.cream : ThemeBackend.dockLauncherOnAccent) : ThemeBackend.dockLauncherSubtext0
                                    elide: Text.ElideRight
                                    horizontalAlignment: Text.AlignHCenter
                                    maximumLineCount: 1

                                    Behavior on color {
                                        ColorAnimation { duration: 150; easing.type: Easing.OutCubic }
                                    }
                                }

                                MouseArea {
                                    id: emojiMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        launcherWindow.isKeyboardNav = false;
                                        emojiGrid.currentIndex = index;
                                        activateEmoji(index);
                                    }
                                    onEntered: {
                                        if (!launcherWindow.isKeyboardNav) {
                                            emojiGrid.currentIndex = index;
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Item {
                        anchors.centerIn: parent
                        visible: launcherWindow.currentTabIndex === 2 && launcherWindow.emojiTargetCount === 0 && !launcherWindow.emojiFilterPending && launcherWindow.emojiSearch !== null
                        width: parent.width
                        height: launcherWindow.s(60)

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: launcherWindow.s(6)
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: "🔍"
                                font.pixelSize: launcherWindow.s(24)
                            }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: typeof I18n !== "undefined" ? I18n.t("applauncher.no_emojis_found", "No emojis found") : "No emojis found"
                                font.family: ThemeBackend.fontFamily
                                font.pixelSize: launcherWindow.s(12)
                                color: ThemeBackend.dockLauncherSubtext0
                            }
                        }
                    }
                }
            }

            Loader {
                id: searchOverLoader
                z: 15
                active: Festive.decorations
                visible: contentContainer.visible && searchInput.visible && contentContainer.height >= searchInput.height
                x: contentContainer.x + searchInput.x
                y: contentContainer.y + searchInput.y
                width: searchInput.width
                height: searchInput.height
                sourceComponent: Component {
                    LauncherInputChristmasDecor {
                        anchors.fill: parent
                        focused: searchInput.hasFocus
                        hasText: searchInput.text.length > 0
                        running: launcherWindow.christmasRunning
                        cornerRadius: searchInput.cornerRadius
                    }
                }
            }

            Loader {
                id: switchOverLoader
                z: 15
                active: Festive.decorations
                visible: contentContainer.visible && tabSwitch.visible && contentContainer.height >= (searchInput.height + tabSwitch.height + launcherWindow.s(8))
                x: contentContainer.x + tabSwitch.x
                y: contentContainer.y + tabSwitch.y
                width: tabSwitch.width
                height: tabSwitch.height
                sourceComponent: Component {
                    LauncherSwitchChristmasDecor {
                        anchors.fill: parent
                        segX: bgCard.activeTabSegment.x
                        segW: bgCard.activeTabSegment.w
                        running: launcherWindow.christmasRunning
                        cornerRadius: tabSwitch.cornerRadius
                    }
                }
            }

            Loader {
                id: christmasOverLoader
                anchors.fill: parent
                z: 20
                active: Festive.decorations
                sourceComponent: Component {
                    LauncherChristmasOver {
                        host: launcherWindow
                    }
                }
            }
        }
    }
}
