/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

PanelWindow {
    id: win

    property var polkit: null
    readonly property bool active: polkit ? !!polkit.active : false
    readonly property string message: polkit ? String(polkit.message || "") : ""
    readonly property string info: polkit ? String(polkit.info || "") : ""
    readonly property string errText: polkit ? String(polkit.error || "") : ""
    readonly property string promptLabel: {
        const raw = polkit ? String(polkit.prompt || "").trim().replace(/:\s*$/, "") : "";
        return raw.length > 0 ? raw : "Password";
    }
    readonly property bool echoMode: polkit ? !!polkit.echo : false
    readonly property bool busy: polkit ? !!polkit.busy : false
    readonly property string fpState: polkit ? String(polkit.fingerprint || "") : ""

    property real reveal: 0
    property real shakeX: 0
    property real shakeY: 0
    property int typedLen: secretInput.text.length
    property int _prevLen: 0

    screen: (WmBridge.focusedOutput && Runtime.screenFor(WmBridge.focusedOutput))
        || (Quickshell.screens.length > 0 ? Quickshell.screens[0] : null)
    visible: active || reveal > 0.01
    color: "transparent"

    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "pyromaniac-polkit"
    WlrLayershell.keyboardFocus: active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0

    readonly property real heatFrac: Math.min(1.0, typedLen / 10.0)

    function trySubmit() {
        if (!win.polkit || win.busy) return;
        const secret = secretInput.text;
        if (secret.length === 0) return;
        if (!Settings.motionReduced) {
            sparks.burstArc(card.x + card.width * 0.5, card.y + card.height * 0.6, 18, -1.2, 1.7);
        }
        win.polkit.submit(secret);
    }

    function resetField() {
        secretInput.text = "";
        Qt.callLater(function() { secretInput.forceActiveFocus(Qt.OtherFocusReason); });
    }

    Component.onCompleted: {
        if (Settings.motionReduced) reveal = 1;
        else enterAnim.restart();
        resetField();
    }

    onErrTextChanged: {
        if (errText.length > 0) {
            failShake.restart();
            resetField();
        }
    }

    onTypedLenChanged: {
        if (!Settings.motionReduced && typedLen > _prevLen) {
            sparks.burstArc(
                card.x + 36 + Math.min(card.width - 110, typedLen * 14),
                card.y + inputBox.y + inputBox.height * 0.5,
                6, -0.9, 1.3
            );
        }
        _prevLen = typedLen;
    }

    Connections {
        target: win.polkit
        ignoreUnknownSignals: true
        function onRefreshed() {
            win.resetField();
        }
    }

    NumberAnimation {
        id: enterAnim
        target: win; property: "reveal"
        from: 0; to: 1; duration: 190
        easing.type: Easing.OutBack; easing.overshoot: 1.12
    }

    SequentialAnimation {
        id: failShake
        ParallelAnimation {
            NumberAnimation { target: win; property: "shakeX"; to: 12; duration: 32 }
            NumberAnimation { target: win; property: "shakeY"; to: -3; duration: 32 }
        }
        ParallelAnimation {
            NumberAnimation { target: win; property: "shakeX"; to: -10; duration: 36 }
            NumberAnimation { target: win; property: "shakeY"; to: 2; duration: 36 }
        }
        ParallelAnimation {
            NumberAnimation { target: win; property: "shakeX"; to: 6; duration: 36 }
            NumberAnimation { target: win; property: "shakeY"; to: -2; duration: 36 }
        }
        ParallelAnimation {
            NumberAnimation { target: win; property: "shakeX"; to: 0; duration: 40 }
            NumberAnimation { target: win; property: "shakeY"; to: 0; duration: 40 }
        }
    }

    ScreenDoor {
        anchors.fill: parent
        coverage: 0.68 * win.reveal
        pixel: 3
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: if (win.polkit) win.polkit.cancel()

        // Absorb clicks outside card
        MouseArea { anchors.fill: parent; onClicked: secretInput.forceActiveFocus(Qt.OtherFocusReason) }

        // Outer frame fire warms up as password is typed (strictly outside card face!)
        RetroFire {
            visible: win.typedLen > 0 || win.errText.length > 0
            running: win.visible && visible && !Settings.motionReduced
            mode: "frame"
            x: card.x - 14
            y: card.y - 14
            width: card.width + 28
            height: card.height + 28
            edge: 14
            pixel: 3
            intensity: win.errText.length > 0 ? 1.1 : (0.35 + win.heatFrac * 0.78)
            seed: 0.63
            z: 2
        }

        Item {
            id: card
            anchors.centerIn: parent
            width: 440
            height: cardCol.implicitHeight + 48
            scale: 0.92 + 0.08 * win.reveal
            transform: Translate { x: Math.round(win.shakeX); y: Math.round(win.shakeY) }
            z: 4

            // Hard 6 px ink offset shadow
            Chamfer { x: 6; y: 6; width: parent.width; height: parent.height; cut: 10; fill: Pyro.ink; strokeW: 0 }

            Item {
                anchors.fill: parent
                clip: true
                CharMesh {
                    anchors.fill: parent
                    cellSize: 38
                    seed: 31.7
                    lightAt: Qt.point(card.width * 0.5, 16)
                    lightReach: 280 + win.heatFrac * 180
                    heat: win.errText.length > 0 ? 0.95 : (0.28 + win.heatFrac * 0.68)
                }
            }

            Chamfer {
                anchors.fill: parent
                cut: 10; fill: "transparent"
                strokeColor: win.errText.length > 0 ? Pyro.ember : (win.typedLen > 0 ? Pyro.flame : Pyro.ink)
                strokeW: Pyro.stroke
            }

            Column {
                id: cardCol
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 24 }
                spacing: 14

                // Header badge row
                Row {
                    width: parent.width
                    spacing: 12

                    // Pixel keyhole seal
                    Item {
                        width: 40; height: 40
                        anchors.verticalCenter: parent.verticalCenter
                        Rectangle { anchors.fill: parent; color: Pyro.ink; border.width: 2; border.color: win.errText.length > 0 ? Pyro.ember : Pyro.char3 }
                        Rectangle { x: 13; y: 8; width: 14; height: 14; color: win.errText.length > 0 ? Pyro.ember : (win.typedLen > 0 ? Pyro.core : Pyro.flame); border.width: 2; border.color: Pyro.ink }
                        Rectangle { x: 16; y: 20; width: 8; height: 12; color: Pyro.ink }
                    }

                    Column {
                        width: parent.width - 52
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Label {
                            voice: "display"; size: 17
                            color: Pyro.bone
                            text: "AUTHORIZE"
                        }
                        Label {
                            voice: "mono"; size: 10
                            color: win.fpState === "scanning" ? Pyro.core : Pyro.ash
                            text: win.fpState === "scanning" ? "touch fingerprint sensor or type"
                                : (win.fpState === "fail" ? "sensor mismatch · use password" : "administrator access required")
                        }
                    }
                }

                // Action description from polkitd
                Rectangle {
                    width: parent.width
                    height: msgLbl.implicitHeight + 16
                    color: Pyro.char0
                    border.width: 2; border.color: Pyro.ink
                    Label {
                        id: msgLbl
                        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 12; rightMargin: 12 }
                        voice: "label"; size: 12
                        color: Pyro.bone2
                        wrapMode: Text.Wrap
                        text: win.message.length > 0 ? win.message : "An application requested elevated privileges."
                    }
                }

                Label {
                    visible: win.info.length > 0
                    width: parent.width
                    voice: "mono"; size: 10
                    color: Pyro.flame
                    wrapMode: Text.Wrap
                    text: win.info
                }

                // Password input well
                Column {
                    width: parent.width
                    spacing: 6

                    Label {
                        voice: "mono"; size: 10
                        color: Pyro.ash
                        text: win.promptLabel.toLowerCase()
                    }

                    Item {
                        id: inputBox
                        width: parent.width
                        height: 46

                        Rectangle {
                            anchors.fill: parent
                            color: Pyro.ink
                            border.width: 2
                            border.color: win.errText.length > 0 ? Pyro.ember : (secretInput.activeFocus ? Pyro.core : Pyro.char3)
                        }

                        TextInput {
                            id: secretInput
                            anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                            focus: true
                            enabled: !win.busy
                            echoMode: win.echoMode ? TextInput.Normal : TextInput.Password
                            passwordCharacter: "*"
                            color: win.echoMode ? Pyro.bone : "transparent"
                            selectionColor: Pyro.ember
                            selectedTextColor: Pyro.hot
                            cursorVisible: win.echoMode
                            verticalAlignment: TextInput.AlignVCenter
                            font.family: Pyro.mono
                            font.pixelSize: 13
                            onAccepted: win.trySubmit()
                        }

                        // Masked chunky ember pips (when echoMode is false)
                        Row {
                            visible: !win.echoMode && win.typedLen > 0
                            anchors { left: parent.left; leftMargin: 14; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                            spacing: 5
                            clip: true
                            Repeater {
                                model: Math.min(22, win.typedLen)
                                delegate: Rectangle {
                                    required property int index
                                    readonly property real hf: Math.min(1, (index + 1) / 10)
                                    width: 9; height: 13
                                    border.width: 1; border.color: Pyro.ink
                                    color: hf > 0.8 ? Pyro.hot : (hf > 0.55 ? Pyro.core : (hf > 0.3 ? Pyro.flame : Pyro.ember))
                                }
                            }
                        }

                        Label {
                            visible: win.typedLen === 0 && !win.busy
                            anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                            voice: "mono"; size: 11
                            color: Pyro.smoke
                            text: win.errText.length > 0 ? "try again" : "enter secret..."
                        }

                        Label {
                            visible: win.busy
                            anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                            voice: "mono"; size: 11
                            color: Pyro.core
                            text: "verifying..."
                        }
                    }
                }

                Label {
                    visible: win.errText.length > 0
                    width: parent.width
                    voice: "mono"; size: 11
                    color: Pyro.ember
                    wrapMode: Text.Wrap
                    text: win.errText
                }

                // Action buttons
                Row {
                    width: parent.width
                    spacing: 10

                    Item {
                        width: Math.floor((cardCol.width - 10) * 0.42)
                        height: 38
                        BoneSlab {
                            anchors.fill: parent; small: true
                            hovered: cnlHov.hovered
                            pressed: cnlTap.pressed
                            fill: cnlHov.hovered ? Pyro.char3 : Pyro.char1
                            Label { anchors.centerIn: parent; voice: "mono"; size: 11; color: cnlHov.hovered ? Pyro.bone : Pyro.ash; text: "cancel" }
                        }
                        HoverHandler { id: cnlHov; cursorShape: Qt.PointingHandCursor }
                        TapHandler { id: cnlTap; onTapped: if (win.polkit) win.polkit.cancel() }
                    }

                    Item {
                        width: Math.floor((cardCol.width - 10) * 0.58)
                        height: 38
                        BoneSlab {
                            anchors.fill: parent; small: true
                            selected: win.typedLen > 0
                            hovered: okHov.hovered
                            pressed: okTap.pressed
                            fill: win.busy ? Pyro.char2 : (win.typedLen > 0 ? (okHov.hovered ? Pyro.flame : Pyro.ember) : Pyro.char2)
                            Label {
                                anchors.centerIn: parent
                                voice: "display"; size: 13
                                color: win.typedLen > 0 ? Pyro.hot : Pyro.smoke
                                text: win.busy ? "CHECKING" : "IGNITE"
                            }
                        }
                        HoverHandler { id: okHov; cursorShape: Qt.PointingHandCursor }
                        TapHandler { id: okTap; onTapped: win.trySubmit() }
                    }
                }
            }
        }

        PixelParticles {
            id: sparks
            anchors.fill: parent
            kind: "sparks"
            z: 10
        }
    }
}
