pragma ComponentBehavior: Bound
import QtQuick
import inir.services
import inir.modules.common
import inir.modules.shared.rest
import inir.modules.nihil.style

// A quiet version of the lock dial. The minute lights one more mark, with no continuous animation.
RestWindow {
    id: rest
    fadeIn: NihilStyle.durationLong
    fadeOut: NihilStyle.durationRecede
    readonly property var player: (Config.options?.idle?.restMedia ?? true) ? MprisController.activePlayer : null
    readonly property string title: MprisController.titleOf(rest.player)

    backdrop: Component {
        Rectangle {
            id: back
            property var screen: null
            color: NihilStyle.pictureShade
            Image {
                anchors.fill: parent
                source: back.screen ? rest.wallpaperOf(back.screen) : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                retainWhileLoading: true
                cache: false
                sourceSize: Qt.size(back.width, back.height)
                opacity: 0.42
            }
        }
    }

    face: Component {
        Item {
            id: face
            readonly property int diameter: Math.round(Math.min(width * 0.77, height * 0.61))
            NRing {
                id: dial
                anchors.centerIn: parent
                width: face.diameter
                height: width
                level: DateTime.clock.date.getMinutes() / 60
                tickColor: Qt.alpha(NihilStyle.pictureInk, 0.34)
                fillColor: NihilStyle.highlightTint
                trackColor: Qt.alpha(NihilStyle.pictureShade, 0.34)

                Column {
                    anchors.centerIn: parent
                    width: Math.round(dial.width * 0.72)
                    spacing: NihilStyle.spacing
                    NDisplay {
                        width: parent.width
                        text: DateTime.timeDisplay
                        size: Math.round(parent.width / Math.max(3, text.length * 0.6))
                        horizontalAlignment: Text.AlignHCenter
                        color: NihilStyle.pictureInk
                    }
                    NText {
                        width: parent.width
                        text: DateTime.date
                        horizontalAlignment: Text.AlignHCenter
                        font.pixelSize: Math.min(NihilStyle.textTitle, Math.round(dial.width * 0.05))
                        color: NihilStyle.pictureInk
                    }
                }
            }

            Row {
                visible: rest.title.length > 0
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: dial.bottom
                anchors.topMargin: NihilStyle.spacing * 3
                spacing: NihilStyle.spacing
                NIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "music"
                    color: NihilStyle.highlightTint
                }
                NText {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, face.width * 0.68)
                    readonly property string artist: MprisController.artistOf(rest.player)
                    text: artist ? rest.title + "  ·  " + artist : rest.title
                    font.pixelSize: NihilStyle.textLarge
                    color: NihilStyle.pictureInk
                }
            }
        }
    }
}
