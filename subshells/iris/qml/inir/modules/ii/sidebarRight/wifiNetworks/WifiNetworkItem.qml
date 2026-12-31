import inir
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.kit
import inir.services
import inir.services.network
import QtQuick
import QtQuick.Layouts

DialogListItem {
    id: root
    required property WifiAccessPoint wifiNetwork
    enabled: !(Network.wifiConnectTarget === root.wifiNetwork && !wifiNetwork?.active)

    active: (wifiNetwork?.askingPassword || wifiNetwork?.active) ?? false
    onClicked: {
        Network.connectToWifiNetwork(wifiNetwork);
    }
    // The keys of what it asks stay in sight.
    onHeightChanged: {
        const view = root.ListView.view
        // Not under the hand of who is already further down the form.
        if (view && root.wifiNetwork?.askingPassword && !(root.wifiNetwork.signIn?.more && view.contentY > root.y))
            view.contentY = Math.max(view.originY - view.topMargin, Math.min(root.y - view.topMargin, Math.max(view.contentY, root.y + root.height + view.bottomMargin - view.height)))
    }

    contentItem: ColumnLayout {
        anchors {
            fill: parent
            topMargin: root.verticalPadding
            bottomMargin: root.verticalPadding
            leftMargin: root.horizontalPadding
            rightMargin: root.horizontalPadding
        }
        spacing: 0

        RowLayout {
            // Name
            spacing: 10
            MaterialSymbol {
                iconSize: Appearance.font.pixelSize.larger
                property int strength: root.wifiNetwork?.strength ?? 0
                text: strength > 80 ? "signal_wifi_4_bar" : strength > 60 ? "network_wifi_3_bar" : strength > 40 ? "network_wifi_2_bar" : strength > 20 ? "network_wifi_1_bar" : "signal_wifi_0_bar"
                color: root.markInk
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                StyledText {
                    Layout.fillWidth: true
                    color: root.ink
                    elide: Text.ElideRight
                    text: root.wifiNetwork?.ssid ?? Translation.tr("Unknown")
                }
                Revealer {
                    vertical: true
                    reveal: root.wifiNetwork?.active ?? false
                    Layout.fillWidth: true
                    StyledText {
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: root.quietInk
                        elide: Text.ElideRight
                        text: {
                            if (!root.wifiNetwork?.active) return "";
                            const details = Network.accessPointDetails(root.wifiNetwork, true).split(" | ").join(" • ");
                            return details.length > 0
                                ? `${Translation.tr("Connected")} • ${details}`
                                : Translation.tr("Connected");
                        }
                    }
                }
            }
            MaterialSymbol {
                visible: (root.wifiNetwork?.isSecure || root.wifiNetwork?.active) ?? false
                text: root.wifiNetwork?.active ? "check" : Network.wifiConnectTarget === root.wifiNetwork ? "settings_ethernet" : "lock"
                iconSize: Appearance.font.pixelSize.larger
                color: root.markInk
            }
        }

        ColumnLayout { // Password
            id: passwordPrompt
            Layout.topMargin: 8
            visible: (root.wifiNetwork?.askingPassword && !root.wifiNetwork?.enterprise) ?? false
            onVisibleChanged: if (visible) { passwordField.forceActiveFocus(); passwordField.selectAll() }

            MaterialTextField {
                id: passwordField
                Layout.fillWidth: true
                placeholderText: Translation.tr("Password")

                // Password
                echoMode: TextInput.Password
                inputMethodHints: Qt.ImhSensitiveData

                onAccepted: {
                    Network.changePassword(root.wifiNetwork, passwordField.text);
                }
                Keys.onEscapePressed: Network.cancelWifi(root.wifiNetwork)
            }

            RowLayout {
                Layout.fillWidth: true

                Item {
                    Layout.fillWidth: true
                }

                DialogButton {
                    buttonText: Translation.tr("Cancel")
                    onClicked: {
                        root.wifiNetwork.askingPassword = false;
                    }
                }

                DialogButton {
                    buttonText: Translation.tr("Connect")
                    onClicked: {
                        Network.changePassword(root.wifiNetwork, passwordField.text);
                    }
                }
            }
        }

        Loader { // Username and password, on an enterprise network
            Layout.fillWidth: true
            Layout.topMargin: 14
            active: (root.wifiNetwork?.askingPassword && root.wifiNetwork?.enterprise) ?? false
            visible: active
            sourceComponent: WifiSignInForm {
                wifiNetwork: root.wifiNetwork
                ink: root.ink
                list: root.ListView.view
            }
        }

        ColumnLayout { // Public wifi login page
            id: publicWifiPortal
            Layout.topMargin: 8
            visible: (root.wifiNetwork?.active && (root.wifiNetwork?.security ?? "").trim().length === 0) ?? false

            RowLayout {
                DialogButton {
                    Layout.fillWidth: true
                    buttonText: Translation.tr("Open network portal")
                    colBackground: Appearance.angelEverywhere ? Appearance.angel.colGlassCard
                        : Appearance.auroraEverywhere ? "transparent" : Appearance.colors.colLayer4
                    colBackgroundHover: Appearance.angelEverywhere ? Appearance.angel.colGlassCardHover
                        : Appearance.auroraEverywhere ? Appearance.aurora.colSubSurfaceHover : Appearance.colors.colLayer4Hover
                    colRipple: Appearance.angelEverywhere ? Appearance.angel.colGlassCardActive
                        : Appearance.auroraEverywhere ? Appearance.aurora.colSubSurfaceActive : Appearance.colors.colLayer4Active
                    onClicked: {
                        Network.openPublicWifiPortal()
                        GlobalStates.sidebarRightOpen = false
                    }
                }
            }
        }

        Item {
            Layout.fillHeight: true
        }
    }
}
