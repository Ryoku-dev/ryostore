pragma ComponentBehavior: Bound

import QtQuick
import "../bar"
import "../common"
import "../panels"
import "../services"

// A setting whose choices are pictures: each card draws, live and in your
// own colours, what the bar would show.
Item {
    id: root

    property string key: ""
    property string desc: ""
    property int index: 0
    property bool last: false
    property real baseDelay: 0
    // [{ value, label }]
    property var options: []
    property string current: ""
    property var sound: null
    // What the pictures are of: "" the bar's middle (by value), or "hour",
    // "season", "weather" (values are WMO codes), "moon", "day", "star", "rings", or
    // "edge", the edges of the equalizer's picture.
    property string of: ""
    signal picked(string value)

    property int columns: root.options.length % 3 === 0 ? 3 : 2
    readonly property real cardW: (root.width - 2 * Theme.s5 - (root.columns - 1) * 10) / root.columns

    width: parent ? parent.width : 400
    implicitHeight: words.hit ? words.height + grid.height + Theme.s4 : 0
    height: root.implicitHeight
    clip: !words.hit

    SettingRow {
        id: words
        key: root.key
        desc: root.desc
        index: root.index
        baseDelay: root.baseDelay
        last: true
    }

    Grid {
        id: grid
        x: Theme.s5
        y: words.height
        visible: words.hit
        opacity: words.opacity
        columns: root.columns
        spacing: 10

        Repeater {
            model: root.options

            delegate: Rectangle {
                id: card
                required property var modelData
                readonly property string value: card.modelData.value
                readonly property bool chosen: root.current === card.value

                width: root.cardW
                height: 82
                color: card.chosen ? Theme.alpha(Theme.lift, 0.9) : Theme.alpha(Theme.raised, mouse.containsMouse ? 0.95 : 0.7)
                border.width: card.chosen || card.activeFocus ? 2 : 1
                border.color: card.chosen ? Theme.khaki : (mouse.containsMouse || card.activeFocus ? Theme.hoverEdge : Theme.hairline)
                activeFocusOnTab: true
                Accessible.role: Accessible.RadioButton
                Accessible.name: card.modelData.label
                Accessible.checked: card.chosen
                Keys.onReturnPressed: root.picked(card.value)
                Keys.onSpacePressed: root.picked(card.value)

                Rectangle {
                    id: pic
                    x: 6
                    y: 6
                    width: card.width - 12
                    height: 44
                    clip: true
                    color: Theme.alpha(Theme.deepest, 0.85)

                    // What it draws: "land", "tacet", a theme of SoundWave,
                    // or a mode of Ambience.
                    readonly property string shows: root.of === "edge" ? "edge" : root.of !== "" ? (["star", "rings"].includes(root.of) ? "star" : "land") : ({
                            land: "land",
                            ice: "ice",
                            waves: Scenery.choice === "waves" ? Scenery.look : "tacet",
                            stars: Settings.o.starMode
                        })[card.value] ?? card.value
                    readonly property bool scene: ["ice", "aurora", "ember", "astral", "print"].includes(pic.shows)

                    Loader {
                        asynchronous: true
                        active: pic.shows === "land"
                        anchors.fill: parent
                        sourceComponent: Landscape {
                            free: 1
                            land: 1
                            picture: root.of !== ""
                            modeOf: root.of === "hour" ? card.value : (root.of === "season" ? "sun" : root.of === "moon" || root.of === "day" ? "moon" : Settings.o.skyMode)
                            seasonOf: root.of === "season" ? card.value : (root.of === "weather" ? "off" : Settings.o.skySeason)
                            dayOf: root.of === "day" ? card.value : "none"
                            moonOf: root.of === "moon" ? card.value : Settings.o.skyMoon
                            codeOf: ["season", "moon", "day"].includes(root.of) ? 0 : (root.of === "weather" ? Number(card.value) : -1)
                            // All of it is one stretch, with the clock out
                            // of the picture.
                            born: 4
                            gapL: Qt.vector2d(0, width)
                            gapR: Qt.vector2d(width + 400, width + 400)
                            box: Qt.vector2d(width + 100, width + 300)
                        }
                    }
                    Loader {
                        asynchronous: true
                        active: pic.shows === "edge"
                        anchors.fill: parent
                        sourceComponent: Item {
                            id: art
                            readonly property string wears: card.value !== "auto" ? card.value : (Theme.ryoku ? "frame" : "wave")
                            PrintScene {
                                anchors.fill: parent
                                opacity: 0.8
                            }
                            Loader {
                                anchors.fill: parent
                                active: art.wears === "frame"
                                sourceComponent: ArtEdge {
                                    sound: root.sound
                                    cut: 10
                                    gap: 2
                                    reach: 6
                                    disc: 4
                                }
                            }
                            Loader {
                                width: parent.width
                                height: parent.height
                                active: !["frame", "none"].includes(art.wears)
                                sourceComponent: SoundWave {
                                    sound: root.sound
                                    look: art.wears === "wave" ? inPanel : art.wears
                                    lineY: stands ? height - 9 : height / 2
                                }
                            }
                        }
                    }
                    Loader {
                        asynchronous: true
                        active: pic.shows === "star"
                        enabled: false
                        anchors.centerIn: parent
                        sourceComponent: StarButton {
                            preview: true
                            look: root.of === "star" ? card.value : Settings.o.starLook
                            rings: root.of === "rings" ? card.value : Settings.o.starRings
                            scale: 40 / Math.max(40, height)
                        }
                    }
                    Loader {
                        asynchronous: true
                        active: pic.scene
                        anchors.fill: parent
                        sourceComponent: SoundWave {
                            sound: root.sound
                            look: pic.shows
                            from: "right"
                            lineY: stands ? height - 9 : height / 2
                            cold: look === "ice" && Settings.o.iceCold ? Math.max(0.35, Scenery.cold) : 0
                        }
                    }
                    Loader {
                        asynchronous: true
                        active: pic.shows === "tacet"
                        anchors.fill: parent
                        sourceComponent: TacetWave {
                            levels: root.sound?.bands ?? []
                            playing: true
                        }
                    }
                    Loader {
                        asynchronous: true
                        active: pic.shows !== "land" && pic.shows !== "star" && pic.shows !== "edge" && pic.shows !== "tacet" && !pic.scene
                        anchors.fill: parent
                        sourceComponent: Ambience {
                            mode: pic.shows
                            levels: root.sound?.bands ?? []
                        }
                    }
                }
                Txt {
                    x: 10
                    width: card.width - 20
                    y: 56
                    text: card.modelData.label
                    elide: Text.ElideRight
                    font.pixelSize: 13
                    weight: card.chosen ? Font.DemiBold : Font.Normal
                    color: card.chosen ? Theme.select : Theme.text1
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked(card.value)
                }
            }
        }
    }

    Rectangle {
        visible: !root.last && words.hit
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Theme.hairline
    }
}
