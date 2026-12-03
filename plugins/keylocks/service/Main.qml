pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// Service: polls the keyboard LEDs and publishes caps/num/scroll. No UI here.
Item {
    id: svc

    property var pluginApi
    readonly property var settings: pluginApi ? pluginApi.pluginSettings : null

    readonly property int pollMs: Math.max(200, Number(settings?.poll ?? 1000))

    // Resolve the script from this file's own location, so the command is valid
    // from the first instant and never depends on pluginApi arriving.
    readonly property string script: String(Qt.resolvedUrl("../bin/locks")).replace(/^file:\/\//, "")

    property bool caps: false
    property bool num: false
    property bool scroll: false
    property bool ready: false

    function parse(text) {
        const lines = String(text || "").split("\n");
        for (let i = 0; i < lines.length; i += 1) {
            const sep = lines[i].indexOf("=");
            if (sep < 0)
                continue;
            const key = lines[i].slice(0, sep).trim();
            const on = lines[i].slice(sep + 1).trim() === "1";
            if (key === "capslock")
                svc.caps = on;
            else if (key === "numlock")
                svc.num = on;
            else if (key === "scrolllock")
                svc.scroll = on;
        }
        svc.ready = true;
    }

    function refresh() {
        if (reader.running)
            return;
        reader.running = true;
    }

    Process {
        id: reader
        command: [svc.script]
        stdout: StdioCollector {
            onStreamFinished: svc.parse(text)
        }
    }

    Timer {
        interval: svc.pollMs
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: svc.refresh()
    }
}
