/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../primitives"
import "../../services"

// Authentic Windose 20 Login Screen (inspired by login.png & bg_boot_en.png)
FocusScope {
    id: lockView

    property var targetScreen: null
    property bool live: true
    property string userName: Settings.userName
    property string avatarSource: ""
    property bool fingerprintAvailable: false
    property bool authenticating: false
    property bool unlocked: false
    property string errorText: ""
    property int errorNonce: 0

    signal submitPassword(string password)

    function focusInput() {
        pwdInput.forceInputFocus();
    }

    onErrorNonceChanged: {
        if (errorNonce > 0 && !Motion.reducedMotion) shakeAnim.restart();
    }

    // Pastel Windose 20 grid backdrop
    Image {
        anchors.fill: parent
        source: Qt.resolvedUrl("../../assets/backgrounds/FHDbg.png")
        smooth: false
        fillMode: Image.PreserveAspectCrop
    }

    // Soft lavender login veil
    Rectangle {
        anchors.fill: parent
        color: WindosePalette.loginCard
        opacity: 0.42
    }

    // Top-right giant pixel clock
    Column {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: Math.max(48, parent.height * 0.1)
        spacing: 6

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: AmeStateService.clockTime
            color: WindosePalette.ink
            font.family: Typography.display
            font.pixelSize: 44
            renderType: Text.NativeRendering
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "DAY " + Settings.dayCounter + " · " + AmeStateService.clockDate
            color: WindosePalette.ink
            font.family: Typography.pixelBold
            font.pixelSize: Typography.lg
            font.bold: true
            renderType: Text.NativeRendering
        }
    }

    // Centered Windose 20 Login Dialog
    WindoseWindow {
        id: loginWin
        title: "Windose 20 — Login"
        iconSource: Qt.resolvedUrl("../../assets/icons/icon_ame.png")
        showMinimize: false
        showMaximize: false
        showClose: false
        statusText: lockView.authenticating ? "Authenticating..." : "Password Required"
        width: 400
        height: 274
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 24

        property real shakeX: 0
        transform: Translate { x: loginWin.shakeX }

        SequentialAnimation {
            id: shakeAnim
            NumberAnimation { target: loginWin; property: "shakeX"; to: -10; duration: 40 }
            NumberAnimation { target: loginWin; property: "shakeX"; to: 10; duration: 40 }
            NumberAnimation { target: loginWin; property: "shakeX"; to: -6; duration: 40 }
            NumberAnimation { target: loginWin; property: "shakeX"; to: 6; duration: 40 }
            NumberAnimation { target: loginWin; property: "shakeX"; to: 0; duration: 40 }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Rectangle {
                    Layout.preferredWidth: 64
                    Layout.preferredHeight: 64
                    color: WindosePalette.titleActive
                    border.width: 2
                    border.color: WindosePalette.ink

                    Image {
                        anchors.fill: parent
                        anchors.margins: 3
                        source: lockView.avatarSource.length > 0
                            ? lockView.avatarSource
                            : Qt.resolvedUrl("../../assets/icons/icon_ame.png")
                        smooth: false
                        fillMode: Image.PreserveAspectCrop
                    }
                }

                Column {
                    Layout.fillWidth: true
                    spacing: 4
                    Text {
                        text: lockView.userName || "P-chan"
                        color: WindosePalette.ink
                        font.family: Typography.pixelBold
                        font.pixelSize: Typography.xl
                        font.bold: true
                        renderType: Text.NativeRendering
                    }
                    Text {
                        text: lockView.unlocked ? "Welcome back! †BLESS†"
                            : "Enter password to unlock Windose 20"
                        color: WindosePalette.inkMuted
                        font.family: Typography.pixel
                        font.pixelSize: Typography.sm
                        renderType: Text.NativeRendering
                    }
                }
            }

            WindoseInput {
                id: pwdInput
                Layout.fillWidth: true
                implicitHeight: 36
                echoMode: TextInput.Password
                placeholderText: "Password..."
                readOnly: lockView.authenticating
                onAccepted: {
                    if (pwdInput.text.length > 0) {
                        var p = pwdInput.text;
                        pwdInput.clearText();
                        lockView.submitPassword(p);
                    }
                }
            }

            Rectangle {
                visible: lockView.errorText.length > 0
                Layout.fillWidth: true
                Layout.preferredHeight: 28
                color: WindosePalette.badgeAlert
                border.width: 2
                border.color: WindosePalette.danger

                Text {
                    anchors.centerIn: parent
                    text: "! " + lockView.errorText
                    color: WindosePalette.danger
                    font.family: Typography.pixelBold
                    font.pixelSize: Typography.sm
                    font.bold: true
                    renderType: Text.NativeRendering
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Item { Layout.fillWidth: true }
                WindoseButton {
                    text: lockView.authenticating ? "Logging in..." : "LOGIN"
                    bold: true
                    enabled: !lockView.authenticating
                    implicitWidth: 120
                    onClicked: {
                        if (pwdInput.text.length > 0) {
                            var p = pwdInput.text;
                            pwdInput.clearText();
                            lockView.submitPassword(p);
                        }
                    }
                }
            }
        }
    }
}
