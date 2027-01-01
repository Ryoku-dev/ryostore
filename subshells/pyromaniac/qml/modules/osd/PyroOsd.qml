/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../theme"
import "../../primitives"
import "../../services"

// horizontal match OSD over a CharMesh readout.
// deliberately no View3D here — mounting QtQuick3D inside an async loader
// hits a QSSGRenderRoot::reindex abort on Qt 6.12.1. don't put it back.
Item {
    id: root

    property string kind: "volume"
    property real us: 1
    property bool shown: false
    property real value: 0
    property real maxValue: 1.5
    property bool muted: false
    property string label: ""

    property real reveal: 0
    property real slideOffset: 0
    property real animValue: 0
    property real flameFlick: 0.65
    property bool _wasMuted: false
    property real _lastLevel: 0

    readonly property real s: Math.max(0.75, root.us)
    readonly property int cardW: Math.round(304 * root.s)
    readonly property int stageH: Math.round(88 * root.s)
    readonly property int cardH: Math.round(68 * root.s)
    readonly property int gapY: Math.round(4 * root.s)

    implicitWidth: cardW + 8
    implicitHeight: stageH + gapY + cardH + 8

    readonly property real safeMax: Math.max(0.1, root.maxValue)
    readonly property real normLevel: root.muted ? 0 : Math.max(0, Math.min(1, root.animValue / root.safeMax))
    readonly property int pctValue: root.muted ? 0 : Math.round(root.animValue * 100)
    readonly property bool isBoost: !root.muted && root.safeMax > 1.05 && root.animValue > 1.005
    readonly property real litStrength: (root.muted || root.normLevel <= 0.005)
        ? 0
        : Math.min(1.0, 0.28 + Math.pow(root.normLevel, 0.72) * 0.85)
    readonly property real lightBoost: (root.muted || root.normLevel <= 0.005)
        ? 0
        : Math.min(1.4, 0.20 + root.normLevel * 1.2)
    readonly property string kindTag: root.muted
        ? (root.kind === "mic" ? "CUT" : "MUTE")
        : (root.kind === "mic" ? "MIC" : (root.kind === "brightness" ? "LAMP" : "VOL"))

    readonly property real matchOriginX: Math.round(38 * root.s + root.normLevel * 10 * root.s)
    readonly property real matchOriginY: Math.round(root.stageH - 22 * root.s - (root.isBoost ? 3 * root.s : 0))
    readonly property real matchTipX: root.matchOriginX + Math.round(196 * root.s)
    readonly property real matchTipY: root.matchOriginY - Math.round(1 * root.s)

    onValueChanged: {
        var next = Math.max(0, Math.min(root.safeMax, root.value));
        var prev = root._lastLevel;
        root._lastLevel = next;
        root.animValue = next;
        if (root.shown && root.reveal > 0.3 && !root.muted && next > prev + 0.04 && !Settings.motionReduced) {
            sparks.burstArc(root.matchTipX, root.matchTipY, next > 1.0 ? 12 : 6, -1.0, 1.4);
        }
    }
    onMutedChanged: {
        if (root.muted && !root._wasMuted && root.shown && !Settings.motionReduced) {
            smokePuffs.burst(root.matchTipX, root.matchTipY, 6);
        } else if (!root.muted && root._wasMuted && root.shown && root.value > 0.01 && !Settings.motionReduced) {
            sparks.burstArc(root.matchTipX, root.matchTipY, 14, -1.1, 1.5);
        }
        root._wasMuted = root.muted;
    }
    onShownChanged: {
        if (root.shown) {
            exitAnim.stop();
            root.animValue = Math.max(0, Math.min(root.safeMax, root.value));
            root._lastLevel = root.animValue;
            root._wasMuted = root.muted;
            if (Settings.motionReduced) {
                root.reveal = 1;
                root.slideOffset = 0;
            } else {
                enterAnim.restart();
            }
        } else {
            enterAnim.stop();
            if (Settings.motionReduced) {
                root.reveal = 0;
                root.slideOffset = 18;
            } else {
                if (!root.muted && root.normLevel > 0.05) {
                    smokePuffs.burst(root.matchTipX, root.matchTipY, 5);
                }
                exitAnim.restart();
            }
        }
    }

    Component.onCompleted: {
        root.animValue = Math.max(0, Math.min(root.safeMax, root.value));
        root._lastLevel = root.animValue;
        root._wasMuted = root.muted;
        if (root.shown) {
            root.reveal = 1;
            root.slideOffset = 0;
        }
    }

    Behavior on animValue {
        enabled: root.shown && !Settings.motionReduced
        NumberAnimation { duration: 135; easing.type: Easing.OutCubic }
    }

    ParallelAnimation {
        id: enterAnim
        NumberAnimation { target: root; property: "reveal"; to: 1; duration: 200; easing.type: Easing.OutBack; easing.overshoot: 1.15 }
        NumberAnimation { target: root; property: "slideOffset"; from: 26; to: 0; duration: 220; easing.type: Easing.OutBack; easing.overshoot: 1.14 }
        SequentialAnimation {
            PauseAnimation { duration: 85 }
            ScriptAction {
                script: {
                    if (!root.muted && root.normLevel > 0.02)
                        sparks.burstArc(root.matchTipX, root.matchTipY, 12, -1.0, 1.45);
                }
            }
        }
    }

    ParallelAnimation {
        id: exitAnim
        NumberAnimation { target: root; property: "reveal"; to: 0; duration: 190; easing.type: Easing.InCubic }
        NumberAnimation { target: root; property: "slideOffset"; to: 20; duration: 190; easing.type: Easing.InCubic }
    }

    Timer {
        interval: Pyro.pixelFrameMs
        repeat: true
        running: root.shown && root.reveal > 0.05 && !root.muted && root.normLevel > 0.005 && !Settings.motionReduced
        onTriggered: {
            root.flameFlick = 0.42 + Math.random() * 0.58;
            if (root.isBoost && Math.random() < 0.25) {
                sparks.burstArc(root.matchTipX, root.matchTipY, 3, -0.8, 1.2);
            }
        }
    }

    Item {
        id: container
        width: root.cardW
        height: root.stageH + root.gapY + root.cardH
        x: 2
        y: 2 + Math.round(root.slideOffset * root.s)
        visible: root.reveal > 0.02

        Item {
            id: matchGraphic
            x: root.matchOriginX
            y: root.matchOriginY - Math.round(11 * root.s)
            width: Math.round(212 * root.s)
            height: Math.round(22 * root.s)
            z: 4

            // slight tilt so muted looks limp and boost looks angry
            transform: Rotation {
                origin.x: Math.round(90 * root.s)
                origin.y: Math.round(11 * root.s)
                angle: root.muted ? 2.5 : (root.isBoost ? -2.0 : 0)
                Behavior on angle {
                    enabled: root.shown && !Settings.motionReduced
                    NumberAnimation { duration: 160; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
                }
            }

            Rectangle {
                x: Math.round(4 * root.s); y: Math.round(8 * root.s)
                width: Math.round(184 * root.s); height: Math.round(12 * root.s)
                color: Pyro.ink
            }
            Rectangle {
                x: Math.round(184 * root.s); y: Math.round(4 * root.s)
                width: Math.round(24 * root.s); height: Math.round(20 * root.s)
                color: Pyro.ink
            }

            Rectangle {
                x: 0; y: Math.round(5 * root.s)
                width: Math.round(186 * root.s); height: Math.round(12 * root.s)
                color: Pyro.ink
            }
            Rectangle {
                x: Math.round(3 * root.s); y: Math.round(7 * root.s)
                width: Math.round(96 * root.s); height: Math.round(4 * root.s)
                color: root.litStrength > 0.5 ? Pyro.bone2 : Pyro.ash
            }
            Rectangle {
                x: Math.round(99 * root.s); y: Math.round(7 * root.s)
                width: Math.round(58 * root.s); height: Math.round(4 * root.s)
                color: root.litStrength > 0.6 ? Pyro.core
                    : (root.litStrength > 0.25 ? Pyro.bone : Pyro.bone2)
            }
            Rectangle {
                x: Math.round(3 * root.s); y: Math.round(11 * root.s)
                width: Math.round(154 * root.s); height: Math.round(4 * root.s)
                color: root.litStrength > 0.65 ? Pyro.bone2 : Pyro.char3
            }

            Rectangle {
                x: Math.round(157 * root.s); y: Math.round(7 * root.s)
                width: Math.round(24 * root.s); height: Math.round(8 * root.s)
                color: Pyro.coal
            }
            Rectangle {
                x: Math.round(169 * root.s); y: Math.round(7 * root.s)
                width: Math.round(12 * root.s); height: Math.round(4 * root.s)
                color: root.litStrength > 0.45 ? Pyro.blood : Pyro.char1
            }

            Chamfer {
                x: Math.round(178 * root.s)
                y: Math.round(1 * root.s)
                width: Math.round(28 * root.s)
                height: Math.round(20 * root.s)
                cut: Math.round(5 * root.s)
                fill: root.muted ? Pyro.char2
                    : (root.isBoost ? Pyro.hot
                    : (root.litStrength > 0.72 ? Pyro.core
                    : (root.litStrength > 0.35 ? Pyro.ember : Pyro.blood)))
                strokeColor: Pyro.ink
                strokeW: Math.max(2, Math.round(2.5 * root.s))
            }

            Rectangle {
                visible: !root.muted && root.litStrength > 0.1
                x: Math.round(184 * root.s)
                y: Math.round(4 * root.s)
                width: Math.round(14 * root.s)
                height: Math.round(5 * root.s)
                color: root.isBoost ? Pyro.hot
                    : (root.litStrength > 0.6 ? Pyro.hot : Pyro.flame)
            }
            Rectangle {
                x: Math.round(184 * root.s)
                y: Math.round(13 * root.s)
                width: Math.round(14 * root.s)
                height: Math.round(5 * root.s)
                color: root.muted ? Pyro.ink : Pyro.blood
            }
        }

        RetroFire {
            id: matchFire
            visible: root.litStrength > 0.02 && root.reveal > 0.05
            running: visible && root.shown && !Settings.motionReduced
            z: 5
            width: Math.round((30 + root.normLevel * 32) * root.s)
            height: Math.round((28 + root.normLevel * 56) * root.s)
            x: Math.round(root.matchTipX - width * 0.5)
            y: Math.round(root.matchTipY - height + Math.round(8 * root.s))
            pixel: 3
            intensity: 0.35 + root.lightBoost * 1.15
            spread: 0.30 + root.normLevel * 0.18
            seed: 0.41
        }

        PixelParticles {
            id: sparks
            anchors.fill: parent
            kind: "sparks"
            z: 6
        }

        PixelParticles {
            id: smokePuffs
            anchors.fill: parent
            kind: "smoke"
            z: 6
        }

        Item {
            id: osdCard
            x: 0
            y: root.stageH + root.gapY
            width: root.cardW
            height: root.cardH
            z: 2

            Chamfer {
                x: 4; y: 4
                width: parent.width; height: parent.height
                cut: Math.round(8 * root.s)
                fill: Pyro.ink
                strokeW: 0
            }

            Item {
                anchors.fill: parent
                clip: true

                CharMesh {
                    anchors.fill: parent
                    cellSize: 32
                    seed: 9.7
                    lightAt: Qt.point(root.matchTipX, -10)
                    lightReach: Math.round((130 + root.lightBoost * 240) * root.s)
                    heat: root.muted ? 0.08 : (0.18 + root.lightBoost * (0.72 + root.flameFlick * 0.22))
                }
            }

            Chamfer {
                anchors.fill: parent
                cut: Math.round(8 * root.s)
                fill: "transparent"
                strokeColor: root.isBoost ? Pyro.flame : Pyro.ink
                strokeW: Pyro.stroke
            }

            Item {
                anchors {
                    left: parent.left; right: parent.right; top: parent.top
                    leftMargin: Math.round(14 * root.s)
                    rightMargin: Math.round(14 * root.s)
                    topMargin: Math.round(10 * root.s)
                }
                height: Math.round(24 * root.s)

                Row {
                    anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                    spacing: Math.round(8 * root.s)

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.round(8 * root.s)
                        height: Math.round(8 * root.s)
                        color: root.muted ? Pyro.smoke
                            : (root.isBoost ? Pyro.hot
                            : (root.normLevel > 0.6 ? Pyro.core : Pyro.ember))
                        border.width: 1
                        border.color: Pyro.ink
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        voice: "display"
                        size: Math.round(14 * root.s)
                        color: root.muted ? Pyro.ember : Pyro.bone
                        text: root.kindTag
                    }

                    Label {
                        visible: root.isBoost
                        anchors.verticalCenter: parent.verticalCenter
                        voice: "mono"
                        size: Math.round(9 * root.s)
                        color: Pyro.hot
                        text: "boost"
                    }
                }

                Label {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    voice: "mono"
                    size: Math.round(19 * root.s)
                    color: root.muted ? Pyro.smoke
                        : (root.isBoost ? Pyro.hot
                        : (root.normLevel > 0.6 ? Pyro.core : Pyro.bone))
                    text: root.muted ? "MUTE" : (root.pctValue + "%")
                }
            }

            Item {
                id: meterTrack
                anchors {
                    left: parent.left; right: parent.right; bottom: parent.bottom
                    leftMargin: Math.round(14 * root.s)
                    rightMargin: Math.round(14 * root.s)
                    bottomMargin: Math.round(12 * root.s)
                }
                height: Math.round(16 * root.s)

                readonly property int segCount: 16
                readonly property real segGap: 2
                readonly property real fillX: Math.max(0, Math.min(width - 4, root.normLevel * (width - 4)))

                Rectangle {
                    anchors.fill: parent
                    color: Pyro.ink
                }

                Row {
                    anchors { fill: parent; margins: 2 }
                    spacing: meterTrack.segGap
                    Repeater {
                        model: meterTrack.segCount
                        delegate: Rectangle {
                            required property int index
                            readonly property real thr: (index + 1) / meterTrack.segCount - 0.03
                            readonly property bool lit: !root.muted && root.normLevel >= thr
                            width: Math.max(4, Math.floor((meterTrack.width - 4 - (meterTrack.segCount - 1) * meterTrack.segGap) / meterTrack.segCount))
                            height: meterTrack.height - 4
                            color: !lit ? Pyro.char1
                                : index < 4 ? Pyro.blood
                                : index < 8 ? Pyro.ember
                                : index < 11 ? Pyro.flame
                                : index < 14 ? Pyro.core
                                : Pyro.hot
                        }
                    }
                }

                Rectangle {
                    visible: root.safeMax > 1.05
                    x: Math.round((1.0 / root.safeMax) * meterTrack.width) - 1
                    y: -2
                    width: 2
                    height: meterTrack.height + 4
                    color: root.isBoost ? Pyro.hot : Pyro.bone2
                    z: 2
                }

                Rectangle {
                    visible: !root.muted && root.normLevel > 0.01
                    x: Math.round(meterTrack.fillX)
                    y: -1
                    width: 4
                    height: meterTrack.height + 2
                    color: root.isBoost ? Pyro.hot : Pyro.bone
                    border.width: 1
                    border.color: Pyro.ink
                    z: 3
                }
            }
        }
    }
}
