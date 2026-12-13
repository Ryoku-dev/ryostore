pragma Singleton
import Quickshell
import "../../../services"
import "../../../ryoku"
import ".."

// Ryoku adapter for ii's session actions. Upstream calls systemctl, loginctl,
// hyprlock and pkill Hyprland; Ryoku's daemon owns the session, so every action
// goes through SessionActions (lock, suspend, logout, reboot, shutdown), which
// works the same on every init system and compositor. Ryoku has no verb for
// hibernate or a firmware reboot: those open Ryoku's power menu instead.
Singleton {
    id: root

    function run(action) {
        if (RyokuHost.session)
            RyokuHost.session.run(action);
        else
            RyokuHost.route([action === "shutdown" ? "poweroff" : action]);
    }

    function closeAllWindows() {
        // Ryoku's logout and power verbs close the session cleanly themselves.
    }

    function changePassword() {
        Quickshell.execDetached(["bash", "-c", `${Config.options.apps.changePassword}`]);
    }

    function lock() {
        root.run("lock");
    }

    function suspend() {
        root.run("suspend");
    }

    function logout() {
        root.run("logout");
    }

    function launchTaskManager() {
        Quickshell.execDetached(["bash", "-c", `${Config.options.apps.taskManager}`]);
    }

    function hibernate() {
        RyokuHost.route(["power"]);
    }

    function poweroff() {
        root.run("shutdown");
    }

    function reboot() {
        root.run("reboot");
    }

    function rebootToFirmware() {
        RyokuHost.route(["power"]);
    }
}
