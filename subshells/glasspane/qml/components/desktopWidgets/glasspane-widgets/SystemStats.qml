pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import shell.services as R
import "../../../shared" as S

ColumnLayout {
    id: root
    required property var colors
    property bool compact: false
    readonly property var monitor: R.Sysinfo.monitor
    spacing: 10
    Component.onCompleted: R.Sysinfo.setActive(root,visible)
    onVisibleChanged: R.Sysinfo.setActive(root,visible)
    Component.onDestruction: R.Sysinfo.setActive(root,false)
    component Metric: ColumnLayout {
        id: metric
        property string title: ""
        property string detail: ""
        property real fraction: 0
        property bool available: true
        Layout.fillWidth: true
        spacing: 5
        RowLayout {
            Layout.fillWidth: true
            Text { Layout.fillWidth: true; text: metric.title; color: root.colors.ink; font.pixelSize: 12 }
            Text { text: metric.available ? metric.detail : "Unavailable"; color: root.colors.muted; font.pixelSize: 11 }
        }
        Rectangle {
            Layout.fillWidth: true; height: 5; radius: 2.5; color: root.colors.sliderTrack
            Rectangle { width: metric.available ? parent.width*Math.max(0,Math.min(1,metric.fraction)) : 0; height: parent.height; radius: 2.5; color: root.colors.accent }
        }
    }
    RowLayout {
        Layout.fillWidth: true
        Text { text: "System"; color: root.colors.muted; font.pixelSize: 12; font.weight: Font.Medium }
        Item { Layout.fillWidth: true }
        Text { visible: R.Sysinfo.hasTemp; text: Math.round(R.Sysinfo.tempC)+"°C"; color: root.colors.muted; font.pixelSize: 11 }
    }
    Metric { title: "Processor"; detail: Math.round(R.Sysinfo.cpu*100)+"%"; fraction: R.Sysinfo.cpu }
    Metric { title: "Memory"; detail: R.Sysinfo.memUsedGiB.toFixed(1)+" / "+R.Sysinfo.memTotalGiB.toFixed(1)+" GiB"; fraction: R.Sysinfo.mem; available: R.Sysinfo.memTotalGiB>0 }
    Metric { title: "Storage"; detail: monitor.storageUsedGiB.toFixed(1)+" / "+monitor.storageTotalGiB.toFixed(1)+" GiB"; fraction: monitor.storageTotalGiB>0 ? monitor.storageUsedGiB/monitor.storageTotalGiB : 0; available: monitor.storageTotalGiB>0 }
    Item { Layout.fillHeight: true }
    Rectangle { visible: !root.compact; Layout.fillWidth: true; height: 1; color: root.colors.border }
    RowLayout {
        Layout.fillWidth: true; visible: !root.compact
        S.SystemIcon { name: R.Network.kind==="wifi" ? "wifi-"+Math.ceil(Math.max(0,Math.min(1,R.Network.level))*3) : R.Network.kind==="ethernet" || R.Network.kind==="wired" ? "ethernet" : "offline"; dark: root.colors.dark; Layout.preferredWidth: 16; Layout.preferredHeight: 16 }
        Text { Layout.fillWidth: true; text: R.Network.activeSsid || (R.Network.kind==="ethernet" || R.Network.kind==="wired" ? "Ethernet" : "Not connected"); elide: Text.ElideRight; color: root.colors.muted; font.pixelSize: 11 }
        Text { visible: R.Battery.present; text: R.Battery.pct+"%"+(R.Battery.charging ? " charging" : " battery"); color: root.colors.muted; font.pixelSize: 11 }
    }
}
