pragma Singleton

import QtQml
import Quickshell
import shell.services as Ryoku

Singleton {
    readonly property string name: Ryoku.Sysinfo.monitor.cpuName.replace(/\(R\)|\(TM\)|CPU|\d+(?:th|nd|rd|st) Gen |Core |Processor/gi, "").replace(/\s+/g, " ").trim()
    readonly property real percentage: Ryoku.Sysinfo.cpu
    readonly property real temperature: Ryoku.Sysinfo.tempC

    function ref(owner: QtObject): void {
        Ryoku.Sysinfo.setActive(owner, true);
    }

    function unref(owner: QtObject): void {
        Ryoku.Sysinfo.setActive(owner, false);
    }
}
