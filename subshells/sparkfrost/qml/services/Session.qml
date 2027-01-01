pragma Singleton

import QtQuick
import Quickshell
import "../common"

// Lock, sleep, log out, restart, shut down: the one place that knows how, on
// any compositor and with systemd or elogind. Inside Ryoku, Ryoku does it.
Singleton {
    id: root

    // A locker of the compositor's own family first. KDE and COSMIC lock when
    // logind asks; elsewhere logind's request reaches nobody unless an idle
    // daemon listens, so a lock screen that is installed is started itself.
    readonly property string lockScript: `
        if [ -n "$2" ]; then
            # One at a time, where that can be told; without it, locked still.
            f=\${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/sparkfrost-lock
            if command -v flock >/dev/null 2>&1 && ( : >"$f" ) 2>/dev/null; then
                exec 9>"$f"
                flock -n 9 || exit 0
            fi
            for q in quickshell qs; do command -v "$q" >/dev/null 2>&1 && "$q" -p "$2" 9>&- && exit 0; done
        fi
        pgrep -u "$(id -u)" -x "hyprlock|swaylock|gtklock|waylock" >/dev/null 2>&1 && exit 0
        case "$1" in
        kde) ;;
        hyprland) set -- hyprlock swaylock gtklock waylock ;;
        *) set -- swaylock gtklock hyprlock waylock ;;
        esac
        case ":$XDG_CURRENT_DESKTOP:" in *:COSMIC:*|*:KDE:*) set -- ;; esac
        for l in "$@"; do command -v "$l" >/dev/null 2>&1 && exec "$l"; done
        exec loginctl lock-session`

    readonly property string logoutScript: `
        [ "$1" = kde ] && gdbus call --session --dest org.kde.Shutdown --object-path /Shutdown --method org.kde.Shutdown.logout >/dev/null 2>&1 && exit 0
        id=$XDG_SESSION_ID
        [ -n "$id" ] || id=$(loginctl show-user "$(id -u)" -p Display --value 2>/dev/null)
        [ -n "$id" ] && exec loginctl terminate-session "$id"
        exec loginctl terminate-user "$(id -u)"`

    // Ryoku's own way on any init; elsewhere the login manager's (logind or
    // elogind answer the same call), which may ask for your password.
    readonly property string powerScript: `
        command -v ryoku-host >/dev/null 2>&1 && exec ryoku-host power "$1"
        case $1 in suspend) m=Suspend ;; reboot) m=Reboot ;; *) m=PowerOff ;; esac
        gdbus call --system --dest org.freedesktop.login1 --object-path /org/freedesktop/login1 --method "org.freedesktop.login1.Manager.$m" true >/dev/null 2>&1 && exit 0
        command -v systemctl >/dev/null 2>&1 && exec systemctl "$1"
        exec loginctl "$1"`

    // Before 0.3.1, a Quickshell that comes back after a crash leaves marks in
    // its variables, and any `qs` started from it, even for its version, becomes
    // one more shell. What may start one goes through here.
    readonly property bool marked: ["INFO_FD", "DUMP_PID"].some(v => !!Quickshell.env("__QUICKSHELL_CRASH_" + v))
    function clean(cmd) {
        return root.marked ? ["env"].concat(...["INFO_FD", "DUMP_PID", "SIGNAL", "DUMP_FD", "LOG_FD"].map(v => ["-u", "__QUICKSHELL_CRASH_" + v]), cmd) : cmd;
    }

    // A command in the terminal there is; with none, the terminal itself.
    function inTerminal(cmd) {
        return ["sh", "-c", "for t in \"$TERMINAL\" xdg-terminal-exec kitty foot alacritty ghostty wezterm konsole gnome-terminal xterm; do [ -n \"$t\" ] && command -v \"$t\" >/dev/null 2>&1 || continue; [ $# -eq 0 ] && exec \"$t\"; case $t in xdg-terminal-exec|kitty|foot) exec \"$t\" \"$@\";; wezterm) exec \"$t\" start -- \"$@\";; gnome-terminal) exec \"$t\" -- \"$@\";; *) exec \"$t\" -e \"$@\";; esac; done", "sh"].concat(cmd ?? []);
    }

    // The page that asks which.
    function ask(output) {
        ShellState.close();
        if (Host.ryoku?.powerMenu)
            Host.ryoku.powerMenu(output);
        else
            ShellState.powerAsked(output);
    }

    // verb: lock | suspend | logout | reboot | shutdown
    function run(verb) {
        const bridge = Host.ryoku;
        if (bridge && typeof bridge.session === "function" && bridge.session(verb))
            return;
        const kind = Compositor.kind;
        const power = {
            suspend: "suspend",
            reboot: "reboot",
            shutdown: "poweroff"
        }[verb];
        if (verb === "lock")
            Quickshell.execDetached(root.clean(["sh", "-c", root.lockScript, "sh", kind, Settings.o.lockOwn ? String(Qt.resolvedUrl("../lock.qml")).replace("file://", "") : ""]));
        else if (verb === "logout")
            Quickshell.execDetached(["sh", "-c", root.logoutScript, "sh", kind]);
        else if (power)
            Quickshell.execDetached(["sh", "-c", root.powerScript, "sh", power]);
    }
}
