pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons
import "../modules/tansu/keyboard" as Keyboard

// The keyboard is drawn only while open (and during its exit animation). Key
// commands are serialized so fast taps arrive in order at the focused client.
Singleton {
    id: root
    readonly property bool available: true
    property bool open: false
    readonly property bool running: open
    property string targetMonitorName: ""
    property var queue: []
    property bool requested: false

    function refresh() {}
    function show() {
        if (open || probe.running) return
        requested = true
        probe.running = true
    }
    function hide() {
        requested = false
        queue = []
        if (open) closeDelay.restart()
        open = false
    }
    function toggle() { if (open || requested) hide(); else show() }
    function send(argv) {
        if (!open || !argv || argv.length === 0) return
        if (queue.length >= 64) queue.shift()
        queue.push(argv)
        drain()
    }
    function drain() {
        if (runner.running || queue.length === 0 || !open) return
        runner.command = queue.shift()
        runner.running = true
    }

    Process {
        id: runner
        onExited: (code, status) => {
            if (code !== 0) {
                root.queue = []
                Quickshell.execDetached(["notify-send", "-a", "Tansu", "On-screen keyboard", "The focused application did not accept virtual-keyboard input."])
            } else Qt.callLater(root.drain)
        }
    }
    Process {
        id: probe
        command: ["sh", "-c", "command -v wtype >/dev/null 2>&1"]
        onExited: (code, status) => {
            if (!root.requested) return
            root.requested = false
            if (code === 0) {
                root.targetMonitorName = Wm.focusedOutput
                root.open = true
            } else {
                Quickshell.execDetached(["notify-send", "-a", "Tansu", "On-screen keyboard", "Install wtype to use the on-screen keyboard."])
            }
        }
    }
    Timer { id: closeDelay; interval: 180 }
    LazyLoader {
        active: root.open || closeDelay.running
        Keyboard.OnScreenKeyboard {}
    }
    IpcHandler {
        target: "tansu-keyboard"
        function toggle(): void { root.toggle() }
        function show(): void { root.show() }
        function hide(): void { root.hide() }
    }
}
