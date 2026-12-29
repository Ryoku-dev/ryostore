pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// How full the battery is and for how long, and how hard the machine works.
Column {
    id: root

    spacing: Theme.s4

    PanelHeader {
        width: parent.width
        title: I18n.t("battery")

        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: Battery.stateText
            color: Theme.text2
            font.pixelSize: Theme.fsMeta
        }
    }
    Reveal {
        width: root.width
        order: 1

        Column {
            width: parent.width
            spacing: Theme.s3

            Txt {
                text: Battery.percent + "%"
                font.pixelSize: 44
                font.weight: Font.Light
                color: Battery.level > 0 ? Theme.severityColor(Battery.level) : Theme.text1
            }
            Meter {
                width: parent.width
                ratio: Battery.share
                level: Battery.level
            }
        }
    }
    Reveal {
        width: root.width
        order: 2

        Column {
            width: parent.width

            InfoRow {
                visible: Battery.seconds > 0 && !Battery.full
                width: parent.width
                label: I18n.t(Battery.charging ? "batToFull" : "batLeft")
                value: Sys.formatUptime(Battery.seconds)
            }
            InfoRow {
                visible: Battery.watts > 0
                width: parent.width
                label: I18n.t("batRate")
                value: Battery.watts.toFixed(1) + " W"
            }
            InfoRow {
                visible: Battery.health > 0
                width: parent.width
                label: I18n.t("batHealth")
                value: Math.round(Battery.health) + "%"
            }
        }
    }
    Divider {
        visible: Battery.profiles
        width: parent.width
    }
    Reveal {
        visible: Battery.profiles
        width: root.width
        order: 3

        Column {
            width: parent.width
            spacing: Theme.s3

            Txt {
                text: I18n.t("powerProfile")
                weight: Font.Medium
            }
            Seg {
                width: parent.width
                fill: true
                label: I18n.t("powerProfile")
                options: ["saver", "balanced", "performance"].filter(k => k !== "performance" || Battery.faster).map(k => ({
                            label: I18n.t("pp_" + k),
                            value: k
                        }))
                current: Battery.profile
                onPicked: v => Battery.setProfile(v)
            }
        }
    }
}
