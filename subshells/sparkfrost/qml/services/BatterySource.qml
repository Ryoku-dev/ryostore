import QtQuick
import Quickshell.Services.UPower

// UPower, behind one file that Battery.qml loads by name: without the module
// (or the daemon) the shell only has no battery to show.
QtObject {
    id: root

    readonly property var device: UPower.displayDevice
    readonly property bool present: root.device?.ready === true && root.device.isLaptopBattery === true
    readonly property real share: {
        const p = Number(root.device?.percentage) || 0;
        return Math.max(0, Math.min(1, p > 1 ? p / 100 : p));
    }
    readonly property int state: root.device?.state ?? 0
    readonly property bool charging: root.state === UPowerDeviceState.Charging || root.state === UPowerDeviceState.PendingCharge
    readonly property bool full: root.state === UPowerDeviceState.FullyCharged
    readonly property real toEmpty: Number(root.device?.timeToEmpty) || 0
    readonly property real toFull: Number(root.device?.timeToFull) || 0
    readonly property real watts: Math.abs(Number(root.device?.changeRate) || 0)
    // The display device is a sum and has no health; the battery itself does.
    readonly property real health: {
        for (const d of UPower.devices?.values ?? [])
            if (d?.isLaptopBattery && d.healthSupported)
                return Number(d.healthPercentage) || 0;
        return 0;
    }

    // power-profiles-daemon (or tuned's stand-in for it)
    readonly property bool faster: PowerProfiles.hasPerformanceProfile === true
    readonly property string profile: PowerProfiles.profile === PowerProfile.PowerSaver ? "saver" : PowerProfiles.profile === PowerProfile.Performance ? "performance" : "balanced"
    function setProfile(name) {
        PowerProfiles.profile = name === "saver" ? PowerProfile.PowerSaver : name === "performance" ? PowerProfile.Performance : PowerProfile.Balanced;
    }
}
