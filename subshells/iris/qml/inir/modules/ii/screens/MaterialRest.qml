pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.shared.rest

// Material's rest screen: the wallpaper softened behind a minute dial that holds the time, the date under it
// and, while something plays, what it is.
RestWindow {
    id: rest

    readonly property var player: (Config.options?.idle?.restMedia ?? true) ? MprisController.activePlayer : null

    backdrop: Component {
        Item {
            id: back
            property var screen: null

            // Opaque under everything: the blur fades its edges, and the desktop must not show through them.
            Rectangle {
                anchors.fill: parent
                color: Appearance.colors.colLayer0
            }
            Image {
                id: wall
                anchors.fill: parent
                anchors.margins: Appearance.effectsEnabled ? -48 : 0
                source: back.screen ? rest.wallpaperOf(back.screen) : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
                retainWhileLoading: true
                sourceSize.width: Math.round(back.width / 2)
                sourceSize.height: Math.round(back.height / 2)
                visible: !Appearance.effectsEnabled
            }
            Loader {
                anchors.fill: wall
                active: Appearance.effectsEnabled
                sourceComponent: MultiEffect {
                    source: wall
                    blurEnabled: true
                    blurMax: 48
                    blur: 1
                    saturation: 0.15
                }
            }
            Rectangle {
                anchors.fill: parent
                color: Appearance.colors.colLayer0
                opacity: 0.62
            }
        }
    }

    face: Component {
        Item {
            id: face
            readonly property real unit: Math.min(face.width, face.height)
            readonly property real cookie: Math.round(face.unit * 0.42)

            Column {
                anchors.centerIn: parent
                spacing: Math.round(face.unit * 0.035)

                Item {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: face.cookie
                    height: face.cookie

                    MaterialShape {
                        id: shape
                        anchors.fill: parent
                        implicitSize: face.cookie
                        shape: MaterialShape.Shape.Cookie12Sided
                        color: Appearance.colors.colPrimaryContainer
                    }

                    // The minute marker only moves when the minute changes.
                    Item {
                        anchors.fill: parent
                        rotation: DateTime.clock.date.getMinutes() * 6
                        Behavior on rotation {
                            enabled: rest.shown && Appearance.animationsEnabled
                            RotationAnimation {
                                direction: RotationAnimation.Shortest
                                duration: Appearance.animation.elementMove.duration
                                easing.type: Easing.InOutCubic
                            }
                        }
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: Math.round(face.cookie * 0.11)
                            width: Math.round(face.cookie * 0.045)
                            height: width
                            radius: width / 2
                            color: Appearance.colors.colOnPrimaryContainer
                        }
                    }

                    StyledText {
                        anchors.centerIn: parent
                        text: DateTime.timeDisplay
                        font.family: Appearance.font.family.numbers
                        font.pixelSize: Math.round(face.cookie / Math.max(4, text.length * 0.82))
                        font.weight: Font.Medium
                        color: Appearance.colors.colOnPrimaryContainer
                    }
                }

                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: DateTime.date
                    font.family: Appearance.font.family.title
                    font.pixelSize: Math.round(face.cookie * 0.08)
                    font.capitalization: Font.Capitalize
                    color: Appearance.colors.colOnLayer0
                }

                Loader {
                    anchors.horizontalCenter: parent.horizontalCenter
                    active: rest.player !== null && MprisController.titleOf(rest.player).length > 0
                    visible: active
                    sourceComponent: Rectangle {
                        width: Math.min(face.width * 0.6, Math.max(songTitle.implicitWidth, songArtist.implicitWidth) + 72)
                        height: 56
                        radius: height / 2
                        color: Appearance.colors.colSecondaryContainer

                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            x: 10
                            width: parent.width - 24
                            spacing: 12

                            Item {
                                width: 36
                                height: 36
                                anchors.verticalCenter: parent.verticalCenter
                                Rectangle {
                                    anchors.fill: parent
                                    radius: width / 2
                                    color: Appearance.colors.colPrimaryContainer
                                    MaterialSymbol {
                                        anchors.centerIn: parent
                                        text: "music_note"
                                        iconSize: 20
                                        color: Appearance.colors.colOnPrimaryContainer
                                    }
                                }
                                StyledImage {
                                    id: art
                                    anchors.fill: parent
                                    source: MprisController.artUrlOf(rest.player) ?? ""
                                    fillMode: Image.PreserveAspectCrop
                                    sourceSize: Qt.size(72, 72)
                                    visible: false
                                }
                                MultiEffect {
                                    anchors.fill: parent
                                    source: art
                                    visible: art.painted
                                    maskEnabled: true
                                    maskSource: artMask
                                    maskThresholdMin: 0.5
                                    maskSpreadAtMin: 1
                                }
                                Rectangle {
                                    id: artMask
                                    anchors.fill: parent
                                    radius: width / 2
                                    visible: false
                                    layer.enabled: true
                                }
                            }

                            Column {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 48
                                StyledText {
                                    id: songTitle
                                    width: parent.width
                                    text: MprisController.titleOf(rest.player) ?? ""
                                    elide: Text.ElideRight
                                    font.pixelSize: Appearance.font.pixelSize.normal
                                    font.weight: Font.Medium
                                    color: Appearance.colors.colOnSecondaryContainer
                                }
                                StyledText {
                                    id: songArtist
                                    width: parent.width
                                    visible: text.length > 0
                                    text: MprisController.artistOf(rest.player) ?? ""
                                    elide: Text.ElideRight
                                    font.pixelSize: Appearance.font.pixelSize.small
                                    color: ColorUtils.transparentize(Appearance.colors.colOnSecondaryContainer, 0.3)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
