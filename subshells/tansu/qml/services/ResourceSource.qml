import Quickshell
import QtQuick
import shell.services as Ryoku

// Ryoku adapter for upstream's ResourceSource: CPU and memory from Ryoku's
// Sysinfo (the sampler the shell's own monitors share) instead of reading /proc.
// The sampler is claimed only while `wanted` (Bar.qml: the module is on this bar
// or its popup is open) and released when this goes away, so an unseen indicator
// costs nothing.
//
//   cpuPercent   0-100
//   memPercent   0-100
//   memUsedLabel / memTotalLabel   e.g. "6.1", "16.0" (GiB, one decimal)
Scope {
    id: root

    property bool wanted: true

    readonly property string owner: "tansu-resources-" + Math.random().toString(36).slice(2)

    onWantedChanged: Ryoku.Sysinfo.setActive(root.owner, root.wanted)
    Component.onCompleted: Ryoku.Sysinfo.setActive(root.owner, root.wanted)
    Component.onDestruction: Ryoku.Sysinfo.setActive(root.owner, false)

    readonly property bool sampling: root.wanted && Ryoku.Sysinfo.memTotalGiB > 0

    readonly property real cpuPercent: root.wanted ? Math.round(Ryoku.Sysinfo.cpu * 100) : 0
    readonly property real memPercent: root.wanted ? Math.round(Ryoku.Sysinfo.mem * 100) : 0
    readonly property string memUsedLabel: root.sampling ? Ryoku.Sysinfo.memUsedGiB.toFixed(1) : "--"
    readonly property string memTotalLabel: root.sampling ? Ryoku.Sysinfo.memTotalGiB.toFixed(1) : "--"
}
