/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../theme"
import "../../primitives"
import "../../services"

// analog VU tower + vertical fader with a hard detent at 100% (release & drag again to push 150%).
Item {
    id: root

    property var panelHost: null
    readonly property bool ready: !!(panelHost && panelHost.audioReady)
    readonly property bool muted: !!(panelHost && panelHost.audioMuted)
    readonly property real vol: panelHost ? Number(panelHost.audioVol || 0) : 0
    readonly property int pct: panelHost ? Number(panelHost.audioPct || 0) : 0
    readonly property var outputs: (panelHost && panelHost.audioOutputs) ? panelHost.audioOutputs : []
    readonly property var sink: panelHost ? panelHost.sink : null

    implicitHeight: mainCol.implicitHeight

    Column {
        id: mainCol
        width: parent.width
        spacing: 14

        Row {
            width: parent.width
            spacing: 10

            Column {
                width: parent.width - muteBox.width - 10
                spacing: 0
                Label {
                    voice: "display"
                    size: 22
                    color: Pyro.bone
                    text: "AUDIO"
                }
                Label {
                    voice: "mono"
                    size: 28
                    color: root.muted ? Pyro.smoke : (root.pct > 100 ? Pyro.flame : Pyro.core)
                    text: root.muted ? "CUT" : (root.pct + "%")
                }
            }

            // Heavy mechanical mute kill-switch lever
            Item {
                id: muteBox
                width: 78
                height: 54
                anchors.verticalCenter: parent.verticalCenter

                Chamfer {
                    x: 4; y: 4; width: parent.width; height: parent.height
                    cut: 6; fill: Pyro.ink; strokeW: 0
                }
                Chamfer {
                    anchors.fill: parent
                    cut: 6
                    fill: root.muted ? Pyro.blood : Pyro.char0
                    strokeColor: Pyro.ink; strokeW: 2
                }
                Column {
                    anchors.centerIn: parent
                    spacing: 4
                    // Toggle lamp square
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 24; height: 8
                        color: root.muted ? Pyro.ember : Pyro.core
                        border.width: 2; border.color: Pyro.ink
                    }
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        voice: "mono"; size: 11
                        color: Pyro.bone
                        text: root.muted ? "muted" : "live"
                    }
                }
                HoverHandler { cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: if (root.panelHost) root.panelHost.toggleMute() }
            }
        }

        Item {
            width: parent.width
            height: 236

            Chamfer {
                x: 4; y: 4; width: parent.width; height: parent.height
                cut: 8; fill: Pyro.ink; strokeW: 0
            }
            Chamfer {
                anchors.fill: parent
                cut: 8; fill: Pyro.char0; strokeColor: Pyro.ink; strokeW: 2
            }

            Column {
                x: 14; y: 18
                height: parent.height - 36
                width: 34
                Repeater {
                    model: ["150", "100", "75", "50", "25", "0"]
                    delegate: Item {
                        id: tickItem
                        required property string modelData
                        width: 34
                        height: (200) / 6
                        Label {
                            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                            voice: "mono"; size: 10
                            color: tickItem.modelData === "100" ? Pyro.flame : (tickItem.modelData === "150" ? Pyro.ember : Pyro.smoke)
                            text: tickItem.modelData
                        }
                    }
                }
            }

            Item {
                id: vuTower
                x: 58; y: 16
                width: parent.width - 148
                height: parent.height - 32

                Rectangle {
                    anchors.fill: parent
                    color: Pyro.ink
                }

                Column {
                    anchors { fill: parent; margins: 4 }
                    spacing: 2
                    Repeater {
                        model: 16
                        delegate: Rectangle {
                            id: rung
                            required property int index
                            // Top rung is 150%, bottom is ~9%
                            readonly property int levelIdx: 15 - index
                            readonly property real thresh: (levelIdx + 1) * (1.5 / 16) - 0.04
                            readonly property bool lit: !root.muted && root.vol >= thresh
                            width: parent.width
                            height: Math.floor((vuTower.height - 8 - 15 * 2) / 16)
                            color: !lit ? Pyro.char1
                                : levelIdx >= 13 ? Pyro.hot
                                : levelIdx >= 10 ? Pyro.core
                                : levelIdx >= 7 ? Pyro.flame
                                : levelIdx >= 3 ? Pyro.ember
                                : Pyro.blood
                            border.width: 1
                            border.color: Pyro.ink
                        }
                    }
                }
            }

            Item {
                id: faderArea
                x: parent.width - 78; y: 16
                width: 62
                height: parent.height - 32

                // Dark recessed mechanical slot
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 8
                    width: 12
                    height: parent.height - 16
                    color: Pyro.ink
                    Rectangle {
                        anchors.centerIn: parent
                        width: 4
                        height: parent.height - 6
                        color: Pyro.char2
                    }
                }

                // Physical 100% overdrive detent notch bar (stops first drag cleanly at 100%)
                Rectangle {
                    id: detentBar
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: Math.round((1 - 1.0 / 1.5) * (faderArea.height - 26)) + 11
                    width: 44
                    height: 4
                    color: faderMouse.hitDetent ? Pyro.hot
                        : (root.vol > 1.005 ? Pyro.ember : Pyro.flame)
                    border.width: 1
                    border.color: Pyro.ink
                }

                // Sliding notched bone fader cap
                Item {
                    id: faderKnob
                    readonly property real frac: Math.max(0, Math.min(1, root.vol / 1.5))
                    width: 52
                    height: 26
                    x: Math.round((faderArea.width - width) * 0.5)
                    y: Math.round((1 - frac) * (faderArea.height - height))

                    Behavior on y {
                        enabled: !faderMouse.pressed && !Settings.motionReduced
                        NumberAnimation { duration: 110; easing.type: Easing.OutCubic }
                    }

                    Chamfer { x: 3; y: 3; width: parent.width; height: parent.height; cut: 4; fill: Pyro.ink; strokeW: 0 }
                    Chamfer {
                        anchors.fill: parent
                        cut: 4
                        fill: root.muted ? Pyro.smoke
                            : (faderMouse.hitDetent ? Pyro.core
                            : (faderMouse.pressed ? Pyro.ember : (root.vol > 1.005 ? Pyro.flame : Pyro.bone)))
                        strokeColor: Pyro.ink; strokeW: 2
                    }
                    // Engraved horizontal fader grip notch
                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width - 14
                        height: 4
                        color: root.muted ? Pyro.char1 : (faderMouse.pressed ? Pyro.core : Pyro.ink)
                    }
                }

                MouseArea {
                    id: faderMouse
                    anchors.fill: parent
                    cursorShape: Qt.SizeVerCursor
                    // stops the first drag at 100; release and grab again to unlock boost
                    property bool boostUnlocked: false
                    property bool hitDetent: false
                    property bool detentBumped: false
                    property bool wheelBoostUnlocked: false
                    Timer {
                        id: wheelUnlockTimer
                        interval: 320
                        onTriggered: if (root.vol >= 0.995) faderMouse.wheelBoostUnlocked = true
                    }
                    function setFromY(my) {
                        if (!root.panelHost) return;
                        var frac = 1 - Math.max(0, Math.min(1, (my - 13) / Math.max(1, height - 26)));
                        var raw = Math.round(frac * 30) * 0.05;
                        if (!boostUnlocked && raw > 1.0) {
                            hitDetent = true;
                            raw = 1.0;
                            if (!detentBumped) {
                                detentBumped = true;
                                if (typeof root.panelHost.shakeDetent === "function")
                                    root.panelHost.shakeDetent();
                            }
                        } else {
                            hitDetent = false;
                            if (raw < 0.95) detentBumped = false;
                        }
                        root.panelHost.setVolume(raw, false);
                    }
                    onPressed: function(m) {
                        boostUnlocked = (root.vol >= 0.995);
                        hitDetent = false;
                        detentBumped = false;
                        if (root.panelHost) root.panelHost.beginVolumeDrag();
                        setFromY(m.y);
                    }
                    onPositionChanged: function(m) { if (pressed) setFromY(m.y); }
                    onReleased: {
                        hitDetent = false;
                        detentBumped = false;
                        if (root.panelHost) root.panelHost.endVolumeDrag();
                    }
                    onCanceled: {
                        hitDetent = false;
                        detentBumped = false;
                        if (root.panelHost) root.panelHost.endVolumeDrag();
                    }
                    onWheel: function(w) {
                        if (!root.panelHost) return;
                        var delta = w.angleDelta.y > 0 ? 0.05 : -0.05;
                        if (delta > 0) {
                            if (root.vol < 0.995) {
                                wheelBoostUnlocked = false;
                                hitDetent = false;
                                root.panelHost.setVolume(Math.min(1.0, root.vol + delta), false);
                            } else if (wheelBoostUnlocked) {
                                hitDetent = false;
                                root.panelHost.setVolume(root.vol + delta, false);
                            } else {
                                hitDetent = true;
                                if (typeof root.panelHost.shakeDetent === "function")
                                    root.panelHost.shakeDetent();
                                wheelUnlockTimer.restart();
                            }
                        } else {
                            hitDetent = false;
                            if (root.vol <= 1.005) wheelBoostUnlocked = false;
                            root.panelHost.setVolume(root.vol + delta, false);
                        }
                    }
                }
            }
        }

        // Quick preset notch row with single unified gliding ember selector
        Item {
            id: preStrip
            width: parent.width
            height: 30
            readonly property var presets: [
                { label: "0",   val: 0.0 },
                { label: "25",  val: 0.25 },
                { label: "50",  val: 0.5 },
                { label: "75",  val: 0.75 },
                { label: "100", val: 1.0 }
            ]
            readonly property int activeIdx: {
                if (root.muted) return -1;
                for (let i = 0; i < presets.length; i++) {
                    if (Math.abs(root.vol - presets[i].val) < 0.04) return i;
                }
                return -1;
            }
            readonly property real slotW: (width - 24) / 5
            property real glideIdx: Math.max(0, activeIdx)
            onActiveIdxChanged: if (activeIdx >= 0) glideIdx = activeIdx

            Behavior on glideIdx {
                enabled: !Settings.motionReduced
                NumberAnimation { duration: 165; easing.type: Easing.OutBack; easing.overshoot: 1.18 }
            }

            BoneSlab {
                visible: preStrip.activeIdx >= 0
                x: Math.round(preStrip.glideIdx * (preStrip.slotW + 6))
                y: 0
                width: Math.floor(preStrip.slotW)
                height: 30
                small: true
                selected: true
                fill: Pyro.ember
                z: 0
            }

            Row {
                anchors.fill: parent
                spacing: 6
                z: 1
                Repeater {
                    model: preStrip.presets
                    delegate: Item {
                        id: preChip
                        required property var modelData
                        required property int index
                        readonly property bool cur: preStrip.activeIdx === index
                        width: Math.floor(preStrip.slotW)
                        height: 30

                        Chamfer {
                            visible: !preChip.cur
                            anchors.fill: parent; cut: 4
                            fill: preHov.hovered ? Pyro.char3 : Pyro.char2
                            strokeColor: Pyro.ink; strokeW: 2
                        }
                        Label {
                            anchors.centerIn: parent
                            voice: "mono"; size: 11
                            color: preChip.cur ? Pyro.bone : (preHov.hovered ? Pyro.core : Pyro.bone2)
                            text: preChip.modelData.label
                        }
                        HoverHandler { id: preHov; cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: if (root.panelHost) root.panelHost.setVolume(preChip.modelData.val, true); id: preTap }
                    }
                }
            }
        }

        // Output patch-bay jacks with unified gliding active patch plate
        Column {
            visible: root.outputs.length > 0
            width: parent.width
            spacing: 7

            Label {
                voice: "mono"; size: 11
                color: Pyro.ash
                text: "patch bay \u00B7 output"
            }

            Item {
                id: jackBay
                width: mainCol.width
                height: Math.max(0, root.outputs.length * 45 - 7)
                readonly property int patchedIdx: {
                    if (!root.sink) return -1;
                    for (let i = 0; i < root.outputs.length; i++) {
                        if (root.outputs[i] && root.outputs[i].id === root.sink.id) return i;
                    }
                    return -1;
                }
                property real glideY: Math.max(0, patchedIdx) * 45
                onPatchedIdxChanged: if (patchedIdx >= 0) glideY = patchedIdx * 45

                Behavior on glideY {
                    enabled: !Settings.motionReduced
                    NumberAnimation { duration: 190; easing.type: Easing.OutBack; easing.overshoot: 1.08 }
                }

                // Single gliding ember patch plate
                Chamfer {
                    visible: jackBay.patchedIdx >= 0
                    y: Math.round(jackBay.glideY)
                    width: parent.width; height: 38
                    cut: 5; fill: Pyro.ember; strokeColor: Pyro.ink; strokeW: 2
                    z: 0
                }

                Column {
                    width: parent.width
                    spacing: 7
                    z: 1
                    Repeater {
                        model: root.outputs
                        delegate: Item {
                            id: jackRow
                            required property var modelData
                            required property int index
                            readonly property bool patched: jackBay.patchedIdx === index
                            width: jackBay.width
                            height: 38

                            Chamfer {
                                visible: !jackRow.patched
                                x: 3; y: 3; width: parent.width; height: parent.height
                                cut: 5; fill: Pyro.ink; strokeW: 0
                            }
                            Chamfer {
                                visible: !jackRow.patched
                                anchors.fill: parent
                                cut: 5
                                fill: jHov.hovered ? Pyro.char2 : Pyro.char1
                                strokeColor: Pyro.ink; strokeW: 2
                            }

                            Row {
                                anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                                spacing: 10

                                // Square hardware jack socket with lit plug center
                                Rectangle {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 18; height: 18
                                    color: Pyro.ink
                                    border.width: 1
                                    border.color: jackRow.patched ? Pyro.bone : Pyro.char3
                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: 8; height: 8
                                        color: jackRow.patched ? Pyro.core : Pyro.char2
                                    }
                                }

                                Label {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 78
                                    voice: "label"; size: 11
                                    color: jackRow.patched ? Pyro.bone : Pyro.bone2
                                    text: (Runtime.hostAudio && typeof Runtime.hostAudio.nodeLabel === "function")
                                        ? String(Runtime.hostAudio.nodeLabel(jackRow.modelData) || "Output")
                                        : String(jackRow.modelData.description || jackRow.modelData.name || "Output")
                                }

                                Label {
                                    anchors.verticalCenter: parent.verticalCenter
                                    voice: "mono"; size: 10
                                    color: jackRow.patched ? Pyro.hot : Pyro.smoke
                                    text: jackRow.patched ? "in" : "--"
                                }
                            }

                            HoverHandler { id: jHov; cursorShape: Qt.PointingHandCursor }
                            TapHandler {
                                onTapped: if (Runtime.hostAudio && typeof Runtime.hostAudio.setOutput === "function")
                                    Runtime.hostAudio.setOutput(jackRow.modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
