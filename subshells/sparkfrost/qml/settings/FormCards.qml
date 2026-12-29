pragma ComponentBehavior: Bound

import QtQuick
import "../common"

// The bar's form, as cards (like the form cards in Ryoku's QS Bar Settings):
// a small drawing of each style, its name and one line. The chosen one gets
// the game's selection: a 2 px khaki frame and pale-yellow text.
Item {
    id: root

    readonly property var styles: [
        {
            key: "line",
            name: I18n.t("styleLine"),
            desc: I18n.t("styleLineDesc")
        },
        {
            key: "band",
            name: I18n.t("styleBand"),
            desc: I18n.t("styleBandDesc")
        },
        {
            key: "shards",
            name: I18n.t("styleShards"),
            desc: I18n.t("styleShardsDesc")
        },
        {
            key: "engraved",
            name: I18n.t("styleEngraved"),
            desc: I18n.t("styleEngravedDesc")
        }
    ]

    implicitHeight: 2 * 132 + 10 + 2 * 14

    Grid {
        x: 16
        y: 14
        columns: 2
        spacing: 10

        Repeater {
            model: root.styles

            delegate: Item {
                id: card
                required property var modelData
                readonly property bool chosen: Theme.barStyle === card.modelData.key

                width: (root.width - 32 - 10) / 2
                height: 132

                Rectangle {
                    anchors.fill: parent
                    color: card.chosen ? Theme.alpha(Theme.lift, 0.9) : Theme.alpha(Theme.raised, mouse.containsMouse ? 0.95 : 0.7)
                    border.width: card.chosen ? 2 : 1
                    border.color: card.chosen ? Theme.khaki : (mouse.containsMouse ? Theme.hoverEdge : Theme.hairline)
                }

                // A sketch of the style.
                Item {
                    x: 12
                    y: 12
                    width: card.width - 24
                    height: 44

                    // Line: a hairline with stars and an emblem.
                    // Repeated items place themselves by id, not by parent:
                    // while the cards are rebuilt (a new language) a
                    // delegate can be without a parent for a moment.
                    Item {
                        id: lineSketch
                        anchors.fill: parent
                        visible: card.modelData.key === "line"

                        Rule {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width
                        }
                        Repeater {
                            model: 4
                            Star {
                                required property int index
                                x: 6 + index * 14
                                y: (lineSketch.height - height) / 2
                                size: index === 1 ? 11 : 7
                                color: index === 1 ? Theme.select : Theme.text1
                            }
                        }
                        Txt {
                            anchors.centerIn: parent
                            text: "14:24"
                            font.pixelSize: 13
                            weight: Font.DemiBold
                            style: Text.Outline
                            styleColor: Theme.card
                        }
                    }
                    // Band: a slate band, a framed tab, pills.
                    Item {
                        id: bandSketch
                        anchors.fill: parent
                        visible: card.modelData.key === "band"

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width
                            height: 24
                            color: Theme.alpha(Theme.card, 0.95)
                            border.width: 1
                            border.color: Theme.hairline
                        }
                        Rectangle {
                            x: 6
                            anchors.verticalCenter: parent.verticalCenter
                            width: 16
                            height: 16
                            color: "transparent"
                            border.width: 2
                            border.color: Theme.khaki
                        }
                        Repeater {
                            model: 3
                            Rectangle {
                                required property int index
                                x: bandSketch.width - 18 - index * 24
                                y: (bandSketch.height - height) / 2
                                width: 20
                                height: 12
                                radius: 6
                                color: "transparent"
                                border.width: 1.5
                                border.color: Theme.hairlineStrong
                            }
                        }
                    }
                    // Shards: three angled plates.
                    Item {
                        anchors.fill: parent
                        visible: card.modelData.key === "shards"

                        Shard {
                            x: 0
                            y: 8
                            width: parent.width * 0.34
                            height: 28
                            kind: "start"
                            tip: 8
                            cut: 6
                            glint: false
                        }
                        Shard {
                            x: parent.width * 0.38
                            y: 6
                            width: parent.width * 0.26
                            height: 32
                            kind: "prism"
                            tip: 8
                            glint: false
                        }
                        Shard {
                            x: parent.width * 0.68
                            y: 8
                            width: parent.width * 0.32
                            height: 28
                            kind: "end"
                            tip: 8
                            cut: 6
                            glint: false
                        }
                    }
                }

                // Engraved: lines, a low sun, the clock's marked box.
                Item {
                    id: cutSketch
                    x: 12
                    y: 12
                    width: card.width - 24
                    height: 44
                    visible: card.modelData.key === "engraved"
                    clip: true
                    Rectangle {
                        x: parent.width * 0.72
                        y: 16
                        width: 34
                        height: 34
                        radius: 17
                        color: "#e2342a"
                    }
                    Repeater {
                        model: 11
                        Rectangle {
                            required property int index
                            y: index * 4
                            width: cutSketch.width
                            height: index % 3 === 0 ? 2 : 1
                            color: Theme.alpha("#CDC4BA", 0.55)
                        }
                    }
                    MarkedBox {
                        anchors.centerIn: parent
                        width: 58
                        height: 26
                        Txt {
                            anchors.centerIn: parent
                            text: "14:24"
                            font.pixelSize: 13
                            weight: Font.DemiBold
                        }
                    }
                }
                Txt {
                    x: 14
                    y: 68
                    text: card.modelData.name.toUpperCase()
                    weight: Font.DemiBold
                    font.pixelSize: 13
                    font.letterSpacing: 1.6
                    color: card.chosen ? Theme.select : Theme.text1
                }
                Txt {
                    x: 14
                    y: 90
                    width: card.width - 28
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    text: card.modelData.desc
                    font.pixelSize: 12
                    color: Theme.text3
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Settings.o.barStyle = card.modelData.key
                }
            }
        }
    }
}
