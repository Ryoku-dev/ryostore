/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

// Pyromaniac Shortcuts Sheet (cheatsheet):
// Searchable PS2 reference board covering Ryoku platform chords, Pyromaniac
// shell controls, and media/system keys.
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
    WlrLayershell.namespace: "pyromaniac-cheatsheet"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0

    property real reveal: 0
    property string query: ""
    property bool _closing: false

    readonly property var groups: [
        {
            title: "DESK & SHELL",
            items: [
                { chord: "SUPER + SPACE", desc: "App launcher (Zippo lighter)" },
                { chord: "SUPER + TAB",   desc: "Window overview desk" },
                { chord: "SUPER + W",     desc: "Wallpaper picker (Burning Hand)" },
                { chord: "SUPER + V",     desc: "Clipboard history deck" },
                { chord: "SUPER + ESC",   desc: "Quick settings / Matchbox" },
                { chord: "SUPER + ,",     desc: "Ryoku Hub settings" },
                { chord: "SUPER + .",     desc: "Pyromaniac settings" }
            ]
        },
        {
            title: "WINDOWS & FOCUS",
            items: [
                { chord: "SUPER + Q",       desc: "Close focused window" },
                { chord: "SUPER + F",       desc: "Fullscreen window" },
                { chord: "SUPER + T",       desc: "Toggle floating" },
                { chord: "SUPER + ARROWS",  desc: "Move focus" },
                { chord: "SUPER + 1-9",     desc: "Switch workspace" },
                { chord: "SUPER + SHIFT 1-9", desc: "Move window to workspace" }
            ]
        },
        {
            title: "PYROMANIAC CONTROLS",
            items: [
                { chord: "CC 1-6",       desc: "Jump Matchbox consoles" },
                { chord: "CC ESC / ←",   desc: "Return match to box" },
                { chord: "WALL ← / →",   desc: "Flip burning wallpaper cards" },
                { chord: "WALL SHIFT+WHL", desc: "Jump 5 wallpapers" },
                { chord: "WALL R / N",   desc: "Random / next wallpaper" },
                { chord: "POWER 1-5",    desc: "Trigger power switchboard" }
            ]
        },
        {
            title: "SYSTEM & SESSION",
            items: [
                { chord: "SUPER + L",      desc: "Lock screen (Burn Lock)" },
                { chord: "PRINT",          desc: "Screenshot capture" },
                { chord: "VOL UP / DOWN",  desc: "Horizontal match OSD" },
                { chord: "VOL MUTE",       desc: "Extinguish match OSD" },
                { chord: "CTRL+ALT+SPACE", desc: "Cycle keyboard layout" }
            ]
        }
    ]

    readonly property var filteredGroups: {
        const q = win.query.trim().toLowerCase();
        if (q.length === 0) return win.groups;
        const out = [];
        for (let i = 0; i < win.groups.length; i++) {
            const g = win.groups[i];
            const hits = [];
            for (let j = 0; j < g.items.length; j++) {
                const it = g.items[j];
                if ((it.chord + " " + it.desc + " " + g.title).toLowerCase().indexOf(q) >= 0)
                    hits.push(it);
            }
            if (hits.length > 0) out.push({ title: g.title, items: hits });
        }
        return out;
    }

    function openSeq() {
        _closing = false;
        exitAnim.stop();
        searchFld.forceActiveFocus(Qt.OtherFocusReason);
        if (Settings.motionReduced) reveal = 1;
        else enterAnim.restart();
    }
    function closeSeq() {
        if (_closing) return;
        _closing = true;
        enterAnim.stop();
        if (Settings.motionReduced) { reveal = 0; exitFinished(); }
        else exitAnim.restart();
    }

    onOpenChanged: open ? openSeq() : closeSeq()
    Component.onCompleted: if (open) openSeq()

    NumberAnimation { id: enterAnim; target: win; property: "reveal"; to: 1; duration: 190; easing.type: Easing.OutBack; easing.overshoot: 1.08 }
    SequentialAnimation {
        id: exitAnim
        NumberAnimation { target: win; property: "reveal"; to: 0; duration: 150; easing.type: Easing.InCubic }
        ScriptAction { script: win.exitFinished() }
    }

    ScreenDoor {
        anchors.fill: parent
        coverage: 0.68 * win.reveal
        pixel: 3
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: {
            if (searchFld.text.length > 0) searchFld.text = "";
            else win.closeRequested();
        }

        MouseArea { anchors.fill: parent; onClicked: win.closeRequested() }

        Item {
            id: sheet
            anchors.centerIn: parent
            width: Math.min(parent.width - 64, 820)
            height: Math.min(parent.height - 96, 560)
            scale: 0.94 + 0.06 * win.reveal

            Chamfer { x: 6; y: 6; width: parent.width; height: parent.height; cut: 10; fill: Pyro.ink; strokeW: 0 }

            Item {
                anchors.fill: parent
                clip: true
                CharMesh {
                    anchors.fill: parent
                    cellSize: 52
                    seed: 64.9
                    lightAt: Qt.point(sheet.width * 0.5, 40)
                    lightReach: 480
                    heat: 0.30
                }
            }

            Chamfer { anchors.fill: parent; cut: 10; fill: "transparent"; strokeColor: Pyro.ink; strokeW: Pyro.stroke }

            Column {
                anchors { fill: parent; margins: 22 }
                spacing: 14

                Row {
                    width: parent.width
                    spacing: 12
                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        voice: "display"; size: 19
                        color: Pyro.bone
                        text: "KEY MAP"
                    }

                    Item {
                        width: Math.max(160, sheet.width - 230)
                        height: 30
                        anchors.verticalCenter: parent.verticalCenter
                        Rectangle { anchors.fill: parent; color: Pyro.ink; border.width: 2; border.color: searchFld.activeFocus ? Pyro.flame : Pyro.char3 }
                        TextInput {
                            id: searchFld
                            anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                            verticalAlignment: TextInput.AlignVCenter
                            color: Pyro.bone; selectionColor: Pyro.ember; selectedTextColor: Pyro.hot
                            font.family: Pyro.mono; font.pixelSize: 11
                            onTextChanged: win.query = text
                        }
                        Label {
                            visible: searchFld.text.length === 0
                            anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                            voice: "mono"; size: 10; color: Pyro.smoke
                            text: "filter shortcuts..."
                        }
                    }

                    Item {
                        width: 28; height: 28
                        anchors.verticalCenter: parent.verticalCenter
                        BoneSlab {
                            anchors.fill: parent; small: true
                            hovered: clsHov.hovered; fill: clsHov.hovered ? Pyro.ember : Pyro.char2
                            Label { anchors.centerIn: parent; voice: "mono"; size: 12; color: clsHov.hovered ? Pyro.hot : Pyro.ash; text: "\u00D7" }
                        }
                        HoverHandler { id: clsHov; cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: win.closeRequested() }
                    }
                }

                Rectangle { width: parent.width; height: 2; color: Pyro.ink }

                Flickable {
                    width: parent.width
                    height: Math.max(120, sheet.height - 108)
                    clip: true
                    contentWidth: width
                    contentHeight: groupsGrid.implicitHeight + 8
                    boundsBehavior: Flickable.StopAtBounds

                    Grid {
                        id: groupsGrid
                        width: parent.width
                        columns: 2
                        columnSpacing: 18
                        rowSpacing: 18

                        Repeater {
                            model: win.filteredGroups
                            delegate: Column {
                                id: grp
                                required property var modelData
                                width: Math.floor((groupsGrid.width - 18) / 2)
                                spacing: 6

                                Label {
                                    voice: "mono"; size: 10
                                    color: Pyro.flame
                                    text: grp.modelData.title
                                }

                                Repeater {
                                    model: grp.modelData.items
                                    delegate: Rectangle {
                                        id: bindRow
                                        required property var modelData
                                        width: grp.width
                                        height: 30
                                        color: Pyro.char0
                                        border.width: 2; border.color: Pyro.ink

                                        Row {
                                            anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                                            spacing: 8
                                            Rectangle {
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: Math.min(148, chLbl.implicitWidth + 10)
                                                height: 20
                                                color: Pyro.char2
                                                border.width: 1; border.color: Pyro.char3
                                                Label {
                                                    id: chLbl
                                                    anchors.centerIn: parent
                                                    voice: "mono"; size: 9
                                                    color: Pyro.core
                                                    text: bindRow.modelData.chord
                                                }
                                            }
                                            Label {
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: Math.max(40, parent.width - Math.min(148, chLbl.implicitWidth + 10) - 8)
                                                voice: "mono"; size: 9
                                                color: Pyro.bone2
                                                elide: Text.ElideRight
                                                text: bindRow.modelData.desc
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
