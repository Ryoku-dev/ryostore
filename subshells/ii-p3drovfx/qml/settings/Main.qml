pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../modules/common"
import "../ryoku"
import ".."

// ii's own Settings app as the item's `[shell] settingsWindow` (Super+.,
// `ryoku-shell subshell-settings`). Ryoku loads this controller on the first
// open and unloads it a moment after it hides. It holds what upstream's
// shell.qml held for Settings and the Welcome: one Loader each, bound to
// GlobalStates.settingsOpen / welcomeOpen, so ii's own Settings buttons, its
// deep links (GlobalStates.openSettingsPage) and Super+. all drive one window.
// While this controller is not loaded, PanelHost sends ii's buttons through
// Ryoku's route, which loads it.
Scope {
    id: root

    readonly property bool shown: GlobalStates.settingsOpen
        || GlobalStates.settingsSuspendedForScreenshot
        || GlobalStates.welcomeOpen
    // the monitor Super+. was pressed on; the window opens there
    property string monitor: ""

    function screenFor(mon) {
        const screens = Quickshell.screens;
        return screens.find(s => s.name === mon) ?? null;
    }

    function show(mon) {
        root.monitor = String(mon ?? "");
        PanelHost.boot();
        if (PanelHost.welcomeRequested) {
            PanelHost.welcomeRequested = false;
            GlobalStates.openWelcome();
            return;
        }
        GlobalStates.openSettings();
    }

    function hide() {
        GlobalStates.settingsSuspendedForScreenshot = false;
        GlobalStates.settingsOpen = false;
        if (GlobalStates.welcomeOpen)
            GlobalStates.closeWelcome();
    }

    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }

    Component.onCompleted: PanelHost.settingsController = root
    Component.onDestruction: {
        if (PanelHost.settingsController === root)
            PanelHost.settingsController = null;
    }

    // Upstream's settingsLoader (shell.qml): built when Settings opens, freed
    // `appearance.settingsUnloadDelay` seconds after it closes (0 at once).
    // Ryoku unloads this controller a few seconds after the window hides, so a
    // longer or negative delay ends there.
    Loader {
        id: settingsLoader
        readonly property int unloadDelay: Config.options?.appearance?.settingsUnloadDelay ?? 0
        readonly property bool keepAliveWanted: unloadDelay !== 0
        property bool keptAlive: false

        active: GlobalStates.settingsOpen || GlobalStates.settingsSuspendedForScreenshot || keptAlive
        asynchronous: false
        // The window upstream's apps/settingsApp/settings.qml builds around the page.
        sourceComponent: FloatingWindow {
            id: window
            property Item settingsController: null
            readonly property real screenWidth: window.screen?.width ?? 1920
            readonly property real screenHeight: window.screen?.height ?? 1080

            title: "illogical-impulse Settings"
            implicitWidth: Math.min(1100, Math.round(screenWidth * 0.92))
            implicitHeight: Math.min(750, Math.round(screenHeight * 0.88))
            minimumSize: Qt.size(Math.min(750, Math.round(screenWidth * 0.9)), Math.min(500, Math.round(screenHeight * 0.75)))
            color: "transparent"
            visible: false
            Component.onCompleted: visible = GlobalStates.settingsOpen

            SettingsWindow {
                hostWindow: window
                parent: window.contentItem
                anchors.fill: parent
                Component.onCompleted: window.settingsController = this
            }
        }
        onLoaded: {
            const screen = root.screenFor(root.monitor);
            if (screen)
                item.screen = screen;
        }
        onActiveChanged: {
            if (!active)
                settingsGarbageCollect.restart();
        }
        onUnloadDelayChanged: {
            settingsUnloadTimer.stop();
            if (!keepAliveWanted)
                keptAlive = false;
            else if (GlobalStates.settingsOpen)
                keptAlive = true;
            else if (keptAlive && unloadDelay > 0)
                settingsUnloadTimer.restart();
        }
    }

    Timer {
        id: settingsUnloadTimer
        interval: Math.max(1, settingsLoader.unloadDelay) * 1000
        onTriggered: {
            if (!GlobalStates.settingsOpen)
                settingsLoader.keptAlive = false;
        }
    }

    Connections {
        target: GlobalStates
        function onSettingsOpenChanged() {
            if (GlobalStates.settingsOpen) {
                settingsUnloadTimer.stop();
                settingsLoader.keptAlive = settingsLoader.keepAliveWanted;
            } else if (settingsLoader.keptAlive && settingsLoader.unloadDelay > 0) {
                settingsUnloadTimer.restart();
            }
        }
    }

    // Loader deletion is deferred: collect once the window's tree and its
    // search data are gone, as upstream's shell.qml does.
    Timer {
        id: settingsGarbageCollect
        interval: 0
        onTriggered: {
            if (!settingsLoader.active)
                gc();
        }
    }

    // The Welcome runs in-process, as upstream's does: it shares Config and
    // GlobalStates with Settings and is destroyed on close.
    Loader {
        id: welcomeLoader
        active: Config.ready && GlobalStates.welcomeOpen
        asynchronous: true
        source: "../modules/welcome/WelcomeWindow.qml"
    }

    // A number on each physical panel while the Welcome's displays step asks
    // which screen is which.
    LazyLoader {
        readonly property bool wanted: Config.ready && GlobalStates.displayIdentifyActive
        source: wanted ? "../modules/welcome/WelcomeDisplayIdentifier.qml" : ""
        active: wanted && source !== ""
    }

    // The Welcome's stand-in while it is stepped aside for Edit Mode.
    LazyLoader {
        readonly property bool wanted: Config.ready && GlobalStates.welcomeOpen && GlobalStates.welcomeCollapsed
        source: wanted ? "../modules/welcome/WelcomeCollapsedPill.qml" : ""
        active: wanted && source !== ""
    }
}
