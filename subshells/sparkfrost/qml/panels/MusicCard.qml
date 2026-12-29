pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// Now playing as a card in the game's manner, compact for the control
// center and large for the sound panel. Under the pointer the card warms
// its edge, a gleam crosses it, the sound-wave marker slides in at its side
// and the cover's corner ticks open out. A new song slides its title in
// and flashes a flare over the cover. Play turns into pause with a quarter
// turn and a spark; previous and next nudge the way they go; every press
// leaves a ripple. The waveform below is the song's progress line.
Item {
    id: root

    property bool large: false
    readonly property bool hovered: hover.hovered

    implicitHeight: body.item ? body.item.implicitHeight : 0

    onHoveredChanged: {
        if (root.hovered)
            sheen.play();
    }

    HoverHandler {
        id: hover
    }

    // The card's own plate, only under the pointer.
    Rectangle {
        x: -10
        y: -8
        width: root.width + 20
        height: root.implicitHeight + 14
        color: Theme.alpha(Theme.lift, 0.38)
        border.width: 1
        border.color: Theme.hoverEdge
        opacity: root.hovered ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.t200
            }
        }

        Sheen {
            id: sheen
        }
    }

    Marker {
        x: root.hovered ? -32 : -40
        y: (root.large ? 112 : 58) / 2 - height / 2
        opacity: root.hovered ? 1 : 0
        live: Media.playing && ShellState.panelOpen

        Behavior on x {
            NumberAnimation {
                duration: Theme.t300
                easing.type: Easing.OutCubic
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.t200
            }
        }
    }

    Loader {
        id: body
        width: root.width
        sourceComponent: root.large ? largeLayout : compactLayout
    }

    // ── Compact: cover, title and controls on one line, the wave below.
    Component {
        id: compactLayout

        Column {
            width: root.width
            spacing: 8

            Item {
                width: parent.width
                height: 58

                Cover {
                    id: smallCover
                    width: smallCover.landscape ? 103 : 58
                    height: 58
                    hovered: root.hovered

                    Behavior on width {
                        enabled: Theme.k > 0
                        NumberAnimation {
                            duration: Theme.t300
                            easing.type: Easing.OutCubic
                        }
                    }
                }

                TitleBlock {
                    x: smallCover.width + 14
                    width: controls.x - x - 8
                    anchors.verticalCenter: parent.verticalCenter
                }

                Row {
                    id: controls
                    anchors.right: parent.right
                    y: (parent.height - height) / 2 - 6
                    spacing: 6

                    CtrlBtn {
                        icon: "prev"
                        iconSize: 15
                        nudge: -1
                        label: I18n.t("previous")
                        onClicked: Media.previous()
                    }
                    PlayBtn {
                        box: 30
                    }
                    CtrlBtn {
                        icon: "next"
                        iconSize: 15
                        nudge: 1
                        label: I18n.t("next")
                        onClicked: Media.next()
                    }
                }

                // The cover and the title open the sound panel.
                MouseArea {
                    width: controls.x - 6
                    height: parent.height
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ShellState.openSound("play", ShellState.panelScreen, -1)
                }
            }

            TacetSeek {
                width: parent.width
                waveHeight: 26
                bleed: 8
            }
        }
    }

    // ── Large: the cover with the song beside it over a little stardust,
    // the wave, then the controls.
    Component {
        id: largeLayout

        Column {
            width: root.width
            spacing: 14

            Item {
                width: parent.width
                height: Math.max(112, info.implicitHeight)

                Ambience {
                    x: -12
                    y: -10
                    width: parent.width + 24
                    height: parent.height + 20
                    visible: Media.playing && ShellState.panelOpen
                    mode: "stardust"
                    levels: Cava.levels
                    opacity: 0.5
                }
                // The themed wave at the foot of the header, past the words.
                SoundWave {
                    x: Math.round(parent.width * 0.58)
                    width: parent.width - x + 6
                    height: 54
                    y: parent.height - height + 10
                    visible: Media.playing && ShellState.panelOpen
                    opacity: 0.8
                    sound: Sound
                    ask: true
                    look: inPanel
                    from: "right"
                    fadeLen: 40
                    lineY: stands ? height * 0.82 : height * 0.55
                }

                Cover {
                    id: bigCover
                    anchors.verticalCenter: parent.verticalCenter
                    width: bigCover.landscape ? 176 : 112
                    height: bigCover.landscape ? 99 : 112
                    hovered: root.hovered

                    Behavior on width {
                        enabled: Theme.k > 0
                        NumberAnimation {
                            duration: Theme.t300
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on height {
                        enabled: Theme.k > 0
                        NumberAnimation {
                            duration: Theme.t300
                            easing.type: Easing.OutCubic
                        }
                    }
                }

                Column {
                    id: info
                    x: bigCover.width + 18
                    width: parent.width - x
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 5

                    Row {
                        visible: Media.source !== "" && (!Media.hidden || Media.live)
                        spacing: 7

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 5
                            height: 5
                            rotation: 45
                            antialiasing: true
                            color: Theme.gold
                        }
                        Txt {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !Media.hidden
                            text: Media.site !== "" ? Media.source + " · " + Media.site : Media.source
                            font.pixelSize: 12
                            weight: Font.Medium
                            color: Theme.gold
                        }
                        Txt {
                            visible: Media.live
                            anchors.verticalCenter: parent.verticalCenter
                            text: "LIVE"
                            mono: true
                            font.pixelSize: 10
                            weight: Font.DemiBold
                            color: Theme.badge
                        }
                    }
                    TitleBlock {
                        width: parent.width
                        large: true
                    }
                    Txt {
                        visible: Media.album !== ""
                        width: parent.width
                        text: Media.album
                        font.pixelSize: 12
                        color: Theme.text3
                    }
                }
            }

            TacetSeek {
                width: parent.width
                waveHeight: 44
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 18

                CtrlBtn {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "shuffle"
                    iconSize: 16
                    usable: Media.canShuffle
                    active: Media.shuffle
                    label: I18n.t("shuffle")
                    onClicked: Media.toggleShuffle()
                }
                CtrlBtn {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "prev"
                    iconSize: 18
                    nudge: -1
                    label: I18n.t("previous")
                    onClicked: Media.previous()
                }
                PlayBtn {
                    anchors.verticalCenter: parent.verticalCenter
                    box: 46
                    framed: true
                }
                CtrlBtn {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "next"
                    iconSize: 18
                    nudge: 1
                    label: I18n.t("next")
                    onClicked: Media.next()
                }
                CtrlBtn {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: Media.loop === "track" ? "repeatOne" : "repeat"
                    iconSize: 16
                    usable: Media.canLoop
                    active: Media.loop !== "none"
                    label: I18n.t("repeat")
                    onClicked: Media.cycleLoop()
                }
            }
        }
    }

    // Title and artist; a new song slides them in from the right.
    component TitleBlock: Column {
        id: tb

        property bool large: false

        spacing: tb.large ? 4 : 3
        transform: Translate {
            id: slide
        }

        Connections {
            target: Media
            function onTrackSerialChanged() {
                if (Theme.k > 0)
                    slideIn.restart();
            }
        }

        ParallelAnimation {
            id: slideIn

            NumberAnimation {
                property: "x"
                target: slide
                from: 16
                to: 0
                duration: Math.max(1, Theme.t500)
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                property: "opacity"
                target: tb
                from: 0
                to: 1
                duration: Math.max(1, Theme.t300)
                easing.type: Easing.OutCubic
            }
        }

        Txt {
            width: parent.width
            text: Media.title || I18n.t("nothingPlaying")
            font.pixelSize: tb.large ? 19 : 15
            weight: Font.DemiBold
            color: Theme.text1
            wrapMode: tb.large ? Text.Wrap : Text.NoWrap
            maximumLineCount: tb.large ? 2 : 1
        }
        Txt {
            visible: text !== ""
            width: parent.width
            text: Media.artist
            font.pixelSize: tb.large ? 14 : 12
            color: Theme.text2
        }
    }

    // A bare control: hover draws a diamond edge behind it, a press leaves a
    // ripple and nudges the glyph the way it goes.
    component CtrlBtn: Item {
        id: btn

        property string icon: ""
        property real iconSize: 16
        property string label: ""
        property int nudge: 0
        property bool active: false
        property bool usable: true

        signal clicked

        width: btn.iconSize + 16
        height: btn.iconSize + 16
        opacity: btn.usable ? 1 : 0.35
        activeFocusOnTab: btn.usable
        Accessible.role: Accessible.Button
        Accessible.name: btn.label
        Keys.onReturnPressed: btn.press()
        Keys.onSpacePressed: btn.press()

        function press() {
            if (!btn.usable)
                return;
            ripple.burstCentre();
            if (btn.nudge !== 0 && Theme.k > 0)
                kick.restart();
            btn.clicked();
        }

        Rectangle {
            anchors.centerIn: parent
            width: btn.iconSize + 6
            height: width
            rotation: 45
            antialiasing: true
            color: "transparent"
            border.width: 1
            border.color: btn.active ? Theme.khaki : Theme.hoverEdge
            opacity: btnMouse.containsMouse || btn.activeFocus || btn.active ? 1 : 0
            scale: btnMouse.containsMouse || btn.active ? 1 : 0.6

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.t200
                }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: Theme.t300
                    easing.type: Easing.OutBack
                }
            }
        }

        Item {
            width: btn.iconSize
            height: btn.iconSize
            anchors.centerIn: parent

            Icon {
                id: glyph
                name: btn.icon
                size: btn.iconSize
                color: btn.active || btnMouse.containsMouse ? Theme.select : Theme.text2
            }
        }

        SequentialAnimation {
            id: kick

            NumberAnimation {
                property: "x"
                target: glyph
                from: 0
                to: 4 * btn.nudge
                duration: Math.max(1, Theme.t100)
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                property: "x"
                target: glyph
                from: 4 * btn.nudge
                to: 0
                duration: Math.max(1, Theme.t300)
                easing.type: Easing.OutBack
            }
        }

        Ripple {
            id: ripple
            size: btn.width + 14
            diamond: true
        }

        MouseArea {
            id: btnMouse
            anchors.fill: parent
            hoverEnabled: true
            enabled: btn.usable
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.press()
        }
    }

    // Play and pause trade places with a quarter turn; starting the music
    // throws a spark.
    component PlayBtn: Item {
        id: pb

        property real box: 30
        property bool framed: false

        width: pb.box
        height: pb.box
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: Media.playing ? I18n.t("pause") : I18n.t("play")
        Keys.onReturnPressed: pb.press()
        Keys.onSpacePressed: pb.press()

        function press() {
            ring.burstCentre();
            if (!Media.playing)
                spark.burst();
            Media.toggle();
        }

        Rectangle {
            anchors.centerIn: parent
            width: pb.box * 0.72
            height: width
            rotation: 45
            antialiasing: true
            color: pb.framed ? Theme.alpha(Theme.lift, 0.7) : "transparent"
            border.width: pb.framed ? 2 : 1
            border.color: pb.framed ? Theme.khaki : Theme.hoverEdge
            opacity: pb.framed || pbMouse.containsMouse || pb.activeFocus ? 1 : 0
            scale: pbMouse.pressed ? 0.9 : (pbMouse.containsMouse ? 1.08 : 1)

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.t200
                }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: Theme.t200
                    easing.type: Easing.OutCubic
                }
            }
        }

        Icon {
            anchors.centerIn: parent
            name: "play"
            size: pb.box * 0.5
            color: pbMouse.containsMouse || pb.framed ? Theme.select : Theme.text1
            opacity: Media.playing ? 0 : 1
            rotation: Media.playing ? -90 : 0
            scale: Media.playing ? 0.4 : 1

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.t200
                }
            }
            Behavior on rotation {
                NumberAnimation {
                    duration: Theme.t300
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: Theme.t300
                    easing.type: Easing.OutCubic
                }
            }
        }
        Icon {
            anchors.centerIn: parent
            name: "pause"
            size: pb.box * 0.5
            color: pbMouse.containsMouse || pb.framed ? Theme.select : Theme.text1
            opacity: Media.playing ? 1 : 0
            rotation: Media.playing ? 0 : 90
            scale: Media.playing ? 1 : 0.4

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.t200
                }
            }
            Behavior on rotation {
                NumberAnimation {
                    duration: Theme.t300
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: Theme.t300
                    easing.type: Easing.OutCubic
                }
            }
        }

        Ripple {
            id: ring
            size: pb.box + 22
            diamond: true
        }
        Sparks {
            id: spark
            x: pb.width / 2
            y: pb.height / 2
            spread: pb.box * 0.75
            flareSize: pb.box * 0.7
        }

        MouseArea {
            id: pbMouse
            anchors.fill: parent
            anchors.margins: -4
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: pb.press()
        }
    }
}
