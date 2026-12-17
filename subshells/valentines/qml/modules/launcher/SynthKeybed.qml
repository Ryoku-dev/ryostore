/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import Quickshell.Widgets
import "../../theme"
import "../../primitives"
import "../../services"

Item {
    id: root

    property var quickSlots: []

    property string activeMode: "all"

    signal whiteKeyTriggered(int index)
    signal blackKeyTriggered(string actionId)
    signal keyPlayed(real pitchNorm)
    signal hoveredText(string text)

    readonly property var blackDefs: [
        { gap: 0, id: "all",      shortLabel: "ALL", tip: "Bank · All Apps" },
        { gap: 1, id: "pinned",   shortLabel: "PIN", tip: "Bank · Pinned Favorites" },
        { gap: 3, id: "math",     shortLabel: "=",   tip: "Mode · Calculator (=)" },
        { gap: 4, id: "cmd",      shortLabel: ">",   tip: "Mode · Run Shell Command (>)" },
        { gap: 5, id: "windows",  shortLabel: "WIN", tip: "Bank · Open Windows" },
        { gap: 7, id: "valen",    shortLabel: "V",   tip: "Launch · Valen Music Player" },
        { gap: 8, id: "settings", shortLabel: "CFG", tip: "Open · Valentines Settings" }
    ]

    property int _pulseWhiteIdx: -1
    property int _pulseBlackIdx: -1
    property int _pulseNonce: 0

    function pulseWhite(idx) {
        if (idx < 0 || idx > 9) return;
        _pulseBlackIdx = -1;
        _pulseWhiteIdx = idx;
        _pulseNonce++;
        pulseClearTimer.restart();
        keyPlayed((idx + 0.5) / 10.0);
    }

    function pulseBlack(idx) {
        if (idx < 0 || idx >= blackDefs.length) return;
        _pulseWhiteIdx = -1;
        _pulseBlackIdx = idx;
        _pulseNonce++;
        pulseClearTimer.restart();
        keyPlayed((idx + 0.5) / 7.0);
    }

    function pulseForChar(ch) {
        if (!ch || ch.length === 0) return;
        var code = ch.charCodeAt(0);
        if (code === 61) { pulseBlack(2); return; }
        if (code === 62) { pulseBlack(3); return; }
        if (code % 5 === 0) {
            pulseBlack(code % blackDefs.length);
        } else {
            pulseWhite(code % 10);
        }
    }

    Timer {
        id: pulseClearTimer
        interval: 155
        onTriggered: {
            root._pulseWhiteIdx = -1;
            root._pulseBlackIdx = -1;
        }
    }

    readonly property real padX: 10
    readonly property real innerW: Math.max(10, width - padX * 2)
    readonly property real whiteStep: innerW / 10.0

    Repeater {
        model: 10
        Item {
            id: wKey
            required property int index
            readonly property var slotData: (root.quickSlots && index < root.quickSlots.length) ? root.quickSlots[index] : null
            readonly property bool isDown: wArea.pressed || root._pulseWhiteIdx === index
            readonly property string keyNum: index === 9 ? "0" : String(index + 1)

            x: root.padX + root.whiteStep * index - root.whiteStep * 0.05
            y: 0
            width: root.whiteStep * 1.10
            height: root.height

            ValenSpring {
                id: dipSpring
                stiffness: Motion.springSquish.stiffness
                dampingRatio: Motion.springSquish.dampingRatio
                target: wKey.isDown ? 4.5 : (wArea.containsMouse ? 1.2 : 0.0)
                Component.onCompleted: snapTo(0)
            }

            Item {
                anchors.fill: parent
                y: dipSpring.value

                Image {
                    anchors.fill: parent
                    source: Qt.resolvedUrl("../../assets/synth/" + (wKey.isDown ? "key_white_down.webp" : "key_white_up.webp"))
                    fillMode: Image.Stretch
                    smooth: true
                    mipmap: true
                }

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 10
                    width: parent.width * 0.54
                    height: 3.5
                    radius: 2
                    color: ValenPalette.primary
                    opacity: wKey.isDown ? 0.98 : (wArea.containsMouse ? 0.58 : 0.0)
                    Behavior on opacity { NumberAnimation { duration: 110 } }
                }

                IconImage {
                    visible: wKey.slotData !== null && String(wKey.slotData.icon || "").length > 0
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 24
                    width: 19
                    height: 19
                    source: wKey.slotData ? Quickshell.iconPath(wKey.slotData.icon, true) : ""
                    opacity: wKey.isDown ? 1.0 : (wArea.containsMouse ? 0.96 : 0.72)
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 13
                    text: wKey.keyNum
                    color: wKey.isDown ? "#CC141016" : "#661A161E"
                    font.family: Type.uiFamily
                    font.weight: Font.DemiBold
                    font.pixelSize: 9
                    font.features: Type.tabularFeatures
                }
            }

            MouseArea {
                id: wArea
                anchors.fill: parent
                anchors.leftMargin: 3
                anchors.rightMargin: 3
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: {
                    if (wKey.slotData) {
                        root.hoveredText("Key " + wKey.keyNum + " · " + wKey.slotData.name);
                    } else {
                        root.hoveredText("Key " + wKey.keyNum + " · Empty patch");
                    }
                }
                onExited: root.hoveredText("")
                onPressed: root.keyPlayed((wKey.index + 0.5) / 10.0)
                onClicked: root.whiteKeyTriggered(wKey.index)
            }
        }
    }

    Repeater {
        model: root.blackDefs
        Item {
            id: bKey
            required property var modelData
            required property int index
            readonly property bool isActive: root.activeMode === modelData.id
            readonly property bool isDown: bArea.pressed || root._pulseBlackIdx === index

            width: root.whiteStep * 0.74
            height: root.height * 0.62
            x: root.padX + root.whiteStep * (modelData.gap + 1.0) - width * 0.5
            y: 3
            z: 10

            ValenSpring {
                id: bDipSpring
                stiffness: Motion.springSquish.stiffness
                dampingRatio: Motion.springSquish.dampingRatio
                target: bKey.isDown ? 4.0 : (bArea.containsMouse ? 1.0 : 0.0)
                Component.onCompleted: snapTo(0)
            }

            Item {
                anchors.fill: parent
                y: bDipSpring.value

                Image {
                    anchors.fill: parent
                    source: Qt.resolvedUrl("../../assets/synth/" + (bKey.isDown ? "key_black_down.webp" : "key_black_up.webp"))
                    fillMode: Image.Stretch
                    smooth: true
                    mipmap: true
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 18
                    text: bKey.modelData.shortLabel
                    color: (bKey.isActive || bKey.isDown || bArea.containsMouse) ? ValenPalette.primary : "#7AFFFFFF"
                    font.family: Type.uiFamily
                    font.weight: Font.DemiBold
                    font.pixelSize: bKey.modelData.shortLabel.length === 1 ? 11 : 8
                }

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 11
                    width: parent.width * 0.42
                    height: 3
                    radius: 1.5
                    color: ValenPalette.primary
                    opacity: bKey.isActive ? 1.0 : (bKey.isDown ? 0.85 : (bArea.containsMouse ? 0.45 : 0.0))
                    Behavior on opacity { NumberAnimation { duration: 120 } }
                }
            }

            MouseArea {
                id: bArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: root.hoveredText(bKey.modelData.tip)
                onExited: root.hoveredText("")
                onPressed: root.keyPlayed((bKey.index + 0.5) / 7.0)
                onClicked: root.blackKeyTriggered(bKey.modelData.id)
            }
        }
    }
}
