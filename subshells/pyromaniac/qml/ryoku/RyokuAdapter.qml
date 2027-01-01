/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import stage as Stage
import "../theme"
import "../services"

// Dual-mode seam: attaches Ryoku v2 singletons into Pyromaniac's neutral
// services so the core modules never import Ryoku directly.
QtObject {
    id: adapter

    function _syncMotion() {
        Settings.hostReducedMotion = !!Ryoku.Perf.reduceMotion;
        Pyro.reducedMotion = Settings.motionReduced;
    }

    function _syncPalette() {
        if (!Ryoku.Theme) return;
        Settings.hostPalette = {
            surface: Ryoku.Theme.surface,
            surfaceContainerLowest: Ryoku.Theme.surfaceContainerLowest,
            surfaceContainerLow: Ryoku.Theme.surfaceContainerLow,
            surfaceContainer: Ryoku.Theme.surfaceContainer,
            surfaceContainerHigh: Ryoku.Theme.surfaceContainerHigh,
            surfaceContainerHighest: Ryoku.Theme.surfaceContainerHighest,
            outlineVariant: Ryoku.Theme.outlineVariant,
            outline: Ryoku.Theme.outline,
            onSurfaceVariant: Ryoku.Theme.onSurfaceVariant,
            onSurface: Ryoku.Theme.onSurface,
            primary: Ryoku.Theme.primary,
            primaryContainer: Ryoku.Theme.primaryContainer,
            secondary: Ryoku.Theme.secondary,
            tertiary: Ryoku.Theme.tertiary
        };
    }

    Component.onCompleted: {
        Runtime.isRyoku = true;
        WmBridge.hostWm = Wm;
        Runtime.hostAudio = Ryoku.Audio;
        Runtime.hostBattery = Ryoku.Battery;
        Runtime.hostNetwork = Ryoku.Network;
        Runtime.hostBluetooth = Ryoku.BluetoothPower;
        Runtime.hostNightlight = Ryoku.Nightlight;
        Runtime.hostPowerProfiles = Ryoku.PowerProfiles;
        Runtime.hostNotifs = Ryoku.Notifs;
        Runtime.hostToggles = Ryoku.Toggles;
        Runtime.hostSessionActions = Ryoku.SessionActions;
        Runtime.hostSession = Ryoku.Session;
        Runtime.stageGlobalStates = Stage.GlobalStates;

        Apps.hostLaunch = function(entry) {
            Ryoku.AppLaunch.run(entry);
        };
        Apps.hostIconPath = function(name, fallback) {
            return Ryoku.Icons.path(name, fallback);
        };
        Apps.hostAppIcon = function(appId) {
            return Ryoku.Icons.appIcon(appId);
        };

        Runtime.hostToggleLauncher = function(scr) {
            Ryoku.ShellState.requestSurface("launcher", scr ? String(scr.name || "") : "");
        };
        Runtime.hostToggleOverview = function(_scr) {
            Quickshell.execDetached(["ryoku-shell", "overview"]);
        };
        Runtime.hostToggleSettings = function(_scr) {
            Quickshell.execDetached(["ryoku-shell", "subshell-settings"]);
        };

        adapter._syncMotion();
        adapter._syncPalette();
    }

    readonly property Connections _themeConn: Connections {
        target: Ryoku.Theme
        ignoreUnknownSignals: true
        function onPrimaryChanged() { adapter._syncPalette(); }
        function onSecondaryChanged() { adapter._syncPalette(); }
        function onTertiaryChanged() { adapter._syncPalette(); }
        function onSurfaceChanged() { adapter._syncPalette(); }
        function onOnSurfaceChanged() { adapter._syncPalette(); }
        function onDarkChanged() { adapter._syncPalette(); }
    }

    readonly property Connections _perfConn: Connections {
        target: Ryoku.Perf
        ignoreUnknownSignals: true
        function onReduceMotionChanged() { adapter._syncMotion(); }
    }

    readonly property Connections _settingsConn: Connections {
        target: Settings
        function onMotionReducedChanged() { adapter._syncMotion(); }
    }
}
