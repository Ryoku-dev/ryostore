pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Ryoku adapter for upstream services/InfoStore.qml: the About page's facts,
// read from the system's own files instead of by upstream's script.
QtObject {
    id: root
    property bool ready: false
    readonly property bool loading: false
    readonly property string error: ""
    readonly property var repo: ({ detected: true, version: "Ryoku subshell" })
    property var system: ({})
    property var hardware: ({})
    function load() { ready = true }
    function refresh() { facts.running = true }

    // One read of the files upstream's script reads; a row with no value is not shown.
    property Process facts: Process {
        running: true
        command: ["sh", "-c", ". /etc/os-release; printf '%s\\n' \"$PRETTY_NAME\" \"$ID\" \"${VERSION_ID-}\" \"$(uname -r)\" \"$(uname -m)\" \"$(cat /proc/sys/kernel/hostname)\" \"${XDG_SESSION_TYPE-}\" \"${XDG_CURRENT_DESKTOP-}\" \"${SHELL##*/}\" \"$(cat /sys/class/dmi/id/product_name 2>/dev/null)\" \"$(cat /sys/class/dmi/id/sys_vendor 2>/dev/null)\" \"$(sed -n 's/^model name[^:]*: //p' /proc/cpuinfo | head -n1)\" \"$(awk '/^MemTotal/ {printf \"%.0f\", $2 * 1024}' /proc/meminfo)\""]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.split("\n")
                root.system = { distroPretty: f[0], distroId: f[1], distroVersion: f[2], kernel: f[3], arch: f[4], hostname: f[5], sessionType: f[6], desktop: f[7], shell: f[8] }
                root.hardware = { device: { model: f[9], manufacturer: f[10] }, cpu: { model: f[11] }, memory: { totalBytes: Number(f[12]) } }
            }
        }
    }
}
