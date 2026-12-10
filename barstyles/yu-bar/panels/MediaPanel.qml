import QtQuick
import "../parts"
import "../lib/format.js" as Format

// The track, its progress, the transport and the volume.
PanelBody {
    id: root

    objectName: "panel-media"
    title: root.look.tr("Now playing")
    meta: root.backend.playerName
    topics: ["position"]
    spacing: 8

    // which player the sound widgets show
    Flow {
        objectName: "sources"
        visible: root.backend.severalSources
        width: parent.width
        spacing: 8
        Repeater {
            model: root.backend.severalSources ? root.backend.mediaSources : []
            delegate: Button {
                required property var modelData
                required property int index
                objectName: "source-" + index
                height: 28
                look: root.look
                label: modelData.key === "" ? root.look.tr("Auto") : modelData.name
                filled: root.backend.mediaSource === modelData.key
                onClicked: root.backend.selectMediaSource(modelData.key)
            }
        }
    }

    T {
        visible: !root.backend.mediaPresent
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        look: root.look
        text: root.look.tr("Nothing playing")
        color: root.look.muted
    }

    Column {
        visible: root.backend.mediaPresent
        width: parent.width
        spacing: 8

        Cover {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 200
            height: 190
            corner: 10
            look: root.look
            art: root.backend.trackArt
        }
        Column {
            width: parent.width
            topPadding: 6
            spacing: 2
            T {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                look: root.look
                text: root.backend.trackTitle
                font.pixelSize: 17
                font.weight: root.look.strongWeight
            }
            T {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                look: root.look
                text: [root.backend.trackArtist, root.backend.trackAlbum].filter(s => s).join(" · ")
                color: root.look.muted
                font.pixelSize: 12
            }
        }
        Column {
            width: parent.width
            spacing: 0
            visible: root.backend.trackLength > 0
            Slider {
                objectName: "seek"
                width: parent.width
                look: root.look
                live: false
                usable: root.backend.canSeek
                opacity: 1
                step: 5 / Math.max(5, root.backend.trackLength)
                value: root.backend.trackLength > 0 ? root.backend.trackPosition / root.backend.trackLength : 0
                onMoved: v => root.backend.seek(v)
            }
            Item {
                width: parent.width
                height: 12
                Meta {
                    look: root.look
                    label: Format.duration(root.backend.trackPosition)
                }
                Meta {
                    anchors.right: parent.right
                    look: root.look
                    label: Format.duration(root.backend.trackLength)
                }
            }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 18

            component Transport: Item {
                id: control
                property var look
                property string icon: ""
                property bool usable: true
                signal clicked()
                width: 44
                height: 44
                opacity: usable ? 1 : 0.35
                Icon {
                    anchors.centerIn: parent
                    name: control.icon
                    size: 20
                    tone: control.look.text
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: control.usable
                    cursorShape: Qt.PointingHandCursor
                    onClicked: control.clicked()
                }
            }

            Transport {
                objectName: "previous"
                look: root.look
                icon: "previous"
                usable: root.backend.canPrevious
                onClicked: root.backend.previousTrack()
            }
            Item {
                objectName: "playPause"
                width: 44
                height: 44
                Plate {
                    anchors.fill: parent
                    radius: root.look.ink ? 22 : root.look.radius
                    chamfer: root.look.galdr ? 11 : 0
                    fill: root.look.controlFill
                }
                Icon {
                    anchors.centerIn: parent
                    name: root.backend.playing ? "pause" : "play"
                    size: 20
                    tone: root.look.controlInk
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.backend.playPause()
                }
            }
            Transport {
                objectName: "next"
                look: root.look
                icon: "next"
                usable: root.backend.canNext
                onClicked: root.backend.nextTrack()
            }
        }
    }

    Item {
        width: parent.width
        height: 24
        visible: root.backend.mediaPresent && (root.backend.playerHasVolume || root.backend.hasOutput)
        Meta {
            id: volumeLabel
            anchors.verticalCenter: parent.verticalCenter
            look: root.look
            label: root.look.tr("Volume")
        }
        Slider {
            objectName: "mediaVolume"
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            width: parent.width - 74
            look: root.look
            value: root.backend.mediaVolume
            onMoved: v => root.backend.setMediaVolume(v)
        }
    }
}
