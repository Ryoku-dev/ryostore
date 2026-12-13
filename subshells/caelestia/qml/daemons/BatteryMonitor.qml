import QtQuick
import Quickshell
import Quickshell.Services.UPower
import "../config"
import "../port/core"
import "../port/i18n"

// Upstream's battery daemon: the charger toasts and the configured warning
// levels (general.battery.warnLevels), from the same UPower display device the
// bar's battery icon reads. Upstream also hibernates at
// general.battery.criticalLevel; Ryoku's session API has no hibernate verb, so
// that step waits for one (Ryoku's own battery alerts still warn at its
// critical level).
Scope {
    id: root

    readonly property list<var> warnLevels: [...GlobalConfig.general.battery.warnLevels.values].sort((a, b) => a.level - b.level)
    property real lastPercentage: 100

    function handleBatteryWarnings(): void {
        const p = UPower.displayDevice.percentage * 100;

        if (!UPower.onBattery) {
            root.lastPercentage = p;
            return;
        }

        if (root.lastPercentage >= 0) {
            for (const level of root.warnLevels) {
                if (p <= level.level && root.lastPercentage > level.level) {
                    Toaster.toast(Tr.trMarked(level.title ?? Tr.tr("Battery warning")), Tr.trMarked(level.message ?? Tr.tr("Battery level is low")), level.icon ?? "battery_android_alert", level.critical ? Toast.Error : Toast.Warning);
                    break;
                }
            }
        }

        root.lastPercentage = p;
    }

    Connections {
        function onOnBatteryChanged(): void {
            if (!UPower.displayDevice.ready || !UPower.displayDevice.isLaptopBattery)
                return;

            if (UPower.onBattery) {
                if (GlobalConfig.utilities.toasts.chargingChanged)
                    Toaster.toast(Tr.tr("Charger unplugged"), Tr.tr("Battery is discharging"), "power_off");
                root.handleBatteryWarnings();
            } else {
                if (GlobalConfig.utilities.toasts.chargingChanged)
                    Toaster.toast(Tr.tr("Charger plugged in"), Tr.tr("Battery is charging"), "power");
                root.lastPercentage = 100;
            }
        }

        target: UPower
    }

    Connections {
        function onReadyChanged(): void {
            if (UPower.displayDevice.ready && UPower.displayDevice.isLaptopBattery)
                root.handleBatteryWarnings();
        }

        function onPercentageChanged(): void {
            if (UPower.displayDevice.ready && UPower.displayDevice.isLaptopBattery)
                root.handleBatteryWarnings();
        }

        target: UPower.displayDevice
    }
}
