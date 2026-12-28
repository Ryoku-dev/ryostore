pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.UPower
import inir.services
import inir.modules.ansi.style

// What feeds the machine: the charge, how long it lasts, the profile and the light of the screen.
Pane {
    id: root
    readonly property bool profiles: PowerProfilePersistence.available && !root.slim
    readonly property var choices: [{ value: PowerProfile.PowerSaver, label: Translation.tr("Saver") }, { value: PowerProfile.Balanced, label: Translation.tr("Balanced") }]
        .concat(root.profiles && PowerProfiles.hasPerformanceProfile ? [{ value: PowerProfile.Performance, label: Translation.tr("Performance") }] : [])
    readonly property var screen: Brightness.getMonitorForScreen(root.QsWindow.window?.screen ?? Quickshell.screens[0])
    readonly property int remaining: Battery.isCharging ? Battery.timeToFull : Battery.timeToEmpty
    status: Battery.available ? (Battery.isCharging ? Translation.tr("Charging") : Battery.isPluggedIn ? Translation.tr("Plugged in") : Translation.tr("On battery")) : Translation.tr("Plugged in")
    // A small pane has no room for the switches.
    readonly property bool slim: root.cols < 28
    readonly property bool lasts: Boolean(root.pick("showTime", true)) && root.remaining > 0
    readonly property bool lit: !root.slim && Number.isFinite(Number(root.screen?.brightness))
    drawing: "plug"
    empty: !Battery.available && root.slim ? Translation.tr("This computer has no battery") : ""
    wants: (Battery.available ? 5 : 0) + (root.profiles ? 1 : 0) + (root.lit ? 2 : 0) + 2
    hints: "←→ " + Translation.tr("Profile") + (root.lit ? "  +/- " + Translation.tr("Brightness") : "")
    function setProfile(value: var): void { if (root.profiles) PowerProfiles.profile = value }
    function key(event: var): bool {
        if (event.key === Qt.Key_Left || event.key === Qt.Key_H) { profile.step(-1); return true }
        if (event.key === Qt.Key_Right || event.key === Qt.Key_L) { profile.step(1); return true }
        if (event.key === Qt.Key_Plus || event.key === Qt.Key_Minus) { if (root.lit) root.screen.setBrightness(Tui.clamp(root.screen.brightness + (event.key === Qt.Key_Plus ? 0.05 : -0.05), 0, 1)); return true }
        return false
    }
    Column {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        Row {
            visible: Battery.available && root.rows >= 7
            spacing: Tui.cw * 2
            TBig { text: Math.round(Battery.percentage * 100) + "%"; tone: Battery.isLowAndNotCharging ? Tui.red : Tui.accent }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                TText { visible: root.lasts; say: Math.floor(root.remaining / 3600) + "h " + String(Math.floor(root.remaining % 3600 / 60)).padStart(2, "0") + "m"; font.bold: true }
                TText { visible: root.lasts; label: true; say: Battery.isCharging ? Translation.tr("Until full") : Translation.tr("Until empty"); color: Tui.dim }
                TText { visible: Battery.energyRate > 0; say: Math.abs(Battery.energyRate).toFixed(1) + " W"; color: Tui.dim }
            }
        }
        TGauge { visible: Battery.available; width: parent.width; value: Battery.percentage; tone: Battery.isLowAndNotCharging ? Tui.red : Battery.isCharging ? Tui.green : Tui.accent; end: tone }
        Item { width: 1; height: Tui.ch; visible: Battery.available }
        TSegmented { id: profile; visible: root.profiles; width: parent.width; options: root.choices; current: root.profiles ? PowerProfiles.profile : PowerProfile.Balanced; accessibleName: Translation.tr("Power Profile"); activeFocusOnTab: false; onPicked: value => root.setProfile(value) }
        Item { width: 1; height: Tui.ch; visible: root.profiles && root.lit }
        Item {
            width: parent.width
            height: Tui.ch
            visible: root.lit
            TText { id: word; label: true; say: Translation.tr("Brightness"); color: Tui.soft }
            TSlider { x: word.width + Tui.cw * 2; width: Math.max(4, Tui.cols(parent.width - x) - 5) * Tui.cw; value: root.screen?.brightness ?? 0; name: Translation.tr("Brightness"); activeFocusOnTab: false; onMoved: value => root.screen?.setBrightness(value) }
            TText { anchors.right: parent.right; say: Math.round((root.screen?.brightness ?? 0) * 100) + "%" }
        }
    }
}
