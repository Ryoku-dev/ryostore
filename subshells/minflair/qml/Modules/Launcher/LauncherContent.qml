import QtQml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import shell.services as Ryoku
import "../../Core"
import "../../Core/Components"
import "../../Core/Services"
import "../../Core/Utils"
import "Components"

Item {
    id: root

    property var widget: null
    readonly property string query: searchField.text.trim()
    readonly property var engine: engineForQuery(searchField.text)
    readonly property string modeIcon: query.startsWith(">") ? "terminal-2" : engine ? "world"
        : results[0]?.type === "calculator" ? "calculator" : "search"
    readonly property string searchHint: {
        switch (modeIcon) {
        case "terminal-2": return "Run command...";
        case "world": return "Search " + (engine?.name || "the web") + "...";
        case "calculator": return "Calculate...";
        default: return "Search applications...";
        }
    }
    readonly property var indexedApps: AppState.launcherApps
        .filter(app => !isMinflairShortcut(app)).map(app => appEntry(app))
    property var results: []
    property alias initialFocusItem: searchField.textField
    property int maxVisibleItems: 7
    readonly property bool isSearching: query !== ""
    readonly property string emptyStateText: {
        if (engine)
            return "Type what to search on " + engine.name;

        return "No results found";
    }
    readonly property int currentResultsCount: root.results ? root.results.length : 0
    readonly property var searchEngines: [{
        "prefix": "g",
        "name": "Google",
        "url": "https://www.google.com/search?q="
    }, {
        "prefix": "yt",
        "name": "YouTube",
        "url": "https://www.youtube.com/results?search_query="
    }, {
        "prefix": "w",
        "name": "Wikipedia",
        "url": "https://en.wikipedia.org/w/index.php?search="
    }, {
        "prefix": "gh",
        "name": "GitHub",
        "url": "https://github.com/search?q="
    }, {
        "prefix": "ddg",
        "name": "DuckDuckGo",
        "url": "https://duckduckgo.com/?q="
    }]
    property int preferredContentWidth: 640
    readonly property int searchBarHeight: Constants.size4Xl
    readonly property int itemHeight: Math.max(Constants.size4Xl + Constants.size2Xs, Math.ceil(Constants.size4Xl * SettingsService.fontScale))
    readonly property int actionHeight: Math.max(Constants.size3Xl, Math.ceil(Constants.size2Xl * SettingsService.fontScale))
    readonly property int listSpacing: Constants.size2Xs
    readonly property int layoutSpacing: Constants.sizeSm
    readonly property int visibleListHeight: {
        const count = Math.min(maxVisibleItems, currentResultsCount);
        if (!count)
            return itemHeight * 3;

        const rows = count * itemHeight + (count - 1) * listSpacing;
        const actions = results[appsView.expandedIndex]?.actions?.length ?? 0;
        const extra = actions ? actions * actionHeight + (actions - 1) * Constants.size2Xs + Constants.sizeXs : 0;
        return rows + Math.min(extra, Constants.size4Xl * 5);
    }

    function isMinflairShortcut(app) {
        return app && app.exec && app.exec.indexOf("open_minflair_") !== -1;
    }

    function appEntry(app) {
        return {
            "type": "app",
            "desktopId": app.id,
            "searchName": app.name.toLowerCase(),
            "subtitle": app.description || "",
            "name": app.name,
            "exec": app.exec,
            "icon": app.icon,
            "terminal": app.terminal,
            "actions": app.actions || []
        };
    }

    function matchingApps(query) {
        const needle = query.toLowerCase();
        const out = needle ? indexedApps.filter(app => app.searchName.includes(needle)) : indexedApps;
        if (!needle && SettingsService.launcherFrequentApps) {
            const counts = SettingsService.launcherLaunchCounts;
            const frequent = out.filter(app => counts[app.desktopId] > 0)
                .sort((a, b) => counts[b.desktopId] - counts[a.desktopId]).slice(0, 5);
            return frequent.concat(out.filter(app => !frequent.includes(app)));
        }
        return out;
    }

    function matchingCommands(query) {
        let out = [];
        let needle = query.toLowerCase();
        let list = launcherCommands.items.filter(c => c.widgetId !== "packagemanager" || SettingsService.packageWindowHere);
        for (let i = 0; i < list.length; i++) {
            let command = list[i];
            let matched = command.name.toLowerCase().indexOf(needle) !== -1;
            if (!matched) {
                for (let k = 0; k < command.keywords.length; k++) {
                    if (command.keywords[k].indexOf(needle) !== -1) {
                        matched = true;
                        break;
                    }
                }
            }
            if (matched)
                out.push({
                "type": "command",
                "symbol": "terminal-2",
                "name": command.name,
                "subtitle": command.subtitle,
                "widgetId": command.widgetId,
                "verb": command.verb
            });

        }
        return out;
    }

    function webResult(term, engine) {
        if (!term || term.length === 0)
            return null;

        return {
            "type": "search",
            "symbol": "world",
            "name": term,
            "subtitle": engine.name,
            "url": engine.url + encodeURIComponent(term)
        };
    }

    function findEngine(token) {
        let needle = token.toLowerCase();
        for (let i = 0; i < root.searchEngines.length; i++) {
            if (root.searchEngines[i].prefix === needle)
                return root.searchEngines[i];

        }
        return null;
    }

    // A search engine only kicks in once a space follows the prefix, so plain
    // app searches like "w" keep working.
    function engineForQuery(query) {
        let parts = String(query).replace(/^\s+/, "").split(/\s+/);
        if (parts.length < 2)
            return null;

        return findEngine(parts[0]);
    }

    function buildResults(query) {
        let text = query.trim();
        let out = [];
        if (text === "") {
            out = matchingApps("");
        } else if (text.startsWith(">")) {
            // Command mode: Minflair applications first, then anything else
            // is offered as a shell command for kitty.
            let term = text.substring(1).trim();
            out = matchingCommands(term);
            if (out.length === 0 && term.length > 0)
                out.push({
                "type": "run",
                "symbol": "terminal-2",
                "name": term,
                "subtitle": "Run in terminal",
                "command": term
            });

        } else {
            // Calculator: only real expressions, never a bare number.
            if (MathEval.isExpression(text)) {
                let formatted = MathEval.format(MathEval.evaluate(text));
                if (formatted !== "")
                    out.push({
                    "type": "calculator",
                    "symbol": "calculator",
                    "name": text + " = " + formatted,
                    "subtitle": "Copy result",
                    "value": formatted
                });

            }
            // Web search only through an explicit prefix (g, yt, w, gh, ddg).
            let engine = engineForQuery(query);
            if (engine) {
                let parts = query.replace(/^\s+/, "").split(/\s+/);
                let search = webResult(parts.slice(1).join(" ").trim(), engine);
                if (search)
                    out.push(search);

            } else {
                out = out.concat(matchingApps(text));
            }
        }
        root.results = out;
        if (appsView) {
            appsView.expandedIndex = -1;
            appsView.currentIndex = root.results.length > 0 ? 0 : -1;
        }
    }

    function closeLauncher() {
        if (!SettingsService.barEdgeMode)
            AppState.closeAllWidgets();
        if (root.widget && typeof root.widget.close === "function")
            root.widget.close();
        else if (root.widget && root.widget.isOpen !== undefined)
            root.widget.isOpen = false;
    }

    function shellQuote(text) {
        return "'" + String(text).replace(/'/g, "'\\''") + "'";
    }

    function launchApp(exec, terminal, desktopId) {
        if (!exec)
            return ;

        let parts = String(exec).split("#action=");
        let entry = DesktopEntries.byId(parts[0]);
        SettingsService.recordLauncherApp(desktopId);
        closeLauncher();
        if (entry)
            Ryoku.AppLaunch.run(entry, parts.length > 1 ? Array.from(entry.actions)[Number(parts[1])] : null);
    }

    // Apps come from Quickshell's desktop entry index; exec holds the entry id
    // ("<id>#action=<n>" for an action) and Ryoku.AppLaunch starts it.
    function ryokuApps() {
        return Array.from(DesktopEntries.applications.values).filter((e) => !e.noDisplay).map((e) => ({
            "id": e.id,
            "name": e.name,
            "description": e.genericName || e.comment || "",
            "exec": e.id,
            "icon": e.icon,
            "terminal": e.runInTerminal,
            "actions": Array.from(e.actions || []).map((a, i) => ({ "name": a.name, "exec": e.id + "#action=" + i }))
        })).sort((a, b) => a.name.toLowerCase().localeCompare(b.name.toLowerCase()));
    }

    function copyToClipboard(text) {
        clipboardCopier.command = ["wl-copy", "--", text];
        clipboardCopier.startDetached();
    }

    function openUrl(url) {
        if (!url)
            return ;

        // The browser picked in Ryoku Settings (Default apps) opens the page.
        Quickshell.execDetached(["ryoku-app", "browser", "--", url]);
    }

    function activateResult(index) {
        if (index < 0 || index >= root.results.length)
            return ;

        let item = root.results[index];
        if (item.type === "calculator") {
            copyToClipboard(item.value);
            closeLauncher();
        } else if (item.type === "command") {
            closeLauncher();
            // Alone, the launcher is unloaded after closing and cannot keep a window or an install
            // alive: without the minflair bar or subshell, Ryoku Settings has the apps.
            if (item.widgetId === "packagemanager" && !AppState.packageHosts.length)
                Quickshell.execDetached(["ryoku-shell", "hub", "open", "installed-apps"]);
            else if (item.verb)
                Quickshell.execDetached(item.verb);
            else
                AppState.openWidget(item.widgetId);
        } else if (item.type === "search") {
            closeLauncher();
            openUrl(item.url);
        } else if (item.type === "run") {
            closeLauncher();
            CompositorService.launchShell("ryoku-app terminal -- sh -c " + shellQuote(item.command + "; exec \"${SHELL:-sh}\""));
        } else {
            launchApp(item.exec, item.terminal, item.desktopId);
        }
    }

    function handleKeyPress(event, fromSearch) {
        let currentDelegate = appsView.currentItem;
        if (event.key === Qt.Key_Down) {
            if (currentDelegate && currentDelegate.isExpanded && currentDelegate.currentActionIndex < currentDelegate.actionCount - 1) {
                currentDelegate.currentActionIndex++;
                event.accepted = true;
            } else if (appsView.count > 0) {
                appsView.expandedIndex = -1;
                appsView.currentIndex = Math.min(appsView.count - 1, appsView.currentIndex + 1);
                event.accepted = true;
            }
        } else if (event.key === Qt.Key_Up) {
            if (currentDelegate && currentDelegate.isExpanded && currentDelegate.currentActionIndex >= 0) {
                currentDelegate.currentActionIndex--;
                event.accepted = true;
            } else if (appsView.count > 0) {
                appsView.expandedIndex = -1;
                appsView.currentIndex = Math.max(0, appsView.currentIndex - 1);
                event.accepted = true;
            }
        } else if (event.key === Qt.Key_Right) {
            if (currentDelegate && currentDelegate.hasActions && !currentDelegate.isExpanded) {
                appsView.expandedIndex = appsView.currentIndex;
                currentDelegate.currentActionIndex = 0;
                event.accepted = true;
            }
        } else if (event.key === Qt.Key_Left) {
            if (currentDelegate && currentDelegate.isExpanded) {
                appsView.expandedIndex = -1;
                event.accepted = true;
            }
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            let idx = appsView.currentIndex >= 0 ? appsView.currentIndex : 0;
            if (root.results.length > idx) {
                if (currentDelegate && currentDelegate.isExpanded && currentDelegate.currentActionIndex >= 0) {
                    let action = root.results[idx].actions[currentDelegate.currentActionIndex];
                    launchApp(action.exec, false, root.results[idx].desktopId);
                } else {
                    activateResult(idx);
                }
                event.accepted = true;
            }
        } else if (event.key === Qt.Key_Escape) {
            closeLauncher();
            event.accepted = true;
        }
    }

    function resetLauncher() {
        if (appsView)
            appsView.expandedIndex = -1;

        searchField.text = "";
        AppState.launcherApps = root.ryokuApps();
        buildResults("");
        initialFocusItem.forceActiveFocus();
    }

    implicitWidth: preferredContentWidth
    implicitHeight: searchBarHeight + layoutSpacing + visibleListHeight
    width: parent && parent.width > 0 ? parent.width : implicitWidth
    height: parent && parent.height > 0 ? parent.height : implicitHeight
    Behavior on implicitHeight {
        enabled: root.visible && !SettingsService.usesBottomDrawer
        NumberAnimation { duration: Constants.animFast; easing.type: Easing.OutCubic }
    }

    Component.onCompleted: {
        resetLauncher();
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: root.layoutSpacing

        Item {
            id: topSearchContainer

            Layout.fillWidth: true
            Layout.preferredHeight: SettingsService.usesBottomDrawer ? 0 : Constants.size4Xl
            visible: !SettingsService.usesBottomDrawer
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: root.visibleListHeight
            clip: true

            GhostEmptyState {
                anchors.centerIn: parent
                width: parent.width
                visible: opacity > 0.001
                opacity: (root.results.length === 0 && root.isSearching) ? 1 : 0
                icon: root.engine ? "world" : "search"
                text: root.emptyStateText
                description: root.engine ? "" : "Try a shorter name or check the spelling."
                isAnimating: visible

                Behavior on opacity {
                    NumberAnimation {
                        duration: Constants.animFast
                        easing.type: Easing.OutCubic
                    }

                }

            }

            ListView {
                id: appsView

                property int expandedIndex: -1

                function revealAction() {
                    const row = currentItem;
                    if (!row || !row.isExpanded || moving)
                        return;

                    const step = root.actionHeight + Constants.size2Xs;
                    const top = row.currentActionIndex < 0 ? row.y : row.y + root.itemHeight + row.currentActionIndex * step;
                    const bottom = top + (row.currentActionIndex < 0 ? root.itemHeight : step);
                    if (bottom > contentY + height)
                        contentY = Math.min(bottom - height, originY + contentHeight - height);
                    else if (top < contentY)
                        contentY = Math.max(originY, top);
                }

                onExpandedIndexChanged: {
                    if (expandedIndex >= 0)
                        Qt.callLater(revealAction);
                }
                onHeightChanged: Qt.callLater(revealAction)
                anchors.fill: parent
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: root.results
                spacing: root.listSpacing
                currentIndex: -1
                highlightResizeDuration: 0
                highlightMoveVelocity: -1
                highlightResizeVelocity: -1
                highlightMoveDuration: Constants.animFast
                highlightFollowsCurrentItem: true
                visible: root.results.length > 0
                Keys.onPressed: function(event) {
                    root.handleKeyPress(event, false);
                }

                highlight: Rectangle {
                    width: appsView.width
                    radius: Constants.panelCardRadius
                    color: Theme.bgSecondary
                    z: 1

                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: Constants.size2Xs
                        y: (root.itemHeight - height) / 2
                        width: Constants.size2Xs
                        height: Constants.size2Xl
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0; color: Theme.accent }
                            GradientStop { position: 1; color: Theme.accentComplementary }
                        }
                    }
                }

                delegate: LauncherItemDelegate {
                    query: root.query
                    rowHeight: root.itemHeight
                    actionHeight: root.actionHeight
                    isCurrent: appsView.currentIndex === index
                    isExpanded: appsView.expandedIndex === index
                    onCurrentActionIndexChanged: {
                        if (isExpanded)
                            Qt.callLater(appsView.revealAction);
                    }
                    onHeightChanged: {
                        if (isExpanded)
                            Qt.callLater(appsView.revealAction);
                    }
                    onToggleExpanded: {
                        if (appsView.expandedIndex === index) {
                            appsView.expandedIndex = -1;
                        } else {
                            appsView.currentIndex = index;
                            appsView.expandedIndex = index;
                        }
                    }
                    onLaunchRequested: function(execCmd, terminalFlag) {
                        root.launchApp(execCmd, terminalFlag, modelData.desktopId);
                    }
                    onActivateRequested: {
                        root.activateResult(index);
                    }
                }

                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AlwaysOff
                    active: true
                }

            }

        }

        Item {
            id: bottomSearchContainer

            Layout.fillWidth: true
            Layout.preferredHeight: SettingsService.usesBottomDrawer ? root.searchBarHeight : 0
            visible: SettingsService.usesBottomDrawer
        }

    }

    ThemedSearchBar {
        id: searchField

        parent: SettingsService.usesBottomDrawer ? bottomSearchContainer : topSearchContainer
        anchors.fill: parent
        preferredHeight: Constants.size4Xl
        searchIcon: root.modeIcon
        placeholderText: root.searchHint
        statusText: {
            const count = root.currentResultsCount;
            const counter = (count ? appsView.currentIndex + 1 : 0) + " / " + count;
            if (root.query === ">" || (root.engine && root.query.toLowerCase() === root.engine.prefix))
                return root.searchHint + "   " + counter;
            return counter;
        }
        onSearchRequested: (text) => {
            return root.buildResults(text);
        }
        textField.Keys.onPressed: function(event) {
            root.handleKeyPress(event, true);
        }
    }

    Process {
        id: clipboardCopier
    }

    LauncherCommands {
        id: launcherCommands
    }

}
