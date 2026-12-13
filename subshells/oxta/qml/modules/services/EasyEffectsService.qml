pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import shell.services as Ryoku

// Ryoku adapter for Ambxst's EasyEffectsService. Upstream drove the EasyEffects
// app with `easyeffects -b/-l` and listed its preset files from QML. Ryoku's audio
// effects are Ryoku Equalizer (`ryoku-eq`, a WirePlumber filter in front of the
// default sink), so the Effects panel reads and drives it: the switch is the
// equalizer on or off (bypassed = off), the output presets are its presets, and
// "open" shows Ryoku's Sounds page where its bands are edited. Ryoku's equalizer
// has no microphone chain, so there are no input presets. Nothing runs until the
// panel opens (initialize).
Singleton {
    id: root

    readonly property bool available: true
    readonly property bool bypassed: !Ryoku.Equalizer.on

    readonly property var outputPresets: Ryoku.Equalizer.presets
    readonly property var inputPresets: []

    readonly property string activeOutputPreset: Ryoku.Equalizer.on ? Ryoku.Equalizer.preset : ""
    readonly property string activeInputPreset: ""

    function toggleBypass() {
        Ryoku.Equalizer.setOn(root.bypassed);
    }

    function setBypass(enable: bool) {
        Ryoku.Equalizer.setOn(!enable);
    }

    function loadOutputPreset(name: string) {
        if (!Ryoku.Equalizer.on)
            Ryoku.Equalizer.setOn(true);
        Ryoku.Equalizer.applyPreset(name);
    }

    function loadInputPreset(name: string) {
    }

    function loadPreset(name: string) {
        root.loadOutputPreset(name);
    }

    function refresh() {
        Ryoku.Equalizer.refresh();
    }

    function openApp() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "sounds"]);
    }

    function initialize() {
        Ryoku.Equalizer.refresh();
    }
}
