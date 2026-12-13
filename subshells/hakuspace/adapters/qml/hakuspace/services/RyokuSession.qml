pragma Singleton
import QtQuick
import Ryoku.Ui.Singletons as RyokuUi

// Ryoku adapter, not upstream code. The session actions HakuSpace's scripts
// (power_ctl.sh) performed go to Ryoku's daemon: lock and suspend are its own
// verbs, reboot, shutdown and logout are its session calls. Only Ryoku.Ui is
// imported, so the lock screen can use this inside Ryoku's lock process.
QtObject {
    id: root

    // Upstream action ids (UiCatalog.actionMenuPowerActions) to Ryoku's verbs.
    function power(id) {
        switch (id) {
        case "lock":
        case "suspend":
            RyokuUi.Bus.run(id)
            return true
        case "reboot":
            RyokuUi.Bus.call("session.reboot", {})
            return true
        case "poweroff":
            RyokuUi.Bus.call("session.shutdown", {})
            return true
        case "logout":
            RyokuUi.Bus.call("session.logout", {})
            return true
        }
        return false
    }

    // Ryoku Hub, on one of its pages when given (for example "style").
    function openHub(page) {
        RyokuUi.Bus.run(page ? "hub open " + page : "hub open")
    }
}
