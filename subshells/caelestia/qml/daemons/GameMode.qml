import QtQuick
import Quickshell
import Quickshell.Io
import "../config"
import "../port/core"
import "../port/i18n"
import "../port/state"

// Upstream's game mode daemon wrote Hyprland options (animations, blur, gaps,
// shadows, rounding, tearing) with hyprctl and reloaded the config to undo
// them. RuntimeState.gameMode is Ryoku's Flags.gameMode, whose game mode makes
// those changes through the wm seam on every compositor; this keeps the
// daemon's toasts and its `gameMode` IPC.
Scope {
    id: root

    property bool ready

    Component.onCompleted: ready = true

    Connections {
        function onGameModeChanged(): void {
            if (!root.ready || !GlobalConfig.utilities.toasts.gameModeChanged)
                return;
            if (RuntimeState.gameMode)
                Toaster.toast(Tr.tr("Game mode enabled"), Tr.tr("Disabled animations, blur, gaps and shadows"), "gamepad");
            else
                Toaster.toast(Tr.tr("Game mode disabled"), Tr.tr("Window effects restored"), "gamepad");
        }

        target: RuntimeState
    }

    IpcHandler {
        function isEnabled(): bool {
            return RuntimeState.gameMode;
        }

        function toggle(): void {
            RuntimeState.gameMode = !RuntimeState.gameMode;
        }

        function enable(): void {
            RuntimeState.gameMode = true;
        }

        function disable(): void {
            RuntimeState.gameMode = false;
        }

        target: "gameMode"
    }
}
