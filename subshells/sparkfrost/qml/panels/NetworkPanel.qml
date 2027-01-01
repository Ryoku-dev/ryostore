pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// Connection details, live throughput, a speed test and DNS presets.
Column {
    id: root

    spacing: Theme.s4

    Watching {
        panel: "network"
        onLooking: on => Net.watch(on)
    }

    PanelHeader {
        width: parent.width
        title: I18n.t("network")

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 6
            height: 6
            radius: 3
            color: Net.connected ? Theme.good : Theme.text3
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: Net.connected ? I18n.t("connected") : I18n.t("disconnected")
            color: Theme.text2
            font.pixelSize: Theme.fsMeta
        }
    }

    Reveal {
        width: root.width
        order: 1

        Column {
            width: parent.width

            InfoRow {
                width: parent.width
                label: I18n.t("type")
                value: Net.type === "wifi" ? "Wi-Fi · " + Privacy.mask(Net.ssid) : (Net.type === "ethernet" ? "Ethernet" : "—")
            }
            InfoRow {
                visible: Net.device !== ""
                width: parent.width
                label: I18n.t("interface")
                value: Privacy.mask(Net.device)
            }
            InfoRow {
                visible: Net.ip !== ""
                width: parent.width
                label: I18n.t("address")
                value: Privacy.mask(Net.ip)
            }
            InfoRow {
                visible: Net.linkSpeed > 0
                width: parent.width
                label: I18n.t("linkSpeed")
                value: Net.linkSpeed >= 1000 ? (Net.linkSpeed / 1000) + " Gbit/s" : Net.linkSpeed + " Mbit/s"
            }
            InfoRow {
                visible: Net.type === "wifi"
                width: parent.width
                label: I18n.t("signal")
                value: Net.signal + "%"
            }
            InfoRow {
                visible: Net.vpns.length > 0
                width: parent.width
                label: I18n.t("vpn")
                value: Privacy.mask(Net.vpns.join(", "))
            }
            InfoRow {
                width: parent.width
                label: I18n.t("traffic")
                value: "↓ " + Sys.formatRate(Sys.rxRate) + "   ↑ " + Sys.formatRate(Sys.txRate)
            }
        }
    }

    Divider {
        width: parent.width
    }

    // ── Speed test
    Reveal {
        width: root.width
        order: 2

        Column {
            width: parent.width
            spacing: Theme.s3

            Item {
                width: parent.width
                height: 32

                Txt {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("speedTest")
                    weight: Font.Medium
                }
                Btn {
                    ends: false
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "gauge"
                    text: Net.testing ? I18n.t("test_" + Net.testStep) : I18n.t("start")
                    enabledState: !Net.testing
                    onClicked: Net.speedTest()
                }
            }

            Row {
                visible: Net.testStep !== "" && Net.testStep !== "error"
                width: parent.width

                Repeater {
                    model: [
                        {
                            label: I18n.t("ping"),
                            value: Net.ping > 0 ? Math.round(Net.ping) + " ms" : "…"
                        },
                        {
                            label: I18n.t("download"),
                            value: Net.down > 0 ? Net.down.toFixed(0) + " Mbit/s" : "…"
                        },
                        {
                            label: I18n.t("upload"),
                            value: Net.up > 0 ? Net.up.toFixed(0) + " Mbit/s" : "…"
                        }
                    ]

                    delegate: Column {
                        required property var modelData
                        width: root.width / 3
                        spacing: 2

                        Txt {
                            text: modelData.label
                            font.pixelSize: Theme.fsMeta
                            color: Theme.text3
                        }
                        Txt {
                            text: modelData.value
                            mono: true
                            font.pixelSize: Theme.fsTitle
                        }
                    }
                }
            }

            Txt {
                visible: Net.testStep === "error"
                text: I18n.t("testFailed")
                color: Theme.text3
                font.pixelSize: Theme.fsMeta
            }
        }
    }

    Divider {
        visible: Net.managed
        width: parent.width
    }

    // ── DNS, which NetworkManager sets
    Reveal {
        visible: Net.managed
        width: root.width
        order: 3

        Column {
            width: parent.width
            spacing: Theme.s3

            Txt {
                text: I18n.t("dns")
                weight: Font.Medium
            }
            Seg {
                width: parent.width
                fill: true
                label: I18n.t("dns")
                options: [
                    {
                        label: "DHCP",
                        value: "dhcp"
                    },
                    {
                        label: "Cloudflare",
                        value: "cloudflare"
                    },
                    {
                        label: "Google",
                        value: "google"
                    },
                    {
                        label: "Quad9",
                        value: "quad9"
                    },
                    {
                        label: I18n.t("custom"),
                        value: "custom"
                    }
                ]
                current: customRow.editing ? "custom" : Net.dnsProvider
                onPicked: v => {
                    if (v === "custom")
                        customRow.editing = true;
                    else {
                        customRow.editing = false;
                        Net.setDns(v);
                    }
                }
            }
            Row {
                id: customRow
                property bool editing: false
                visible: customRow.editing || Net.dnsProvider === "custom"
                Connections {
                    target: ShellState
                    function onOpenPanelChanged() {
                        customRow.editing = false;
                    }
                }
                width: parent.width
                spacing: Theme.s2

                Field {
                    id: customField
                    secret: true
                    width: parent.width - apply.width - Theme.s2
                    text: Net.dnsProvider === "custom" ? Net.dnsServers : ""
                    placeholderText: "1.1.1.1 9.9.9.9"
                    onAccepted: {
                        Net.setDns("custom", text);
                        customRow.editing = false;
                    }
                }
                Btn {
                    ends: false
                    id: apply
                    text: I18n.t("apply")
                    enabledState: Net.dnsOf(customField.text) !== ""
                    onClicked: {
                        Net.setDns("custom", customField.text);
                        customRow.editing = false;
                    }
                }
            }
            Txt {
                text: Net.dnsServers !== "" ? Privacy.mask(Net.dnsServers) : I18n.t("fromRouter")
                mono: true
                color: Theme.text3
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
            text: I18n.t("networkSettings")
            onClicked: {
                ShellState.close();
                Net.openSettings();
            }
        }
    }
}
