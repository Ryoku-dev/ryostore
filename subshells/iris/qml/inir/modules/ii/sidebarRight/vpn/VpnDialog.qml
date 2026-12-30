pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import inir
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.kit
import inir.services

// The connections there are: NetworkManager's profiles and Tailscale, each a press away.
WindowDialog {
    id: root
    backgroundHeight: 450

    readonly property real bleed: Appearance.angelEverywhere ? Appearance.angel.roundingNormal
        : Appearance.inirEverywhere ? Appearance.inir.roundingNormal : Appearance.rounding.large

    Component.onCompleted: Vpn.keepAlive()
    Component.onDestruction: Vpn.releaseKeepAlive()
    // A file chooser, NetworkManager's editor or a terminal opens with nothing over it.
    Connections {
        target: Vpn
        function onHandOff(): void { GlobalStates.sidebarRightOpen = false }
    }

    WindowDialogTitle { text: Translation.tr("VPN") }
    Item {
        Layout.fillWidth: true
        Layout.topMargin: -8
        Layout.bottomMargin: -8
        Layout.leftMargin: -root.bleed
        Layout.rightMargin: -root.bleed
        implicitHeight: Math.max(1, progress.implicitHeight)
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            height: 1
            visible: !Vpn.moving
            color: Appearance.colors.colOutlineVariant
        }
        StyledIndeterminateProgressBar {
            id: progress
            anchors.left: parent.left
            anchors.right: parent.right
            visible: Vpn.moving !== null
        }
    }
    StyledListView {
        id: list
        visible: Vpn.choices.length > 0
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.topMargin: -8
        Layout.bottomMargin: -16
        topMargin: 8
        bottomMargin: 8
        // The words of a failure take their room from the list: the row they are about stays in sight.
        onHeightChanged: {
            const at = Vpn.choices.findIndex(entry => entry.id === Vpn.failed)
            if (at >= 0) list.positionViewAtIndex(at, ListView.Contain)
        }
        Layout.leftMargin: 8 - root.bleed
        Layout.rightMargin: 8 - root.bleed
        clip: true
        spacing: 4
        animateAppearance: false
        model: ScriptModel {
            objectProp: "id"
            values: Vpn.choices
        }
        delegate: VpnItem {
            required property var modelData
            entry: modelData
            width: ListView.view.width
        }
    }
    ColumnLayout {
        visible: Vpn.choices.length === 0
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 6
        Item { Layout.fillHeight: true }
        MascotImage {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 100
            Layout.preferredHeight: 100
            pose: "network-offline"
            surface: "wifi"
            fallbackSurface: "emptyStates"
        }
        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: Translation.tr("No VPN yet. Import the .conf or .ovpn file your provider gives you, or install Tailscale.")
            font.pixelSize: Appearance.font.pixelSize.small
            color: Appearance.colMetadataText
        }
        Item { Layout.fillHeight: true }
    }
    ColumnLayout {
        visible: Vpn.errorText.length > 0
        Layout.fillWidth: true
        Layout.topMargin: 16
        spacing: 4
        StyledText {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            maximumLineCount: 4
            elide: Text.ElideRight
            text: Vpn.errorText
            font.pixelSize: Appearance.font.pixelSize.small
            color: Appearance.colors.colError
        }
        DialogButton {
            visible: Vpn.needsSecrets && Vpn.failed.length > 0
            Layout.leftMargin: -padding
            buttonText: Translation.tr("Type the password")
            onClicked: Vpn.askSecrets(Vpn.failed)
        }
        DialogButton {
            visible: Vpn.needsTailscaleOperator
            Layout.leftMargin: -padding
            buttonText: Translation.tr("Let me control Tailscale")
            onClicked: Vpn.fixTailscaleOperator()
        }
    }
    WindowDialogSeparator {}
    WindowDialogButtonRow {
        DialogButton {
            visible: Vpn.hasNmcli
            buttonText: Translation.tr("Import a file…")
            onClicked: Vpn.chooseProfileFile()
        }
        Item { Layout.fillWidth: true }
        DialogButton {
            buttonText: Translation.tr("Done")
            onClicked: root.dismiss()
        }
    }
}
