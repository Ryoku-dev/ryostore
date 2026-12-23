/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell

QtObject {
    id: power

    property var hostRunAction: null
    property var hostNightLight: null

    readonly property bool nightLightActive: hostNightLight && hostNightLight.enabled !== undefined
        ? !!hostNightLight.enabled : false

    function toggleNightLight() {
        if (hostNightLight && typeof hostNightLight.toggle === "function") {
            hostNightLight.toggle();
        } else {
            Quickshell.execDetached(["ryoku-shell", "nightlight"]);
        }
    }

    function run(action) {
        var act = String(action || "");
        if (act === "poweroff") act = "shutdown";
        if (hostRunAction) {
            hostRunAction(act);
            return;
        }
        if (act === "lock") {
            Quickshell.execDetached(["sh", "-c", "command -v ryoku-shell >/dev/null && ryoku-shell lock || loginctl lock-session"]);
        } else if (act === "logout") {
            Quickshell.execDetached(["sh", "-c", "command -v ryoku-host >/dev/null && ryoku-host power logout || loginctl terminate-session \"${XDG_SESSION_ID:-}\""]);
        } else if (act === "suspend") {
            Quickshell.execDetached([
                "sh", "-c",
                "command -v ryoku-host >/dev/null && ryoku-host power suspend || "
                + "dbus-send --system --print-reply --dest=org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager.Suspend boolean:true"
            ]);
        } else if (act === "reboot") {
            Quickshell.execDetached([
                "sh", "-c",
                "command -v ryoku-host >/dev/null && ryoku-host power reboot || "
                + "dbus-send --system --print-reply --dest=org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager.Reboot boolean:true"
            ]);
        } else if (act === "poweroff" || act === "shutdown") {
            Quickshell.execDetached([
                "sh", "-c",
                "command -v ryoku-host >/dev/null && ryoku-host power poweroff || "
                + "dbus-send --system --print-reply --dest=org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager.PowerOff boolean:true"
            ]);
        }
    }
}
