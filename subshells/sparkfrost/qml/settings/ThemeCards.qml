pragma ComponentBehavior: Bound

import QtQuick
import "../common"

// The themes as small sketches in their own colours: the ones that come with
// the shell, then yours. A click puts one on.
Item {
    id: root

    readonly property var all: Themes.ready.map(t => ({
                title: I18n.t(t.name),
                look: t.look,
                own: false
            })).concat(Themes.saved.map(t => ({
                title: t.name,
                look: t.look,
                own: true,
                theme: t
            })))
    readonly property int per: 3

    implicitHeight: grid.implicitHeight + 2 * 14

    Grid {
        id: grid
        x: 16
        y: 14
        columns: root.per
        spacing: 10

        Repeater {
            model: root.all

            delegate: Item {
                id: card
                required property var modelData
                readonly property var look: card.modelData.look
                readonly property bool rk: card.look.edition === "ryoku"
                readonly property bool on: Themes.now !== "" && Themes.wears(card.look)
                // One that says nothing of colours leaves the ones worn now.
                readonly property string from: card.look.colorMode ?? Theme.colours
                readonly property var worn: Theme.dress(card.look.edition, card.look.accent === "wallpaper" && card.from === "theme" ? "wallpaper" : card.from)
                readonly property color accent: card.from !== "theme" || card.look.accent === "wallpaper" ? card.worn.main : card.look.accent === "custom" && card.look.accentCustom ? card.look.accentCustom : Theme.accents[card.look.accent] ?? Theme.accents.ice
                readonly property color ink: card.from !== "theme" ? card.worn.metal : card.rk ? "#CDC4BA" : "#D7C396"
                width: (root.width - 32 - (root.per - 1) * grid.spacing) / root.per
                height: 112
                scale: mouse.pressed ? 0.98 : 1
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: card.modelData.title
                Keys.onReturnPressed: Themes.apply(card.look)
                Keys.onSpacePressed: Themes.apply(card.look)

                Behavior on scale {
                    NumberAnimation {
                        duration: Theme.t100
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: card.rk ? "#050403" : "#0d161e"
                    border.width: card.on || card.activeFocus ? 2 : 1
                    border.color: card.on ? Theme.khaki : mouse.containsMouse || card.activeFocus ? Theme.hoverEdge : Theme.hairline
                }
                ShaderEffect {
                    visible: card.look.scenes !== false
                    anchors.fill: parent
                    anchors.margins: 2
                    readonly property vector2d size: Qt.vector2d(width, height)
                    readonly property vector2d pointer: Qt.vector2d(0, 0)
                    readonly property real cut: 0
                    readonly property real t: pulse.t
                    readonly property real seed: 0.35
                    readonly property real flip: 0
                    readonly property real grown: 1
                    readonly property real stars: (card.look.sceneStars ?? 100) / 100
                    readonly property real orbits: (card.look.sceneOrbits ?? 100) / 100
                    readonly property real haze: (card.look.sceneHaze ?? 100) / 100
                    readonly property real bass: 0
                    readonly property color accent: card.worn.shift.w > 0 && !card.rk ? card.worn.raw : card.accent
                    readonly property vector4d shift: card.worn.shift
                    readonly property color gold: card.ink
                    readonly property real day: 0
                    readonly property vector4d wash: Qt.vector4d(0, 0, 0, 0)
                    fragmentShader: Qt.resolvedUrl(card.rk ? "../shaders/sceneengrave.frag.qsb" : "../shaders/scene.frag.qsb")
                }
                Pulse {
                    id: pulse
                    anchors.fill: parent
                    want: mouse.containsMouse || card.on
                }

                // Its bar: the star, the stops, the sound, the figures.
                Rectangle {
                    x: 10
                    y: 10
                    width: parent.width - 20
                    height: 20
                    color: Qt.rgba(1, 1, 1, card.look.barStyle === "line" ? 0 : 0.06)
                    border.width: card.look.barStyle === "shards" ? 1 : 0
                    border.color: Theme.alpha(card.ink, 0.4)

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 1
                        color: Theme.alpha(card.ink, 0.45)
                    }
                    Star {
                        x: 5
                        anchors.verticalCenter: parent.verticalCenter
                        size: 14
                        color: card.look.starLook === "auto" && card.from !== "theme" ? card.ink : ["auto", "gold"].includes(card.look.starLook) ? "#F7E3A3" : card.look.starLook === "silver" ? "#dfe6ee" : card.look.starLook === "ice" ? "#bfeefc" : card.accent
                        glow: 0.6
                    }
                    Row {
                        anchors.centerIn: parent
                        height: 12
                        spacing: 3
                        Repeater {
                            model: 13
                            delegate: Rectangle {
                                required property int index
                                y: (12 - height) / 2
                                width: 2
                                height: 3 + 9 * Math.abs(Math.sin(index * 1.1 + pulse.t * 1.6)) * (1 - Math.abs(index - 6) / 9)
                                color: card.accent
                            }
                        }
                    }
                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: 7
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 5
                        Repeater {
                            model: 3
                            delegate: Rectangle {
                                width: 5
                                height: 5
                                rotation: 45
                                antialiasing: true
                                color: Theme.alpha(card.ink, 0.8)
                            }
                        }
                    }
                }
                Rectangle {
                    x: 2
                    y: parent.height - height - 2
                    width: parent.width - 4
                    height: 56
                    gradient: Gradient {
                        GradientStop {
                            position: 0
                            color: "transparent"
                        }
                        GradientStop {
                            position: 0.55
                            color: card.rk ? "#e6050403" : "#e60d161e"
                        }
                    }
                }
                Txt {
                    x: 14
                    y: parent.height - 32
                    width: parent.width - 28 - (tools.visible ? tools.width : 0)
                    text: card.modelData.title
                    font.pixelSize: 14
                    weight: Font.DemiBold
                    color: card.rk ? "#E6DED4" : "#F8F4E7"
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Themes.apply(card.look)
                }
                Row {
                    id: tools
                    visible: card.modelData.own
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    y: parent.height - 38

                    GlyphBtn {
                        icon: "arrowUpRight"
                        iconSize: 14
                        label: I18n.t("export")
                        onClicked: Themes.give(card.modelData.theme)
                    }
                    GlyphBtn {
                        icon: "trash"
                        iconSize: 14
                        label: I18n.t("lnDrop")
                        onClicked: Themes.drop(card.modelData.title)
                    }
                }
            }
        }
    }
}
