import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// Power profile and what the machine is doing, as base stats.
Column {
    id: root
    spacing: Look.px(14)
    readonly property var names: ({ "power-saver": I18n.tr("Saver"), "balanced": I18n.tr("Balanced"), "performance": I18n.tr("Full") })
    readonly property var glyphs: ({ "power-saver": "eco", "balanced": "balance", "performance": "bolt" })
    function pct(v) { return Math.round(v || 0) + "%" }

    Tabs {
        id: profile
        width: parent.width; height: Look.px(42); size: 14
        visible: Ryoku.PowerProfiles.available
        model: Ryoku.PowerProfiles.profiles.map(p => ({ label: root.names[p] || p, icon: root.glyphs[p] || "speed" }))
        index: Math.max(0, Ryoku.PowerProfiles.profiles.indexOf(Ryoku.PowerProfiles.profile))
        onChosen: i => Ryoku.PowerProfiles.setProfile(Ryoku.PowerProfiles.profiles[i])
        activeFocusOnTab: true
        Keys.onLeftPressed: chosen(Math.max(0, index - 1))
        Keys.onRightPressed: chosen(Math.min(model.length - 1, index + 1))
        FocusRing { on: profile.activeFocus }
    }
    Caption { width: root.width; text: I18n.tr("Base stats") }
    Grid {
        id: grid
        columns: 2; columnSpacing: Look.px(12); rowSpacing: Look.px(12)
        width: parent.width
        readonly property real cell: (width - columnSpacing) / 2
        Stat { width: grid.cell; label: I18n.tr("CPU"); icon: "memory"; tone: Look.elements.fire; part: Ryoku.Sysinfo.cpu; value: root.pct(Ryoku.Sysinfo.cpu * 100); marked: Ryoku.Sysinfo.cpu > 0.85 }
        Stat { width: grid.cell; label: I18n.tr("Memory"); icon: "database"; tone: Look.elements.physical; part: Ryoku.Sysinfo.mem; value: Ryoku.Sysinfo.memUsedGiB.toFixed(1) + " G"; marked: Ryoku.Sysinfo.mem > 0.88 }
        Stat { width: grid.cell; visible: Ryoku.StatsFeed.gpuAvailable; label: I18n.tr("GPU"); icon: "developer_board"; tone: Look.elements.ether; part: Ryoku.StatsFeed.gpuPct / 100; value: root.pct(Ryoku.StatsFeed.gpuPct) }
        Stat {
            readonly property real part_: Ryoku.StatsFeed.diskTotalGiB > 0 ? Ryoku.StatsFeed.diskUsedGiB / Ryoku.StatsFeed.diskTotalGiB : 0
            width: grid.cell; label: I18n.tr("Disk"); icon: "hard_drive"; tone: Look.elements.ice; part: part_; value: root.pct(part_ * 100); marked: part_ > 0.92
        }
        Stat { width: grid.cell; visible: Ryoku.Sysinfo.hasTemp; label: I18n.tr("Heat"); icon: "device_thermostat"; tone: Look.elements.fire; part: Ryoku.Sysinfo.tempC / 100; value: Math.round(Ryoku.Sysinfo.tempC) + "°C"; marked: Ryoku.Sysinfo.tempC > 82 }
        Stat {
            function rate(b) { return b > 1048576 ? (b / 1048576).toFixed(1) + " M/s" : Math.round(b / 1024) + " K/s" }
            width: grid.cell; label: I18n.tr("Net"); icon: "arrow_downward"; tone: Look.elements.electric; value: rate(Ryoku.Sysinfo.monitor.networkRxBytesPerSec)
        }
        Stat { width: grid.cell; visible: Ryoku.Battery.present; label: Ryoku.Battery.charging ? I18n.tr("Charging") : I18n.tr("Battery"); icon: Ryoku.Battery.charging ? "bolt" : "battery_full"; tone: Look.ok; part: Ryoku.Battery.frac; value: Ryoku.Battery.pct + "%"; marked: Ryoku.Battery.low }
    }
}
