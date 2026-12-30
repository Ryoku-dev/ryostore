pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../"
import "../../panels/layouts.js" as Registry

// Serpantinum's surface router over Ryoku: master surfaces open in the panels
// host (panels/Host.qml), standalone ones through their controllers, the
// launcher and clipboard hand off to Ryoku's own (ShellState), settings open
// the style's settings window (Runtime), and caffeine is Ryoku's Keep Awake.
QtObject {
    id: router

    property var masterWindow: null

    // Upstream's idle service is not ported (Ryoku owns idle); its caffeine
    // surface is Ryoku's Keep Awake flag, which has no timer.
    readonly property QtObject ryokuIdle: QtObject {
        readonly property bool caffeineActive: Ryoku.Flags.keepAwake
        readonly property real caffeineEndTime: 0
        readonly property int caffeineSecondsLeft: 0
        function toggleCaffeine() { Ryoku.Flags.keepAwake = !Ryoku.Flags.keepAwake; }
        function increaseCaffeine(seconds) { Ryoku.Flags.keepAwake = true; }
    }
    property var idleService: ryokuIdle
    property bool settingsWindowOpen: false
    property string settingsWindowTab: ""
    readonly property bool settingsOpen: settingsWindowOpen || (masterWindow !== null && masterWindow.targetActive === "guide")

    readonly property bool settingsSeparateWindow: Config.getSetting("general.settingsSeparateWindow", false) === true

    signal settingsWindowRequested()


    function registerMaster(win) {
        if (win) router.masterWindow = win;
    }

    function unregisterMaster(win) {
        if (!win || router.masterWindow === win) {
            router.masterWindow = null;
        }
    }

    // Ryoku hosts some panels outside the master window (the system panel as
    // Ryoku's sidebar component); a close addressed to that surface reaches
    // the hosting component too.
    property var externalHosts: ({})

    function registerHost(id, host) {
        if (!id || !host) return;
        let next = Object.assign({}, router.externalHosts);
        next[id] = host;
        router.externalHosts = next;
    }

    function unregisterHost(id, host) {
        if (!id || router.externalHosts[id] !== host) return;
        let next = Object.assign({}, router.externalHosts);
        delete next[id];
        router.externalHosts = next;
    }

    function _standaloneController(id) {
        switch (id) {
        case "calendar": return typeof DashboardController !== "undefined" ? DashboardController : null;
        case "dockappmenu": return typeof DockAppMenuController !== "undefined" ? DockAppMenuController : null;
        case "traymenu": return typeof TrayMenuController !== "undefined" ? TrayMenuController : null;
        case "sidemusic": return typeof SideMusicController !== "undefined" ? SideMusicController : null;
        case "floating": return typeof FloatingController !== "undefined" ? FloatingController : null;
        case "screenshot": return typeof ScreenshotController !== "undefined" ? ScreenshotController : null;
        case "colorpicker": return typeof ScreenshotController !== "undefined" ? ScreenshotController.colorPickerSurface : null;
        default: return null;
        }
    }

    function _hideStandalone(id) {
        let ctrl = _standaloneController(id);
        if (!ctrl) return;
        if (id === "floating") {
            if (typeof ctrl.close === "function") ctrl.close(null);
            return;
        }
        if (typeof ctrl.hide === "function") ctrl.hide();
    }

    function _isStandaloneOpen(id) {
        let ctrl = _standaloneController(id);
        if (!ctrl) return false;
        return Boolean(ctrl.isVisible);
    }

    function closeGroup(group, exceptId) {
        if (!group || group === "none") return;
        let resolvedExcept = exceptId ? Registry.resolveId(exceptId) : "";
        let exceptMeta = resolvedExcept ? Registry.getSurface(resolvedExcept) : null;
        let members = Registry.surfacesInGroup(group);
        let closeMaster = false;

        for (let i = 0; i < members.length; i++) {
            let m = members[i];
            if (m.id === resolvedExcept) continue;
            if (m.host === "standalone") {
                _hideStandalone(m.id);
            } else if (m.host === "master") {
                if (!exceptMeta || exceptMeta.host !== "master") {
                    closeMaster = true;
                }
            }
        }

        if (closeMaster && router.masterWindow && router.masterWindow.targetActive !== "hidden") {
            router.masterWindow.switchWidget("hidden", "");
        }
    }

    function closeAll() {
        closeGroup("popover", "");
        closeGroup("modal", "");
        settingsWindowOpen = false;
        if (router.masterWindow && router.masterWindow.targetActive !== "hidden") {
            router.masterWindow.switchWidget("hidden", "");
        }
    }

    function _effectiveArg(rawId, resolvedId, arg) {
        let a = (arg !== undefined && arg !== null) ? String(arg) : "";
        if (a !== "") return a;
        let raw = rawId ? String(rawId).trim().toLowerCase() : "";
        if (resolvedId === "network" && (raw === "wifi" || raw === "bt" || raw === "bluetooth" || raw === "ethernet")) {
            return raw === "bluetooth" ? "bt" : (raw === "ethernet" ? "eth" : raw);
        }
        return "";
    }

    function open(id, arg, screen) {
        let surface = Registry.getSurface(id);
        if (!surface) return;

        let effectiveArg = _effectiveArg(id, surface.id, arg);
        let scr = screen !== undefined ? screen : null;

        if (surface.id === "hidden") {
            closeAll();
            return;
        }

        if (surface.id === "guide") {
            embeddedSettings("open", effectiveArg, scr);
            return;
        }

        if (surface.host === "ryoku") {
            _handOff(surface.id, scr);
            return;
        }

        if (surface.exclusiveGroup && surface.exclusiveGroup !== "none") {
            closeGroup(surface.exclusiveGroup, surface.id);
        }

        if (surface.host === "standalone") {
            let ctrl = _standaloneController(surface.id);
            if (!ctrl) return;
            if (surface.id === "floating") {
                if (effectiveArg !== "" && typeof ctrl.showTab === "function") ctrl.showTab(effectiveArg, scr);
                else if (typeof ctrl.open === "function") ctrl.open(scr);
                return;
            }
            if (typeof ctrl.show === "function") {
                if (scr !== null) ctrl.show(scr);
                else ctrl.show();
            }
            return;
        }

        if (surface.host === "master" && router._ensureMaster("open", surface.id, effectiveArg)) {
            router.masterWindow.openSurface(surface.id, effectiveArg, scr);
        }
    }

    function close(id) {
        if (id === undefined || id === null || String(id).trim() === "") {
            closeAll();
            return;
        }
        let surface = Registry.getSurface(id);
        if (!surface) return;
        if (surface.id === "guide") settingsWindowOpen = false;
        if (surface.id === "guide") {
            embeddedSettings("close", "");
        } else if (surface.host === "standalone") {
            _hideStandalone(surface.id);
        } else if (surface.host === "master" && router.masterWindow) {
            if (router.masterWindow.targetActive === surface.id || router.masterWindow.currentActive === surface.id) {
                router.masterWindow.switchWidget("hidden", "");
            }
        }
        let external = router.externalHosts[surface.id];
        if (external && typeof external.switchWidget === "function") external.switchWidget("hidden", "");
    }

    function toggle(id, arg, screen) {
        let surface = Registry.getSurface(id);
        if (!surface) return;

        let effectiveArg = _effectiveArg(id, surface.id, arg);
        let scr = screen !== undefined ? screen : null;

        if (surface.id === "hidden") {
            closeAll();
            return;
        }

        if (surface.id === "guide") {
            embeddedSettings("toggle", effectiveArg, scr);
            return;
        }

        if (surface.host === "ryoku") {
            _handOff(surface.id, scr);
            return;
        }

        if (surface.host === "standalone") {
            let ctrl = _standaloneController(surface.id);
            if (!ctrl) return;
            if (surface.id === "floating") {
                if (effectiveArg !== "" && typeof ctrl.showTab === "function") ctrl.showTab(effectiveArg, scr);
                else if (typeof ctrl.toggle === "function") ctrl.toggle(scr);
                return;
            }
            let wasOpen = _isStandaloneOpen(surface.id);
            if (!wasOpen && surface.exclusiveGroup && surface.exclusiveGroup !== "none") {
                closeGroup(surface.exclusiveGroup, surface.id);
            }
            if (typeof ctrl.toggle === "function") {
                if (scr !== null) ctrl.toggle(scr);
                else ctrl.toggle();
            }
            return;
        }

        if (surface.host === "master" && router._ensureMaster("toggle", surface.id, effectiveArg)) {
            let mw = router.masterWindow;
            if (mw.targetActive === surface.id) {
                if (effectiveArg !== "" && effectiveArg !== mw.activeArg) {
                    mw.activateCurrent(effectiveArg);
                } else {
                    mw.switchWidget("hidden", "");
                }
            } else {
                if (surface.exclusiveGroup && surface.exclusiveGroup !== "none") {
                    closeGroup(surface.exclusiveGroup, surface.id);
                }
                mw.openSurface(surface.id, effectiveArg, scr);
            }
        }
    }

    // Ryoku's settings window for the style replaces the embedded guide.
    function embeddedSettings(action, tab, screen) {
        let act = action || "toggle";
        let t = (tab !== undefined && tab !== null) ? String(tab) : "";
        if (act === "close") {
            Runtime.closeSettings();
        } else if (act === "open") {
            Runtime.openSettings(t);
        } else {
            Runtime.toggleSettings(t);
        }
    }

    // The panels host loads with the bar; without one, Runtime loads it and
    // replays the command once it has registered.
    function _ensureMaster(action, id, arg) {
        if (router.masterWindow) return true;
        if (!Runtime.barActive && !Runtime.panelRequested) Runtime.command(action, id, arg);
        return false;
    }

    function _handOff(id, screen) {
        let out = (screen && screen.name) ? String(screen.name) : (typeof screen === "string" ? screen : Compositor.focusedOutput);
        Ryoku.ShellState.requestSurface(id, out, undefined);
    }

    // A whole reload would bounce every Ryoku surface sharing the shell; the
    // style's settings ride the daemon's live frames instead.
    function reload() {}

    function clearNotifications() {
        NotificationManager.clearNotifications();
    }

    function toggleAirplane() {
        Connectivity.toggleAirplaneMode();
    }

    function toggleBarAutohide() {
        let bar = Config.getSetting("bar", {});
        bar.autohide = !bar.autohide;
        Config.setSetting("bar", bar);
    }

    function handleCommand(cmd, targetWidget, arg) {
        cmd = cmd || "";
        targetWidget = targetWidget || "";
        arg = arg || "";

        if (cmd === "notifications" && targetWidget === "clear") {
            clearNotifications();
            return;
        }

        let isSettingsCmd = cmd === "settings" || targetWidget === "settings";
        let isGuideCmd = cmd === "guide" || targetWidget === "guide";
        if (isSettingsCmd || isGuideCmd) {
            if (isGuideCmd) {
                console.warn("'guide' is deprecated, use 'settings' instead");
            }
            let settingsAction = cmd === "close" ? "close" : (cmd === "open" ? "open" : "toggle");
            let settingsTab = (cmd === "settings" || cmd === "guide") ? targetWidget : arg;
            if (settingsTab === "settings" || settingsTab === "guide") settingsTab = "";
            embeddedSettings(settingsAction, settingsTab);
            return;
        }

        if (cmd === "network" && targetWidget === "airplane") {
            toggleAirplane();
            return;
        }

        if (cmd === "bar" && targetWidget === "autohide") {
            toggleBarAutohide();
            return;
        }

        if (cmd === "close") {
            close(targetWidget);
            return;
        }

        if (cmd === "open") {
            open(targetWidget, arg);
            return;
        }

        if (cmd === "toggle") {
            toggle(targetWidget, arg);
            return;
        }

        let legacySurface = Registry.getSurface(cmd);
        if (legacySurface) {
            toggle(cmd, targetWidget);
        }
    }
}
