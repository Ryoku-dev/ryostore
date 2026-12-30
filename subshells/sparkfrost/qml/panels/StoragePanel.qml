pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// Memory first, then every drive: how full, how busy, what is free, what it
// reads and writes right now, and how warm it is.
Column {
    id: root

    spacing: Theme.s4

    Watching {
        panel: "storage"
        onLooking: on => Storage.inspect(on)
    }

    PanelHeader {
        width: parent.width
        title: I18n.t("storage")
        note: Storage.drives.length > 0 ? Storage.drives.length + " " + I18n.t("drives") : ""
    }

    // ── Memory
    Reveal {
        width: root.width
        order: 1

        Column {
            width: parent.width
            spacing: Theme.s2

            MeterRow {
                width: parent.width
                label: I18n.t("memory")
                value: Math.round(Sys.memRatio * 100) + "%"
                ratio: Sys.memRatio
            }
            Figures {
                width: parent.width
                used: Sys.memUsed
                free: Sys.memTotal - Sys.memUsed
                total: Sys.memTotal
            }
            Txt {
                visible: Sys.swapTotal > 0
                text: I18n.t("swap") + "  " + Sys.formatBytes(Sys.swapUsed, true) + " / " + Sys.formatBytes(Sys.swapTotal, true)
                color: Theme.text3
            }
        }
    }

    // By place, not by the list: a new reading keeps the rows and their meters.
    Repeater {
        model: Storage.drives.length

        delegate: Column {
            id: drive
            required property int index
            readonly property var info: Storage.drives[drive.index] ?? ({})
            readonly property var state_: Storage.states[drive.info.name] ?? ({})
            readonly property var load: Storage.loads[drive.info.name] ?? null
            readonly property bool mounted: (drive.info.total ?? 0) > 0
            readonly property int heat: drive.state_.temp > 0 ? Theme.severity(drive.state_.temp, drive.state_.limit) : 0
            readonly property real half: (drive.width - Theme.s4) / 2
            width: root.width
            spacing: Theme.s2

            Divider {
                width: parent.width
            }

            Item {
                width: parent.width
                height: 20

                Icon {
                    id: mark
                    anchors.verticalCenter: parent.verticalCenter
                    name: "drive"
                    size: 16
                    color: Theme.gold
                }
                Txt {
                    id: kind
                    anchors.left: mark.right
                    anchors.leftMargin: Theme.s2
                    anchors.verticalCenter: parent.verticalCenter
                    text: drive.info.short ?? ""
                    color: Theme.gold
                    weight: Font.DemiBold
                }
                Txt {
                    anchors.left: kind.right
                    anchors.leftMargin: Theme.s2
                    anchors.right: size.left
                    anchors.rightMargin: Theme.s2
                    anchors.verticalCenter: parent.verticalCenter
                    text: (drive.info.isRoot ? I18n.t("systemDrive") + " · " : "") + Storage.title(drive.info)
                    weight: Font.Medium
                }
                Txt {
                    id: size
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: Sys.formatBytes(drive.info.size ?? 0, false)
                    color: Theme.text2
                }
            }
            Txt {
                visible: text !== ""
                width: parent.width
                // One that is not in use says so, and is done in two lines.
                text: [Storage.title(drive.info) !== drive.info.model ? drive.info.model : "", drive.info.fs, Privacy.on ? "" : (drive.info.mounts ?? []).join(", "), drive.mounted ? "" : I18n.t("notMounted"), !drive.mounted && drive.state_.temp > 0 ? Math.round(drive.state_.temp) + " °C" : "", !drive.mounted && drive.state_.failing ? I18n.t("driveFailing") : ""].filter(s => s).join(" · ")
                color: !drive.mounted && drive.state_.failing ? Theme.severityColor(2) : Theme.text3
            }
            Row {
                visible: drive.mounted
                spacing: Theme.s4

                Column {
                    width: drive.half
                    spacing: 2

                    MeterRow {
                        width: parent.width
                        label: I18n.t("full")
                        value: drive.info.percent > 0 && drive.info.percent < 1 ? "<1%" : Math.round(drive.info.percent) + "%"
                        ratio: drive.info.percent / 100
                        level: Theme.severity(drive.info.used, drive.info.total)
                        words: false
                    }
                    Txt {
                        width: parent.width
                        text: Sys.formatBytes(drive.info.used, true) + " / " + Sys.formatBytes(drive.info.total, true)
                        font.pixelSize: Theme.fsMeta
                        color: Theme.text3
                    }
                }
                Column {
                    width: drive.half
                    spacing: 2

                    MeterRow {
                        width: parent.width
                        label: I18n.t("busy")
                        value: drive.load ? Math.round(drive.load.busy * 100) + "%" : "–"
                        ratio: drive.load?.busy ?? 0
                    }
                    Txt {
                        width: parent.width
                        text: drive.state_.failing ? I18n.t("driveFailing") : (drive.state_.hours > 0 ? I18n.t("driveHours").arg(drive.state_.hours) : " ")
                        mono: !drive.state_.failing
                        font.pixelSize: Theme.fsMeta
                        color: drive.state_.failing ? Theme.severityColor(2) : Theme.text3
                    }
                }
            }
            Facts {
                visible: drive.mounted
                width: parent.width
                facts: [
                    {
                        label: I18n.t("free"),
                        value: Sys.formatBytes(drive.info.free, true)
                    },
                    {
                        label: I18n.t("diskRead"),
                        value: drive.load ? Sys.formatRate(drive.load.read) : "–"
                    },
                    {
                        label: I18n.t("diskWrite"),
                        value: drive.load ? Sys.formatRate(drive.load.write) : "–"
                    },
                    {
                        label: I18n.t("diskTemp"),
                        value: drive.state_.temp > 0 ? Math.round(drive.state_.temp) + " °C" : "–",
                        level: drive.heat
                    }
                ]
            }
        }
    }

    // Figures side by side, each under its name.
    component Facts: Row {
        id: facts_
        property var facts: []

        Repeater {
            model: facts_.facts.length

            delegate: Column {
                id: fact
                required property int index
                readonly property var it: facts_.facts[fact.index] ?? ({})
                width: facts_.width / facts_.facts.length
                spacing: 2

                Txt {
                    width: parent.width - 4
                    text: fact.it.label ?? ""
                    font.pixelSize: Theme.fsMeta
                    color: Theme.text3
                }
                Txt {
                    width: parent.width - 4
                    text: fact.it.value ?? ""
                    color: fact.it.level > 0 ? Theme.severityColor(fact.it.level) : Theme.text1
                }
            }
        }
    }

    component Figures: Facts {
        id: figures
        property real used: 0
        property real free: 0
        property real total: 0
        facts: [
            {
                label: I18n.t("used"),
                value: Sys.formatBytes(figures.used, true)
            },
            {
                label: I18n.t("free"),
                value: Sys.formatBytes(figures.free, true)
            },
            {
                label: I18n.t("total"),
                value: Sys.formatBytes(figures.total, true)
            }
        ]
    }
}
