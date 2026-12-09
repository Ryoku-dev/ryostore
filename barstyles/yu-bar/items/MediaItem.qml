import QtQuick
import "../parts"

// What is playing, with its progress and a pause button.
BarItem {
    id: root

    property real titleWidth: look.px(144)

    objectName: "media"
    panel: "media"
    pad: look.px(10)

    Claim {
        backend: root.backend
        topic: "position"
        wanted: root.visible
    }

    Row {
        spacing: root.look.px(10)
        height: root.look.px(32)

        Cover {
            anchors.verticalCenter: parent.verticalCenter
            width: root.look.px(26)
            height: root.look.px(26)
            corner: root.look.px(6)
            look: root.look
            art: root.backend.trackArt
        }
        Column {
            y: Math.round((parent.height - height) / 2)
            width: root.titleWidth
            spacing: root.look.px(1)
            T {
                objectName: "mediaTitle"
                width: parent.width
                look: root.look
                text: root.backend.trackTitle
                font.pixelSize: root.look.type(12)
                renderType: root.look.barRender
            }
            Meta {
                width: parent.width
                height: Math.max(10, root.look.px(11))
                look: root.look
                label: root.backend.trackArtist
                font.pixelSize: root.look.type(8)
                renderType: root.look.barRender
            }
            Rectangle {
                width: parent.width
                height: Math.max(1, root.look.px(2))
                color: root.look.faint
                Rectangle {
                    width: root.backend.trackLength > 0
                        ? parent.width * Math.min(1, root.backend.trackPosition / root.backend.trackLength) : 0
                    height: parent.height
                    color: root.look.brutal ? root.look.accentText : root.look.mark
                }
            }
        }
        Item {
            objectName: "mediaToggle"
            anchors.verticalCenter: parent.verticalCenter
            width: root.look.px(28)
            height: root.look.px(28)
            Icon {
                id: playMark
                anchors.centerIn: parent
                name: root.backend.playing ? "pause" : "play"
                size: root.look.px(18)
                tone: root.look.brutal ? root.look.accentText : root.look.mark
                // only the mark moves: pressed it gives, and it springs back
                // when play and pause swap
                property real give: playArea.pressed ? 1 : 0
                Behavior on give {
                    enabled: root.look.lively
                    NumberAnimation { duration: root.look.brutal ? 70 : root.look.hoverMs; easing.type: root.look.ease }
                }
                scale: 1 - (root.look.brutal ? 0.18 : 0.12) * playMark.give
                // Galdr turns the new mark in by a facet, Shizuka lets it come
                // up out of the paper; Brutalismo just cuts to it
                onNameChanged: if (root.visible && !root.look.brutal && root.look.lively) swap.restart()
                ParallelAnimation {
                    id: swap
                    NumberAnimation {
                        target: playMark; property: "rotation"
                        from: root.look.galdr ? -45 : 0; to: 0
                        duration: root.look.moveMs; easing.type: Easing.OutCubic
                    }
                    NumberAnimation {
                        target: playMark; property: "opacity"
                        from: root.look.ink ? 0.15 : 1; to: 1
                        duration: root.look.moveMs; easing.type: Easing.OutSine
                    }
                }
            }
            MouseArea {
                id: playArea
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.backend.playPause()
            }
        }
    }
}
