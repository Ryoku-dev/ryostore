//@ pragma Env QML_XHR_ALLOW_FILE_READ=1
import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons as Platform
import shell.services as Host
import "../qml/services" as Services
import "../qml/modules/common" as Common

Scope {
    id: test
    property var entries: ({})
    property bool failed: false
    property int step: 0
    property bool proceed: false
    readonly property string mode: Quickshell.env("TANSU_TEST_MODE")
    readonly property string item: Quickshell.env("TANSU_ITEM_ROOT")
    readonly property var screen: Quickshell.screens[0]
    function check(value, message) {
        if (!value) { test.failed = true; console.error("TANSU_FAIL " + message); }
    }
    function create(path, name) {
        const component = Qt.createComponent("file://" + path);
        test.check(component.status === Component.Ready, component.errorString());
        if (component.status !== Component.Ready) { Qt.quit(); return; }
        const screen = name === "bar2" ? Quickshell.screens.find(screen => screen.name === "tansu-secondary") : test.screen;
        entries[name] = component.createObject(test, name === "launcher" || name === "power" ? {} : {modelData: screen});
        test.check(!!entries[name], "Could not create " + path);
    }
    function barWindow(object, seen) {
        if (!object || seen.has(object)) return null;
        seen.add(object);
        if (typeof object.openLauncher === "function") return object;
        for (const child of [...(object.children ?? []), ...(object.data ?? []), ...(object.instances ?? []), ...(object.surfaces ?? [])]) {
            const found = test.barWindow(child, seen);
            if (found) return found;
        }
        return null;
    }
    Component.onCompleted: {
        Platform.Wm._apply({ready:true,provider:"hyprland",caps:{focusGrab:true},outputs:Quickshell.screens.map(s => ({name:s.name,width:s.width,height:s.height,scale:1,activeWorkspace:"1"})),focusedOutput:screen.name,windows:[],workspaces:[{id:"1",index:1,name:"1",output:screen.name,active:true,windows:0}]});
        // CREATE_ENTRIES
        tick.start();
    }
    Connections {
        target: Host.ShellState.forScreen(test.screen)
        function onLauncherOpenChanged() {
            if (test.entries.launcher && target.launcherOpen) test.entries.launcher.show(test.screen.name);
        }
    }
    IpcHandler {
        target: "tansu-test"
        function proceed(): void { test.proceed = true; }
    }
    Loader {
        id: audioProbe
        active: false
        sourceComponent: Services.MediaTap { wanted: true }
    }
    Timer {
        id: motionProbe
        interval: 150
        property real initialLift: 0
        onTriggered: {
            const launcher = test.entries.launcher
            if (!launcher || !launcher.surface) {
                test.check(false, "Launcher disappeared during entrance")
                return
            }
            test.check(initialLift >= test.screen.height, "Launcher started on screen instead of below it")
            test.check(launcher.surface.lift > 0 && launcher.surface.lift < initialLift,
                "Launcher did not move into view over multiple frames")
        }
    }
    Timer {
        id: reopenProbe
        interval: 100
        onTriggered: {
            const launcher = test.entries.launcher
            test.check(launcher.shown && launcher.surface.lift > 0, "Launcher did not animate its exit")
            launcher.show(test.screen.name)
            Qt.callLater(() => launcher.hide())
        }
    }
    Timer {
        id: tick
        interval: 1500
        repeat: true
        onTriggered: {
            if (!Services.SettingsService.loaded) return;
            if (test.step === 2 && !test.proceed) return;
            test.step++;
            if (test.step === 1) {
                test.check(Services.SettingsService.loaded, "Private settings did not load");
                test.check(Host.Theme.design === Quickshell.env("TANSU_DESIGN"), "Style did not follow the private file preference");
                test.check(Host.Theme.subshellDesign === Quickshell.env("TANSU_SUBSHELL_DESIGN"), "Desktop design source did not follow the private preference");
                test.check(!Host.Theme.useSubshellDesign || (Common.Theme.authoredTypeface.status === FontLoader.Ready
                    && Common.Theme.fontFamily === "Google Sans Flex" && Qt.fontFamilies().indexOf("Google Sans Flex") >= 0),
                    "Authored typography depends on a font registered by another subshell");
                test.check(Services.SettingsService.get("panel.peek") === 80, "Legacy preferences were not adopted");
                test.check(!!Services.PhoneLink.panel === !!test.entries.extras, "A sibling phone loaded implicitly");
                if (test.entries.power) test.entries.power.show(test.screen.name);
                if (test.entries.launcher) {
                    test.check(!test.entries.launcher.shown, "Launcher started open");
                    if (test.mode === "launcher-handoff") Services.PhoneLink.panel.openWallpapers(test.screen);
                    else if (test.mode === "mixed") Services.PhoneLink.panel.goApps("");
                    else if (test.mode === "bar-routing") test.barWindow(test.entries.bar, new Set()).openLauncher();
                    else Services.PhoneLink.openLauncher(test.screen);
                    if (test.entries.launcher.surface) {
                        motionProbe.initialLift = test.entries.launcher.surface.lift
                        motionProbe.restart()
                    }
                }
                if (test.mode === "bar-popups") test.barWindow(test.entries.bar, new Set()).toggleCalendarPopup();
                if (test.mode === "settings") Services.PhoneLink.panel.openSettings(test.screen);
                else if (test.entries.extras && !test.entries.launcher) Services.PhoneLink.panel.openOn(test.screen);
                Services.SettingsService.set("time.use24h", true);
                if (test.mode === "bar") audioProbe.active = true;
            }
            if (test.step === 2) {
                if (test.mode === "launcher-handoff") {
                    test.check(Services.PhoneLink.panel.settingsShown, "Wallpaper board did not open before handoff");
                    Services.PhoneLink.panel.goApps("");
                    test.check(!Services.PhoneLink.panel.settingsShown, "Launcher retained an outgoing landscape phone");
                }
                if (test.entries.launcher) {
                    test.check(test.entries.launcher.shown, "Selected launcher did not open");
                    if (test.mode !== "mixed" && test.mode !== "bar-routing")
                        test.entries.launcher.search(test.mode === "launcher" ? "tansu motion probe" : "fire");
                    const surface = test.entries.launcher.surface;
                    if (surface) console.log("TANSU_LAUNCHER_SURFACE " + JSON.stringify({visible:surface.visible,
                        width:surface.width,height:surface.height,screen:surface.screen ? surface.screen.name : ""}));
                }
                if (test.mode === "bar-popups") {
                    const bar = test.barWindow(test.entries.bar, new Set());
                    test.check(bar.calendarPopupOpen, "Calendar did not open");
                    bar.calendarPopupOpen = false;
                    bar.toggleResourcePopup();
                    test.check(bar.resourcePopupOpen, "Resource popup did not open");
                }
                if (test.mode === "file-picker") Services.PhoneLink.panel.pickImage("avatar");
                if (test.mode === "wallpaper-routing") Services.WallpaperService.openLockSettings();
                if (test.mode === "bar") test.check(Host.AudioBars.activeOwners.some(owner => owner.startsWith("tansu-media-")), "Shared audio demand did not activate");
                console.log("TANSU_READY");
            }
            if (test.step === 3) {
                if (test.entries.launcher && test.mode !== "mixed" && test.mode !== "bar-routing") {
                    const state = test.entries.launcher.stateDump();
                    test.check(state.query === (test.mode === "launcher" ? "tansu motion probe" : "fire") && state.resultCount > 0, "Application search did not filter real desktop entries");
                    if (test.mode === "launcher")
                        test.entries.launcher.surface.activateCurrent();
                }
                if (test.mode === "file-picker") test.check(Common.PanelImages.busy, "Native file picker did not open");
                if (test.mode === "multi-bar") {
                    test.entries.bar.destroy(); delete test.entries.bar;
                }
                if (test.mode === "switch") {
                    test.entries.bar.destroy(); delete test.entries.bar;
                    test.create(Quickshell.env("TANSU_FOREIGN_BAR"), "foreignBar");
                    test.check(!!Services.PhoneLink.panel, "Changing the bar removed the full bundle");
                    test.check(test.entries.launcher.shown, "Changing the bar dismissed the selected launcher");
                }
                if (test.entries.power) {
                    test.entries.power.hide();
                    test.check(test.entries.power.shown, "Power rail disappeared before its exit");
                }
                if (test.entries.launcher) {
                    test.entries.launcher.hide();
                    test.check(test.entries.launcher.shown, "Launcher disappeared before its exit")
                    reopenProbe.restart()
                }
                if (Services.PhoneLink.panel) Services.PhoneLink.panel.close();
            }
            if (test.step === 4) {
                audioProbe.active = false;
                if (test.mode === "multi-bar") test.check(Host.Sysinfo.owners.filter(owner => owner.startsWith("tansu-resource-")).length === 1, "Removing one monitor disabled another bar's stats");
                if (test.entries.launcher) test.check(!test.entries.launcher.shown, "Launcher did not finish hiding");
                if (test.entries.power) test.check(!test.entries.power.shown, "Power rail did not finish hiding");
                for (const key of Object.keys(test.entries)) test.entries[key].destroy();
                test.entries = ({});
            }
            if (test.step === 5) {
                test.check(!Services.PhoneLink.panel, "Phone bridge survived its entry");
                test.check(!Host.Sysinfo.owners.some(owner => owner.startsWith("tansu-resource-")), "Stats ownership survived unload");
                test.check(!Host.AudioBars.activeOwners.some(owner => owner.startsWith("tansu-media-")), "Audio demand survived unload");
                console.log(test.failed ? "TANSU_FAIL verification" : "TANSU_UNLOADED");
            }
            if (test.step === 6) {
                if (!test.failed) console.log("TANSU_DONE");
                Qt.quit();
            }
        }
    }
}
