// Shima is based on iNiR by snowarch and iNiR contributors, GPL-3.0-only.
// Ryoku adapter: the desktop has a 10-band equalizer of its own (ryoku-eq), so what upstream sends to the EasyEffects
// program drives that one.
pragma Singleton
import QtQuick
import Quickshell
import inir
import shell.services as Ryoku

Singleton {
    id: root

    readonly property bool available: true
    readonly property bool nativeInstalled: true
    readonly property bool active: Ryoku.Equalizer.on
    readonly property bool equalizerLoading: false
    readonly property bool equalizerServerAvailable: true
    readonly property bool equalizerPluginAvailable: true
    readonly property bool equalizerSupported: true
    readonly property bool equalizerReady: root.equalizerBandCount === 10
    readonly property int equalizerBandCount: root.equalizerBands.length
    readonly property int equalizerInstanceId: 0
    readonly property bool equalizerSplitChannels: false
    readonly property bool equalizerBypassed: !root.active
    readonly property string equalizerError: ""
    readonly property string equalizerPreset: Ryoku.Equalizer.preset
    readonly property var equalizerBands: [31, 63, 125, 250, 500, 1000, 2000, 4000, 8000, 16000].map((frequency, index) =>
        ({ index, frequency, gain: Ryoku.Equalizer.gainAt(index) }))

    function toggle(): void { Ryoku.Equalizer.setOn(!root.active) }
    function enable(): void { Ryoku.Equalizer.setOn(true) }
    function disable(): void { Ryoku.Equalizer.setOn(false) }
    function openWindow(): void { GlobalStates.openEqualizer("") }
    function setEqualizerBand(index: int, gain: real): void { Ryoku.Equalizer.setBand(index, gain) }
    function applyEqualizerPreset(name: string): void { Ryoku.Equalizer.applyPreset(name) }
    function configureTenBandEqualizer(): void { root.enable() }
    function refreshEqualizer(): void { Ryoku.Equalizer.refresh() }
    // Upstream looks for the program and its state here; Ryoku's equalizer is always there and says so itself.
    function ensureEqualizer(): void {}
    function fetchAvailability(): void {}
    function fetchActiveState(): void {}
}
