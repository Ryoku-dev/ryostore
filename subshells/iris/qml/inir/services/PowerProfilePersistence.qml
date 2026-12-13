pragma Singleton

import QtQuick
import Quickshell
import inir.modules.common
import shell.services as Ryoku

// Keeps the power profile the person last chose and puts it back when the shell starts (upstream's
// powerProfiles.restoreOnStart / preferredProfile). Ryoku's daemon owns the D-Bus client (Ryoku.PowerProfiles
// streams the profile and takes the change back), so nothing here probes the system bus or starts a second client:
// `available` is the daemon reporting any profile, and the restore goes through Ryoku's setProfile.
Singleton {
    id: root

    property bool _initialized: false
    readonly property bool available: Ryoku.PowerProfiles.available
    onAvailableChanged: if (root.available && Config.ready) Qt.callLater(() => root._applyPreferredProfile())

    function _applyPreferredProfile(): void {
        if (!Config.ready || !root.available || root._initialized)
            return
        root._initialized = true
        if (!(Config.options?.powerProfiles?.restoreOnStart ?? true))
            return
        const preferred = String(Config.options?.powerProfiles?.preferredProfile ?? "").trim()
        // setProfile refuses a profile this machine does not offer (no performance profile, for one).
        if (preferred.length > 0 && preferred !== Ryoku.PowerProfiles.profile)
            Ryoku.PowerProfiles.setProfile(preferred)
    }

    Connections {
        target: Config
        function onReadyChanged(): void {
            if (Config.ready)
                Qt.callLater(() => root._applyPreferredProfile())
        }
    }

    // Config may already be ready when this singleton is first touched; _initialized keeps the restore to one.
    Component.onCompleted: if (Config.ready) Qt.callLater(() => root._applyPreferredProfile())

    Connections {
        target: Ryoku.PowerProfiles
        function onProfileChanged(): void {
            // Only after the restore has had its turn: the first frame is the profile the machine woke with.
            const profile = String(Ryoku.PowerProfiles.profile ?? "")
            if (!root._initialized || profile.length === 0)
                return
            if (String(Config.options?.powerProfiles?.preferredProfile ?? "") !== profile)
                Config.setNestedValue("powerProfiles.preferredProfile", profile)
        }
    }
}
