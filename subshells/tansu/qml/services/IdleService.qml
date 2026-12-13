pragma Singleton
import QtQuick
import Quickshell

// Ryoku adapter: Ryoku owns idle (lock, screen off, sleep) on every compositor and init
// system (Ryoku Settings -> Power & battery). This shell writes no idle file and starts,
// restarts or links no idle daemon. The members upstream's Settings read stay with honest
// values: `linked` is "managed" (Ryoku's own idle setup is in charge), nothing is linking
// or failing, and link() opens Ryoku's Power page, where the idle times are set.
Singleton {
    id: root

    readonly property int lockMinutes: SettingsService.get("idle.lock")
    readonly property int screenOffMinutes: SettingsService.get("idle.screenOff")
    readonly property int sleepMinutes: SettingsService.get("idle.sleep")
    readonly property string sleepAction: SettingsService.get("idle.sleepAction") === "hibernate" ? "hibernate" : "suspend"

    readonly property string linked: "managed"
    readonly property bool running: true
    readonly property string canHibernate: "unknown"
    readonly property bool linking: false
    readonly property string linkError: ""

    readonly property bool ready: SettingsService.loaded

    function refresh() {
    }

    function link() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "power"])
    }

    function write() {
    }
}
