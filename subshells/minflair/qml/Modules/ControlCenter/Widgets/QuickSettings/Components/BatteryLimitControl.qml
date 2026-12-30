// Ryoku adapter for minflair's BatteryLimitControl: the privileged helper and its
// status poll are gone; the tile reads battery state from SystemInfoService and
// opens the Hub Power page's charge-limit row. Public members kept:
// isLimitActive, isVisible, disabled, batteryStateText.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../../../../Core"
import "../../../../../Core/Components"
import "../../../../../Core/Services"

QuickSettingsTile {
    id: root

    property bool isLimitActive: false
    property bool isVisible: true
    property bool disabled: false
    // Ryoku: the charge limit is a privileged host knob owned by the Hub Power
    // page (ryoku-host power charge-limit). No daemon topic reports it, so the
    // tile never claims a limit state and opens that Hub row instead.
    readonly property string batteryStateText: {
        if (!SystemInfoService.hasBattery)
            return "No battery";

        let status = SystemInfoService.batteryStatus;
        if (!status || status === "Unknown")
            return SystemInfoService.batteryPercentage;

        return SystemInfoService.batteryPercentage + " • " + status;
    }

    available: SystemInfoService.hasBattery
    isActive: root.isLimitActive
    icon: (SystemInfoService.batteryStatus === "Charging" || root.isActive) ? "charger-filled" : "charger"
    label: "Charge Limit"
    subtitle: root.batteryStateText
    onMenuClicked: clicked()
    onClicked: {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "power/charge-limit"]);
    }

}
