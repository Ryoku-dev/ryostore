import Quickshell
import QtQuick
import shell.services as Ryoku

// Ryoku adapter for upstream's BatterySource: the battery indicator's readouts
// from Ryoku's Battery service (the daemon's UPower view), so the bar agrees with
// the rest of the shell and starts no UPower client of its own. A desktop with no
// battery reports available=false and the indicator hides itself.
Scope {
    id: root

    readonly property bool available: Ryoku.Battery.present
    readonly property int percentage: Ryoku.Battery.pct
    readonly property bool isCharging: Ryoku.Battery.charging
    readonly property bool isPluggedIn: Ryoku.Battery.charging || Ryoku.Battery.onAc
    readonly property bool isLow: root.available && Ryoku.Battery.low

    // "1h 42m" / "38m": whichever of time to empty / time to full applies right
    // now; "" while Ryoku does not know yet.
    readonly property string timeRemaining: Ryoku.Battery.hasTime ? Ryoku.Battery.timeStr : ""

    readonly property string statusLabel: {
        if (!available) return ""
        if (percentage >= 100 && isPluggedIn) return "Fully charged"
        if (isCharging) return "Charging"
        if (isPluggedIn) return "Plugged in"
        return "On battery"
    }
}
