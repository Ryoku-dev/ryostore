pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import shell.services as Ryoku
import Ryoku.Ui.Singletons as RyokuUi

// Ryoku adapter for Ambxst's Visibilities. The registries and per-screen
// module flags are upstream's. setActiveModule() is where 0xta meets Ryoku:
// a module opens inline in the island only when the whole 0xta desktop is
// selected and the user's pick for that part (launcher, sidebar, overview,
// power menu) is 0xta's own. Otherwise the request goes to Ryoku's route,
// which opens whatever the user selected. openModule()/closeModule() are the
// entry points 0xta's component wrappers use for the inline case.

Singleton {
    id: root

    property var screens: ({})
    property var panels: ({})
    property var bars: ({})
    property var barPanels: ({})
    property var notches: ({})
    property var notchPanels: ({})
    property var docks: ({})
    property var dockPanels: ({})
    property string currentActiveModule: ""
    property string lastFocusedScreen: ""
    property var contextMenu: null
    property bool playerMenuOpen: false
    readonly property var moduleNames: ["launcher", "dashboard", "overview", "powermenu", "tools", "presets"]

    // BarPopup registry keyed by groupId. Each entry is a list of
    // currently-open BarPopup instances belonging to that group.
    // BarPopup.open() registers itself and asks the registry to close
    // anything else already in its group, giving the bar flyouts the
    // mutually-exclusive behavior expected of a menu bar.
    property var barPopupGroups: ({})

    function registerBarPopup(popup) {
        if (!popup || !popup.groupId) return;
        const groups = Object.assign({}, barPopupGroups);
        const list = groups[popup.groupId] || [];
        for (let i = 0; i < list.length; i++) {
            if (list[i] !== popup && list[i] !== null && list[i].visible) {
                list[i].close();
            }
        }
        groups[popup.groupId] = list.concat([popup]);
        barPopupGroups = groups;
    }

    function unregisterBarPopup(popup) {
        if (!popup || !popup.groupId) return;
        const groups = Object.assign({}, barPopupGroups);
        const list = (groups[popup.groupId] || []).filter(p => p !== popup && p !== null);
        if (list.length === 0) {
            delete groups[popup.groupId];
        } else {
            groups[popup.groupId] = list;
        }
        barPopupGroups = groups;
    }

    function setContextMenu(menu) {
        contextMenu = menu;
    }

    function getForScreen(screenName) {
        if (!screens[screenName]) {
            screens[screenName] = screenPropertiesComponent.createObject(root, {
                screenName: screenName
            });
        }
        return screens[screenName];
    }

    function getForActive() {
        if (!AxctlService.focusedMonitor) {
            return null;
        }
        return getForScreen(AxctlService.focusedMonitor.name);
    }

    // Helper to clone map and trigger update
    function _updateMap(map, key, value) {
        var newMap = {};
        for (var k in map) {
            newMap[k] = map[k];
        }
        if (value === null) {
            delete newMap[key];
        } else {
            newMap[key] = value;
        }
        return newMap;
    }

    function registerPanel(screenName, panel) {
        panels = _updateMap(panels, screenName, panel);
    }

    function unregisterPanel(screenName) {
        panels = _updateMap(panels, screenName, null);
    }

    function registerBar(screenName, barContainer) {
        bars = _updateMap(bars, screenName, barContainer);
    }

    function unregisterBar(screenName) {
        bars = _updateMap(bars, screenName, null);
    }

    function getBarForScreen(screenName) {
        return bars[screenName] || null;
    }

    function registerBarPanel(screenName, barPanel) {
        barPanels = _updateMap(barPanels, screenName, barPanel);
    }

    function unregisterBarPanel(screenName) {
        barPanels = _updateMap(barPanels, screenName, null);
    }

    function getBarPanelForScreen(screenName) {
        return barPanels[screenName] || null;
    }

    function registerNotch(screenName, notchContainer) {
        notches = _updateMap(notches, screenName, notchContainer);
    }

    function unregisterNotch(screenName) {
        notches = _updateMap(notches, screenName, null);
    }

    function getNotchForScreen(screenName) {
        return notches[screenName] || null;
    }

    function registerNotchPanel(screenName, notchPanel) {
        notchPanels = _updateMap(notchPanels, screenName, notchPanel);
    }

    function unregisterNotchPanel(screenName) {
        notchPanels = _updateMap(notchPanels, screenName, null);
    }

    function getNotchPanelForScreen(screenName) {
        return notchPanels[screenName] || null;
    }

    function registerDock(screenName, dockContainer) {
        docks = _updateMap(docks, screenName, dockContainer);
    }

    function unregisterDock(screenName) {
        docks = _updateMap(docks, screenName, null);
    }

    function getDockForScreen(screenName) {
        return docks[screenName] || null;
    }

    function registerDockPanel(screenName, dockPanel) {
        dockPanels = _updateMap(dockPanels, screenName, dockPanel);
    }

    function unregisterDockPanel(screenName) {
        dockPanels = _updateMap(dockPanels, screenName, null);
    }

    function getDockPanelForScreen(screenName) {
        return dockPanels[screenName] || null;
    }

    function setActiveModule(moduleName) {
        const focusedMonitor = AxctlService.focusedMonitor;
        const focusedScreenName = focusedMonitor ? focusedMonitor.name : RyokuUi.Wm.focusedOutput;

        if (!moduleName) {
            clearAll();
            currentActiveModule = "";
            lastFocusedScreen = focusedScreenName;
            return;
        }

        if (root.opensInline(moduleName, focusedScreenName)) {
            root.openModule(moduleName, focusedScreenName);
            return;
        }

        const route = OxtaDesktop.routeFor(moduleName);
        if (!route) {
            console.error("0xta Visibilities: no Ryoku route for module '" + moduleName + "'");
            return;
        }
        clearAll();
        currentActiveModule = "";
        Ryoku.ShellState.requestSurfaceActive(route, focusedScreenName);
    }

    // The island can show this module on that screen: a 0xta unified panel is
    // there, and the module is 0xta's own selection (tools have no Ryoku kind
    // and live in the island whenever the panel does).
    function opensInline(moduleName, screenName) {
        // The presets switcher (upstream PresetsPopup) is the bar entry's own
        // window on every screen the bar runs on, the whole desktop or not.
        if (moduleName === "presets")
            return true;
        // The overview is its own window per screen (upstream OverviewPopup),
        // drawn by the oxta-overview wrapper on Ryoku's route.
        if (moduleName === "overview")
            return false;
        if (!root.getNotchPanelForScreen(screenName))
            return false;
        if (moduleName === "tools")
            return true;
        const kind = OxtaDesktop.kindFor(moduleName);
        return kind !== "" && OxtaDesktop.hosted(kind);
    }

    // Open a module in the island on `screenName` (a component wrapper's show(mon)).
    function openModule(moduleName, screenName) {
        clearAll();
        currentActiveModule = moduleName;
        applyActiveModuleToScreen(screenName);
        lastFocusedScreen = screenName;
    }

    function closeModule(moduleName) {
        if (currentActiveModule !== moduleName)
            return;
        clearAll();
        currentActiveModule = "";
    }

    function moduleShown(moduleName, screenName) {
        const props = screens[screenName];
        return !!props && props[moduleName] === true;
    }

    function moveActiveModuleToFocusedScreen() {
        const focusedMonitor = AxctlService.focusedMonitor;
        if (!focusedMonitor || !currentActiveModule)
            return;

        const newFocusedScreen = focusedMonitor.name;
        if (newFocusedScreen === lastFocusedScreen)
            return;

        clearAll();
        applyActiveModuleToScreen(newFocusedScreen);
        lastFocusedScreen = newFocusedScreen;
    }

    Component {
        id: screenPropertiesComponent
        QtObject {
            property string screenName
            property bool launcher: false
            property bool dashboard: false
            property bool overview: false
            property bool powermenu: false
            property bool tools: false
            property bool presets: false
        }
    }

    function clearAll() {
        for (const screenName in screens) {
            const screenProps = screens[screenName];
            for (let i = 0; i < moduleNames.length; i++) {
                screenProps[moduleNames[i]] = false;
            }
        }
    }

    function applyActiveModuleToScreen(screenName) {
        if (!currentActiveModule)
            return;

        const screenProps = getForScreen(screenName);
        if (moduleNames.indexOf(currentActiveModule) !== -1) {
            screenProps[currentActiveModule] = true;
        }
    }

    // Monitor focus changes
    Connections {
        target: AxctlService
        function onFocusedMonitorChanged() {
            moveActiveModuleToFocusedScreen();
        }
    }
}
