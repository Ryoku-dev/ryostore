pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"

// The laptop's battery. On a computer without one `present` stays false and
// nothing of it shows anywhere.
Singleton {
    id: root

    readonly property var from: source.item
    readonly property bool present: root.from?.present ?? false
    readonly property real share: root.from?.share ?? 0
    readonly property int percent: Math.round(root.share * 100)
    readonly property bool charging: root.from?.charging ?? false
    readonly property bool full: (root.from?.full ?? false) || (root.charging && root.percent >= 100)
    readonly property bool draining: root.present && !root.charging && !root.full
    // 0 fine, 1 low, 2 nearly empty
    readonly property int level: !root.draining ? 0 : root.percent <= 10 ? 2 : root.percent <= 20 ? 1 : 0
    readonly property real seconds: root.charging ? root.from.toFull : (root.from?.toEmpty ?? 0)
    readonly property real watts: root.from?.watts ?? 0
    readonly property real health: root.from?.health ?? 0
    readonly property bool profiles: root.present && tool.found
    readonly property bool faster: root.from?.faster ?? false
    readonly property string profile: root.from?.profile ?? "balanced"
    readonly property string stateText: I18n.t(root.full ? "batFull" : root.charging ? "batCharging" : "batDraining")

    function setProfile(name) {
        root.from?.setProfile(name);
    }

    // Once at 20% and once at 10%. Inside Ryoku the shell around us warns.
    property int told: 0
    onLevelChanged: {
        const worse = root.level > root.told;
        root.told = root.level === 0 ? 0 : Math.max(root.told, root.level);
        if (worse && ShellState.standalone)
            Quickshell.execDetached(["notify-send", "-u", root.level > 1 ? "critical" : "normal", "-a", "SparkFrost", "-i", "battery-low", I18n.t("batLowTitle").replace("%1", root.percent), I18n.t("batLowBody")]);
    }

    LazyLoader {
        id: source
        active: true
        source: Qt.resolvedUrl("BatterySource.qml")
    }
    Cmd {
        id: tool
        property bool found: false
    }
    onPresentChanged: if (root.present)
        tool.run(["sh", "-c", "command -v powerprofilesctl"], out => tool.found = String(out).trim() !== "")
}
