import QtQuick
import shell.services as Ryoku

// Compact Sound Deck hover peek pill with thumbnail, inline skip/pause, and progress bar.
Rectangle {
    id: peek
    required property var style
    required property var controller
    property bool wanted: false
    readonly property bool hovered: peekHover.hovered

    width: 288
    height: 60
    radius: style.cardRadius
    color: Qt.alpha(style.surface, style.trayAlpha)
    border.width: 1
    border.color: Ryoku.Media.playing ? Qt.alpha(style.primary, 0.42) : style.frameBorder
    opacity: wanted ? 1.0 : 0.0
    visible: wanted || opacity > 0.01
    clip: true

    Behavior on opacity { enabled: !peek.style.reduceMotion; NumberAnimation { duration: 150 } }

    HoverHandler { id: peekHover }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: event => {
            if (event.button === Qt.RightButton) Ryoku.Media.toggle();
            else peek.controller.openTab("media");
        }
    }

    Row {
        anchors { fill: parent; leftMargin: 10; rightMargin: 10; bottomMargin: 2 }
        spacing: 10

        Rectangle {
            width: 38; height: 38
            radius: Math.max(5, peek.style.cardRadius - 5)
            anchors.verticalCenter: parent.verticalCenter
            clip: true
            color: peek.style.cardFill
            border.width: 1; border.color: peek.style.frameBorder

            Image {
                id: peekArt
                anchors.fill: parent
                visible: Boolean(Ryoku.Media?.player?.trackArtUrl)
                source: String(Ryoku.Media?.player?.trackArtUrl || "")
                sourceSize.width: 80; sourceSize.height: 80
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
            StrataIcon {
                visible: !peekArt.visible || peekArt.status === Image.Error
                anchors.centerIn: parent; width: 15; height: 15
                name: Ryoku.Media.playing ? "disc" : "play"
                tint: peek.style.primary
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 134
            spacing: 1
            Text {
                width: parent.width; elide: Text.ElideRight
                text: String(Ryoku.Media?.player?.trackTitle || "Active Media")
                color: peek.style.fg
                font { family: peek.style.fontSans; pixelSize: 12; weight: Font.Bold }
            }
            Text {
                width: parent.width; elide: Text.ElideRight
                text: String(Ryoku.Media?.player?.trackArtist || Ryoku.Media?.player?.identity || "Sound Deck")
                color: peek.style.fgMuted
                font { family: peek.style.fontSans; pixelSize: 10 }
            }
        }

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3

            Rectangle {
                width: 24; height: 24; radius: 12
                color: pkPrevHov.containsMouse ? peek.style.hoverFill : "transparent"
                StrataIcon { anchors.centerIn: parent; width: 11; height: 11; name: "prev"; tint: peek.style.fgMuted }
                MouseArea {
                    id: pkPrevHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: if (Ryoku.Media?.player && Ryoku.Media.player.canGoPrevious) Ryoku.Media.player.previous()
                }
            }

            Rectangle {
                width: 28; height: 28; radius: 14
                color: peek.style.primary
                scale: pkPlayHov.pressed ? 0.88 : 1.0
                Behavior on scale { enabled: !peek.style.reduceMotion; NumberAnimation { duration: 90 } }
                StrataIcon { anchors.centerIn: parent; width: 11; height: 11; name: Ryoku.Media.playing ? "pause" : "play"; tint: peek.style.accentFg }
                MouseArea {
                    id: pkPlayHov; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onClicked: Ryoku.Media.toggle()
                }
            }

            Rectangle {
                width: 24; height: 24; radius: 12
                color: pkNextHov.containsMouse ? peek.style.hoverFill : "transparent"
                StrataIcon { anchors.centerIn: parent; width: 11; height: 11; name: "next"; tint: peek.style.fgMuted }
                MouseArea {
                    id: pkNextHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: if (Ryoku.Media?.player && Ryoku.Media.player.canGoNext) Ryoku.Media.player.next()
                }
            }
        }
    }

    Rectangle {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 2
        color: peek.style.wash(0.10)
        Rectangle {
            width: parent.width * peek.controller.railMediaProgress
            height: parent.height
            color: peek.style.tertiary
            Behavior on width { enabled: !peek.style.reduceMotion; NumberAnimation { duration: 200 } }
        }
    }
}
