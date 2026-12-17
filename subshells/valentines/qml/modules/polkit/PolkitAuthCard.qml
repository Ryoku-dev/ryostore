/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

PanelWindow {
    id: polkitWin

    property var targetScreen: Runtime.targetScreen
    screen: targetScreen

    property bool active: false
    property string message: "Authentication is required"
    property string userName: Settings.userName
    property string errorText: ""
    property bool busy: false

    signal submitted(string password)
    signal cancelled()

    visible: active
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "valentines:polkit"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onActiveChanged: {
        if (active) {
            passField.text = "";
            passField.forceActiveFocus();
            if (!Motion.reducedMotion) bloomSpring.impulse(0.88, 1.0, 0.0);
        }
    }

    onErrorTextChanged: {
        if (errorText.length > 0 && !Motion.reducedMotion) shakeSpring.impulse(-14, 0.0, 380);
    }

    ValenSpring {
        id: bloomSpring
        stiffness: Motion.springBloom.stiffness
        dampingRatio: Motion.springBloom.dampingRatio
        value: 1.0
        target: 1.0
    }

    ValenSpring {
        id: shakeSpring
        stiffness: Motion.springJelly.stiffness
        dampingRatio: Motion.springJelly.dampingRatio
        target: 0.0
    }

    ValenBackdrop {
        id: pkBackdrop
        targetScreen: polkitWin.screen
        needed: polkitWin.visible && Settings.glassBlur && !Motion.reducedMotion
    }

    Rectangle {
        anchors.fill: parent
        color: "#80000000"
        MouseArea { anchors.fill: parent; onClicked: polkitWin.cancelled() }
    }

    AmbientWash {
        anchors.fill: parent
        opacity: 0.45
        drift: false
        fade: 0.48
        strength: 0.55 * Settings.washStrength
        pourOrigin: Qt.point(0.5, 0.5)
    }

    GlassSurface {
        id: pkCard
        anchors.centerIn: parent
        width: 396
        height: cardCol.implicitHeight + Dimens.step6 * 2
        scale: bloomSpring.value
        radius: 30
        backdrop: pkBackdrop
        screenX: pkCard.x
        screenY: pkCard.y
        blurRadius: Math.max(12, Settings.glassBlurRadius)
        tintStrength: Math.min(0.52, Settings.glassTint + 0.12)
        rimStrength: Settings.glassRim
        sweepKey: polkitWin.errorText
        transform: Translate { x: shakeSpring.value }

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: cardCol
            anchors.fill: parent
            anchors.margins: Dimens.step6
            spacing: Dimens.step4

            KineticText {
                text: "Confirm identity"
                pixelSize: 26
                underline: true
                maxUnderlineWidth: 210
            }

            Text {
                Layout.fillWidth: true
                text: polkitWin.message
                color: ValenPalette.text2
                font.family: Type.uiMediumFamily
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 52
                radius: 26
                color: ValenPalette.fill
                border.width: 1
                border.color: passField.activeFocus ? ValenPalette.withAlpha(ValenPalette.primary, 0.78) : ValenPalette.hairline

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Dimens.step4
                    anchors.rightMargin: Dimens.step4
                    spacing: Dimens.step2

                    MaterialIcon { icon: "key"; size: 18; color: polkitWin.errorText.length > 0 ? ValenPalette.danger : ValenPalette.primary }

                    TextInput {
                        id: passField
                        Layout.fillWidth: true
                        echoMode: TextInput.Password
                        passwordCharacter: "•"
                        color: ValenPalette.text
                        font.family: Type.uiFamily
                        font.weight: Font.DemiBold
                        font.pixelSize: 15
                        enabled: !polkitWin.busy
                        clip: true

                        Text {
                            visible: passField.text.length === 0
                            text: "Password for " + polkitWin.userName
                            color: ValenPalette.text3
                            font: passField.font
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Keys.onEscapePressed: polkitWin.cancelled()
                        Keys.onReturnPressed: if (!polkitWin.busy) polkitWin.submitted(text)
                        Keys.onEnterPressed: if (!polkitWin.busy) polkitWin.submitted(text)
                    }

                    LiquidWait {
                        visible: polkitWin.busy
                        running: polkitWin.busy
                        width: 24
                        height: 24
                    }
                }
            }

            Text {
                visible: polkitWin.errorText.length > 0
                text: polkitWin.errorText
                color: ValenPalette.danger
                font.family: Type.uiFamily
                font.weight: Font.DemiBold
                font.pixelSize: 12
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Dimens.step2
                Item { Layout.fillWidth: true }
                ValenButton {
                    text: "Cancel"
                    role: "quiet"
                    onClicked: polkitWin.cancelled()
                }
                ValenButton {
                    text: "Confirm"
                    role: "primary"
                    enabled: !polkitWin.busy
                    onClicked: polkitWin.submitted(passField.text)
                }
            }
        }
    }
}
