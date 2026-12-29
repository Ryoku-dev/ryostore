pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style

// The VPNs there are, under the Control Center's grid: a tap connects one, leaves it, or gives up while it connects.
// Addresses, devices and exit nodes stay on the VPN card.
ColumnLayout {
    id: root

    readonly property real d: IrisStyle.density
    // Its rows' corner: the plate it lies in sets it, so the rows stay concentric with that plate.
    property real rowRadius: IrisStyle.radiusTile
    spacing: 2 * root.d

    property bool holding: false
    function hold(): void {
        if (root.visible === root.holding) return
        root.holding = root.visible
        if (root.holding) Vpn.keepAlive()
        else Vpn.releaseKeepAlive()
    }
    Component.onCompleted: root.hold()
    onVisibleChanged: root.hold()
    Component.onDestruction: if (root.holding) Vpn.releaseKeepAlive()
    // A file chooser, NetworkManager's editor or a terminal opens with nothing over it.
    Connections {
        target: Vpn
        enabled: root.visible
        function onHandOff(): void { GlobalStates.controlPanelOpen = false }
    }

    component Line: IrisButton {
        Layout.fillWidth: true
        quiet: true
        implicitHeight: Math.round(34 * root.d)
        buttonRadius: root.rowRadius
    }

    IrisText {
        visible: Vpn.choices.length === 0
        Layout.fillWidth: true
        Layout.margins: 10 * root.d
        text: Translation.tr("No VPN yet. Import the .conf or .ovpn file your provider gives you, or install Tailscale.")
        role: IrisText.Meta
        wrapMode: Text.WordWrap
    }
    ListView {
        id: list
        visible: count > 0
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, Math.round(42 * root.d) * 7)
        clip: true
        spacing: 2 * root.d
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel {
            objectProp: "id"
            values: Vpn.choices
        }
        delegate: IrisButton {
            id: row
            required property var modelData
            readonly property bool on: row.modelData.state === "on"
            width: list.width
            quiet: true
            implicitHeight: Math.round(40 * root.d)
            buttonRadius: root.rowRadius
            Accessible.name: row.modelData.name
            Accessible.description: row.modelData.note
            Accessible.checkable: true
            Accessible.checked: row.on
            onClicked: Vpn.choose(row.modelData.id)
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10 * root.d
                anchors.rightMargin: 10 * root.d
                spacing: 10 * root.d
                MaterialSymbol {
                    text: row.modelData.id === "tailscale" ? "hub" : "vpn_key"
                    fill: row.on ? 1 : 0
                    iconSize: Math.round(19 * root.d)
                    color: row.on ? IrisStyle.accent : IrisStyle.text
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: -2
                    IrisText {
                        Layout.fillWidth: true
                        text: row.modelData.name
                        elide: Text.ElideRight
                        color: row.on ? IrisStyle.accent : IrisStyle.text
                    }
                    IrisText {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        text: row.modelData.note
                        color: row.modelData.state === "failed" ? IrisStyle.danger : IrisStyle.textSecondary
                        role: IrisText.Meta
                        elide: Text.ElideRight
                    }
                }
                MaterialSymbol {
                    visible: row.on || row.modelData.state === "busy"
                    text: row.on ? "check" : "close"
                    iconSize: Math.round(17 * root.d)
                    color: row.on ? IrisStyle.accent : IrisStyle.textSecondary
                }
            }
        }
    }
    IrisText {
        visible: Vpn.errorText.length > 0
        Layout.fillWidth: true
        Layout.margins: 10 * root.d
        text: Vpn.errorText
        color: IrisStyle.danger
        role: IrisText.Meta
        wrapMode: Text.WordWrap
        maximumLineCount: 3
        elide: Text.ElideRight
    }
    Line {
        visible: Vpn.needsSecrets && Vpn.failed.length > 0
        text: Translation.tr("Type the password")
        onClicked: Vpn.askSecrets(Vpn.failed)
    }
    Line {
        visible: Vpn.needsTailscaleOperator
        text: Translation.tr("Let me control Tailscale")
        onClicked: Vpn.fixTailscaleOperator()
    }
    Line {
        Layout.topMargin: 2 * root.d
        visible: Vpn.hasNmcli
        text: Translation.tr("Import a file…")
        onClicked: Vpn.chooseProfileFile()
    }
}
