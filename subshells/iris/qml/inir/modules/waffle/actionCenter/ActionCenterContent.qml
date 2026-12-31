pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.waffle.looks
import inir.modules.waffle.actionCenter
import inir.modules.waffle.actionCenter.mainPage
import inir.modules.waffle.actionCenter.vpn

WBarAttachedPanelContent {
    id: root
    nativeBackdrop: true
    blurPieces: [mediaPane.blurRegion, mainPane.blurRegion]

    revealFromSides: true
    revealFromLeft: false

    readonly property bool barAtBottom: Config.options?.waffles?.bar?.bottom ?? false
    
    contentItem: ColumnLayout {
        // This somewhat sophisticated anchoring is needed to make opening anim not jump abruptly when stuff appear
        spacing: Looks.dp(12)

        WPane {
            id: mediaPane
            nativeBackdrop: root.nativeBackdrop
            readonly property bool hasActivePlayer: MprisController.activePlayer != null
            visible: hasActivePlayer
            Layout.fillWidth: true
            screenX: root.panelScreenX + root.visualMargin * 2
            screenY: root.panelScreenY + root.visualMargin * 2
            screenWidth: root._screenW
            screenHeight: root._screenH
            contentItem: MediaPaneContent {}
        }
        WPane {
            id: mainPane
            nativeBackdrop: root.nativeBackdrop
            Layout.fillWidth: true
            screenX: root.panelScreenX + root.visualMargin * 2
            screenY: root.panelScreenY + root.visualMargin * 2 + (mediaPane.visible ? mediaPane.height + Looks.dp(12) : 0)
            screenWidth: root._screenW
            screenHeight: root._screenH
            contentItem: WStackView {
                id: stackView
                implicitWidth: initItem.implicitWidth
                implicitHeight: Math.max(initItem.implicitHeight, Math.min(stackView.currentItem?.wantedHeight ?? 0,
                    root._screenH - Looks.dp(72) - (mediaPane.visible ? mediaPane.height + Looks.dp(12) : 0)))

                initialItem: WPanelPageColumn {
                    id: initItem
                    MainPageBody {}
                    WPanelSeparator {}
                    MainPageFooter {}
                }

                Component.onCompleted: {
                    ActionCenterContext.stackView = this;
                    Qt.callLater(stackView.answer)
                }
                Component { id: vpnPage; VpnControl {} }
                function answer(): void {
                    if (ActionCenterContext.page !== "vpn") return
                    ActionCenterContext.page = ""
                    stackView.push(vpnPage)
                }
                Connections {
                    target: ActionCenterContext
                    function onAsked(): void { stackView.answer() }
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.BackButton
                    onClicked: {
                        ActionCenterContext.back();
                    }
                }
            }
        }
    }
}
