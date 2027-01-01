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
    Cmd {
        id: left
    }
    readonly property string mark: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/sparkfrost-night.pid"
    property string asked: ""
    readonly property string kind: Compositor.kind
    onKindChanged: {
        if (root.kind === "" || root.bridged || root.asked === root.kind)
            return;
        root.asked = root.kind;
        probe.run(["sh", "-c", "case \":$XDG_CURRENT_DESKTOP:\" in *:KDE:*|*:COSMIC:*) exit;; esac; [ \"$1\" = kde ] && exit; [ \"$1\" = hyprland ] && set -- hyprsunset || set -- wlsunset gammastep; for t in \"$@\"; do command -v \"$t\" >/dev/null 2>&1 && { echo \"$t\"; exit; }; done", "sh", root.kind], text => {
            const tool = String(text).trim();
            if (tool === "")
                return;
            // One left by a shell that fell still warms the screen: it ends,
            // and the light goes on as ours.
            left.run(["sh", "-c", 'p=$(cat "$1" 2>/dev/null) || exit 0; case "$p" in ""|*[!0-9]*) exit 0;; esac; [ "$(cat "/proc/$p/comm" 2>/dev/null)" = "$2" ] && kill "$p" && sleep 0.4 && echo on', "sh", root.mark, tool], was => {
                root.tool = tool;
                if (String(was).trim() === "on")
                    root.ownOn = true;
            });
        });
    }
    Component.onCompleted: root.kindChanged()

    // Off and on again before the old one has left: it leaves first.
    property bool leaving: false
    onOwnOnChanged: if (!root.ownOn && light.running)
        root.leaving = true
    Process {
        id: light
        running: !root.bridged && root.ownOn && root.ownAvailable && !root.leaving
        command: root.commands[root.tool] ? ["sh", "-c", 'echo $$ > "$1"; shift; exec "$@"', "sh", root.mark].concat(root.commands[root.tool]) : ["true"]
        // Ended by itself (another one holds the screen's colours): the
        // toggle goes back to off instead of claiming what is not so.
        onExited: {
            if (root.leaving)
                Qt.callLater(() => root.leaving = false);
            else
                root.ownOn = false;
        }
    }
}
