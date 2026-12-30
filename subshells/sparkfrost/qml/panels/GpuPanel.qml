import QtQuick
import Quickshell
import "../common"
import "../services"

// Graphics card: load, then the figures that matter, then btop.
Column {
    id: root

    spacing: Theme.s4

    Watching {
        panel: "gpu"
        onLooking: on => Gpu.watch(on)
    }

    PanelHeader {
        width: parent.width
        title: I18n.t("gpuTitle")
    }

    Reveal {
        width: root.width
        order: 1

        Txt {
            width: parent.width
            text: Gpu.available ? (Gpu.name || "NVIDIA") + (Gpu.asleep ? " · " + I18n.t("gpuAsleep") : "") : I18n.t("noGpu")
            weight: Font.Medium
            color: Gpu.available ? Theme.text1 : Theme.text3
        }
    }

    Reveal {
        visible: Gpu.available
        width: root.width
        order: 2

        MeterRow {
            width: parent.width
            label: I18n.t("load")
            value: Math.round(Gpu.util * 100) + "%"
            ratio: Gpu.util
        }
    }

    Reveal {
        visible: Gpu.available
        width: root.width
        order: 3

        Column {
            width: parent.width

            InfoRow {
                visible: Gpu.temp > 0
                width: parent.width
                label: I18n.t("temperature")
                value: Math.round(Gpu.temp) + " °C"
                valueColor: Theme.severity(Gpu.temp, Gpu.tempLimit) > 0 ? Theme.severityColor(Theme.severity(Gpu.temp, Gpu.tempLimit)) : Theme.text1
            }
            InfoRow {
                visible: Gpu.memTotal > 0
                width: parent.width
                label: I18n.t("vram")
                value: Gpu.memTotal > 0 ? (Gpu.memUsed / 1024).toFixed(1) + " / " + (Gpu.memTotal / 1024).toFixed(1) + " GiB" : "—"
            }
            InfoRow {
                visible: Gpu.clock > 0
                width: parent.width
                label: I18n.t("clock")
                value: Math.round(Gpu.clock) + " MHz"
            }
            InfoRow {
                visible: Gpu.power > 0
                width: parent.width
                label: I18n.t("power")
                value: Math.round(Gpu.power) + (Gpu.powerLimit > 0 ? " / " + Math.round(Gpu.powerLimit) : "") + " W"
            }
            InfoRow {
                visible: Gpu.fan >= 0 || Gpu.pstate !== ""
                width: parent.width
                label: I18n.t("fanState")
                value: (Gpu.fan >= 0 ? Math.round(Gpu.fan) + "%" : "—") + (Gpu.pstate !== "" ? " · " + Gpu.pstate : "")
            }
            InfoRow {
                visible: Gpu.driver !== ""
                width: parent.width
                label: I18n.t("driver")
                value: Gpu.driver
            }
        }
    }

    Reveal {
        width: root.width
        order: 4

        Btn {
            ends: false
            width: parent.width
            size: 40
            icon: "terminal"
            text: I18n.t("openBtop")
            onClicked: {
                ShellState.close();
                Quickshell.execDetached(Session.inTerminal(["sh", "-c", "for t in btop nvtop htop top; do command -v $t >/dev/null 2>&1 && exec $t; done"]));
            }
        }
    }
}
