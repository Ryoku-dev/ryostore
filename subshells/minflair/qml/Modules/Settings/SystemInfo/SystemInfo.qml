import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../../Core"
import "../../../Core/Components"
import "../../../Core/Services"
import "../Components"

AppContainer {
    id: root

    property string osName: SystemStats.osName
    property string hostModel: SystemStats.hostModel
    property string kernel: SystemStats.kernel
    property string hostname: SystemStats.hostname
    property string username: SystemStats.username
    property string shell: SystemStats.shell
    property string wm: SystemStats.wm
    property string packages: SystemStats.packages
    property string display: SystemStats.display
    property string cpuModel: SystemStats.cpuModel
    property string cpuCores: SystemStats.cpuCores
    property string memTotal: SystemStats.memTotal
    property string diskTotal: SystemStats.diskTotal
    property string gpuName: SystemStats.gpuName

    // System Overview Hero Card
    Card {
        Layout.fillWidth: true
        contentPadding: Constants.sizeLg
        cardRadius: Constants.sizeSm
        useBorder: true

        RowLayout {
            spacing: Constants.sizeLg

            AnimatedMinflair {
                iconSize: Constants.size5Xl
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Constants.size2Xs

                ThemedText {
                    text: root.username + "@" + root.hostname
                    font.weight: Font.Bold
                    customSize: Constants.sizeMd
                    color: Theme.fg
                }

                ThemedText {
                    text: root.osName + (root.kernel !== "" ? (" (" + root.kernel + ")") : "")
                    customSize: Constants.sizeSm
                    color: Theme.muted
                }

            }

        }

    }

    AppGroup {
        title: "System Information"
        icon: "info"

        InfoRow {
            label: "Minflair"
            value: "v" + Constants.appVersion
        }

        InfoRow {
            label: "Host Model"
            value: root.hostModel
            visible: root.hostModel !== ""
        }

        InfoRow {
            label: "OS"
            value: root.osName
        }

        InfoRow {
            label: "Kernel"
            value: root.kernel
        }

        InfoRow {
            label: "Desktop / WM"
            value: root.wm
        }

        InfoRow {
            label: "Shell"
            value: root.shell
        }

        InfoRow {
            label: "Packages"
            value: root.packages
        }

        InfoRow {
            label: "Display"
            value: root.display
        }

    }

    AppGroup {
        title: "Hardware Specifications"
        icon: "cpu"

        InfoRow {
            label: "Processor"
            value: root.cpuModel
        }

        InfoRow {
            label: "Cores & Threads"
            value: root.cpuCores
        }

        InfoRow {
            label: "Installed Memory"
            value: root.memTotal
        }

        InfoRow {
            label: "Storage (/)"
            value: root.diskTotal
        }

        InfoRow {
            label: "Graphics"
            value: root.gpuName
            visible: root.gpuName !== "" && root.gpuName !== "None"
        }

    }

    AppGroup {
        title: "System Updates"
        icon: "update"

        SettingRowTemplate {
            label: "Update checks"
            description: "Ryoku checks for updates on its own schedule"

            ThemedButton {
                text: "Open"
                onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "updates"])
            }

        }

    }

}
