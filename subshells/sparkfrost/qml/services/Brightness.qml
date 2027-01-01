pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// Backlight through brightnessctl. Desktops with external monitors usually
// have none, and the slider hides itself.
Singleton {
    id: root

    property bool available: false
    property real value: 0      // 0..1

    function set(v) {
        root.value = Math.max(0.01, Math.min(1, v));
        // One at a time, the last one wins.
        setter.run(["brightnessctl", "-q", "set", Math.round(root.value * 100) + "%"], () => after.restart());
    }

    // The keys, or another program, moved it: the kernel's file says so.
    property string path: ""
    property int most: 0
    FileView {
        id: file
        path: root.path
        watchChanges: true
        printErrors: false
        onFileChanged: file.reload()
        onLoaded: {
            // While the slider moves the file is a step behind.
            if (setter.running || setter.pending) {
                after.restart();
                return;
            }
            const now = parseInt(file.text());
            if (now >= 0 && root.most > 0 && Math.abs(now / root.most - root.value) > 0.006)
                root.value = now / root.most;
        }
    }

    Timer {
        id: after
        interval: 250
        onTriggered: if (root.path !== "")
            file.reload()
    }
    Cmd {
        id: setter
    }
    Cmd {
        id: probe
    }

    Component.onCompleted: probe.run(["sh", "-c", "command -v brightnessctl >/dev/null && brightnessctl -m -c backlight info 2>/dev/null"], text => {
        // name,class,current,percent%,max
        const f = String(text).trim().split(",");
        if (f.length >= 4 && f[1] === "backlight") {
            root.available = true;
            root.value = parseInt(f[3]) / 100;
            root.most = parseInt(f[4]) || 0;
            root.path = "/sys/class/backlight/" + f[0] + "/brightness";
        }
    })
}
