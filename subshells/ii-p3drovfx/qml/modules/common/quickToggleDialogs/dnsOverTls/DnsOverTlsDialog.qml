import "../../../.."
import "../../../../services"
import "../.."
import "../../widgets"
import "../../functions"
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

WindowDialog {
    id: root
    backgroundWidth: 420

    readonly property var options: Config.options.dnsOverTls
    readonly property bool customPreset: root.options.preset === "custom"
    readonly property bool addressValid: root.options.serverAddress.trim().length > 0

    Component.onCompleted: DnsOverTls.refresh()

    function selectPreset(key: string): void {
        if (key === "custom") {
            root.options.preset = "custom";
        } else {
            DnsOverTls.applyPreset(key);
        }
        if (DnsOverTls.active)
            DnsOverTls.applyNow();
    }

    WindowDialogTitle {
        text: Translation.tr("Encrypted DNS")
    }

    WindowDialogParagraph {
        Layout.fillWidth: true
        text: Translation.tr("Sends DNS queries over TLS so the network can't read or tamper with them.")
    }

    WindowDialogParagraph {
        Layout.fillWidth: true
        text: Translation.tr("Your system may ask you to authorize DNS changes.")
    }

    WindowDialogSectionHeader {
        text: Translation.tr("Server")
    }

    WindowDialogSeparator {
        Layout.topMargin: -22
        Layout.leftMargin: 0
        Layout.rightMargin: 0
    }

    Column {
        id: presetColumn
        spacing: 2
        Layout.topMargin: -16
        Layout.fillWidth: true

        Repeater {
            model: DnsOverTls.presets

            // Clicking a RadioButton overwrites `checked` imperatively, so exclusion
            // is driven by the config value and the binding is restored afterwards.
            delegate: StyledRadioButton {
                id: presetButton
                required property var modelData
                anchors {
                    left: parent?.left
                    right: parent?.right
                }
                autoExclusive: false
                description: modelData.label
                checked: root.options.preset === modelData.key
                onClicked: {
                    root.selectPreset(modelData.key);
                    presetButton.checked = Qt.binding(() => root.options.preset === presetButton.modelData.key);
                }
            }
        }

        StyledRadioButton {
            id: customButton
            anchors {
                left: parent?.left
                right: parent?.right
            }
            autoExclusive: false
            description: Translation.tr("Custom")
            checked: root.customPreset
            onClicked: {
                root.selectPreset("custom");
                customButton.checked = Qt.binding(() => root.customPreset);
            }
        }
    }

    FadeLoader {
        Layout.fillWidth: true
        shown: root.customPreset

        sourceComponent: ColumnLayout {
            spacing: 8

            MaterialTextField {
                Layout.fillWidth: true
                placeholderText: Translation.tr("Server address")
                text: root.options.serverAddress
                error: text.trim().length === 0
                onEditingFinished: root.options.serverAddress = text.trim()
            }

            MaterialTextField {
                Layout.fillWidth: true
                placeholderText: Translation.tr("Fallback address (optional)")
                text: root.options.fallbackAddress
                onEditingFinished: root.options.fallbackAddress = text.trim()
            }

            MaterialTextField {
                Layout.fillWidth: true
                placeholderText: Translation.tr("TLS server name, e.g. dns.adguard-dns.com")
                text: root.options.serverName
                onEditingFinished: root.options.serverName = text.trim()
            }
        }
    }

    WindowDialogSectionHeader {
        text: Translation.tr("Behavior")
    }

    WindowDialogSeparator {
        Layout.topMargin: -22
        Layout.leftMargin: 0
        Layout.rightMargin: 0
    }

    Column {
        spacing: 4
        Layout.topMargin: -16
        Layout.fillWidth: true

        ConfigSwitch {
            anchors {
                left: parent.left
                right: parent.right
            }
            iconSize: Appearance.font.pixelSize.larger
            buttonIcon: "lock"
            text: Translation.tr("Strict mode")
            checked: root.options.strict
            onCheckedChanged: {
                if (checked === root.options.strict)
                    return;
                root.options.strict = checked;
                if (DnsOverTls.active)
                    DnsOverTls.applyNow();
            }
        }

        ConfigSwitch {
            anchors {
                left: parent.left
                right: parent.right
            }
            iconSize: Appearance.font.pixelSize.larger
            buttonIcon: "alt_route"
            text: Translation.tr("Route every domain")
            checked: root.options.routeAllQueries
            onCheckedChanged: {
                if (checked === root.options.routeAllQueries)
                    return;
                root.options.routeAllQueries = checked;
                if (DnsOverTls.active)
                    DnsOverTls.applyNow();
            }
        }

        ConfigSwitch {
            anchors {
                left: parent.left
                right: parent.right
            }
            iconSize: Appearance.font.pixelSize.larger
            buttonIcon: "autorenew"
            text: Translation.tr("Reapply after network changes")
            checked: root.options.reapplyOnNetworkChange
            onCheckedChanged: root.options.reapplyOnNetworkChange = checked
        }
    }

    WindowDialogParagraph {
        Layout.fillWidth: true
        Layout.topMargin: -8
        text: Translation.tr("Strict mode never falls back to unencrypted DNS — turn it off on networks with a sign-in page, which need plain DNS to show the portal. These settings only last until the connection is reconfigured, so they are put back automatically.")
    }

    WindowDialogParagraph {
        Layout.fillWidth: true
        Layout.topMargin: 4
        text: !DnsOverTls.resolvedAvailable ? Translation.tr("systemd-resolved isn't running, so encrypted DNS can't be set up.") : !DnsOverTls.available ? Translation.tr("No active network connection.") : DnsOverTls.active ? Translation.tr("Active on %1 — %2, %3").arg(DnsOverTls.link).arg(DnsOverTls.statusText).arg(DnsOverTls.activeServers) : Translation.tr("Inactive on %1 — currently using %2").arg(DnsOverTls.link).arg(DnsOverTls.activeServers)
    }

    WindowDialogButtonRow {
        Layout.fillWidth: true

        Item {
            Layout.fillWidth: true
        }

        DialogButton {
            buttonText: DnsOverTls.active ? Translation.tr("Turn off") : Translation.tr("Turn on")
            enabled: DnsOverTls.available && !DnsOverTls.busy && (DnsOverTls.active || root.addressValid)
            colText: enabled ? Appearance.colors.colPrimary : Appearance.m3colors.m3outline
            onClicked: DnsOverTls.toggle()
        }

        DialogButton {
            buttonText: Translation.tr("Done")
            onClicked: root.dismiss()
        }
    }
}
