pragma Singleton
import Quickshell
import Ryoku.Ui.Singletons
import ".."

// Session actions go to Ryoku's daemon, the same calls Ryoku's own session
// buttons make: lock and suspend are daemon verbs, logout, reboot and shutdown
// are session.* calls. No compositor or init system command is run here.
Singleton {
    id: root

    function closeAllWindows() {
        const wins = Wm.windows || [];
        for (let i = 0; i < wins.length; i++)
            Wm.closeWindow(wins[i].id);
    }

    // User-configured commands, run as upstream runs them.
    function changePassword() {
        Quickshell.execDetached(["bash", "-c", `${Config.options.apps.changePassword}`]);
    }

    function launchTaskManager() {
        Quickshell.execDetached(["bash", "-c", `${Config.options.apps.taskManager}`]);
    }

    function lock() {
        Bus.run("lock");
    }

    function suspend() {
        Bus.run("suspend");
    }

    function logout() {
        root.closeAllWindows();
        Bus.call("session.logout", {});
    }

    // Ryoku has no hibernate action; suspend is the nearest safe one.
    function hibernate() {
        Bus.run("suspend");
    }

    function poweroff() {
        root.closeAllWindows();
        Bus.call("session.shutdown", {});
    }

    function reboot() {
        root.closeAllWindows();
        Bus.call("session.reboot", {});
    }

    // Ryoku has no reboot-to-firmware action; a plain reboot is the nearest.
    function rebootToFirmware() {
        root.closeAllWindows();
        Bus.call("session.reboot", {});
    }
}
