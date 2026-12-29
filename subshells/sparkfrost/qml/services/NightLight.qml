pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// Warm screen. Inside Ryoku it is the shell's own night light, whose daemon
// owns the backend; on its own, a program that warms the screen while it is on.
Singleton {
    id: root

    readonly property bool bridged: Host.inRyoku
    readonly property bool active: root.bridged ? Host.ryoku.nightOn : root.ownOn
    readonly property bool available: root.bridged || root.ownAvailable

    function toggle() {
        if (root.bridged)
            Host.ryoku.toggleNight();
        else
            root.ownOn = !root.ownOn;
    }

    property bool ownOn: false
    property int temperature: 4500
    // The program that can do it here: Hyprland has its own; on compositors
    // with wlr-gamma-control (niri, Sway, labwc, Wayfire, river) wlsunset or
    // gammastep. KDE and COSMIC let no program do it.
    property string tool: ""
    readonly property bool ownAvailable: root.tool !== ""

    readonly property var commands: ({
            hyprsunset: ["hyprsunset", "-t", String(root.temperature)],
            wlsunset: ["wlsunset", "-t", String(root.temperature), "-T", String(root.temperature + 1), "-S", "06:00", "-s", "18:00"],
            gammastep: ["gammastep", "-m", "wayland", "-P", "-O", String(root.temperature)]
        })

    Cmd {
        id: probe
    }
    readonly property string kind: Compositor.kind
    onKindChanged: {
        if (root.kind === "" || root.bridged)
            return;
        probe.run(["sh", "-c", "case \":$XDG_CURRENT_DESKTOP:\" in *:KDE:*|*:COSMIC:*) exit;; esac; [ \"$1\" = kde ] && exit; [ \"$1\" = hyprland ] && set -- hyprsunset || set -- wlsunset gammastep; for t in \"$@\"; do command -v \"$t\" >/dev/null 2>&1 && { echo \"$t\"; exit; }; done", "sh", root.kind], text => root.tool = String(text).trim());
    }
    Component.onCompleted: root.kindChanged()

    Process {
        running: !root.bridged && root.ownOn && root.ownAvailable
        command: root.commands[root.tool] ?? ["true"]
        // Ended by itself (another one holds the screen's colours): the
        // toggle goes back to off instead of claiming what is not so.
        onExited: root.ownOn = false
    }
}
