import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import Ryoku.Ui.Singletons as Ui
import "../components"
import "../components/Report.js" as Report
import "../.." as Chroma

// CHROMA's About System page (aethctl/chroma-shell ac23177b), its three cards
// and rows as upstream. Upstream read every fact through its backend
// (`chroma-settingsctl system-json`, not shipped). On Ryoku:
// - host, kernel, uptime, CPU, GPU, memory and storage come from Ryoku's
//   ryoku-sysinfo helper (the one Settings' About page reads), run once when
//   the page opens and on Refresh, as upstream ran its backend;
// - the operating system is CHROMA's DistroInfo (os-release, read once);
// - displays are the outputs the shell has (Quickshell.screens), live;
// - upstream's "NixOS generation" row shows the Ryoku release instead
//   (Ryoku's Updates service), the "Hyprland" row the compositor Ryoku's
//   window-manager seam drives (Hyprland or niri);
// - "CHROMA PID" is the Ryoku shell process CHROMA runs in;
// - Copy report builds upstream's report on Ryoku's seams (Report.js).
Flickable {
    id: page

    required property var shell
    required property var settings

    property var info: ({})
    property string rawError: ""
    property string reportStatus: ""

    contentWidth: width
    contentHeight: content.implicitHeight + 28
    clip: true

    function refresh() {
        infoProcess.exec([
            "sh", "-c",
            "ryoku-sysinfo; printf '%s\\n' '---'; qs --version 2>/dev/null | head -n 1"
        ])
    }

    function line(lines, index) {
        return String(lines[index] || "").trim()
    }

    function parse(text) {
        var parts = String(text || "").split("\n---\n")
        var lines = parts[0].split("\n")
        if (lines.length < 17) {
            page.rawError = text.trim().length > 0 ? text.trim() : "RYOKU-SYSINFO GAVE NO ANSWER"
            return
        }
        var gpu = line(lines, 8)
        var gpu2 = line(lines, 9)
        var ramPct = line(lines, 11)
        var diskPct = line(lines, 13)
        page.info = {
            hostname: line(lines, 1),
            kernel: line(lines, 4),
            cpu: line(lines, 6) + (line(lines, 7).length > 0 ? "  ·  " + line(lines, 7) : ""),
            gpu: gpu + (gpu2.length > 0 ? "  +  " + gpu2 : ""),
            memory: line(lines, 10) + (ramPct.length > 0 ? " (" + ramPct + "%)" : ""),
            storage: line(lines, 12) + (diskPct.length > 0 ? " (" + diskPct + "%)" : ""),
            uptime: line(lines, 14),
            resolution: line(lines, 16) + (line(lines, 17).length > 0 ? " @ " + line(lines, 17) : ""),
            quickshell: String(parts[1] || "").trim()
        }
        page.rawError = ""
    }

    readonly property string displays: {
        var count = Quickshell.screens.length
        var text = count + " connected"
        if (page.info.resolution && page.info.resolution.length > 0)
            text += "  ·  " + page.info.resolution
        return text
    }

    readonly property string compositor: {
        var name = String(Ui.Wm.provider || Quickshell.env("XDG_CURRENT_DESKTOP") || "")
        return name.length > 0 ? name.charAt(0).toUpperCase() + name.slice(1) : "—"
    }

    readonly property string release: {
        var installed = Ryoku.Updates.installed
        if (!installed || installed.length === 0)
            return "—"
        var name = Ryoku.Updates.installedName
        var channel = Ryoku.Updates.channel
        return installed
            + (name && name.length > 0 ? " " + name : "")
            + (channel && channel.length > 0 ? "  ·  " + channel : "")
    }

    function copyReport() {
        page.reportStatus = "BUILDING REPORT"
        reportProcess.exec(Report.command(
            Ui.Wm.outputs,
            Report.configuration(page.settings, ["theme: " + shell.themeName])
        ))
    }

    Chroma.DistroInfo {
        id: distro
    }

    Process {
        id: infoProcess
        stdout: StdioCollector {
            onStreamFinished: page.parse(text)
        }
        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim().length > 0 && !page.info.hostname) {
                    page.rawError = text.trim()
                }
            }
        }
    }

    Process {
        id: reportProcess
        stdout: StdioCollector {
            onStreamFinished: page.reportStatus = text.trim()
        }
    }

    Component.onCompleted: refresh()

    ColumnLayout {
        id: content
        width: page.width
        spacing: 16

        PageHeader {
            shell: page.shell
            index: "08"
            title: "About System"
            subtitle: "Live operating system, hardware and shell diagnostics"
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            title: "System identity"
            subtitle: "Ryoku host and active software stack"
            accent: shell.uiPalette[4]

            InfoRow { shell: page.shell; Layout.fillWidth: true; label: "Hostname"; value: page.info.hostname || "LOADING" }
            InfoRow { shell: page.shell; Layout.fillWidth: true; label: "Operating system"; value: distro.prettyName || "—" }
            InfoRow { shell: page.shell; Layout.fillWidth: true; label: "Kernel"; value: page.info.kernel || "—" }
            InfoRow { shell: page.shell; Layout.fillWidth: true; label: "Uptime"; value: page.info.uptime || "—" }
            // Upstream: "NixOS generation" (/run/current-system).
            InfoRow { shell: page.shell; Layout.fillWidth: true; label: "Ryoku release"; value: page.release }
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            title: "Hardware"
            subtitle: "Processor, graphics, memory and root storage"
            accent: shell.uiPalette[1]

            InfoRow { shell: page.shell; Layout.fillWidth: true; label: "CPU"; value: page.info.cpu || "—" }
            InfoRow { shell: page.shell; Layout.fillWidth: true; label: "GPU"; value: page.info.gpu || "—" }
            InfoRow { shell: page.shell; Layout.fillWidth: true; label: "Memory"; value: page.info.memory || "—" }
            InfoRow { shell: page.shell; Layout.fillWidth: true; label: "Root storage"; value: page.info.storage || "—" }
            InfoRow { shell: page.shell; Layout.fillWidth: true; label: "Displays"; value: page.displays }
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            title: "Desktop stack"
            subtitle: "Current compositor and CHROMA runtime"
            accent: shell.uiPalette[6]

            // Upstream: "Hyprland" (hyprctl version).
            InfoRow { shell: page.shell; Layout.fillWidth: true; label: "Compositor"; value: page.compositor }
            InfoRow { shell: page.shell; Layout.fillWidth: true; label: "Quickshell"; value: page.info.quickshell || "—" }
            InfoRow { shell: page.shell; Layout.fillWidth: true; label: "CHROMA PID"; value: Quickshell.processId.toString() }
            InfoRow { shell: page.shell; Layout.fillWidth: true; label: "Theme"; value: shell.themeName }

            RowLayout {
                Layout.fillWidth: true

                SettingsButton {
                    shell: page.shell
                    label: "Refresh"
                    accent: shell.uiPalette[4]
                    enabled: !infoProcess.running
                    onClicked: page.refresh()
                }

                SettingsButton {
                    shell: page.shell
                    label: "Copy report"
                    accent: shell.uiPalette[3]
                    enabled: !reportProcess.running
                    onClicked: page.copyReport()
                }

                Text {
                    Layout.fillWidth: true
                    visible: page.reportStatus.length > 0
                    text: page.reportStatus
                    color: shell.muted
                    elide: Text.ElideRight
                    font.family: shell.fontFamily
                    font.pixelSize: Math.round(8 * shell.fontScale)
                    font.weight: Font.Bold
                }
            }
        }

        Text {
            visible: page.rawError.length > 0
            Layout.fillWidth: true
            text: page.rawError
            color: shell.error
            wrapMode: Text.WrapAnywhere
            font.family: shell.fontFamily
            font.pixelSize: Math.round(8 * shell.fontScale)
        }
    }
}
