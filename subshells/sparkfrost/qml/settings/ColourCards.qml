pragma ComponentBehavior: Bound

import QtQuick
import "../common"

// Where the colours come from, as three sketches in those very colours: the
// edition's own, yours, the wallpaper's.
Item {
    id: root

    // The cards' height.
    property int cell: 118
    implicitHeight: root.cell + 2 * 14

    function choose(mode) {
        // Older settings said "wallpaper" with the accent.
        if (Settings.o.accent === "wallpaper")
            Settings.o.accent = Theme.ryoku ? "sun" : "ice";
        Settings.o.colorMode = mode;
    }

    Row {
        x: 16
        y: 14
        spacing: 10

        Repeater {
            model: ["theme", "mine", "wallpaper"]

            Item {
                id: card
                required property string modelData
                readonly property bool on: Theme.colourMode === card.modelData
                readonly property bool waits: card.modelData === "wallpaper" && !WallAccent.ready && !WallAccent.picks.main
                readonly property var worn: Theme.dress(Settings.o.edition, card.waits ? "theme" : card.modelData)
                readonly property color main: card.modelData !== "theme" ? card.worn.main : Settings.o.accent === "custom" ? Theme.hex(Settings.o.accentCustom, card.worn.main) : Theme.accents[Settings.o.accent] ?? card.worn.main
                width: (root.width - 32 - 20) / 3
                height: root.cell
                scale: mouse.pressed ? 0.98 : 1
                activeFocusOnTab: true
                Accessible.role: Accessible.RadioButton
                Accessible.name: title.text
                Accessible.checked: card.on
                Keys.onReturnPressed: root.choose(card.modelData)
                Keys.onSpacePressed: root.choose(card.modelData)

                Behavior on scale {
                    NumberAnimation {
                        duration: Theme.t100
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: Qt.darker(card.worn.plate, 1.5)
                    border.width: card.on || card.activeFocus ? 2 : 1
                    border.color: card.on ? Theme.khaki : mouse.containsMouse || card.activeFocus ? Theme.hoverEdge : Theme.hairline
                }
                ShaderEffect {
                    anchors.fill: parent
                    anchors.margins: 2
                    readonly property vector2d size: Qt.vector2d(width, height)
                    readonly property vector2d pointer: Qt.vector2d(0, 0)
                    readonly property real cut: 0
                    readonly property real t: pulse.t
                    readonly property real seed: 0.35
                    readonly property real flip: 0
                    readonly property real grown: 1
                    readonly property real stars: 1
                    readonly property real orbits: 1
                    readonly property real haze: 1.3
                    readonly property real bass: 0
                    readonly property color accent: Theme.ryoku || card.modelData === "theme" ? card.main : card.worn.raw
                    readonly property color gold: card.worn.metal
                    readonly property vector4d shift: card.worn.shift
                    readonly property real day: 0
                    readonly property vector4d wash: Qt.vector4d(0, 0, 0, 0)
                    fragmentShader: Qt.resolvedUrl(Theme.ryoku ? "../shaders/sceneengrave.frag.qsb" : "../shaders/scene.frag.qsb")
                }
                Pulse {
                    id: pulse
                    anchors.fill: parent
                    want: mouse.containsMouse || card.on
                }
                // The three colours, as cut stones.
                Row {
                    x: 16
                    y: 16
                    spacing: 9
                    Repeater {
                        model: [card.main, card.worn.metal, card.worn.plate]
                        delegate: Rectangle {
                            required property color modelData
                            width: 14
                            height: 14
                            rotation: 45
                            antialiasing: true
                            color: modelData
                            border.width: 1
                            border.color: Qt.rgba(1, 1, 1, 0.35)
                        }
                    }
                }
                // Shade behind the words.
                Rectangle {
                    x: 2
                    y: card.height - 78
                    width: parent.width - 4
                    height: 76
                    gradient: Gradient {
                        GradientStop {
                            position: 0
                            color: "transparent"
                        }
                        GradientStop {
                            position: 0.45
                            color: Theme.alpha(Qt.darker(card.worn.plate, 1.8), 0.82)
                        }
                    }
                }
                Txt {
                    id: title
                    x: 14
                    y: card.height - 66
                    width: parent.width - 28
                    text: I18n.t("colors_" + card.modelData)
                    font.pixelSize: 14
                    weight: Font.DemiBold
                    // The card is dark by day too.
                    color: Theme.ryoku ? "#E6DED4" : "#F8F4E7"
                }
                Txt {
                    x: 14
                    y: card.height - 46
                    width: parent.width - 28
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    text: I18n.t(card.waits ? "paletteWaiting" : "colors_" + card.modelData + "Desc")
                    font.pixelSize: 12
                    color: Theme.ryoku ? "#CDC4BA" : "#B7C6D5"
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.choose(card.modelData)
                }
            }
        }
    }
}
