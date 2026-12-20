/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "../../theme"
import "../../primitives"
import "../../services"

PanelWindow {
    id: keysWin

    property var targetScreen: Runtime.targetScreen
    screen: targetScreen
    signal closeRequested()

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "valentines:cheatsheet"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    property string filterText: ""

    readonly property var shortcuts: [
        { keys: ["Super", "Space"],   desc: "3D Valen iPod launcher",          cat: "Shell" },
        { keys: ["Tab", "in iPod"],   desc: "Flip 90° into 3D Cover Flow",     cat: "iPod" },
        { keys: ["Spin", "Wheel"],    desc: "Scroll lists or Now Playing vol", cat: "iPod" },
        { keys: ["Super", "Tab"],     desc: "3D CRT TV Broadcast Overview",    cat: "Overview" },
        { keys: ["Tab", "in TVs"],    desc: "Switch 3D Arc ↔ Stacked TV Wall", cat: "Overview" },
        { keys: ["Drag", "on TV"],    desc: "Move windows across 3D CRT TVs",  cat: "Overview" },
        { keys: ["Super", "W"],       desc: "Pasted poster wallpaper gallery", cat: "Shell" },
        { keys: ["Super", "K"],       desc: "This ruled notebook sheet",       cat: "Shell" },
        { keys: ["Super", ","],       desc: "CRT TV Settings Studio",          cat: "Shell" },
        { keys: ["Super", "L"],       desc: "Valen Lock Stage",                cat: "Session" },
        { keys: ["Super", "1–9"],     desc: "Jump directly to workspace",      cat: "WM" },
        { keys: ["Click", "Clock"],   desc: "Pour Valen Stage & live lyrics",  cat: "Bar" },
        { keys: ["Scroll", "Clock"],  desc: "Previous / next track",           cat: "Bar" },
        { keys: ["Hover", "Bottom"],  desc: "Glide up Liquid Glass Dock",      cat: "Dock" },
        { keys: ["R-Click", "Dock V"],desc: "Pin / autohide floating dock",    cat: "Dock" },
        { keys: ["Esc"],              desc: "Tear this notebook page down",    cat: "Shell" }
    ]

    readonly property var visibleShortcuts: {
        var q = filterText.trim().toLowerCase();
        if (q.length === 0) return shortcuts;
        return shortcuts.filter(function(item) {
            var hay = (item.keys.join(" ") + " " + item.desc + " " + item.cat).toLowerCase();
            return hay.indexOf(q) >= 0;
        });
    }

    function close() {
        Runtime.cheatsheetOpen = false;
        closeRequested();
    }

    property real _slapScale: 1.0
    property real _slapRot: 1.2
    property real _tapeAlpha: 1.0
    property real _roomAlpha: 1.0

    Component.onCompleted: {
        if (!Motion.reducedMotion) {
            _slapScale = Motion.slapScale;
            _slapRot = 3.4;
            _tapeAlpha = 0.0;
            _roomAlpha = 0.0;
            slapSeq.restart();
        }
    }

    SequentialAnimation {
        id: slapSeq
        ParallelAnimation {
            NumberAnimation {
                target: keysWin; property: "_roomAlpha"
                from: 0.0; to: 1.0
                duration: 240
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: keysWin; property: "_slapScale"
                from: Motion.slapScale; to: 1.0
                duration: Motion.slapMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Motion.curveKinetic
            }
            NumberAnimation {
                target: keysWin; property: "_slapRot"
                from: 3.4; to: 1.2
                duration: Motion.slapMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Motion.curveKinetic
            }
        }
        NumberAnimation {
            target: keysWin; property: "_tapeAlpha"
            from: 0.0; to: 1.0
            duration: Motion.enterMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.curveEnter
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.62 * keysWin._roomAlpha)
        MouseArea { anchors.fill: parent; onClicked: keysWin.close() }
    }

    AmbientWash {
        anchors.fill: parent
        opacity: 0.55 * keysWin._roomAlpha
        drift: false
        fade: 0.48
        strength: 0.50 * Settings.washStrength
        pourOrigin: Qt.point(0.5, 0.5)
    }

    Item {
        id: sheetHost
        anchors.centerIn: parent
        width: Math.min(820, parent.width - Dimens.step10)
        height: Math.min(600, parent.height - Dimens.step10)
        scale: keysWin._slapScale
        rotation: keysWin._slapRot

        MouseArea { anchors.fill: parent }

        Rectangle {
            anchors.fill: parent
            anchors.margins: -3
            anchors.topMargin: 8
            radius: Dimens.radiusRow + 4
            color: "#55000000"
        }

        ClippingRectangle {
            id: paperClip
            anchors.fill: parent
            radius: Dimens.radiusRow
            color: ValenPalette.surface

            Canvas {
                id: ruleCanvas
                anchors.fill: parent
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                Connections {
                    target: ValenPalette
                    function onPrimaryChanged() { ruleCanvas.requestPaint(); }
                }
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);

                    var g = ctx.createLinearGradient(0, 0, width, height);
                    g.addColorStop(0, "rgba(255,248,238,0.035)");
                    g.addColorStop(1, "rgba(0,0,0,0.08)");
                    ctx.fillStyle = g;
                    ctx.fillRect(0, 0, width, height);

                    ctx.strokeStyle = "rgba(255,255,255,0.085)";
                    ctx.lineWidth = 1;
                    for (var y = 84; y < height - 16; y += 28) {
                        ctx.beginPath();
                        ctx.moveTo(0, y + 0.5);
                        ctx.lineTo(width, y + 0.5);
                        ctx.stroke();
                    }

                    var p = ValenPalette.primary;
                    var pr = Math.round(p.r * 255), pg = Math.round(p.g * 255), pb = Math.round(p.b * 255);
                    ctx.strokeStyle = "rgba(" + pr + "," + pg + "," + pb + ",0.34)";
                    ctx.lineWidth = 1.5;
                    ctx.beginPath();
                    ctx.moveTo(44, 0);
                    ctx.lineTo(44, height);
                    ctx.stroke();

                    ctx.strokeStyle = "rgba(" + pr + "," + pg + "," + pb + ",0.14)";
                    ctx.lineWidth = 1;
                    ctx.beginPath();
                    ctx.moveTo(48, 0);
                    ctx.lineTo(48, height);
                    ctx.stroke();

                    var holes = [height * 0.22, height * 0.50, height * 0.78];
                    for (var h = 0; h < holes.length; ++h) {
                        ctx.beginPath();
                        ctx.arc(22, holes[h], 7.5, 0, Math.PI * 2);
                        ctx.fillStyle = "rgba(0,0,0,0.62)";
                        ctx.fill();
                        ctx.strokeStyle = "rgba(255,255,255,0.10)";
                        ctx.lineWidth = 1;
                        ctx.stroke();
                    }
                }
            }

            WallGrain {
                anchors.fill: parent
                strength: 0.52 * Settings.grainStrength
            }

            Rectangle {
                anchors.fill: parent
                radius: paperClip.radius
                color: "transparent"
                border.width: 1
                border.color: ValenPalette.hairline
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.leftMargin: 66
                anchors.rightMargin: Dimens.step6
                anchors.topMargin: 22
                anchors.bottomMargin: 22
                spacing: 14

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 16

                    KineticText {
                        text: "Keys"
                        pixelSize: 32
                        underline: true
                        maxUnderlineWidth: 110
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.maximumWidth: 270
                        Layout.preferredHeight: 36
                        radius: 18
                        color: ValenPalette.fill
                        border.width: 1
                        border.color: filterField.activeFocus ? ValenPalette.primary : ValenPalette.hairline

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 10
                            spacing: 6

                            MaterialIcon { icon: "edit_note"; size: 16; color: ValenPalette.primary }
                            TextInput {
                                id: filterField
                                Layout.fillWidth: true
                                focus: true
                                color: ValenPalette.text
                                font.family: Type.uiFamily
                                font.weight: Font.DemiBold
                                font.pixelSize: 12
                                clip: true
                                onTextChanged: keysWin.filterText = text
                                Keys.onEscapePressed: {
                                    if (text.length > 0) text = "";
                                    else keysWin.close();
                                }

                                Text {
                                    visible: filterField.text.length === 0
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "Filter shortcuts…"
                                    color: ValenPalette.text3
                                    font: filterField.font
                                }
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    ValenTag {
                        width: 68
                        height: 48
                        animate: false
                        clickable: false
                    }
                }

                Text {
                    visible: keysWin.visibleShortcuts.length === 0
                    Layout.topMargin: 24
                    text: "No shortcuts matching \"" + keysWin.filterText + "\""
                    color: ValenPalette.text2
                    font.family: Type.uiMediumFamily
                    font.pixelSize: 14
                }

                GridLayout {
                    visible: keysWin.visibleShortcuts.length > 0
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    columns: 2
                    columnSpacing: 26
                    rowSpacing: 12

                    Repeater {
                        model: keysWin.visibleShortcuts

                        Item {
                            id: keyRow
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 34

                            PenMark {
                                visible: keysWin.filterText.trim().length > 0
                                active: visible
                                kind: "underline"
                                ink: ValenPalette.primary
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: 8
                                opacity: 0.72
                            }

                            RowLayout {
                                anchors.fill: parent
                                spacing: 10

                                Row {
                                    spacing: 4
                                    Repeater {
                                        model: keyRow.modelData.keys

                                        Rectangle {
                                            required property string modelData
                                            height: 27
                                            width: capTxt.implicitWidth + 14
                                            radius: 7
                                            color: ValenPalette.surface2
                                            border.color: ValenPalette.hairline
                                            border.width: 1

                                            Rectangle {
                                                anchors.left: parent.left
                                                anchors.right: parent.right
                                                anchors.bottom: parent.bottom
                                                height: 2.5
                                                radius: 1.5
                                                color: "#99000000"
                                            }

                                            Text {
                                                id: capTxt
                                                anchors.centerIn: parent
                                                anchors.verticalCenterOffset: -0.5
                                                text: modelData
                                                color: ValenPalette.text
                                                font.family: Type.uiFamily
                                                font.weight: Font.DemiBold
                                                font.pixelSize: 11
                                            }
                                        }
                                    }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: keyRow.modelData.desc
                                    color: ValenPalette.text2
                                    font.family: Type.uiMediumFamily
                                    font.weight: Font.Medium
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "Sound Notebook · Valentines v2"
                        color: ValenPalette.text3
                        font.family: Type.uiMediumFamily
                        font.pixelSize: 11
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: "Type to filter · Esc to take down"
                        color: ValenPalette.text3
                        font.family: Type.uiMediumFamily
                        font.pixelSize: 11
                    }
                }
            }
        }

        Rectangle {
            opacity: keysWin._tapeAlpha
            width: 88; height: 24
            x: -20; y: 6; rotation: -31
            color: ValenPalette.tape
            radius: 1
        }
        Rectangle {
            opacity: keysWin._tapeAlpha
            width: 88; height: 24
            x: parent.width - 68; y: 6; rotation: 31
            color: ValenPalette.tape
            radius: 1
        }
        Rectangle {
            opacity: keysWin._tapeAlpha * 0.85
            width: 74; height: 22
            x: parent.width - 56; y: parent.height - 26; rotation: -28
            color: ValenPalette.tape
            radius: 1
        }
    }
}
