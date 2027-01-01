pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The sound panel: now playing, the mixer and the equalizer, as three pages
// under the game's tabs. A new page slides in from the side of its tab, and
// its parts arrive one after another.
Column {
    id: root

    spacing: 14

    readonly property var pages: ["play", "mix", "eq"]
    property int lastIndex: Math.max(0, root.pages.indexOf(ShellState.soundTab))

    PanelTitle {
        width: root.width
        title: I18n.t("sound")
    }

    Tabs {
        width: root.width
        options: [
            {
                label: I18n.t("playback"),
                value: "play"
            },
            {
                label: I18n.t("mixer"),
                value: "mix"
            },
            {
                label: I18n.t("equalizer"),
                value: "eq"
            }
        ]
        current: ShellState.soundTab
        onPicked: v => ShellState.soundTab = v
    }

    Item {
        id: stage
        width: root.width
        height: page.item ? page.item.implicitHeight : 0

        Loader {
            id: page
            width: stage.width
            sourceComponent: ShellState.soundTab === "mix" ? mixPage : (ShellState.soundTab === "eq" ? eqPage : playPage)
            onLoaded: {
                const i = Math.max(0, root.pages.indexOf(ShellState.soundTab));
                const dir = i >= root.lastIndex ? 1 : -1;
                root.lastIndex = i;
                if (Theme.k <= 0)
                    return;
                slide.from = 28 * dir;
                slide.restart();
                fade.restart();
            }
        }

        NumberAnimation {
            property: "x"
            id: slide
            target: page.item
            to: 0
            duration: Math.max(1, Theme.t300)
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            property: "opacity"
            id: fade
            target: page.item
            from: 0
            to: 1
            duration: Math.max(1, Theme.t300)
            easing.type: Easing.OutCubic
        }
    }

    Component {
        id: playPage

        Column {
            width: stage.width
            spacing: 16

            Reveal {
                visible: Media.present
                width: parent.width
                order: 0

                MusicCard {
                    width: stage.width
                    large: true
                }
            }

            Reveal {
                visible: Lyrics.on && Media.present
                width: parent.width
                order: 1

                LyricsView {
                    width: stage.width
                }
            }

            // Nothing playing: a quiet star and a word.
            Reveal {
                visible: !Media.present
                width: parent.width
                order: 0

                Item {
                    width: stage.width
                    height: 120

                    Star {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 24
                        size: 22
                        stretchY: 1.6
                        color: Theme.text3
                    }
                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 70
                        text: I18n.t("nothingPlaying")
                        font.pixelSize: 14
                        color: Theme.text2
                    }
                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 92
                        text: I18n.t("nothingPlayingHint")
                        font.pixelSize: 12
                        color: Theme.text3
                    }
                }
            }

            // More than one player: pick the one to show.
            SectionLabel {
                visible: Media.players.length > 1
                width: parent.width
                text: I18n.t("players")
                order: 1
            }
            Reveal {
                visible: Media.players.length > 1
                width: parent.width
                order: 2

                Flow {
                    width: stage.width
                    spacing: 8

                    Repeater {
                        model: Media.players

                        delegate: Pill {
                            id: chip
                            required property var modelData
                            implicitHeight: 28
                            pad: 8
                            active: chip.modelData === Media.player
                            label: chip.modelData.identity || chip.modelData.dbusName || "?"
                            onClicked: Media.choose(chip.modelData)

                            MediaThumb {
                                anchors.verticalCenter: parent.verticalCenter
                                source: Media.pictureFor(chip.modelData).url
                                spare: Media.pictureFor(chip.modelData).fallback
                                size: 18
                                badge: false
                                fallbackIcon: chip.modelData.isPlaying ? "audioLines" : "music"
                            }
                            Txt {
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.min(implicitWidth, stage.width - 48)
                                elide: Text.ElideRight
                                text: chip.label
                                font.pixelSize: 13
                                weight: Font.Medium
                                color: chip.active ? Theme.select : Theme.text1
                            }
                        }
                    }
                }
            }
        }
    }

    Component {
        id: mixPage

        MixerView {
            width: stage.width
        }
    }

    Component {
        id: eqPage

        EqView {
            width: stage.width
        }
    }
}
