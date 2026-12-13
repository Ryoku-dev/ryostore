import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons as Platform
import shell.services as Shell
import "../qml" as Python

Scope {
    id: test
    property var entries: ({})
    property int step: 0
    property bool failed: false
    property bool externalReady: false
    readonly property string mode: Quickshell.env("PYTHON_TEST_MODE")

    function check(condition, message) {
        if (!condition) { test.failed = true; console.error("PYTHON_FAIL " + message); }
    }
    function create(path, name) {
        const component = Qt.createComponent("file://" + path);
        if (component.status !== Component.Ready) {
            test.check(false, component.errorString()); Qt.quit(); return;
        }
        const props = name.indexOf("dock") === 0 ? {screen: Quickshell.screens[0]}
            : name === "launcher" ? {} : {modelData: Quickshell.screens[0]};
        const entry = component.createObject(test, props);
        test.check(!!entry, "Could not create " + path);
        entries[name] = entry;
    }
    function hideAll() {
        if (test.entries.launcher) test.entries.launcher.hide();
        Python.Runtime.command("close", "", "");
        Python.Runtime.settingsHost.hide();
    }
    function quickActions(item) {
        if (item.nightLight !== undefined && item.coffee !== undefined) return item;
        const children = item.children || [];
        for (let i = 0; i < children.length; i++) {
            const found = quickActions(children[i]);
            if (found) return found;
        }
        return null;
    }

    Component.onCompleted: {
        Platform.Wm._apply({ready:true,provider:"niri",outputs:Quickshell.screens.map(s => ({name:s.name,width:s.width,height:s.height,scale:1,activeWorkspace:"1"})),focusedOutput:Quickshell.screens[0].name,windows:[],workspaces:[]});
        // CREATE_ENTRIES
    }
    IpcHandler {
        target: "python-test"
        function proceed(): void { test.externalReady = true; }
        function launcherQuery(): string { return test.entries.launcher.stateDump().query; }
    }

    Timer {
        interval: 1500; running: true; repeat: true
        onTriggered: {
            if (test.step === 3 && !test.externalReady) return;
            test.step++;
            if (test.step === 1) {
                test.check(Python.Runtime.barActive === !!test.entries.bar, "Bar lifecycle does not match loaded entry");
                test.check(Python.Runtime.subshellActive === !!test.entries.full, "Subshell identity was confused with the bar");
                test.check(!!Python.Runtime.dockMenu === !!test.entries.dock, "Dock app menu depends on another component");
                test.check(Python.OsdController.barActive === !!test.entries.bar, "OSD helpers do not follow the bar lifecycle");
                test.check(!!Python.Runtime.panels === !!test.entries.bar, "A standalone component preloaded the panel host");
                if (test.entries.dock) {
                    test.check(!!test.entries.dock.surface, "Dock did not publish its surface to the host");
                    test.entries.dock.stageEditing = true;
                }
            }
            if (test.step === 2) {
                if (test.entries.launcher) test.entries.launcher.show(Quickshell.screens[0].name);
                if (test.mode === "dock-menu" || test.mode === "multi-dock")
                    Python.DockAppMenuController.show(Quickshell.screens[0], 500, 650, "bottom", "firefox", "Firefox", "firefox", true, [], 44, test.entries.dock.surface);
                if (test.mode === "launcher-settings") {
                    test.entries.launcher.hide();
                    Python.Runtime.command("open", "settings", "");
                }
                if (["launcher-panel", "bar-panels", "switch-bar"].indexOf(test.mode) >= 0) {
                    if (test.entries.launcher) test.entries.launcher.hide();
                    Python.Runtime.command("open", "network", "wifi");
                }
                if (test.mode === "bar-settings") Python.Runtime.command("open", "system", "");
            }
            if (test.step === 3) {
                if (test.mode === "bar-settings") {
                    const panel = Python.Runtime.panels.widgetCache.system;
                    const actions = panel ? test.quickActions(panel) : null;
                    test.check(!!actions, "System panel quick actions did not load");
                    if (actions) actions.nightLight.rightClicked();
                } else if (test.mode === "launcher-settings")
                    test.check(Python.Runtime.settingsHost.open && !Python.Runtime.barActive && !Python.Runtime.panels, "Standalone launcher settings loaded the bar");
                else if (["launcher-panel", "bar-panels", "switch-bar"].indexOf(test.mode) >= 0)
                    test.check(Python.Runtime.panels && Python.Runtime.panels.currentActive === "network" && Python.Runtime.panels.isVisible, "Panel action could not load from its new folder");
                else if (test.entries.launcher)
                    test.check(test.entries.launcher.shown && test.entries.launcher.stateDump().resultCount > 0, "Launcher did not open with applications");
                if (test.mode === "dock-menu" || test.mode === "multi-dock")
                    test.check(Python.Runtime.dockMenu && Python.Runtime.dockMenu.isVisible, "Standalone dock did not show its app menu");
                console.log("PYTHON_STATE " + JSON.stringify({bar:Python.Runtime.barUsers,dock:Python.Runtime.dockUsers,launcher:Python.Runtime.launcherUsers,subshell:Python.Runtime.subshellUsers}));
                if (!test.failed) console.log("PYTHON_READY");
            }
            if (test.step === 4) {
                if (test.mode === "bar-settings")
                    test.check(Python.Runtime.settingsHost.open && !Python.Runtime.panels.isVisible, "Closing the system panel also closed its settings handoff");
                if (test.entries.launcher) console.log("PYTHON_QUERY " + JSON.stringify(test.entries.launcher.stateDump()));
                if (["launcher", "full", "mixed"].indexOf(test.mode) >= 0)
                    test.check(test.entries.launcher.stateDump().query === "fire", "Native launcher search input was lost");
                if (test.mode === "multi-dock") {
                    Python.DockAppMenuController.show(Quickshell.screens[0], 500, 650, "bottom", "firefox", "Firefox", "firefox", true, [], 44, test.entries.dock.surface);
                    test.entries.dock2.destroy();
                    delete test.entries.dock2;
                } else test.hideAll();
                if (["launcher", "full", "mixed"].indexOf(test.mode) >= 0)
                    test.check(test.entries.launcher.shown, "Launcher stopped reporting its close animation");
                if (test.mode === "switch-bar") {
                    test.entries.bar.destroy();
                    delete test.entries.bar;
                }
            }
            if (test.step === 5) {
                if (test.mode === "multi-dock") console.log("PYTHON_MENU " + JSON.stringify({users:Python.Runtime.dockUsers,menu:!!Python.Runtime.dockMenu,visible:Python.Runtime.dockMenu ? Python.Runtime.dockMenu.isVisible : false,owner:Python.DockAppMenuController.owner === test.entries.dock.surface}));
                if (test.mode === "multi-dock")
                    test.check(Python.Runtime.dockUsers === 1 && Python.Runtime.dockMenu && Python.Runtime.dockMenu.isVisible, "Removing one dock host destroyed the other host's menu");
                if (test.mode === "switch-bar")
                    test.check(Python.Runtime.subshellActive && Python.Runtime.dockUsers === 1 && !Python.Runtime.barActive && !Python.Runtime.panels, "Replacing the bar retained its panel host or lost full-subshell parts");
                Object.values(test.entries).forEach(entry => entry.destroy());
                test.entries = ({});
            }
            if (test.step === 6) {
                test.check(!Python.Runtime.inUse && !Python.Runtime.panels && !Python.Runtime.dockMenu && !Python.Runtime.settingsHost.open, "Unloading left Python surfaces or runtime users behind");
                test.check(Python.SysData.subscribers === 0 && Python.Cava.activeConsumers === 0 && Shell.StatsFeed.owners.length === 0 && Shell.AudioBars.activeOwners.length === 0, "Telemetry/spectrum demand survived unload");
                if (!test.failed) console.log("PYTHON_DONE");
                Qt.quit();
            }
        }
    }
}
