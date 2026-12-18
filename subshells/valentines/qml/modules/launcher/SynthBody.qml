/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../primitives"
import "../../services"
import "IpodMath.js" as IM

Item {
    id: root

    readonly property real designW: 1040
    readonly property real designH: 680

    property real yawOffset: 0
    property real pitchOffset: 0
    property real rollOffset: 0
    property real tubeOpen: 1.0
    property bool active: true
    property real uiScale: 1.0

    property alias screenItem: synthScreen
    property alias keybedItem: synthKeybed

    signal closeRequested()
    signal appLaunched()

    width: designW * uiScale
    height: designH * uiScale

    readonly property var projMatrix: {
        var cx = designW * 0.5;
        var cy = designH * 0.5;
        var rx = IM.rotX(pitchOffset);
        var ry = IM.rotY(yawOffset);
        var rz = IM.rotZ(rollOffset);
        var persp = IM.persp(3400);
        var m = IM.trans(cx, cy, 0);
        m = IM.mul(m, persp);
        m = IM.mul(m, ry);
        m = IM.mul(m, rx);
        m = IM.mul(m, rz);
        m = IM.mul(m, IM.trans(-cx, -cy, 0));
        m = IM.mul(IM.flatZ(), m);
        return Qt.matrix4x4(
            m[0], m[1], m[2], m[3],
            m[4], m[5], m[6], m[7],
            m[8], m[9], m[10], m[11],
            m[12], m[13], m[14], m[15]
        );
    }

    property string hoverLabel: ""
    property string transientStatus: ""
    property real heroAngle: 0
    property real meterEnergy: 0.0

    function showStatus(msg) {
        transientStatus = msg;
        statusClearTimer.restart();
    }

    function pulseMeter(level) {
        meterEnergy = Math.min(1.0, Math.max(meterEnergy, level || 0.75));
    }

    Timer {
        id: statusClearTimer
        interval: 1650
        onTriggered: root.transientStatus = ""
    }

    FrameAnimation {
        running: root.visible && root.active && !Motion.reducedMotion && root.meterEnergy > 0.02
        onTriggered: root.meterEnergy = Math.max(0.0, root.meterEnergy - frameTime * 2.4)
    }

    Item {
        id: stage
        width: root.designW
        height: root.designH
        scale: root.uiScale
        transformOrigin: Item.TopLeft

        transform: Matrix4x4 {
            matrix: root.projMatrix
        }

        Image {
            id: bodyImg
            anchors.fill: parent
            source: Qt.resolvedUrl("../../assets/synth/synth_body.webp")
            fillMode: Image.Stretch
            smooth: true
            mipmap: true
            visible: false
        }

        ShaderEffectSource {
            id: bodySrc
            sourceItem: bodyImg
            live: true
            hideSource: true
            visible: false
        }

        ShaderEffect {
            anchors.fill: parent
            property variant source: bodySrc
            property color tintColor: ValenPalette.primary
            fragmentShader: Qt.resolvedUrl("../../shaders/tint_modulate.frag.qsb")
        }

        Image {
            anchors.fill: parent
            source: Qt.resolvedUrl("../../assets/synth/synth_detail.webp")
            fillMode: Image.Stretch
            smooth: true
            mipmap: true
        }

        Row {
            x: 515.2 - width * 0.5
            y: 127.7 - height * 0.5
            spacing: 6

            ValenTag {
                id: miniTag
                width: 19
                height: 20
                initialOnly: true
                animate: true
                clickable: true
                ink: ValenPalette.primary
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: "Valen-01"
                color: "#E8FFF6EA"
                font.family: Type.displayFamily
                font.weight: Font.DemiBold
                font.pixelSize: 12
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        Rectangle {
            x: 268.05 - width * 0.5
            y: 142.31 - height * 0.5
            width: 11
            height: 11
            radius: 5.5
            color: ValenPalette.primary
            opacity: 0.72 + root.meterEnergy * 0.28
            border.width: 1.5
            border.color: "#CCFFFFFF"
        }

        SynthScreen {
            id: synthScreen
            x: 304
            y: 156
            width: 421
            height: 261
            active: root.active
            tubeOpen: root.tubeOpen

            onCloseRequested: root.closeRequested()
            onAppLaunched: root.appLaunched()
            onCharTyped: function(ch) {
                synthKeybed.pulseForChar(ch);
                root.pulseMeter(0.9);
            }
            onKeyNavigated: function(dir) {
                dpadCtrl.flashDirection(dir);
                if (dir === "down" || dir === "right") root.heroAngle += 24;
                else if (dir === "up" || dir === "left") root.heroAngle -= 24;
                root.pulseMeter(0.45);
            }
            onModePulse: function(energy) { root.pulseMeter(energy); }
            onStatusHint: function(text) { root.showStatus(text); }
        }

        Image {
            anchors.fill: parent
            source: Qt.resolvedUrl("../../assets/synth/synth_glass.webp")
            fillMode: Image.Stretch
            smooth: true
            mipmap: true
            opacity: 0.78
        }

        SynthKnob {
            id: bankKnob
            x: 176.7 - width * 0.5
            y: 224.8 - height * 0.5
            width: 94
            height: 94
            label: "Bank"
            detentLabels: synthScreen.bankNames
            currentIndex: synthScreen.bankIndex
            hoverReadout: "Bank dial · " + synthScreen.bankNames[synthScreen.bankIndex] + " (scroll or click)"
            onClicked: { synthScreen.stepBank(1); synthScreen.focusSearch(); }
            onStepped: function(delta) { synthScreen.stepBank(delta); synthScreen.focusSearch(); }
            onHoveredText: function(t) { root.hoverLabel = t; }
        }

        SynthKnob {
            id: viewKnob
            x: 177.7 - width * 0.5
            y: 340.6 - height * 0.5
            width: 86
            height: 86
            label: "View"
            detentLabels: synthScreen.viewNames
            currentIndex: synthScreen.viewIndex
            hoverReadout: "View dial · " + synthScreen.viewNames[synthScreen.viewIndex] + " (scroll or click)"
            onClicked: { synthScreen.stepView(1); synthScreen.focusSearch(); }
            onStepped: function(delta) { synthScreen.stepView(delta); synthScreen.focusSearch(); }
            onHoveredText: function(t) { root.hoverLabel = t; }
        }

        SynthDpad {
            id: dpadCtrl
            x: 169.5 - width * 0.5
            y: 498.7 - height * 0.5
            width: 108
            height: 108
            onUpClicked: { synthScreen.moveSelection(synthScreen.viewIndex === 1 ? -3 : -1); synthScreen.focusSearch(); }
            onDownClicked: { synthScreen.moveSelection(synthScreen.viewIndex === 1 ? 3 : 1); synthScreen.focusSearch(); }
            onLeftClicked: {
                if (synthScreen.viewIndex === 1) synthScreen.moveSelection(-1);
                else synthScreen.stepBank(-1);
                synthScreen.focusSearch();
            }
            onRightClicked: {
                if (synthScreen.viewIndex === 1) synthScreen.moveSelection(1);
                else synthScreen.stepBank(1);
                synthScreen.focusSearch();
            }
            onCenterClicked: synthScreen.activateSelected()
            onHoveredText: function(t) { root.hoverLabel = t; }
        }

        SynthKnob {
            id: heroKnob
            hero: true
            continuous: true
            continuousAngle: root.heroAngle
            x: 855.8 - width * 0.5
            y: 258.6 - height * 0.5
            width: 126
            height: 126
            label: "Select"
            hoverReadout: "Master dial · Scroll list, click to launch"
            onStepped: function(delta) {
                root.heroAngle += delta * 26;
                synthScreen.moveSelection(delta);
                synthScreen.focusSearch();
            }
            onClicked: synthScreen.activateSelected()
            onHoveredText: function(t) { root.hoverLabel = t; }
        }

        Item {
            id: pinBtn
            x: 811.4 - width * 0.5
            y: 383.8 - height * 0.5
            width: 82
            height: 46

            ValenSpring {
                id: pinSpring
                stiffness: Motion.springSquish.stiffness
                dampingRatio: Motion.springSquish.dampingRatio
                target: pinArea.pressed ? 0.93 : 1.0
                Component.onCompleted: snapTo(1.0)
            }

            Item {
                anchors.fill: parent
                scale: pinSpring.value

                Image {
                    anchors.fill: parent
                    source: Qt.resolvedUrl("../../assets/synth/btn_cream.webp")
                    fillMode: Image.Stretch
                    smooth: true
                    mipmap: true
                }

                Row {
                    anchors.centerIn: parent
                    spacing: 5
                    Rectangle {
                        width: 6; height: 6; radius: 3
                        anchors.verticalCenter: parent.verticalCenter
                        color: synthScreen.currentIsPinned ? ValenPalette.primary : "#4816121A"
                    }
                    Text {
                        text: synthScreen.currentIsPinned ? "Pinned" : "Pin"
                        color: "#E01A141E"
                        font.family: Type.uiFamily
                        font.weight: Font.DemiBold
                        font.pixelSize: 11
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            MouseArea {
                id: pinArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: root.hoverLabel = "Pin · Toggle selected app in Pinned bank (Ctrl+D)"
                onExited: root.hoverLabel = ""
                onClicked: { synthScreen.togglePinCurrent(); synthScreen.focusSearch(); }
            }
        }

        Item {
            id: runBtn
            x: 898.1 - width * 0.5
            y: 383.8 - height * 0.5
            width: 82
            height: 46

            ValenSpring {
                id: runSpring
                stiffness: Motion.springSquish.stiffness
                dampingRatio: Motion.springSquish.dampingRatio
                target: runArea.pressed ? 0.93 : 1.0
                Component.onCompleted: snapTo(1.0)
            }

            Item {
                anchors.fill: parent
                scale: runSpring.value

                Image {
                    id: runBodyImg
                    anchors.fill: parent
                    source: Qt.resolvedUrl("../../assets/synth/btn_body.webp")
                    fillMode: Image.Stretch
                    smooth: true
                    mipmap: true
                    visible: false
                }
                ShaderEffectSource {
                    id: runBodySrc
                    sourceItem: runBodyImg
                    live: true
                    hideSource: true
                    visible: false
                }
                ShaderEffect {
                    anchors.fill: parent
                    property variant source: runBodySrc
                    property color tintColor: ValenPalette.primary
                    fragmentShader: Qt.resolvedUrl("../../shaders/tint_modulate.frag.qsb")
                }
                Image {
                    anchors.fill: parent
                    source: Qt.resolvedUrl("../../assets/synth/btn_body_gloss.webp")
                    fillMode: Image.Stretch
                    smooth: true
                    mipmap: true
                }

                Text {
                    anchors.centerIn: parent
                    text: "Launch"
                    color: ValenPalette.textOnPrimary
                    font.family: Type.uiFamily
                    font.weight: Font.DemiBold
                    font.pixelSize: 11
                }
            }

            MouseArea {
                id: runArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: root.hoverLabel = "Launch · Open selected app or run command (Enter)"
                onExited: root.hoverLabel = ""
                onClicked: synthScreen.activateSelected()
            }
        }

        Column {
            x: 788.2 + 2.5
            y: 466.5 + 5
            width: 11
            spacing: 4

            Repeater {
                model: 7
                Rectangle {
                    required property int index
                    readonly property real threshold: (6 - index) / 6.5
                    readonly property bool lit: root.meterEnergy > threshold || (MediaService.playing && index >= 5)
                    width: 11
                    height: 8
                    radius: 2
                    color: lit ? ValenPalette.primary : "#28FFFFFF"
                    opacity: lit ? 0.95 : 0.35
                }
            }
        }

        SynthKeybed {
            id: synthKeybed
            x: 238.6
            y: 436.6
            width: 523.2
            height: 162.2
            quickSlots: synthScreen.quickKeySlots
            activeMode: synthScreen.activeKeybedMode

            onKeyPlayed: function(pitchNorm) {
                synthScreen.triggerWave(0.65 + pitchNorm * 0.35);
                root.pulseMeter(0.7 + pitchNorm * 0.3);
            }
            onWhiteKeyTriggered: function(idx) {
                synthScreen.activateQuickSlot(idx);
            }
            onBlackKeyTriggered: function(actionId) {
                if (actionId === "all") synthScreen.setBank(0);
                else if (actionId === "pinned") synthScreen.setBank(1);
                else if (actionId === "windows") synthScreen.setBank(3);
                else if (actionId === "math") {
                    synthScreen.setQuery("= ");
                    root.showStatus("Calculator mode · type expression");
                } else if (actionId === "cmd") {
                    synthScreen.setQuery("> ");
                    root.showStatus("Shell mode · type command to run");
                } else if (actionId === "valen") {
                    AppService.launchId("valen");
                    root.appLaunched();
                    root.closeRequested();
                } else if (actionId === "settings") {
                    root.closeRequested();
                    Runtime.openSettings(Runtime.targetScreen);
                }
                synthScreen.focusSearch();
            }
            onHoveredText: function(t) { root.hoverLabel = t; }
        }

        Rectangle {
            x: 237.4
            y: 600.2
            width: 526.8
            height: 19
            radius: 4
            rotation: -0.25
            color: "#D6EDE4D3"
            border.width: 1
            border.color: "#441A151E"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 8

                Text {
                    Layout.fillWidth: true
                    text: root.hoverLabel.length > 0
                        ? root.hoverLabel
                        : (root.transientStatus.length > 0
                            ? root.transientStatus
                            : "Ready · " + synthScreen.bankNames[synthScreen.bankIndex])
                    color: "#E8161219"
                    font.family: Type.uiFamily
                    font.weight: Font.DemiBold
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }

                Text {
                    id: hintText
                    text: "Enter launch · Tab bank · Alt+1–0 keys · Esc close"
                    color: "#9E161219"
                    font.family: Type.uiMediumFamily
                    font.pixelSize: 10
                }
            }
        }
    }
}
