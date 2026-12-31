import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

Card {
    id: root
    implicitWidth: Look.px(440); implicitHeight: Look.px(280)
    readonly property var disk: Ryoku.Sysinfo.monitor
    Component.onCompleted: { Ryoku.Sysinfo.setActive(root, true); Ryoku.StatsFeed.setActive(root, true) }
    Component.onDestruction: { Ryoku.Sysinfo.setActive(root, false); Ryoku.StatsFeed.setActive(root, false) }
    Row {
        anchors.fill: parent; spacing: Look.px(14)
        readonly property real each: (width - 2 * spacing) / 3
        Bust { width: parent.each; height: parent.height; art: "vespasian"; label: I18n.tr("Processor"); value: Ryoku.Sysinfo.cpu }
        Bust { width: parent.each; height: parent.height; art: "philosopher"; label: I18n.tr("Memory"); value: Ryoku.Sysinfo.mem }
        Bust { width: parent.each; height: parent.height; art: "deathmask"; label: I18n.tr("Disk"); value: root.disk.storageUsedGiB / Math.max(1, root.disk.storageTotalGiB); hot: value > 0.92 }
    }
}
