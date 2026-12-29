pragma ComponentBehavior: Bound

import QtQuick
import "../common"

// Choices side by side, each over a small living scene:
// [{ value, title, desc, icon, note, stars, orbits, haze, speed }].
Item {
    id: root

    property var options: []
    property var current
    property int columns: 2
    property int cell: 124
    // Things to know rather than to choose.
    property bool still: false
    property real clock: 0
    signal picked(var value)

    readonly property int rows: Math.ceil(root.options.length / root.columns)
    implicitHeight: root.rows * root.cell + (root.rows - 1) * 10 + 28

    Grid {
        x: 16
        y: 14
        columns: root.columns
        spacing: 10

        Repeater {
            model: root.options

            delegate: Item {
                id: card
                required property var modelData
                required property int index
                readonly property bool on: !root.still && card.modelData.value === root.current
                readonly property bool hot: mouse.containsMouse || card.activeFocus
                width: (root.width - 32 - (root.columns - 1) * 10) / root.columns
                height: root.cell
                scale: mouse.pressed ? 0.98 : 1
                activeFocusOnTab: !root.still
                Accessible.role: root.still ? Accessible.StaticText : Accessible.RadioButton
                Accessible.name: card.modelData.title
                Accessible.checked: card.on
                Keys.onReturnPressed: event => root.still ? event.accepted = false : root.picked(card.modelData.value)
                Keys.onSpacePressed: event => root.still ? event.accepted = false : root.picked(card.modelData.value)
                Behavior on scale {
                    NumberAnimation {
                        duration: Theme.t100
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: card.on ? Theme.alpha(Theme.lift, 0.92) : Theme.alpha(Theme.raised, card.hot && !root.still ? 0.92 : 0.7)
                    border.width: card.on || card.activeFocus ? 2 : 1
                    border.color: card.on ? Theme.khaki : card.hot && !root.still ? Theme.hoverEdge : Theme.hairline
                }
                ShaderEffect {
                    anchors.fill: parent
                    anchors.margins: 2
                    opacity: card.on ? 0.9 : 0.55
                    visible: card.modelData.stars !== undefined
                    readonly property vector2d size: Qt.vector2d(width, height)
                    readonly property vector2d pointer: Qt.vector2d(0, 0)
                    readonly property real cut: 0
                    readonly property real t: 7 + (root.clock - 7) * (card.modelData.speed ?? 0)
                    readonly property real seed: 0.35
                    readonly property real flip: 0
                    readonly property real grown: 1
                    readonly property real stars: card.modelData.stars ?? 0
                    readonly property real orbits: card.modelData.orbits ?? 0
                    readonly property real haze: card.modelData.haze ?? 0
                    readonly property real bass: 0
                    readonly property color accent: Theme.ryoku ? Theme.accent : Theme.rawAccent
                    readonly property color gold: Theme.gold
                    readonly property vector4d shift: Theme.shift
                    readonly property real day: Theme.light ? 1 : 0
                    readonly property vector4d wash: Theme.wash
                    fragmentShader: Qt.resolvedUrl(Theme.ryoku ? "../shaders/sceneengrave.frag.qsb" : "../shaders/scene.frag.qsb")
                }
                Icon {
                    id: sign
                    x: 16
                    y: 16
                    name: card.modelData.icon ?? ""
                    size: 22
                    color: card.on ? Theme.select : Theme.gold
                }
                Txt {
                    anchors.left: sign.right
                    anchors.leftMargin: 12
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.verticalCenter: sign.verticalCenter
                    text: card.modelData.title
                    elide: Text.ElideRight
                    font.pixelSize: 15
                    weight: Font.DemiBold
                    color: card.on ? Theme.select : Theme.text1
                }
                Txt {
                    x: 16
                    y: 48
                    width: parent.width - 32
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    text: card.modelData.desc ?? ""
                    font.pixelSize: 13
                    color: Theme.text2
                }
                Txt {
                    x: 16
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 13
                    width: parent.width - 32
                    elide: Text.ElideRight
                    text: card.modelData.note ?? ""
                    mono: true
                    font.pixelSize: 12
                    color: Theme.gold
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    enabled: !root.still
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked(card.modelData.value)
                }
            }
        }
    }
}
