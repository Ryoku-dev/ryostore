pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// Processor load and every temperature against its own limit.
Column {
    id: root

    spacing: Theme.s4

    // Nothing here tells its temperature (a virtual machine, or no lm_sensors).
    readonly property bool blank: Thermals.cpu <= 0 && !(Gpu.available && Gpu.temp > 0) && root.drives.length === 0

    Watching {
        panel: "thermals"
        onLooking: on => {
            Thermals.watch(on);
            Storage.inspect(on);
        }
    }

    // Every drive that tells its temperature, by its own name; where none can
    // be told apart, the bare sensors.
    readonly property var drives: {
        const own = Storage.drives.filter(d => (Storage.states[d.name]?.temp ?? 0) > 0).map(d => {
            const s = Storage.states[d.name];
            const age = s.seen > 0 ? Math.round(Date.now() / 60000 - s.seen / 60) : 0;
            return {
                name: d.short + " · " + (d.isRoot ? I18n.t("systemDrive") : Storage.title(d)),
                value: s.temp,
                limit: s.limit,
                // A disk at rest is not woken to be asked.
                old: age > 20 ? I18n.t("measuredAgo").arg(age < 120 ? age + " min" : Math.round(age / 60) + " h") : ""
            };
        });
        return own.length > 0 ? own : Thermals.drives;
    }

    PanelHeader {
        width: parent.width
        title: I18n.t("thermals")
    }

    Reveal {
        width: root.width
        order: 1

        MeterRow {
            width: parent.width
            label: I18n.t("cpuLoad")
            value: Math.round(Sys.cpu * 100) + "%"
            ratio: Sys.cpu
        }
    }

    Divider {
        width: parent.width
    }

    Reveal {
        visible: Thermals.cpu > 0
        width: root.width
        order: 2

        MeterRow {
            width: parent.width
            label: I18n.t("cpu") + (Thermals.cpuLabel !== "" ? " · " + Thermals.cpuLabel : "")
            value: Math.round(Thermals.cpu) + " °C"
            note: I18n.t("limit") + " " + Math.round(Thermals.cpuLimit) + " °C"
            ratio: Thermals.cpu / Thermals.cpuLimit
            level: Theme.severity(Thermals.cpu, Thermals.cpuLimit)
        }
    }
    Reveal {
        visible: Gpu.available && Gpu.temp > 0
        width: root.width
        order: 3

        MeterRow {
            width: parent.width
            label: I18n.t("gpu") + (Gpu.name !== "" ? " · " + Gpu.name : "")
            value: Math.round(Gpu.temp) + " °C"
            note: I18n.t("limit") + " " + Math.round(Gpu.tempLimit) + " °C"
            ratio: Gpu.temp / Gpu.tempLimit
            level: Theme.severity(Gpu.temp, Gpu.tempLimit)
        }
    }
    Repeater {
        model: root.drives.length

        delegate: MeterRow {
            required property int index
            readonly property var modelData: root.drives[index] ?? ({
                    name: "",
                    value: 0,
                    limit: 1
                })
            width: root.width
            label: modelData.name
            value: Math.round(modelData.value) + " °C"
            note: (modelData.old ? modelData.old + " · " : "") + I18n.t("limit") + " " + Math.round(modelData.limit) + " °C"
            ratio: modelData.value / modelData.limit
            level: Theme.severity(modelData.value, modelData.limit)
        }
    }

    Reveal {
        visible: root.blank
        width: root.width
        order: 4

        Txt {
            width: parent.width
            wrapMode: Text.Wrap
            text: I18n.t("noSensors")
            color: Theme.text3
            font.pixelSize: Theme.fsMeta
        }
    }

    Divider {
        width: parent.width
    }

    Reveal {
        width: root.width
        order: 5

        Item {
            width: parent.width
            height: 32

            Txt {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("barSensor")
                color: Theme.text2
            }
            Seg {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                label: I18n.t("barSensor")
                options: [
                    {
                        label: I18n.t("cpu"),
                        value: "cpu"
                    },
                    {
                        label: I18n.t("gpu"),
                        value: "gpu"
                    },
                    {
                        label: "NVMe",
                        value: "nvme"
                    }
                ].filter(o => o.value === "cpu" || o.value === Settings.o.tempSensor || (o.value === "gpu" ? Gpu.available && Gpu.temp > 0 : Thermals.drives.length > 0))
                current: Settings.o.tempSensor
                onPicked: v => Settings.o.tempSensor = v
            }
        }
    }
}
