import QtQuick
import Quickshell
import shell.services as Ryoku
import "."
pragma Singleton

// Ryoku adapter for minflair's DisplayProfileService. Upstream ran hyprsunset,
// a systemd-inhibit sleeper and a python game-mode script, and rewrote the
// compositor config for game mode. In Ryoku each switch mirrors the service
// that owns it and writes go back to that service:
// - night light -> Ryoku.Nightlight (daemon `nightlight` topic);
// - caffeine    -> Ryoku.Flags.keepAwake (Ryoku's shared idle inhibit);
// - game mode   -> Ryoku.Flags.gameMode (Ryoku's game mode: power policy,
//   effects and Do Not Disturb follow it).
// Ryoku has no gamemoded watcher, so autoActivatedByDaemon only ever changes
// when a control writes it and gameModeDaemonDetected stays false.
Item {
    id: displayProfileService

    property bool nightLightActive: Ryoku.Nightlight.on
    property int nightLightTemperature: Ryoku.Nightlight.temperature
    property bool caffeineActive: Ryoku.Flags.keepAwake
    property bool gameModeActive: Ryoku.Flags.gameMode
    readonly property bool gameModeDaemonDetected: false
    // Upstream's niri profile; CompositorService never reports niri to reach it.
    readonly property string niriProfileError: ""
    function applyNiriProfile() {}
    property bool autoActivatedByDaemon: false
    readonly property string gameModeSubtitle: {
        if (!gameModeActive)
            return "Off";

        return "Max Perf & Scanout";
    }

    // A control writes the plain property; the write goes to the owning
    // service, and the service's next change re-syncs the property.
    onNightLightActiveChanged: {
        if (nightLightActive !== Ryoku.Nightlight.on)
            Ryoku.Nightlight.setEnabled(nightLightActive, nightLightTemperature);

    }
    onNightLightTemperatureChanged: {
        if (nightLightTemperature !== Ryoku.Nightlight.temperature)
            Ryoku.Nightlight.setTemperature(nightLightTemperature);

    }
    onCaffeineActiveChanged: {
        if (caffeineActive !== Ryoku.Flags.keepAwake)
            Ryoku.Flags.keepAwake = caffeineActive;

    }
    onGameModeActiveChanged: {
        if (gameModeActive !== Ryoku.Flags.gameMode)
            Ryoku.Flags.gameMode = gameModeActive;

    }

    Connections {
        function onOnChanged() {
            displayProfileService.nightLightActive = Ryoku.Nightlight.on;
        }

        function onTemperatureChanged() {
            displayProfileService.nightLightTemperature = Ryoku.Nightlight.temperature;
        }

        target: Ryoku.Nightlight
    }

    Connections {
        function onKeepAwakeChanged() {
            displayProfileService.caffeineActive = Ryoku.Flags.keepAwake;
        }

        function onGameModeChanged() {
            displayProfileService.gameModeActive = Ryoku.Flags.gameMode;
            if (!Ryoku.Flags.gameMode)
                displayProfileService.autoActivatedByDaemon = false;

        }

        target: Ryoku.Flags
    }

}
