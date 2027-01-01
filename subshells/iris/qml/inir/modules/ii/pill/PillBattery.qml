pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower
import inir.services

/**
 * Laptop-battery state for the pill, sourced from the shell's Battery service and
 * gated so a desktop without a battery reports `present` false (the hover
 * cluster and 蓄 surface stay hidden). Exposes percentage, charge state, a
 * signed draw/charge wattage, capacity and optional health, plus a formatted
 * time-to-empty/full string. `low` flags a discharging battery at or below 20%.
 */
Singleton {
    id: root

    readonly property var dev: UPower.displayDevice

    readonly property bool present: Battery.available && Battery.ready
    readonly property real frac: Math.max(0, Math.min(1, Battery.percentage))
    readonly property int pct: Math.round(frac * 100)
    readonly property int state: Battery.chargeState

    readonly property bool charging: state === UPowerDeviceState.Charging
    readonly property bool full: state === UPowerDeviceState.FullyCharged || pct >= 100
    readonly property bool discharging: state === UPowerDeviceState.Discharging
    readonly property bool low: !charging && pct <= 20

    readonly property real rateW: discharging ? -Battery.energyRate : charging ? Battery.energyRate : 0
    readonly property real capacityWh: dev ? dev.energyCapacity : 0

    readonly property bool healthSupported: dev ? dev.healthSupported : false
    readonly property int health: dev ? Math.round(dev.healthPercentage) : 0

    readonly property real left: charging ? Battery.timeToFull : discharging ? Battery.timeToEmpty : 0
    readonly property bool hasTime: left > 0
    readonly property string timeStr: hasTime ? fmt(left) : ""

    readonly property string stateLabel: charging ? Translation.tr("Charging")
        : (full ? Translation.tr("On AC · Full")
        : (discharging ? Translation.tr("Discharging") : Translation.tr("On AC")))

    function fmt(sec) {
        var s = Math.max(0, Math.round(sec));
        var h = Math.floor(s / 3600);
        var m = Math.floor((s % 3600) / 60);
        if (h > 0)
            return h + "h " + m + "m";
        return m + "m";
    }
}
