import QtQuick
import QtQuick.Layouts

// CHROMA's OSD capsule (upstream ChromaOsd.qml, aethctl/chroma-shell ac23177):
// the 370x72 card with the accent edge, the glyph block, the mode label, the
// percentage and the notched level track. Sizes, colours, text and the 100 ms
// fill motion are upstream's.
//
// What changed for Ryoku:
// - Upstream watched the default Pipewire sink itself, took `qs ipc call osd
//   volume|brightness|mute` for brightness, armed after 1.4 s and hid after
//   osdDuration in its own PanelWindow on the bar's monitor. Ryoku's OSD feed
//   (the daemon's audio/osd topics) now decides when it shows and hands the
//   kind, level and mute in; components/osd/chroma-osd places this card in
//   Ryoku's OSD window. This file is the card alone.
// - Ryoku also reports the microphone; upstream knew only volume and
//   brightness, so the microphone uses the volume look with its own label
//   (MICROPHONE / MIC MUTED).
// - The face follows shell.fontFamily (Ryoku style uses the desktop font).
Item {
    id: component

    required property var shell

    // "volume" | "brightness" | "mic", as Ryoku's OSD feed names them.
    property string kind: "volume"
    // 0..100, clamped as upstream's reveal() did.
    property int value: 0
    property bool muted: false

    readonly property string mode:
        kind === "brightness"
            ? "BRIGHTNESS"
            : kind === "mic"
                ? (muted ? "MIC MUTED" : "MICROPHONE")
                : muted ? "MUTED" : "VOLUME"

    readonly property color accent:
        muted
            ? shell.uiPalette[0]
            : mode === "BRIGHTNESS"
                ? shell.uiPalette[2]
                : shell.uiPalette[5]

    implicitWidth: 370
    implicitHeight: 72

    Rectangle {
        id: card

        width: 370
        height: 72

        color: shell.background
        radius: shell.panelRadius
        border.width: shell.borderWidth
        border.color: component.accent
        clip: true

        Rectangle {
            anchors {
                left: parent.left
                top: parent.top
                bottom: parent.bottom
            }
            width: 7
            color: component.accent
        }

        RowLayout {
            anchors {
                fill: parent
                leftMargin: 18
                rightMargin: 14
                topMargin: 10
                bottomMargin: 10
            }
            spacing: 13

            Rectangle {
                Layout.preferredWidth: 42
                Layout.fillHeight: true
                radius: shell.controlRadius
                color: component.accent

                Text {
                    anchors.centerIn: parent
                    text: component.mode === "BRIGHTNESS"
                        ? "☀"
                        : component.muted
                            ? "×"
                            : "♪"
                    color: shell.ink
                    font.pixelSize: Math.round(20 * shell.fontScale)
                    font.weight: Font.Black
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: component.mode
                        color: shell.text
                        font.family: shell.fontFamily
                        font.pixelSize: Math.round(10 * shell.fontScale)
                        font.weight: Font.Black
                        font.letterSpacing: 1.3
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: component.value + "%"
                        color: component.accent
                        font.family: shell.fontFamily
                        font.pixelSize: Math.round(14 * shell.fontScale)
                        font.weight: Font.Black
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 12
                    color: shell.surfaceHover
                    radius: shell.controlRadius
                    clip: true

                    Rectangle {
                        width: parent.width * component.value / 100
                        height: parent.height
                        radius: shell.controlRadius
                        color: component.accent

                        Behavior on width {
                            NumberAnimation {
                                duration: 100
                                easing.type: Easing.OutCubic
                            }
                        }
                    }

                    Row {
                        anchors.fill: parent
                        spacing: 12
                        Repeater {
                            model: 28
                            Rectangle {
                                required property int index
                                width: 2
                                height: parent.height
                                color: shell.background
                                opacity: 0.45
                            }
                        }
                    }
                }
            }
        }
    }
}
