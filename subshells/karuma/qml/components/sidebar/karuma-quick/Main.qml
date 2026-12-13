pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.Pipewire
import shell.services as Shell
import "../../.."

/*
 * Karuma's quick settings sheet as the desktop's quick settings (Super+Escape):
 * the same QuickSettings sheet on the same paper frame the bar opens under its
 * 設 button, with the controls the hub left switched on.
 *
 * Every value comes from Ryoku's services (audio, backlight, network, Bluetooth
 * and stay-awake) and every change goes back through them; this part probes
 * nothing itself.
 */
Item {
    id: root

    property var screen: null
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0

    signal closeRequested()

    // beside the strip's side of the screen, where the 設 button opens it
    readonly property string placement: hp.edge === "left" ? "top-left" : "top-right"

    readonly property real k: root.us
    // room for the frame's soft lift
    readonly property real halo: Math.round(12 * root.k)
    readonly property real frameWidth: Math.min(Math.round(348 * root.k),
        Math.max(Math.round(260 * root.k), (root.availableWidth > 0 ? root.availableWidth : 380 * root.k) - 2 * root.halo))

    implicitWidth: root.frameWidth + 2 * root.halo
    implicitHeight: frame.height + 2 * root.halo

    readonly property var sink: Shell.Audio.sink
    readonly property var source: Shell.Audio.source
    PwObjectTracker { objects: [root.sink, root.source].filter(Boolean) }

    readonly property var volumeInfo: root.sink && root.sink.audio
        ? { percent: Math.round(Math.max(0, root.sink.audio.volume) * 100),
            level: Math.max(0, Math.min(1, root.sink.audio.volume)),
            muted: !!root.sink.audio.muted }
        : null
    readonly property var brightnessInfo: Shell.Devices.backlightAvailable
        ? { percent: Shell.Devices.backlightPct } : null
    readonly property var wifiInfo: Shell.Network.wifiPresent
        ? { on: Shell.Network.wifiRadio, name: Shell.Network.activeSsid } : null
    readonly property var bluetoothInfo: Shell.BluetoothPower.available
        ? { on: Shell.BluetoothPower.enabled, name: "" } : null
    readonly property var micInfo: root.source && root.source.audio
        ? { muted: !!root.source.audio.muted } : null

    KarumaPalette { id: hp }

    PopupFrame {
        id: frame
        x: root.halo
        y: root.halo
        width: root.frameWidth
        height: quick.implicitHeight + 2 * frame.inner
        pal: hp
        k: root.k
        padding: 16

        QuickSettings {
            id: quick
            pal: hp
            k: root.k
            hiddenKey: hp.quickHiddenKey
            volume: root.volumeInfo
            brightness: root.brightnessInfo
            wifi: root.wifiInfo
            bluetooth: root.bluetoothInfo
            mic: root.micInfo
            keepAwake: Shell.Toggles.keepAwake
            onVolumeSet: (level) => {
                if (root.sink && root.sink.audio)
                    root.sink.audio.volume = Math.max(0, Math.min(1, Number(level)));
            }
            onVolumeMute: {
                if (root.sink && root.sink.audio)
                    root.sink.audio.muted = !root.sink.audio.muted;
            }
            onBrightnessSet: (percent) => Shell.Devices.setBacklight(percent)
            onWifiToggle: Shell.Toggles.toggleWifi()
            onBluetoothToggle: Shell.BluetoothPower.toggle()
            onMicToggle: Shell.Toggles.toggleMic()
            onAwakeToggle: Shell.Toggles.toggleCaffeine()
        }
    }
}
