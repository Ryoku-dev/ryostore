pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.shared.rest
import inir.modules.iris.style
import inir.modules.iris.components

// iRiS's rest screen, a standby: the wallpaper dimmed, the date and a large clock low on the left in iRiS's own figures
// and, while something plays, its cover and name under them.
RestWindow {
    id: rest

    readonly property var player: (Config.options?.idle?.restMedia ?? true) ? MprisController.activePlayer : null
    readonly property string title: MprisController.titleOf(rest.player) ?? ""

    backdrop: Component {
        Item {
            id: back
            property var screen: null

            IrisWallpaperView {
                anchors.fill: parent
                screen: back.screen
                live: false
            }
            // Dimmed for rest, and darker where the words sit so they read on any wallpaper.
            Rectangle {
                anchors.fill: parent
                color: "#000000" // iris-literal: the dim of a screen at rest
                opacity: 0.32
            }
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#8c000000" } // iris-literal: shade under the words
                    GradientStop { position: 0.65; color: "#00000000" } // iris-literal: shade under the words
                }
            }
        }
    }

    face: Component {
        Item {
            id: face
            readonly property real unit: Math.min(face.width, face.height)

            Column {
                x: Math.round(face.width * 0.08)
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Math.round(face.height * 0.12)
                spacing: Math.round(face.unit * 0.012)

                IrisText {
                    role: IrisText.Eyebrow
                    color: IrisStyle.onMediaSecondary
                    width: Math.round(face.width * 0.8)
                    elide: Text.ElideRight
                    font.pixelSize: Math.round(Math.max(IrisStyle.typeTitle, face.unit * 0.032))
                    text: DateTime.date
                }

                IrisClock {
                    pixelSize: Math.round(Math.min(face.unit * 0.2, face.width / Math.max(5, text.length * 0.85)))
                    color: IrisStyle.onMedia
                    separatorColor: IrisStyle.accent
                }

                Row {
                    visible: rest.title.length > 0
                    topPadding: Math.round(face.unit * 0.02)
                    spacing: 14

                    IrisArtwork {
                        width: Math.round(Math.max(56 * IrisStyle.density, face.unit * 0.082))
                        height: width
                        source: MprisController.artUrlOf(rest.player) ?? ""
                        decodeSize: Math.ceil(width * 2)
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        IrisText {
                            width: Math.min(implicitWidth, face.width * 0.55)
                            role: IrisText.Name
                            color: IrisStyle.onMedia
                            elide: Text.ElideRight
                            text: rest.title
                        }
                        IrisText {
                            width: Math.min(implicitWidth, face.width * 0.55)
                            visible: text.length > 0
                            role: IrisText.Meta
                            color: IrisStyle.onMediaSecondary
                            elide: Text.ElideRight
                            text: MprisController.artistOf(rest.player) ?? ""
                        }
                    }
                }
            }
        }
    }
}
