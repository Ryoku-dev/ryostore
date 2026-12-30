import QtQuick
import Quickshell
import shell.services as Ryoku
import ".."
import "."
pragma Singleton

// Ryoku adapter for minflair's SystemInfoService. Upstream read the battery
// from sysfs through shell scripts and a udev monitor and set the profile with
// powerprofilesctl. In Ryoku the battery comes from the daemon `battery` topic
// (Ryoku.Battery) and the power profile from Ryoku.PowerProfiles, which also
// applies a chosen profile. Ryoku's power policy owns the animation and
// effect changes upstream made per profile, and its sampler keeps its own
// cadence, so upstream's per-profile refresh interval is gone.
Item {
    id: systemInfoService

    readonly property string powerProfile: Ryoku.PowerProfiles.profile
    readonly property bool hasPerformanceProfile: Ryoku.PowerProfiles.profiles.indexOf("performance") !== -1
    property date currentTime: systemClock.date
    // Upstream's shared clock text. One clock; only a seconds label needs every tick.
    readonly property int performanceInterval: 2000
    readonly property double minuteStart: Math.floor(currentTime.getTime() / 60000) * 60000
    readonly property date currentMinute: new Date(minuteStart)
    readonly property date today: new Date(currentMinute.getFullYear(), currentMinute.getMonth(), currentMinute.getDate(), 12)
    readonly property string clockTime: SettingsService.clock24h ? Qt.formatDateTime(currentMinute, "HH:mm") : (currentMinute.getHours() % 12 || 12) + ":" + currentMinute.getMinutes().toString().padStart(2, "0")
    readonly property string clockPeriod: currentMinute.getHours() >= 12 ? "PM" : "AM"
    readonly property string clockDate: Qt.formatDateTime(today, "ddd, d MMM")
    readonly property string longDate: Qt.formatDate(today, "dddd, d MMMM")
    readonly property bool hasBattery: Ryoku.Battery.present
    readonly property int batteryLevel: Ryoku.Battery.pct
    readonly property string batteryPercentage: batteryLevel + "%"
    readonly property string batteryStatus: {
        if (!Ryoku.Battery.present)
            return "No battery";

        if (Ryoku.Battery.charging)
            return "Charging";

        if (Ryoku.Battery.full)
            return "Full";

        if (Ryoku.Battery.discharging)
            return "Discharging";

        return Ryoku.Battery.onAc ? "Not charging" : "Unknown";
    }
    readonly property string batteryEstimation: {
        if (!hasBattery)
            return "Continuous power supply active";

        if (batteryStatus === "Charging")
            return "Charging";
        else if (batteryStatus === "Discharging")
            return "Discharging";
        else if (batteryStatus === "Full")
            return "Fully Charged";
        else if (batteryStatus === "Not charging")
            return "Not charging";
        else
            return "Stationary";
    }
    readonly property bool isPluggedIn: Ryoku.Battery.onAc || Ryoku.Battery.charging
    property bool _powerInitialized: false
    property bool _fullNotified: false

    function applyProfile(profile) {
        Ryoku.PowerProfiles.setProfile(profile);
        if (profile === "power-saver")
            DisplayProfileService.caffeineActive = false;

    }

    // Upstream's charger and full-battery messages, now fed by Ryoku.Battery.
    function updatePowerState() {
        if (!Ryoku.Battery.ready || !hasBattery)
            return ;

        let plugged = isPluggedIn;
        let level = batteryLevel;
        let isFull = plugged && (batteryStatus === "Full" || (batteryStatus === "Not charging" && level >= 95) || level >= 100);
        if (!_powerInitialized) {
            _powerInitialized = true;
            _lastPlugged = plugged;
            if (isFull)
                _fullNotified = true;

        } else if (_lastPlugged !== plugged) {
            _lastPlugged = plugged;
            if (plugged) {
                OsdService.displayMessage("Charger Connected", batteryPercentage, "charger-filled", true);
                if (isFull)
                    _fullNotified = true;

            } else {
                _fullNotified = false;
                OsdService.displayMessage("Charger Disconnected", batteryPercentage, "charger", false);
            }
        } else if (isFull && !_fullNotified) {
            _fullNotified = true;
            OsdService.displayMessage("Battery Full", batteryPercentage, "charger-filled", true);
        } else if (!isFull && level < 95) {
            _fullNotified = false;
        }
    }

    property bool _lastPlugged: false

    onIsPluggedInChanged: updatePowerState()
    onBatteryStatusChanged: updatePowerState()
    onBatteryLevelChanged: updatePowerState()

    SystemClock {
        id: systemClock

        precision: SettingsService.clockSeconds ? SystemClock.Seconds : SystemClock.Minutes
    }

}
