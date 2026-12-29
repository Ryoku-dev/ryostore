pragma ComponentBehavior: Bound

import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import QtQuick
import Quickshell
import Quickshell.Io

AndroidQuickToggleButton {
    id: root

    name: Translation.tr("Hotspot")
    statusText: root.toggled
        ? (Config.options?.hotspot?.ssid ?? "Shima Hotspot")
        : Translation.tr("Off")

    toggled: false
    buttonIcon: "wifi_tethering"

    function refreshStatus(): void {
        checkStatus.running = false
        checkStatus.running = true
        Config.readHotspot()
    }

    altAction: () => root.openMenu()

    mainAction: () => {
        if (root.toggled) {
            stopProc.running = true
        } else {
            const ssid = Config.options?.hotspot?.ssid ?? "Shima Hotspot"
            const password = Config.options?.hotspot?.password ?? ""
            const band = Config.options?.hotspot?.band ?? "bg"
            startProc.exec([Directories.inir, "hotspot", "start", ssid, band, password])
        }
    }

    Process {
        id: checkStatus
        running: false
        command: ["nmcli", "-t", "-f", "NAME", "connection", "show", "--active"]

        stdout: StdioCollector {
            id: statusCollector
            onStreamFinished: {
                const out = statusCollector.text?.trim() ?? ""
                if (out.length === 0) {
                    root.toggled = false
                    return
                }
                const lines = out.split("\n")
                root.toggled = lines.some(line => line.trim() === "RyokuHotspot")
            }
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                root.toggled = false
        }
    }

    Process {
        id: startProc
        running: false

        stderr: StdioCollector {
            id: startErrCollector
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                const errMsg = (startErrCollector.text?.trim() ?? "")
                Quickshell.execDetached([
                    "notify-send",
                    Translation.tr("Hotspot"),
                    errMsg.length > 0
                        ? errMsg
                        : Translation.tr("Failed to start hotspot. Ensure your Wi-Fi adapter supports AP mode."),
                    "-a", "Shima"
                ])
            }
            root.refreshStatus()
        }
    }

    Process {
        id: stopProc
        running: false
        command: ["nmcli", "connection", "down", "RyokuHotspot"]

        stderr: StdioCollector {
            id: stopErrCollector
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                const errMsg = (stopErrCollector.text?.trim() ?? "")
                Quickshell.execDetached([
                    "notify-send",
                    Translation.tr("Hotspot"),
                    errMsg.length > 0
                        ? errMsg
                        : Translation.tr("Failed to stop hotspot."),
                    "-a", "Shima"
                ])
            }
            root.refreshStatus()
        }
    }

    Timer {
        interval: 5000
        repeat: true
        triggeredOnStart: true
        running: GlobalStates.sidebarRightOpen
        onTriggered: root.refreshStatus()
    }

    Component.onCompleted: root.refreshStatus()

    StyledToolTip {
        text: Translation.tr("Personal Wi-Fi Hotspot")
    }
}
