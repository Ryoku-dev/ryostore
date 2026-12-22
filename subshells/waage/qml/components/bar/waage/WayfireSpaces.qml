import QtQuick
import Quickshell
import Quickshell.Io

// Workspaces on Wayfire. Ryoku's shell does not follow Wayfire any more, but
// Ryoku's own Wayfire provider still reports and switches them. This runs that
// provider directly, and only in a Wayfire session.
Item {
    id: root
    readonly property bool running: /^wayfire\b/i.test(Quickshell.env("XDG_CURRENT_DESKTOP") ?? "")
    property var spaces: []

    function show(id) {
        Quickshell.execDetached(["ryoku-wm-wayfire", "act", "workspace.focus", String(id)]);
    }

    Process {
        id: watcher
        command: ["ryoku-wm-wayfire", "watch"]
        running: root.running
        stdout: SplitParser {
            onRead: line => {
                try {
                    const frame = JSON.parse(line);
                    if (frame.kind === "workspaces")
                        root.spaces = frame.workspaces ?? [];
                } catch (e) {}
            }
        }
        onExited: if (root.running) retry.start()
    }
    Timer {
        id: retry
        interval: 5000
        onTriggered: watcher.running = true
    }
}
