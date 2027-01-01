/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import "../../theme"
import "../../primitives"
import "../../services"

// Chamfered char-mesh Audio Mixer popout dropped beneath the TopBar.
// Custom 16-notch stepped flame volume meter + output device bone slabs.
PanelWindow {
    id: pop

    property var targetScreen: null
    property bool open: false
    signal closeRequested()
    signal exitFinished()

    screen: targetScreen
    visible: true
    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "pyromaniac-audio"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0

    readonly property var sink: Runtime.hostAudio ? Runtime.hostAudio.sink : Pipewire.defaultAudioSink
    readonly property bool ready: !!(sink && sink.audio)
    readonly property bool muted: ready ? !!sink.audio.muted : false
    readonly property real volume: ready ? Number(sink.audio.volume || 0) : 0
    readonly property int pct: Math.round(volume * 100)
    readonly property var outputs: {
        if (!Runtime.hostAudio || !Runtime.hostAudio.outputs) return [];
        const list = Runtime.hostAudio.outputs;
        const alive = typeof Runtime.hostAudio.alive === "function" ? Runtime.hostAudio.alive : function(x) { return !!x; };
        const out = [];
        for (let i = 0; i < list.length; ++i) {
            if (alive(list[i])) out.push(list[i]);
        }
        return out;
    }

    function setVolume(v) {
        if (!ready) return;
        const clamped = Math.max(0, Math.min(1.5, v));
        if (Runtime.hostAudio && typeof Runtime.hostAudio.setNodeVolume === "function")
            Runtime.hostAudio.setNodeVolume(sink, clamped);
        else
            sink.audio.volume = clamped;
    }

    function toggleMute() {
        if (!ready) return;
        sink.audio.muted = !sink.audio.muted;
    }

    property real prog: 0
    onOpenChanged: open ? openAnim.restart() : closeAnim.restart()
    Component.onCompleted: if (open) openAnim.restart()

    NumberAnimation {
        id: openAnim
        target: pop
        property: "prog"
        to: 1
        duration: Settings.motionReduced ? 1 : Pyro.dissolve
        easing.type: Easing.OutQuad
    }
    SequentialAnimation {
        id: closeAnim
        NumberAnimation {
            target: pop
            property: "prog"
            to: 0
            duration: Settings.motionReduced ? 1 : 160
            easing.type: Easing.InQuad
        }
        ScriptAction { script: pop.exitFinished() }
    }

    Item {
        id: contentLayer
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: pop.closeRequested()

        MouseArea {
            anchors.fill: parent
            onClicked: function(m) {
                if (m.x < panel.x || m.x > panel.x + panel.width || m.y < panel.y || m.y > panel.y + panel.height)
                    pop.closeRequested();
            }
        }

        Item {
            id: panel
            width: 356
            height: innerCol.implicitHeight + 44
            x: Math.max(16, parent.width - width - 20)
            y: Pyro.barHeight + 10

            Chamfer {
                x: 8; y: 8
                width: parent.width; height: parent.height
                cut: 12
                fill: Pyro.ink
                strokeW: 0
            }

            CharMesh {
                id: popMesh
                anchors.fill: parent
                visible: false
                layer.enabled: true
                cellSize: 40
                seed: 23.1
                lightAt: Qt.point(width * Math.min(1, pop.volume / 1.5), 76)
                lightReach: 280
                heat: pop.muted ? 0.1 : 0.72
            }

            Shape {
                id: popShape
                anchors.fill: parent
                preferredRendererType: Shape.GeometryRenderer
                antialiasing: false
                readonly property real k: 12
                readonly property real i: Pyro.stroke / 2
                ShapePath {
                    fillItem: popMesh
                    strokeColor: Pyro.ink
                    strokeWidth: Pyro.stroke
                    joinStyle: ShapePath.MiterJoin
                    capStyle: ShapePath.SquareCap
                    startX: popShape.i + popShape.k; startY: popShape.i
                    PathLine { x: panel.width - popShape.i - popShape.k; y: popShape.i }
                    PathLine { x: panel.width - popShape.i; y: popShape.i + popShape.k }
                    PathLine { x: panel.width - popShape.i; y: panel.height - popShape.i - popShape.k }
                    PathLine { x: panel.width - popShape.i - popShape.k; y: panel.height - popShape.i }
                    PathLine { x: popShape.i + popShape.k; y: panel.height - popShape.i }
                    PathLine { x: popShape.i; y: panel.height - popShape.i - popShape.k }
                    PathLine { x: popShape.i; y: popShape.i + popShape.k }
                    PathLine { x: popShape.i + popShape.k; y: popShape.i }
                }
            }

            Column {
                id: innerCol
                anchors {
                    left: parent.left; right: parent.right; top: parent.top
                    leftMargin: 22; rightMargin: 22; topMargin: 20
                }
                spacing: 14

                // Header
                Item {
                    width: parent.width
                    height: 32

                    Label {
                        anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                        voice: "display"
                        size: 24
                        color: Pyro.bone
                        text: "Audio"
                    }

                    Row {
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        spacing: 10

                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            voice: "mono"
                            size: 16
                            color: pop.muted ? Pyro.smoke : (pop.pct > 100 ? Pyro.flame : Pyro.core)
                            text: pop.muted ? "MUTED" : (pop.pct + "%")
                        }

                        Item {
                            width: 64; height: 28
                            BoneSlab {
                                id: muteSlab
                                anchors.fill: parent
                                small: true
                                selected: pop.muted
                                hovered: muteHover.hovered && !pop.muted
                                pressed: muteTap.pressed
                                Label {
                                    anchors.centerIn: parent
                                    voice: "mono"
                                    size: 12
                                    color: muteSlab.textColor
                                    text: pop.muted ? "UNMUTE" : "MUTE"
                                }
                            }
                            HoverHandler { id: muteHover; cursorShape: Qt.PointingHandCursor }
                            TapHandler { id: muteTap; onTapped: pop.toggleMute() }
                        }
                    }
                }

                // 16-notch chunky stepped PS2 flame meter (drag/click interactive)
                Item {
                    id: meterBox
                    width: parent.width
                    height: 34

                    Rectangle {
                        anchors.fill: parent
                        color: Pyro.char0
                        border.width: 2
                        border.color: Pyro.ink
                    }

                    Row {
                        anchors.centerIn: parent
                        spacing: 3

                        Repeater {
                            model: 15
                            delegate: Rectangle {
                                id: notch
                                required property int index
                                readonly property real thresh: (index + 1) * 0.1
                                readonly property bool lit: !pop.muted && pop.volume >= thresh - 0.04
                                width: 17
                                height: 22
                                border.width: 1
                                border.color: Pyro.ink
                                color: !lit ? Pyro.char1
                                     : index < 3 ? Pyro.blood
                                     : index < 7 ? Pyro.ember
                                     : index < 10 ? Pyro.flame
                                     : index < 13 ? Pyro.core
                                     : Pyro.hot
                            }
                        }
                    }

                    // 100% calibration tick mark
                    Rectangle {
                        x: Math.round(parent.width * (10 / 15))
                        y: 0
                        width: 2
                        height: 6
                        color: Pyro.ash
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        function applyX(mx) {
                            const frac = Math.max(0, Math.min(1, mx / Math.max(1, width)));
                            const stepped = Math.round(frac * 30) * 0.05;
                            pop.setVolume(stepped);
                        }
                        onPressed: function(m) { applyX(m.x); }
                        onPositionChanged: function(m) { if (pressed) applyX(m.x); }
                        onWheel: function(w) { pop.setVolume(pop.volume + (w.angleDelta.y > 0 ? 0.05 : -0.05)); }
                    }
                }

                // Output device bone chips (when Ryoku.Audio provides outputs)
                Column {
                    visible: pop.outputs.length > 0
                    width: parent.width
                    spacing: 8

                    Label {
                        voice: "mono"
                        size: 11
                        color: Pyro.ash
                        text: "// output device"
                    }

                    Repeater {
                        model: pop.outputs
                        delegate: Item {
                            id: devItem
                            required property var modelData
                            readonly property bool isCur: pop.sink && devItem.modelData && pop.sink.id === devItem.modelData.id
                            readonly property string devName: {
                                if (Runtime.hostAudio && typeof Runtime.hostAudio.nodeLabel === "function")
                                    return String(Runtime.hostAudio.nodeLabel(devItem.modelData) || "Audio output");
                                return String(devItem.modelData.description || devItem.modelData.name || "Audio output");
                            }

                            width: innerCol.width
                            height: 36

                            BoneSlab {
                                id: devSlab
                                anchors.fill: parent
                                small: true
                                selected: devItem.isCur
                                hovered: devHover.hovered && !devItem.isCur
                                pressed: devTap.pressed

                                Label {
                                    anchors {
                                        left: parent.left; right: parent.right
                                        verticalCenter: parent.verticalCenter
                                        leftMargin: 12; rightMargin: 12
                                    }
                                    voice: "label"
                                    size: 13
                                    color: devSlab.textColor
                                    text: devItem.devName
                                }
                            }

                            HoverHandler { id: devHover; cursorShape: Qt.PointingHandCursor }
                            TapHandler {
                                id: devTap
                                onTapped: {
                                    if (Runtime.hostAudio && typeof Runtime.hostAudio.setOutput === "function")
                                        Runtime.hostAudio.setOutput(devItem.modelData);
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Dissolve {
        anchors.fill: parent
        source: contentLayer
        progress: pop.prog
        pixel: 3
        visible: pop.prog < 1
    }
}
