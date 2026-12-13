pragma Singleton

import "../modules/common"
import Quickshell
import shell.services as Ryoku

// The desktop daemon owns the update schedule and the package backend.
Singleton {
    id: root

    readonly property bool available: Config.ready && (Config.options?.updates?.enableCheck ?? true)
    readonly property int count: root.available ? Ryoku.Updates.systemPending : 0
    readonly property bool updateAdvised: root.available && count > (Config.options?.updates?.adviseUpdateThreshold ?? 10)
    readonly property bool updateStronglyAdvised: root.available && count > (Config.options?.updates?.stronglyAdviseUpdateThreshold ?? 25)

    function refresh() {
        if (root.available)
            Ryoku.Updates.check();
    }
}
