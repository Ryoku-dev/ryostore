import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons as Platform
import shell.services as Host
import stage.services as PlatformServices
import stage.modules.common as PlatformSettings
import shell.modules.stage.Singletons as Editor
import "../qml/shared" as Lifecycle
import "../qml" as Imi
import "../qml/dock" as Design
import "../qml/shared/services" as Services

Scope {
    id: test
    property var entries: ({})
    property bool failed: false
    property int step: 0
    property bool proceed: false
    property var menu: null
    property var requestedSurfaces: []
    property var iconSpecimens: []
    Connections {
        target: Host.ShellState
        function onSurfaceRequested(id, monitor, context) { test.requestedSurfaces.push(id); }
    }
    readonly property string mode: Quickshell.env("IMI_TEST_MODE")
    function check(value, message) {
        if (!value) { failed = true; console.error("IMI_FAIL " + message); }
    }
    function create(path, name) {
        console.log("IMI_LOAD " + name);
        const component = Qt.createComponent("file://" + path);
        test.check(component.status === Component.Ready, component.errorString());
        if (component.status !== Component.Ready) return;
        entries[name] = component.createObject(test, name.startsWith("dock")
            ? {screen:Quickshell.screens[name === "dock2" ? 1 : 0]} : {modelData:Quickshell.screens[0]});
        test.check(!!entries[name], "Entry failed: " + name);
        console.log("IMI_LOADED " + name);
    }
    function appButton(item, seen) {
        if (!item || seen.has(item)) return null;
        seen.add(item);
        if (item.appToplevel?.appId?.includes("firefox") && typeof item.altAction === "function") return item;
        for (const child of [...(item.children ?? []), ...(item.data ?? [])]) {
            const found = appButton(child, seen);
            if (found) return found;
        }
        return null;
    }
    function textValues(item, seen) {
        if (!item || seen.has(item)) return [];
        seen.add(item);
        let values = typeof item.text === "string" ? [item.text] : [];
        for (const child of [...(item.children ?? []), ...(item.data ?? [])])
            values = values.concat(textValues(child, seen));
        return values;
    }
    function createNotificationIcons() {
        const component = Qt.createComponent("file://" + Quickshell.env("IMI_ITEM_ROOT") + "/qml/shared/common/widgets/NotificationAppIcon.qml");
        test.check(component.status === Component.Ready, component.errorString());
        for (const name of ["dialog-warning", "imi-missing-icon-name-that-is-not-a-glyph", "notifications"])
            iconSpecimens.push(component.createObject(test, {image:"image://icon/" + name,summary:"Config updated"}));
    }
    function openDockSettings() {
        const url = Quickshell.env("IMI_ITEM_ROOT") + "/qml/dock/settings/Options.qml";
        entries.settings = Qt.createQmlObject('import QtQuick; import Quickshell; FloatingWindow { width: 1000; height: 850; visible: true; property alias options: optionsLoader; Loader { id: optionsLoader; anchors.fill: parent; source: "file://' + url + '" } }', test);
    }
    Component.onCompleted: {
        Platform.Wm._apply({ready:true,provider:"hyprland",caps:{focusGrab:true},outputs:Quickshell.screens.map(s => ({name:s.name,width:s.width,height:s.height,scale:1,activeWorkspace:"1"})),focusedOutput:Quickshell.screens[0].name,windows:[],workspaces:[{id:"1",index:1,name:"1",output:Quickshell.screens[0].name,active:true,windows:0}]});
        // CREATE_ENTRIES
        tick.start();
    }
    IpcHandler {
        target: "imi-test"
        function proceed(): void { test.proceed = true; }
    }
    Timer {
        id: tick
        interval: 2000
        repeat: true
        onTriggered: {
            if (test.step === 1 && !test.proceed) return;
            test.step++;
            if (test.step === 1) {
                test.check(Lifecycle.Runtime.barActive === !!test.entries.bar, "Bar identity follows another role");
                test.check(Lifecycle.Runtime.subshellActive === !!test.entries.full, "Subshell identity follows barStyle");
                test.check(Lifecycle.Runtime.dockUsers === Object.keys(test.entries).filter(key => key.startsWith("dock")).length, "Dock hosts duplicated their lifecycle");
                if (test.entries.dock) test.check(!!test.entries.dock.surface, "Standalone dock did not publish its surface");
                if (test.mode === "dock-menu" || test.mode === "multi-dock") {
                    test.check(Design.ContextMenus === Services.ContextMenus, "Dock duplicated the shared menu service");
                    test.check(Design.TaskbarApps === Services.TaskbarApps, "Dock duplicated the application model");
                    const button = appButton(test.entries.dock.surface.contentItem, new Set());
                    test.check(!!button, "Pinned application did not create an interactive dock button");
                    if (button) button.altAction();
                    test.menu = Design.GlobalStates.dockPopup;
                    test.check(!!test.menu && test.menu.menuOpen, "The dock button did not open its real app menu");
                }
                if (test.mode === "platform-dock") {
                    test.check(Design.Config.options.time === PlatformSettings.Config.options.time, "Dock changed the existing clock settings owner");
                    test.check(Design.Persistent.states === PlatformSettings.Persistent.states, "Dock duplicated platform persistence");
                    test.check(Design.Runtime.actions.localSendService === PlatformServices.LocalSend, "Dock receiver is not the platform LocalSend service");
                    Design.GlobalStates.openSettingsPage("dock", "widgets", "send");
                    test.check(Editor.StageSession.section === "dock/design:iiWidgets", "Dock Configure used an obsolete settings route: " + Editor.StageSession.section);
                    Editor.StageSession.leave();
                }
                if (test.mode === "dock-settings") openDockSettings();
                if (test.mode === "dock-clock") Design.ClockApp.requestOpen("alarms");
                if (test.mode === "bar-settings") Imi.GlobalStates.openSettings();
                if (test.mode === "timer-alert") PlatformServices.TimerService.addCountdownSeconds(1, "Imi timer check");
                if (test.mode === "timer-draft") {
                    const component = Qt.createComponent("file://" + Quickshell.env("IMI_ITEM_ROOT") + "/qml/shared/common/dashboardWidgets/timer/CountdownTimer.qml");
                    test.check(component.status === Component.Ready, component.errorString());
                    test.entries.countdown = component.createObject(test, {width:420,height:300});
                    test.check(!!test.entries.countdown, "Countdown widget did not load");
                }
                if (test.mode === "notification-icons") createNotificationIcons();
                if (test.mode === "bar-routing") {
                    Imi.GlobalStates.toggleOverview(Quickshell.screens[0].name);
                    Imi.GlobalStates.toggleSearchOnly(Quickshell.screens[0].name);
                    test.check(JSON.stringify(test.requestedSurfaces) === JSON.stringify(["overview","launcher"]), "Bar search/overview bypassed the selected platform surfaces: " + JSON.stringify(test.requestedSurfaces));
                }
                if (test.mode === "extras-panels") Imi.GlobalStates.openRightSidebar(Quickshell.screens[0].name);
                if (!test.failed) console.log("IMI_READY");
            }
            if (test.step === 2) {
                if (test.mode === "timer-draft") {
                    test.entries.countdown.setDraft(0, 1, 23);
                    test.check(test.entries.countdown.draftSeconds === 83, "The dashboard edits a different draft than its timer engine");
                    test.entries.countdown.startDraft();
                    test.check(PlatformServices.TimerService.countdowns.some(timer => timer.durationSeconds === 83), "The dashboard started a different duration than selected");
                }
                if (test.mode === "timer-alert") {
                    test.check(Services.TimerAlerts.alert?.kind === "countdown", "The shared timer did not open Imi's alert");
                    Services.TimerAlerts.dismissAlert();
                    PlatformServices.TimerService.skipPomodoroPhase();
                    test.check(Services.TimerAlerts.alert?.label === "Pomodoro", "The shared Pomodoro phase did not reach Imi's alert");
                    Services.TimerAlerts.dismissAlert();
                }
                if (test.mode === "notification-icons") {
                    for (const icon of test.iconSpecimens) {
                        const labels = textValues(icon, new Set());
                        test.check(!labels.includes(icon.themedImageName) || icon.themedImageName === "notifications", "Missing theme icon rendered as raw notification text: " + labels);
                        test.check(icon.clip, "Notification icon does not contain its rendering");
                        icon.destroy();
                    }
                }
                if (test.mode === "bar-settings") test.check(Lifecycle.Runtime.settingsWindow?.visible, "Imi settings did not fully open");
                if (test.mode === "dock-settings") {
                    test.check(test.entries.settings.options.status === Loader.Ready, "Dock appearance settings did not load");
                    test.entries.settings.options.item.page = "iiWidgets";
                    return;
                }
                if (test.mode === "multi-dock") test.check(test.menu && test.menu.menuOpen, "A second dock host closed its sibling's menu");
                if (test.mode === "switch-bar") {
                    test.entries.bar.destroy();
                    delete test.entries.bar;
                } else if (test.mode === "multi-dock") {
                    test.entries.dock2.destroy();
                    delete test.entries.dock2;
                } else {
                    Object.values(test.entries).forEach(entry => entry.destroy());
                    test.entries = ({});
                }
            }
            if (test.step === 3) {
                if (test.mode === "dock-settings") test.check(test.entries.settings.options.item.status === Loader.Ready, "Dock widget settings did not load");
                if (test.mode === "switch-bar") test.check(!Lifecycle.Runtime.barActive && Lifecycle.Runtime.subshellActive && Lifecycle.Runtime.dockUsers === 1, "Bar switch lost extras or dock");
                if (test.mode === "multi-dock") test.check(Lifecycle.Runtime.dockUsers === 1 && test.entries.dock.surface, "Removing a dock host destroyed its sibling");
                Object.values(test.entries).forEach(entry => entry.destroy());
                test.entries = ({});
            }
            if (test.step === 4) {
                test.check(!Lifecycle.Runtime.inUse && !Lifecycle.Runtime.settingsWindow, "Imi retained users/settings after unload");
                test.check(Services.ResourceUsage.resourcePopupMonitoringRequests === 0 && Services.ResourceUsage.diskMonitoringRequests === 0 && Services.ResourceUsage.gpuMonitoringRequests === 0 && Services.ResourceUsage.historyMonitoringRequests === 0 && Host.AudioBars.activeOwners.length === 0, "Shared resource demand survived unload");
                if (!test.failed) console.log("IMI_DONE");
                Qt.quit();
            }
        }
    }
}
