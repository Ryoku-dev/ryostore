/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

// 5-switch power board; destructive verbs arm on first tap and fire on second.
PanelWindow {
    id: win

    property var targetScreen: null
    property bool open: false
    signal closeRequested()
    signal exitFinished()

    screen: targetScreen
    visible: open || reveal > 0.01
    color: "transparent"

    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "pyromaniac-power-menu"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0

    property real reveal: 0
    property int selIdx: 0
    property string armedId: ""
    property real fuseFrac: 1.0
    property bool _closing: false

    readonly property var actions: [
        { id: "lock",     key: "1", label: "LOCK",   sub: "secure desk",  danger: false, confirm: false },
        { id: "suspend",  key: "2", label: "SLEEP",  sub: "suspend",      danger: false, confirm: false },
        { id: "logout",   key: "3", label: "OUT",    sub: "end session",  danger: true,  confirm: true  },
        { id: "reboot",   key: "4", label: "REBOOT", sub: "restart",      danger: true,  confirm: true  },
        { id: "shutdown", key: "5", label: "OFF",    sub: "power down",   danger: true,  confirm: true  }
    ]

    function _fire(id) {
        armedId = "";
        fuseAnim.stop();
        win.closeRequested();
        Qt.callLater(function() {
            if (Runtime.hostSessionActions && typeof Runtime.hostSessionActions.run === "function")
                Runtime.hostSessionActions.run(id);
        });
    }

    function _trigger(idx) {
        const a = actions[idx];
        if (!a) return;
        selIdx = idx;
        if (!a.confirm) {
            _fire(a.id);
            return;
        }
        if (armedId === a.id) {
            _fire(a.id);
        } else {
            armedId = a.id;
            fuseFrac = 1.0;
            fuseAnim.restart();
            if (!Settings.motionReduced)
                sparks.burstArc(board.x + 22 + idx * 108 + 50, board.y + 72, 14, -1.1, 1.5);
        }
    }

    function openSeq() {
        _closing = false;
        armedId = "";
        selIdx = 0;
        fuseAnim.stop();
        exitAnim.stop();
        keyCatch.forceActiveFocus(Qt.OtherFocusReason);
        if (Settings.motionReduced) reveal = 1;
        else enterAnim.restart();
    }
    function closeSeq() {
        if (_closing) return;
        _closing = true;
        armedId = "";
        fuseAnim.stop();
        enterAnim.stop();
        if (Settings.motionReduced) { reveal = 0; exitFinished(); }
        else exitAnim.restart();
    }

    onOpenChanged: open ? openSeq() : closeSeq()
    Component.onCompleted: if (open) openSeq()

    NumberAnimation { id: enterAnim; target: win; property: "reveal"; to: 1; duration: 190; easing.type: Easing.OutBack; easing.overshoot: 1.12 }
    SequentialAnimation {
        id: exitAnim
        NumberAnimation { target: win; property: "reveal"; to: 0; duration: 150; easing.type: Easing.InCubic }
        ScriptAction { script: win.exitFinished() }
    }
    SequentialAnimation {
        id: fuseAnim
        NumberAnimation { target: win; property: "fuseFrac"; from: 1.0; to: 0.0; duration: 4000; easing.type: Easing.Linear }
        ScriptAction { script: win.armedId = "" }
    }

    ScreenDoor {
        anchors.fill: parent
        coverage: 0.72 * win.reveal
        pixel: 3
    }

    Item {
        id: keyCatch
        anchors.fill: parent
        focus: true
        Keys.onPressed: function(ev) {
            if (ev.key === Qt.Key_Escape) {
                if (win.armedId.length > 0) { win.armedId = ""; fuseAnim.stop(); }
                else win.closeRequested();
                ev.accepted = true;
            } else if (ev.key === Qt.Key_Left || ev.key === Qt.Key_H) {
                win.selIdx = (win.selIdx + win.actions.length - 1) % win.actions.length;
                ev.accepted = true;
            } else if (ev.key === Qt.Key_Right || ev.key === Qt.Key_L) {
                win.selIdx = (win.selIdx + 1) % win.actions.length;
                ev.accepted = true;
            } else if (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter || ev.key === Qt.Key_Space) {
                win._trigger(win.selIdx);
                ev.accepted = true;
            } else if (ev.key >= Qt.Key_1 && ev.key <= Qt.Key_5) {
                win._trigger(ev.key - Qt.Key_1);
                ev.accepted = true;
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: win.closeRequested()
        }

        Item {
            id: board
            anchors.centerIn: parent
            width: 576
            height: win.armedId.length > 0 ? 222 : 178
            scale: 0.90 + 0.10 * win.reveal
            Behavior on height { enabled: !Settings.motionReduced; NumberAnimation { duration: 165; easing.type: Easing.OutBack; easing.overshoot: 1.1 } }

            Chamfer { x: 6; y: 6; width: parent.width; height: parent.height; cut: 10; fill: Pyro.ink; strokeW: 0 }

            Item {
                anchors.fill: parent
                clip: true
                CharMesh {
                    anchors.fill: parent
                    cellSize: 44
                    seed: 55.3
                    lightAt: Qt.point(22 + win.selIdx * 108 + 50, 76)
                    lightReach: 280
                    heat: win.armedId.length > 0 ? 0.92 : 0.44
                }
            }

            Chamfer { anchors.fill: parent; cut: 10; fill: "transparent"; strokeColor: win.armedId.length > 0 ? Pyro.ember : Pyro.ink; strokeW: Pyro.stroke }

            Column {
                anchors { fill: parent; margins: 20 }
                spacing: 14

                Row {
                    width: parent.width
                    Label { width: parent.width - 120; voice: "display"; size: 16; color: Pyro.bone; text: "POWER" }
                    Label {
                        width: 120; horizontalAlignment: Text.AlignRight
                        anchors.verticalCenter: parent.verticalCenter
                        voice: "mono"; size: 10; color: Pyro.ash
                        text: "1-5 · esc"
                    }
                }

                Item {
                    id: switchRow
                    width: parent.width
                    height: 98

                    // Unified gliding ember frame around selected switch
                    Chamfer {
                        x: win.selIdx * 108 - 3
                        y: -3
                        width: 106; height: 104
                        cut: 8; fill: "transparent"
                        strokeColor: win.armedId.length > 0 ? Pyro.hot : Pyro.core
                        strokeW: 3
                        Behavior on x { enabled: !Settings.motionReduced; NumberAnimation { duration: 155; easing.type: Easing.OutBack; easing.overshoot: 1.14 } }
                        z: 2
                    }

                    Row {
                        spacing: 8
                        Repeater {
                            model: win.actions
                            delegate: Item {
                                id: sw
                                required property var modelData
                                required property int index
                                readonly property bool sel: win.selIdx === index
                                readonly property bool armed: win.armedId === modelData.id
                                width: 100; height: 98

                                Chamfer {
                                    anchors.fill: parent; cut: 6
                                    fill: sw.armed ? Pyro.blood : (sw.sel ? Pyro.ember : Pyro.char0)
                                    strokeColor: Pyro.ink; strokeW: 2
                                }

                                Column {
                                    anchors.centerIn: parent
                                    spacing: 6
                                    Rectangle {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        width: 24; height: 6
                                        color: sw.armed ? Pyro.hot : (sw.modelData.danger ? Pyro.blood : Pyro.core)
                                        border.width: 1; border.color: Pyro.ink
                                    }
                                    Label {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        voice: "display"; size: 13
                                        color: (sw.sel || sw.armed) ? Pyro.hot : Pyro.bone
                                        text: sw.modelData.label
                                    }
                                    Label {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        voice: "mono"; size: 9
                                        color: (sw.sel || sw.armed) ? Pyro.bone : Pyro.smoke
                                        text: sw.armed ? "tap again" : sw.modelData.sub
                                    }
                                }

                                HoverHandler {
                                    cursorShape: Qt.PointingHandCursor
                                    onHoveredChanged: if (hovered) win.selIdx = sw.index
                                }
                                TapHandler { onTapped: win._trigger(sw.index) }
                            }
                        }
                    }
                }

                // Armed fuse confirmation strip
                Item {
                    visible: win.armedId.length > 0
                    width: parent.width; height: 34
                    Rectangle { anchors.fill: parent; color: Pyro.coal; border.width: 2; border.color: Pyro.ember }
                    Rectangle {
                        anchors { left: parent.left; bottom: parent.bottom; margins: 2 }
                        height: 3
                        width: Math.max(0, Math.round((parent.width - 4) * win.fuseFrac))
                        color: Pyro.flame
                    }
                    Label {
                        anchors.centerIn: parent
                        voice: "mono"; size: 10; color: Pyro.hot
                        text: "confirm " + win.armedId.toUpperCase() + " — tap or press Enter · Esc cancels"
                    }
                }
            }
        }

        PixelParticles {
            id: sparks
            anchors.fill: parent
            kind: "sparks"
            z: 8
        }
    }
}
