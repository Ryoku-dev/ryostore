pragma ComponentBehavior: Bound

import QtQuick
import "../common"

// The editions, as two cards with a sketch of each.
Item {
    id: root

    // The cards' height.
    property int cell: 150
    implicitHeight: root.cell + 2 * 14

    Row {
        x: 16
        y: 14
        spacing: 10

        Repeater {
            model: ["sparkfrost", "ryoku"]

            Item {
                id: card
                required property string modelData
                readonly property bool rk: card.modelData === "ryoku"
                readonly property var worn: Theme.dress(card.modelData, Theme.colours)
                readonly property bool chosen: Editions.current === card.modelData
                width: (root.width - 32 - 10) / 2
                height: root.cell

                Rectangle {
                    anchors.fill: parent
                    color: card.rk ? "#000000" : "#101820"
                    border.width: card.chosen ? 2 : 1
                    border.color: card.chosen ? Theme.khaki : (mouse.containsMouse ? Theme.hoverEdge : Theme.hairline)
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
                    readonly property real haze: 1
                    readonly property real bass: 0
                    readonly property color accent: card.rk ? card.worn.main : card.worn.raw
                    readonly property color gold: card.worn.metal
                    readonly property vector4d shift: card.worn.shift
                    readonly property real day: 0
                    readonly property vector4d wash: Qt.vector4d(0, 0, 0, 0)
                    fragmentShader: Qt.resolvedUrl(card.rk ? "../shaders/sceneengrave.frag.qsb" : "../shaders/scene.frag.qsb")
                    Pulse {
                        id: pulse
                        anchors.fill: parent
                    }
                }
                RyokuMark {
                    visible: card.rk
                    x: 18
                    y: 18
                    size: 34
                    color: "#CDC4BA"
                    tip: card.worn.main
                }
                Star {
                    visible: !card.rk
                    x: 18
                    y: 18
                    size: 34
                    color: Theme.colours === "theme" ? "#F7E3A3" : card.worn.metal
                    glow: 0.5
                }
                Txt {
                    x: 18
                    y: 64
                    text: I18n.t("edition_" + card.modelData).toUpperCase()
                    weight: Font.DemiBold
                    font.pixelSize: 15
                    font.letterSpacing: 1.8
                    color: card.rk ? "#E6DED4" : "#F8F4E7"
                }
                Txt {
                    x: 18
                    y: 86
                    width: card.width * 0.60
                    wrapMode: Text.WordWrap
                    maximumLineCount: 3
                    text: I18n.t("edition_" + card.modelData + "Desc")
                    font.pixelSize: 12
                    color: card.rk ? "#CDC4BA" : "#B7C6D5"
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Editions.choose(card.modelData)
                }
            }
        }
    }
}
