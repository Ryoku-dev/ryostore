pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"
import "../services"
import "../panels"
import "../common/Daylight.js" as Daylight

// What the player shows, and the buttons chosen in Settings. Ryoku: a piece of
// the dock's plate, the song a sun on the horizon of its sea (seaplate.frag).
// Frost: a record of ice on a piece of the lake, the cover its label, a needle
// that follows the song (record.frag).
Item {
    id: root

    property bool out: true
    // 0..1, how far the ice has come; the plate comes as the dock's does
    // (DockFall).
    property real come: 1
    property bool atLeft: false
    readonly property bool ink: Theme.ryoku
    readonly property var kept: Array.from(Settings.o.mpButtons)
    readonly property bool withVolume: root.kept.includes("volume")
    readonly property bool withPlayers: root.kept.includes("players") && Media.players.length > 0
    readonly property rect pic: Qt.rect(122, 34, 140, 140)
    readonly property bool plain: GraphicsInfo.api === GraphicsInfo.Software

    width: root.ink ? 736 : 518
    height: root.ink ? 208 : 206

    // With no graphics card no shader draws: a plain plate.
    Rectangle {
        anchors.fill: parent
        visible: root.plain
        color: Theme.panel
        border.width: 1
        border.color: Theme.hairlineStrong
    }

    // While it plays the record turns and its grooves carry the sound, or the
    // sea rises with it; not in game mode, where only the needle or the sun
    // moves.
    Pulse {
        id: life
        want: root.out && Media.playing
        property real last: 0
        property real gone: 0
        readonly property bool hears: life.on
        onHearsChanged: Sound.hold(life, life.hears, true)
        Component.onDestruction: Sound.hold(life, false, true)
        onTChanged: {
            const step = life.t - life.last;
            life.last = life.t;
            if (step > 0 && step < 1)
                life.gone = (life.gone + step * 0.9) % 6.2831853;
        }
    }

    Item {
        id: disc
        visible: false
        width: root.ink ? 140 : 92
        height: width
        layer.enabled: true
        layer.textureSize: Qt.size(width * 2, height * 2)
        layer.mipmap: true
        layer.smooth: true
        Art {
            id: label
            anchors.fill: parent
            source: Media.art
            fallback: Media.artFallback
            loadHeight: 300
            play: false
        }
    }
    Image {
        id: made
        visible: false
        asynchronous: true
        mipmap: true
        source: root.ink ? "" : Qt.resolvedUrl("../assets/player/ice.png")
    }
    ShaderEffect {
        anchors.fill: parent
        visible: !root.ink && !root.plain && made.status === Image.Ready
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property real come: root.come
        readonly property real flip: root.atLeft ? 1 : 0
        readonly property real part: Math.max(0, Math.min(1, seek.shown))
        readonly property real day: Theme.light ? 1 : 0
        readonly property real t: 0
        readonly property real turned: life.gone
        property real has: label.ready ? 1 : 0
        Behavior on has {
            NumberAnimation {
                duration: Theme.t500
            }
        }
        readonly property var l0: life.on ? Sound.l0 : Qt.vector4d(0, 0, 0, 0)
        readonly property var l1: life.on ? Sound.l1 : Qt.vector4d(0, 0, 0, 0)
        readonly property var l2: life.on ? Sound.l2 : Qt.vector4d(0, 0, 0, 0)
        readonly property var l3: life.on ? Sound.l3 : Qt.vector4d(0, 0, 0, 0)
        readonly property color accent: Theme.rawAccent
        readonly property color ink: "#D9BE8A"
        readonly property vector4d shift: Theme.shift
        readonly property var first: disc
        readonly property var second: made
        fragmentShader: Qt.resolvedUrl("../shaders/record.frag.qsb")
    }
    Loader {
        anchors.fill: parent
        active: root.ink && !root.plain
        sourceComponent: ShaderEffect {
            id: sea
            readonly property vector2d size: Qt.vector2d(width, height)
            readonly property real t: life.t
            readonly property real sun: side.x + Math.max(0, Math.min(1, seek.shown)) * side.width
            property real lit: Media.present ? 1 : 0
            property real hot: seek.hot ? 1 : 0
            property real has: label.ready ? 1 : 0
            Behavior on lit {
                NumberAnimation {
                    duration: Theme.t500
                }
            }
            Behavior on hot {
                NumberAnimation {
                    duration: Theme.t200
                }
            }
            Behavior on has {
                NumberAnimation {
                    duration: Theme.t500
                }
            }
            readonly property vector4d none: Qt.vector4d(0, 0, 0, 0)
            readonly property vector4d l0: life.on ? Sound.l0 : sea.none
            readonly property vector4d l1: life.on ? Sound.l1 : sea.none
            readonly property vector4d l2: life.on ? Sound.l2 : sea.none
            readonly property vector4d l3: life.on ? Sound.l3 : sea.none
            readonly property real beat: life.on ? Math.min(1, Sound.l0.x) : 0
            readonly property real day: Theme.light ? 1 : 0
            readonly property real grain: Theme.grain
            readonly property vector4d frame: Qt.vector4d(root.pic.x, root.pic.y, root.pic.width, 11)
            readonly property vector4d line_: Qt.vector4d(seek.y + seek.height / 2, side.x, side.x + side.width, 0)
            // The year and its feasts, as over the dock.
            readonly property var kinds: ["spring", "summer", "autumn", "winter"]
            readonly property var year: Settings.o.skySeason === "off" ? [0, 0, 0, 0] : Daylight.seasons(sea.kinds.includes(Settings.o.skySeason) ? sea.kinds.indexOf(Settings.o.skySeason) + 0.5 : Daylight.year(clock.date, Settings.o.latitude))
            readonly property vector4d season: Qt.vector4d(sea.year[0], sea.year[1], sea.year[2], sea.year[3])
            readonly property string feast: Settings.o.skyDays ? Daylight.feast(clock.date, Settings.o.skyBirthday) : "none"
            readonly property real lamps: (Daylight.FEASTS[sea.feast] ?? Daylight.FEASTS.none).lights
            readonly property color tint: Theme.alpha(Theme.deepest, 0.95)
            readonly property color hair: Theme.hairlineStrong
            readonly property color ink: Theme.text2
            readonly property color fire: Theme.accentLit
            readonly property color leaf_: Theme.accent
            readonly property color warm: Theme.accent.hslHue > 0.2 && Theme.accent.hslHue < 0.88 ? Theme.warmGold : Theme.accent
            readonly property bool dyed: Settings.o.skyBranch === "wallpaper" && WallAccent.ready
            readonly property color dye: sea.dyed ? Qt.rgba(WallAccent.color.r, WallAccent.color.g, WallAccent.color.b, 1) : Qt.rgba(1, 1, 1, 0)
            readonly property vector4d tree: Qt.vector4d(62, 148, 116, 1)
            readonly property var pic: disc
            readonly property var grown: grownMap
            Image {
                id: grownMap
                visible: false
                source: Qt.resolvedUrl("../assets/player/tree.png")
                mipmap: true
                asynchronous: true
            }
            fragmentShader: Qt.resolvedUrl("../shaders/seaplate.frag.qsb")
            SystemClock {
                id: clock
                precision: SystemClock.Hours
            }
        }
    }
    Icon {
        visible: root.ink && !label.ready
        x: root.pic.x + (root.pic.width - width) / 2
        y: root.pic.y + (root.pic.height - height) / 2
        name: "music"
        size: 40
        color: Theme.text2
    }

    // ── What lies on it: shown once the ice has frozen.
    Item {
        id: view
        anchors.fill: parent
        opacity: root.ink ? 1 : Math.max(0, Math.min(1, (root.come - 0.62) / 0.33))
        visible: opacity > 0
        Item {
            id: sheet
            anchors.fill: parent
            Sparks {
                id: sparks
                x: root.ink ? 192 : root.atLeft ? root.width - 98 : 98
                y: root.ink ? 104 : 100
                spread: 60
                spark: 6
                flareSize: 50
            }

            // ── The words and what is pressed
            Item {
                id: side
                readonly property real clear: side.width
                readonly property real low: root.withVolume ? 0 : 10
                x: root.ink ? 290 : root.atLeft ? 44 : 214
                width: root.ink ? 324 : 260
                height: root.height

                // A long one is read to its end when it comes, and under the
                // pointer.
                ReadOn {
                    id: title
                    y: root.ink ? 23 : 27
                    width: side.clear
                    text: Media.present ? Media.title || Media.source : I18n.t("mpNothing")
                    font.pixelSize: root.ink ? 20 : 19
                    weight: Font.DemiBold
                    // Another long one, while the card is out: from its start.
                    onTextChanged: Qt.callLater(() => {
                        if (root.out && root.come >= 1 && title.longer)
                            soon.restart();
                    })
                }
                ReadOn {
                    id: by
                    y: title.y + 27
                    width: side.width - (chip.visible ? chip.width + 12 : 0)
                    text: Media.present ? Media.artist || Media.album : I18n.t("mpNothingDesc")
                    font.pixelSize: 14
                    color: Theme.text2
                }
                HoverHandler {
                    id: reader
                    onHoveredChanged: if (reader.hovered) {
                        title.read();
                        by.read();
                    }
                }
                Timer {
                    id: soon
                    interval: 900
                    running: root.out && root.come >= 1 && title.longer
                    onTriggered: title.read()
                }
                // Whose song it is; with more players, a press goes to the next.
                Row {
                    id: chip
                    visible: root.withPlayers
                    x: side.width - width
                    y: title.y + 28
                    spacing: 6
                    opacity: chipMouse.containsMouse && Media.players.length > 1 ? 1 : 0.82
                    Image {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: status === Image.Ready
                        width: 14
                        height: 14
                        sourceSize: Qt.size(28, 28)
                        source: Media.iconFor(Media.player)
                    }
                    Txt {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(implicitWidth, 84)
                        text: I18n.cap(Media.source)
                        font.pixelSize: 12
                        font.underline: chipMouse.containsMouse && Media.players.length > 1
                        color: Theme.text1
                    }
                    Txt {
                        visible: Media.players.length > 1
                        anchors.verticalCenter: parent.verticalCenter
                        text: (Media.players.indexOf(Media.player) + 1) + "/" + Media.players.length
                        font.pixelSize: 12
                        color: Theme.text2
                    }
                }
                MouseArea {
                    id: chipMouse
                    visible: chip.visible
                    anchors.fill: chip
                    anchors.margins: -5
                    hoverEnabled: true
                    cursorShape: Media.players.length > 1 ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: MiniPlayer.run("player")
                }

                OverThread {
                    id: seek
                    y: root.ink ? 97 : title.y + 53
                    width: parent.width
                    bare: root.ink && !root.plain
                    value: Media.progress < 0 ? 0 : Media.progress
                    grips: Media.canSeek
                    onMoved: v => Media.seek(v)
                }

                // Play in the middle, the song before and the next beside it;
                // the time gone and the whole of it at the two ends.
                Item {
                    id: row
                    y: (root.ink ? 128 : title.y + 74) + side.low
                    width: parent.width
                    height: 46
                    component Turn: GlyphBtn {
                        property real at: 0
                        x: row.width / 2 + at - width / 2
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    readonly property real step: root.ink ? 44 : 36
                    // An hour's mix: smaller figures; a day's stream: no room for
                    // more than the three.
                    readonly property int figures: !root.ink && Media.length >= 3600 ? 11 : 13
                    readonly property bool roomy: Media.live || Media.length < 36000
                    Txt {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Media.live ? I18n.t("live") : Media.length > 0 ? Media.time(seek.pressed ? seek.shown * Media.length : Media.position) : ""
                        font.pixelSize: row.figures
                        weight: Font.Medium
                    }
                    Txt {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: Media.length > 0 && !Media.live ? Media.time(Media.length) : ""
                        font.pixelSize: row.figures
                        color: Theme.text2
                    }
                    Turn {
                        at: -2 * row.step - 4
                        visible: root.kept.includes("shuffle") && row.roomy
                        enabled: Media.canShuffle
                        opacity: Media.canShuffle ? 1 : 0.35
                        icon: "shuffle"
                        iconSize: 16
                        active: Media.shuffle
                        label: I18n.t("shuffle")
                        onClicked: Media.toggleShuffle()
                    }
                    Turn {
                        at: -row.step - 2
                        icon: "prev"
                        iconSize: 20
                        opacity: MiniPlayer.canSkip(-1) ? 1 : 0.35
                        label: I18n.t("previous")
                        onClicked: MiniPlayer.run("previous")
                    }
                    Turn {
                        at: row.step + 2
                        icon: "next"
                        iconSize: 20
                        opacity: MiniPlayer.canSkip(1) ? 1 : 0.35
                        label: I18n.t("next")
                        onClicked: MiniPlayer.run("next")
                    }
                    Turn {
                        at: 2 * row.step + 4
                        visible: root.kept.includes("loop") && row.roomy
                        enabled: Media.canLoop
                        opacity: Media.canLoop ? 1 : 0.35
                        icon: Media.loop === "track" ? "repeatOne" : "repeat"
                        iconSize: 16
                        active: Media.loop !== "none"
                        label: I18n.t("repeat")
                        onClicked: Media.cycleLoop()
                    }
                    Item {
                        anchors.centerIn: parent
                        width: 48
                        height: 46
                        scale: mainMouse.pressed ? 0.94 : 1
                        Behavior on scale {
                            NumberAnimation {
                                duration: Theme.t100
                            }
                        }
                        Sigil {
                            anchors.centerIn: parent
                            radius: 21
                            icon: Media.playing ? "pause" : "play"
                            iconSize: 18
                            lit: Media.playing
                            hot: mainMouse.containsMouse
                        }
                        MouseArea {
                            id: mainMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            Accessible.role: Accessible.Button
                            Accessible.name: I18n.t("playPause")
                            onClicked: MiniPlayer.run("play")
                        }
                    }
                }
                // ── How loud the music is
                Item {
                    id: loudRow
                    visible: root.withVolume
                    // Nothing of its own to turn.
                    enabled: MiniPlayer.canLoud
                    opacity: MiniPlayer.canLoud ? 1 : 0.35
                    x: root.ink ? 34 : 14
                    y: root.ink ? 172 : title.y + 122
                    width: parent.width - 2 * x
                    height: 28

                    GlyphBtn {
                        id: less
                        anchors.verticalCenter: parent.verticalCenter
                        icon: "minus"
                        iconSize: 16
                        label: I18n.t("mp_down")
                        onClicked: MiniPlayer.run("down")
                    }
                    OverThread {
                        id: loud
                        x: 44
                        width: parent.width - 88
                        anchors.verticalCenter: parent.verticalCenter
                        value: Math.min(1, MiniPlayer.volume)
                        grips: true
                        direct: true
                        quiet: true
                        onMoved: v => MiniPlayer.setVolume(v)
                    }
                    // While it changes, how much, over the thread's end.
                    Rectangle {
                        id: bubble
                        property bool up: false
                        x: Math.max(44, Math.min(parent.width - 44 - width, 44 + loud.shown * loud.width - width / 2))
                        y: -15
                        width: said.implicitWidth + 14
                        height: 20
                        color: Theme.alpha(Theme.deepest, 0.92)
                        border.width: 1
                        border.color: Theme.alpha(Theme.khaki, 0.6)
                        opacity: bubble.up || loud.pressed ? 1 : 0
                        visible: opacity > 0
                        Behavior on opacity {
                            NumberAnimation {
                                duration: Theme.t200
                            }
                        }
                        Txt {
                            id: said
                            anchors.centerIn: parent
                            text: Math.round(MiniPlayer.volume * 100) + "%"
                            font.pixelSize: 12
                            weight: Font.Medium
                        }
                        Timer {
                            id: down
                            interval: 900
                            onTriggered: bubble.up = false
                        }
                        Connections {
                            target: MiniPlayer
                            function onActsChanged() {
                                if (MiniPlayer.act !== "up" && MiniPlayer.act !== "down")
                                    return;
                                bubble.up = true;
                                down.restart();
                            }
                        }
                    }
                    GlyphBtn {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        icon: "plus"
                        iconSize: 16
                        label: I18n.t("mp_up")
                        onClicked: MiniPlayer.run("up")
                    }
                }
            }
        }
    }
    Connections {
        target: Media
        function onTrackSerialChanged() {
            if (root.out && Theme.live)
                sparks.burst();
        }
    }
    Notches {
        id: notches
    }
    // The wheel goes through the songs, or the clips, one at a time however
    // fast it is spun; over the volume it is the volume's.
    Timer {
        id: turned
        interval: 380
    }
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: e => {
            const n = notches.take(e);
            if (n === 0)
                return;
            if (root.withVolume && loudRow.mapFromItem(root, point.position).y > -12)
                MiniPlayer.run(n > 0 ? "up" : "down");
            else if (!turned.running) {
                turned.start();
                MiniPlayer.run(n > 0 ? "previous" : "next");
            }
        }
    }
}
