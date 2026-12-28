import QtQuick
import Quickshell
import Quickshell.Io
import inir
import inir.services
import inir.modules.common
import inir.host
import shell.services as Ryoku
import shell.modules.stage.Singletons as Stage

// What the complete subshell adds under Ryoku beside ShimaShell (upstream's shell.qml): Ryoku's entrance to surfaces
// Shima already owns, and the windows upstream runs as processes of their own.
Scope {
    id: root
    Connections {
        target: Ryoku.ShellState
        function onSurfaceRequested(id, mon, context) {
            // A chosen sheet already gets this press from Ryoku; a second toggle would close it again.
            if (id === "cheatsheet" && Ryoku.Shells.selected("cheatsheet") === null) GlobalStates.cheatsheetOpen = !GlobalStates.cheatsheetOpen
            else if (id === "tools") GlobalStates.overlayOpen = !GlobalStates.overlayOpen
        }
    }
    // While the family's desktop is the one, Ryoku's Edit Desktop (its keybind and command) opens the family's
    // editor. Ryoku has no contract for this, so it is read off its Stage session.
    Connections {
        target: Stage.StageSession
        function onModeChanged(): void {
            if (!(Config.options?.ownDesktop ?? true) || Stage.StageSession.mode !== "widgets"
                    || Stage.StageSession.section !== "widgets") return
            Qt.callLater(() => {
                Stage.StageSession.leave()
                GlobalStates.setWidgetEditMode(true)
            })
        }
    }
    // An edit mode left open must not stand over the lock or an overview, or outlive the family's desktop.
    readonly property bool desktopAway: Ryoku.Presence.locked || GlobalStates.overviewOpen || NiriService.inOverview
        || (Ryoku.ShellState.forActive()?.overviewOpen ?? false) || !(Config.options?.ownDesktop ?? true)
    onDesktopAwayChanged: if (desktopAway) GlobalStates.setWidgetEditMode(false)
    Connections {
        target: Host
        function onCloseSettings(): void { GlobalStates.settingsWindowOpen = false }
        function onCloseWelcome(): void { GlobalStates.welcomeOpen = false }
    }
    FamilyPartLoader {
        family: Plugins.settingsFamily
        part: "settingsApp"
        when: GlobalStates.settingsWindowOpen && Config.ready && Translation.ready
    }
    // Ryoku's service puts the curve left on back when it starts; under a complete subshell nothing else starts it.
    readonly property bool equalizerOn: Ryoku.Equalizer.on
    // Upstream's equalizer belongs to Material, whose own list loads it. Ryoku's is the desktop's: every family opens it.
    LazyLoader {
        active: Plugins.ready && Plugins.active !== "ii" && (GlobalStates.equalizerOpen || equalizerClosing.running)
        source: Plugins.baseUrl("modules/ii/equalizer/EqualizerPanel.qml")
    }
    Timer { id: equalizerClosing; interval: 260 }
    Connections {
        target: GlobalStates
        function onEqualizerOpenChanged(): void { if (!GlobalStates.equalizerOpen) equalizerClosing.restart() }
    }
    LazyLoader {
        active: Config.ready && Plugins.ready && Plugins.active !== "ii"
        component: IpcHandler {
            target: "equalizer"
            function toggle(): void { GlobalStates.toggleEqualizer("") }
            function open(): void { GlobalStates.openEqualizer("") }
            function close(): void { GlobalStates.closeEqualizer() }
        }
    }
    LazyLoader {
        active: GlobalStates.welcomeOpen && Config.ready && Plugins.ready
        source: Qt.resolvedUrl("ShimaWelcome.qml")
    }
    IpcHandler {
        target: "welcome"
        function open(): void { GlobalStates.welcomeOpen = true }
        function close(): void { GlobalStates.welcomeOpen = false }
        function toggle(): void { GlobalStates.welcomeOpen = !GlobalStates.welcomeOpen }
    }
    // Ryoku Settings' "Settings" action calls `iris settings` (item.toml). The iRiS bar answers it; under another
    // family no bar of iRiS is up. The bar part's stand-in bar leaves a tick after this file loads, so wait for boot.
    LazyLoader {
        active: GlobalStates.deferredPanelsReady && Config.ready && Plugins.ready && Plugins.active !== "iris"
        component: IpcHandler {
            target: "iris"
            function settings(section: string): string {
                GlobalStates.openSettings()
                return section
            }
        }
    }
}
