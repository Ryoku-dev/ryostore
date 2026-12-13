pragma Singleton
import shell.services as HostServices
import Ryoku.Ui.Singletons as RyokuUi
import Quickshell
import "../../services"
import ".."

Singleton {
    id: root

    // Asks every window to close through the compositor, so apps can save
    // before the session goes.
    function closeAllWindows() {
        (RyokuUi.Wm.windows ?? []).forEach(w => RyokuUi.Wm.closeWindow(w.id));
    }

    function changePassword() {
        Quickshell.execDetached(["bash", "-c", `${Config.options.apps.changePassword}`]);
    }

    function lock() {
        // Ryoku's lock: fail-closed, on every compositor, drawn by the lockscreen
        // chosen in Hub.
        HostServices.SessionActions.run("lock");
    }

    function suspend() {
        HostServices.SessionActions.run("suspend");
    }

    function logout() {
        closeAllWindows();
        HostServices.SessionActions.run("logout");
    }

    function launchTaskManager() {
        Quickshell.execDetached(["bash", "-c", `${Config.options.apps.taskManager}`]);
    }

    function hibernate() {
        // Fails silently when the kernel refuses (Secure Boot lockdown, no disk swap) — surface it
        // The host session seam exposes no hibernate action.
        Quickshell.execDetached(["notify-send", "-a", "Shell", "-i", "system-suspend-hibernate", Translation.tr("Hibernate unavailable"), Translation.tr("This edition of the shell offers no hibernate action.")]);
    }

    function poweroff() {
        closeAllWindows();
        HostServices.SessionActions.run("shutdown");
    }

    function reboot() {
        closeAllWindows();
        HostServices.SessionActions.run("reboot");
    }

    function rebootToFirmware() {
        closeAllWindows();
        HostServices.SessionActions.run("reboot");
    }
}
