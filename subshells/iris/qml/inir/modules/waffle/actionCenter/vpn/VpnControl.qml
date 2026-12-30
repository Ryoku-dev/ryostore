pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.waffle.looks
import inir.modules.waffle.actionCenter
import inir.modules.waffle.state

Item {
    id: root

    Component.onCompleted: Vpn.keepAlive()
    Component.onDestruction: Vpn.releaseKeepAlive()
    // A file chooser, NetworkManager's editor or a terminal opens with nothing over it.
    Connections {
        target: Vpn
        function onHandOff(): void { WaffleState.actionCenterOpen = false }
    }

    WPanelPageColumn {
        anchors.fill: parent

        BodyRectangle {
            implicitHeight: 400
            implicitWidth: 50

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 4
                spacing: 4

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    HeaderRow {
                        Layout.fillWidth: true
                        title: Translation.tr("VPN")
                    }
                    FadeLoader {
                        Layout.leftMargin: -4
                        Layout.rightMargin: -4
                        Layout.fillWidth: true
                        // Its room is kept: the rows stay still under the pointer.
                        Layout.preferredHeight: 3
                        shown: Vpn.moving !== null
                        visible: true
                        sourceComponent: WIndeterminateProgressBar {}
                    }
                }
                LInfoBar {
                    Layout.fillWidth: true
                    Layout.leftMargin: 8
                    Layout.rightMargin: 8
                    // A connection's own failure is told in its row.
                    visible: Vpn.errorText.length > 0 && (Vpn.failed.length === 0 || Vpn.needsTailscaleOperator)
                    severity: "critical"
                    text: Vpn.errorText
                    actionText: Vpn.needsTailscaleOperator ? Translation.tr("Let me control Tailscale") : ""
                    onAction: Vpn.fixTailscaleOperator()
                }
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    StyledListView {
                        id: list
                        anchors.fill: parent
                        // A row that opens to tell its failure is brought into sight whole.
                        onContentHeightChanged: {
                            const at = Vpn.choices.findIndex(entry => entry.id === Vpn.failed)
                            if (at >= 0) list.positionViewAtIndex(at, ListView.Contain)
                        }
                        animateAppearance: false
                        clip: true
                        spacing: 4
                        model: ScriptModel {
                            objectProp: "id"
                            values: Vpn.choices
                        }
                        delegate: WVpnItem {
                            required property var modelData
                            entry: modelData
                            width: ListView.view.width
                        }
                    }
                    LEmpty {
                        anchors.centerIn: parent
                        visible: Vpn.choices.length === 0
                        icon: "globe-shield"
                        title: Translation.tr("No profiles")
                        note: Translation.tr("No VPN yet. Import the .conf or .ovpn file your provider gives you, or install Tailscale.")
                    }
                }
            }
        }

        WPanelSeparator {}

        FooterRectangle {
            FooterMoreButton {
                anchors {
                    verticalCenter: parent.verticalCenter
                    left: parent.left
                }
                visible: Vpn.hasNmcli
                text: Translation.tr("Import a file…")
                onClicked: Vpn.chooseProfileFile()
            }
        }
    }
}
