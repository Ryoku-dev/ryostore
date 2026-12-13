pragma Singleton

// Ryoku adapter, kept under the upstream name: night light is the daemon
// `nightlight` topic (Ryoku.Nightlight), which also owns the schedule. Ryoku
// has no software gamma, so gamma stays at 100 and setGamma only reports the
// attempt (the OSD shows it).

import QtQuick
import "../modules/common"
import Quickshell
import shell.services as Ryoku

Singleton {
    id: root
    signal gammaChangeAttempt()

    readonly property real gammaLowerLimit: 25
    readonly property bool isNiri: WM.compositor === "niri"

    property string from: Config.options?.light?.night?.from ?? "19:00"
    property string to: Config.options?.light?.night?.to ?? "06:30"
    property bool automatic: Ryoku.Nightlight.schedule !== "off"
    property int colorTemperature: Config.options?.light?.night?.colorTemperature ?? 5000
    readonly property int gamma: 100
    readonly property bool temperatureActive: Ryoku.Nightlight.on

    function load() {}

    // The topic is live; nothing to fetch.
    function fetchState() {}

    function enableTemperature() {
        Ryoku.Nightlight.setEnabled(true, root.colorTemperature);
    }

    function disableTemperature() {
        Ryoku.Nightlight.setEnabled(false);
    }

    function setGamma(gamma) {
        root.gammaChangeAttempt();
    }

    function toggleTemperature(active = undefined) {
        const next = active !== undefined ? active : !root.temperatureActive;
        if (next)
            root.enableTemperature();
        else
            root.disableTemperature();
    }

    // The settings slider's warmth applies live while the light is on.
    onColorTemperatureChanged: {
        if (Config.ready)
            Ryoku.Nightlight.setTemperature(root.colorTemperature);
    }
}
