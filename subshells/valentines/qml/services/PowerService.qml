/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Singleton {
    id: power

    property var hostRunAction: null

    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery !== null && !!battery.isLaptopBattery
    readonly property int percentage: hasBattery ? Math.round(battery.percentage * 100) : 100
    readonly property bool charging: hasBattery && (battery.state === UPowerDeviceState.Charging || battery.state === UPowerDeviceState.FullyCharged)

    readonly property string batteryIcon: {
        if (!hasBattery) return "bolt";
        if (charging) return "battery_charging_full";
        if (percentage >= 90) return "battery_full";
        if (percentage >= 65) return "battery_5_bar";
        if (percentage >= 40) return "battery_3_bar";
        if (percentage >= 20) return "battery_2_bar";
        return "battery_1_bar";
    }

    property string profile: "balanced"
    // Ryoku's night light, set by RyokuAdapter; without it this drives wlsunset.
    property var hostNightLight: null
    property bool localNightLight: false
    readonly property bool nightLight: hostNightLight ? hostNightLight.on === true : localNightLight

    function cycleProfile() {
        var next = profile === "balanced" ? "performance" : (profile === "performance" ? "power-saver" : "balanced");
        profile = next;
        Quickshell.execDetached(["sh", "-c", "powerprofilesctl set " + next + " 2>/dev/null || true"]);
    }

    function toggleNightLight() {
        if (hostNightLight) {
            hostNightLight.toggle();
            return;
        }
        localNightLight = !localNightLight;
        if (localNightLight) {
            Quickshell.execDetached(["sh", "-c", "pgrep -x wlsunset >/dev/null || wlsunset -t 4200 -T 6500 &"]);
        } else {
            Quickshell.execDetached(["sh", "-c", "pkill -x wlsunset 2>/dev/null || true"]);
        }
    }

    function runSessionAction(action) {
        if (typeof hostRunAction === "function") {
            hostRunAction(action);
            return;
        }
        if (action === "lock") {
            Runtime.lockActive = true;
        } else if (action === "suspend") {
            Quickshell.execDetached(["sh", "-c", "ryoku-host power suspend 2>/dev/null || dbus-send --system --dest=org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager.Suspend boolean:true"]);
        } else if (action === "reboot") {
            Quickshell.execDetached(["sh", "-c", "ryoku-host power reboot 2>/dev/null || dbus-send --system --dest=org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager.Reboot boolean:true"]);
        } else if (action === "shutdown") {
            Quickshell.execDetached(["sh", "-c", "ryoku-host power poweroff 2>/dev/null || dbus-send --system --dest=org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager.PowerOff boolean:true"]);
        } else if (action === "logout") {
            if (WmBridge.standaloneHelperPath.length > 0) {
                Quickshell.execDetached([WmBridge.standaloneHelperPath, "logout"]);
            } else {
                Quickshell.execDetached(["loginctl", "terminate-user", Quickshell.env("USER") || ""]);
            }
        }
    }

    readonly property Process _profileProbe: Process {
        running: true
        command: ["sh", "-c", "powerprofilesctl get 2>/dev/null || echo balanced"]
        stdout: SplitParser {
            onRead: (line) => {
                var p = String(line || "").trim();
                if (p === "power-saver" || p === "balanced" || p === "performance") power.profile = p;
            }
        }
    }
}
