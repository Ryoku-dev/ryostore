import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.services.network
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.waffle.looks
import inir.modules.waffle.actionCenter

ExpandableChoiceButton {
    id: root
    required property WifiAccessPoint wifiNetwork
    readonly property bool asking: root.wifiNetwork?.askingPassword ?? false
    readonly property bool enterprise: root.wifiNetwork?.enterprise ?? false
    readonly property bool connecting: root.wifiNetwork !== null && Network.wifiConnectTarget === root.wifiNetwork
    onAskingChanged: if (root.asking) root.expanded = true
    // Escape puts away what it asks, and the panel stays.
    Keys.onEscapePressed: event => {
        event.accepted = root.asking
        if (!root.asking) return
        Network.cancelWifi(root.wifiNetwork)
        root.forceActiveFocus()
    }
    // The keys of what it asks stay in sight.
    onHeightChanged: {
        const view = root.ListView.view
        // Not under the hand of who is already further down the form.
        if (view && root.asking && !(root.wifiNetwork.signIn?.more && view.contentY > root.y))
            view.contentY = Math.max(view.originY, Math.min(root.y, Math.max(view.contentY, root.y + root.height - view.height)))
    }

    function connect(): void {
        if (!root.asking) Network.connectToWifiNetwork(root.wifiNetwork)
        else if (root.enterprise) Network.signIn(root.wifiNetwork)
        else Network.changePassword(root.wifiNetwork, password.input.text)
    }

    contentItem: RowLayout {
        id: contentItem
        spacing: 12

        FluentIcon { // Duotone hack
            Layout.bottomMargin: 2
            Layout.alignment: Qt.AlignTop
            property int strength: root.wifiNetwork?.strength ?? 0
            icon: "wifi-1"
            filled: false
            implicitSize: 30
            color: Looks.colors.inactiveIcon

            FluentIcon { // Signal
                property int strength: root.wifiNetwork?.strength ?? 0
                icon: WIcons.wifiIconForStrength(strength)
                filled: false
                implicitSize: 30

                FluentIcon { // Security
                    anchors {
                        right: parent.right
                        bottom: parent.bottom
                    }
                    visible: root?.wifiNetwork?.isSecure ?? false
                    icon: "lock-closed"
                    filled: true
                    implicitSize: 14           
                }
            }
        }

        ColumnLayout {
            Layout.topMargin: statusText.visible ? 4 : 7
            Layout.bottomMargin: 4
            Layout.alignment: Qt.AlignTop
            Layout.fillWidth: true
            spacing: 1

            Behavior on Layout.topMargin {
                animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.medium : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
            }

            WText { // Network name
                Layout.fillWidth: true
                elide: Text.ElideRight
                font.pixelSize: Looks.font.pixelSize.large
                text: root.wifiNetwork?.ssid ?? Translation.tr("Unknown")
            }
            WText { // Status
                id: statusText
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: {
                    if (root.connecting) return Translation.tr("Connecting…")
                    if (!root.wifiNetwork?.active)
                        return root.wifiNetwork?.isSecure ? Translation.tr("Secured") : Translation.tr("Not secured");
                    const details = Network.accessPointDetails(root.wifiNetwork);
                    return details.length > 0
                        ? `${Translation.tr("Connected")} · ${details}`
                        : Translation.tr("Connected");
                }
                font.pixelSize: Looks.font.pixelSize.large
                color: Looks.colors.subfg
                visible: root.wifiNetwork?.active || root.expanded || root.connecting
                Behavior on opacity {
                    animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.normal : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
                }
            }

            LField {
                id: password
                Layout.fillWidth: true
                Layout.topMargin: 6
                visible: root.expanded && root.asking && !root.enterprise
                secret: true
                placeholder: Translation.tr("Password")
                onVisibleChanged: if (visible) { clear(); take() }
                onEntered: root.connect()
            }
            Loader {
                Layout.fillWidth: true
                Layout.topMargin: 6
                active: root.asking && root.enterprise
                visible: active && root.expanded
                sourceComponent: WWifiSignInForm {
                    network: root.wifiNetwork
                    list: root.ListView.view
                    onSubmitted: root.connect()
                }
            }
            RowLayout {
                Layout.topMargin: root.asking ? 6 : 0
                Layout.alignment: Qt.AlignRight
                visible: root.expanded
                spacing: 6
                WButton {
                    visible: root.asking
                    horizontalAlignment: Text.AlignHCenter
                    colBackground: Looks.colors.bg2
                    colBackgroundHover: Looks.colors.bg2Hover
                    colBackgroundActive: Looks.colors.bg2Active
                    implicitHeight: 30
                    text: Translation.tr("Cancel")
                    onClicked: Network.cancelWifi(root.wifiNetwork)
                }
                WButton {
                    horizontalAlignment: Text.AlignHCenter
                    enabled: !root.connecting && (!root.asking || (root.enterprise ? root.wifiNetwork?.signIn?.ready ?? false : password.input.text.length > 0))
                    checked: enabled && !(root.wifiNetwork?.active ?? false)
                    colBackground: Looks.colors.bg2
                    colBackgroundHover: Looks.colors.bg2Hover
                    colBackgroundActive: Looks.colors.bg2Active
                    implicitHeight: 30
                    implicitWidth: root.asking ? 96 : 148
                    text: root.wifiNetwork?.active ? Translation.tr("Disconnect") : Translation.tr("Connect")

                    onClicked: {
                        if (root.wifiNetwork?.active) {
                            Network.disconnectWifiNetwork();
                        } else {
                            root.connect();
                        }
                    }
                }
            }
        }
    }
}
