import QtQuick
import Quickshell.Widgets
import Quickshell.Services.Mpris
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The video shop: a sleeve with the disc sliding out of it, the track, seek bar and keys.
Housing {
    id: root
    property var extra: null
    signal closeAsked()
    implicitWidth: Look.px(420)
    implicitHeight: stack.height + Look.px(40)
    radius: Look.px(30)

    readonly property var p: Ryoku.Media.player
    readonly property bool has: Ryoku.Media.present
    readonly property bool playing: Ryoku.Media.playing
    readonly property var players: Ryoku.Media.playerSet.filter(Ryoku.Media.isCandidate)
    readonly property real length: has && p.lengthSupported ? p.length : 0

    function clock(s) { const v = Math.max(0, Math.floor(s)); return Math.floor(v / 60) + ":" + String(v % 60).padStart(2, "0") }
    function seek(d) { if (p?.canSeek) p.seek(d) }

    Component.onCompleted: { Ryoku.AudioBars.setActive(root, true); keys.forceActiveFocus() }
    Component.onDestruction: Ryoku.AudioBars.setActive(root, false)
    Timer { interval: 500; repeat: true; running: root.playing; triggeredOnStart: true; onTriggered: root.p?.positionChanged() }

    Column {
        id: stack
        x: Look.px(12); y: Look.px(12); width: root.width - Look.px(16) - x * 2
        spacing: Look.px(10)

        // ---- sleeve and disc
        Item {
            width: parent.width; height: Look.px(168)
            // the hero strip behind them, in the agent's colour
            ClippingRectangle {
                anchors.fill: parent; radius: Look.px(16); color: Look.void_
                Slab { x: parent.width * 0.3; y: -Look.px(20); width: parent.width * 0.52; height: parent.height + Look.px(40); lean: 0.26; radius: 0; color: Agents.accent; opacity: root.has ? 0.85 : 0.3 }
                Column {
                    x: parent.width * 0.3 + Look.px(30); spacing: Look.px(16); rotation: 14
                    Repeater { model: 9; Rectangle { width: Look.px(9); height: Look.px(13); radius: 2; color: Look.void_; x: -index * Look.px(2); required property int index } }
                }
                Say { anchors { right: parent.right; rightMargin: Look.px(8); bottom: parent.bottom; bottomMargin: -Look.px(14) } voice: "anton"; size: 54; text: root.playing ? I18n.tr("PLAY") : root.has ? I18n.tr("PAUSE") : I18n.tr("STOP"); color: Look.blend(Look.void_, Look.paper, 0.14) }
            }
            Item {
                id: disc
                width: Look.px(146); height: width; anchors.verticalCenter: parent.verticalCenter
                x: root.playing ? Look.px(118) : root.has ? Look.px(62) : Look.px(20)
                Behavior on x { NumberAnimation { duration: Look.ms(420); easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter } }
                Item {
                    id: spin
                    anchors.fill: parent
                    Rectangle { anchors.fill: parent; radius: width / 2; color: "#0b0b0b"; border.width: Look.px(2); border.color: "#3a3a3a" }
                    Repeater {
                        model: [14, 26, 38, 50]
                        Rectangle { required property int modelData; anchors.centerIn: parent; width: spin.width - Look.px(modelData); height: width; radius: width / 2; color: "transparent"; border.width: 1; border.color: "#2c2c2c" }
                    }
                    ClippingRectangle {
                        anchors.centerIn: parent; width: Look.px(66); height: width; radius: width / 2; color: Agents.accent
                        Image { anchors.fill: parent; source: root.p?.trackArtUrl ?? ""; sourceSize: Qt.size(160, 160); fillMode: Image.PreserveAspectCrop; asynchronous: true }
                        Slab { x: Look.px(10); y: Look.px(8); width: Look.px(18); height: Look.px(6); lean: 0.6; color: "#ffffff" }
                        Rectangle { anchors.centerIn: parent; width: Look.px(13); height: width; radius: width / 2; color: "#0b0b0b"; border.width: Look.px(3); border.color: "#d0d0d0" }
                    }
                    RotationAnimator on rotation { running: root.visible && root.has && !Look.calm; paused: running && !root.playing; from: 0; to: 360; duration: 4200; loops: Animation.Infinite }
                }
            }
            Rectangle {
                id: sleeve
                x: Look.px(10); width: Look.px(152); height: width; anchors.verticalCenter: parent.verticalCenter
                radius: Look.px(10); color: Look.hair
                rotation: -2
                ClippingRectangle {
                    anchors.fill: parent; anchors.margins: Look.px(4); radius: Look.px(7); color: Look.shell
                    Image { id: cover; anchors.fill: parent; source: root.p?.trackArtUrl ?? ""; sourceSize: Qt.size(320, 320); fillMode: Image.PreserveAspectCrop; asynchronous: true }
                    Item {
                        anchors.fill: parent; visible: cover.status !== Image.Ready
                        Pattern { kind: "hatch"; anchors.fill: parent; strength: 0.09 }
                        Icon { anchors.centerIn: parent; name: "music_note"; size: 56; color: Look.rimHi }
                    }
                    // the tape's spine label
                    Rectangle { width: Look.px(16); height: parent.height; color: "#0b0b0b"; Say { anchors.centerIn: parent; rotation: -90; voice: "micro"; size: 10; color: "#cfcfcf"; width: sleeve.height - Look.px(20); horizontalAlignment: Text.AlignHCenter; text: root.p?.identity ?? I18n.tr("No tape") } }
                }
            }
        }

        // ---- the track
        Column {
            width: parent.width; spacing: -Look.px(1)
            Say { width: parent.width; voice: "title"; size: 21; text: root.has ? root.p.trackTitle : I18n.tr("Nothing playing") }
            Say { width: parent.width; size: 14; color: Look.steel; text: root.has ? Ryoku.Theme.joinArtists(root.p.trackArtists, root.p.trackArtist) || root.p.trackAlbum || "" : I18n.tr("Start a song and it shows up here.") }
        }

        // ---- the sound itself
        Row {
            id: bars
            width: parent.width; height: Look.px(34); spacing: Look.px(3)
            Repeater {
                model: 40
                Item {
                    required property int index
                    width: (bars.width - bars.spacing * 39) / 40; height: bars.height
                    Slab {
                        anchors.bottom: parent.bottom; width: parent.width; lean: 0.3; radius: 1
                        height: Math.max(Look.px(3), parent.height * Math.min(1, root.playing ? Ryoku.AudioBars.levels[index] ?? 0 : 0))
                        color: root.length > 0 && index / 40 < root.p.position / root.length ? Look.voltA : Look.rim
                    }
                }
            }
        }
        Column {
            width: parent.width; spacing: Look.px(3)
            visible: root.length > 0
            Slide {
                width: parent.width; height: Look.px(34)
                label: I18n.tr("Position"); showValue: false
                from: 0; to: root.length || 1; step: 0
                value: root.p?.position ?? 0
                onDone: v => { if (root.p?.canSeek) root.p.position = v }
                Keys.onLeftPressed: root.seek(-5)
                Keys.onRightPressed: root.seek(5)
            }
            Item {
                width: parent.width; height: Look.px(16)
                Say { x: Look.px(12); voice: "digits"; size: 13; color: Look.steel; text: root.clock(root.p?.position ?? 0) }
                Say { anchors { right: parent.right; rightMargin: Look.px(12) } voice: "digits"; size: 13; color: Look.steel; text: root.clock(root.length) }
            }
        }

        // ---- the keys
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Look.px(12)
            Dial {
                size: 38; icon: "shuffle"; tip: I18n.tr("Shuffle"); anchors.verticalCenter: parent.verticalCenter
                visible: root.p?.shuffleSupported ?? false
                on: root.p?.shuffle ?? false
                onClicked: root.p.shuffle = !root.p.shuffle
            }
            Dial { size: 46; icon: "skip_previous"; tip: I18n.tr("Previous"); anchors.verticalCenter: parent.verticalCenter; opacity: root.p?.canGoPrevious ? 1 : 0.4; onClicked: root.p?.previous() }
            Act {
                id: keys
                width: Look.px(128); height: Look.px(52); primary: root.playing
                icon: root.playing ? "pause" : "play_arrow"; disk: "#0c0c0c"
                text: root.playing ? I18n.tr("Pause") : I18n.tr("Play")
                enabled_: root.p?.canTogglePlaying ?? false
                onClicked: Ryoku.Media.toggle()
                Keys.onReturnPressed: Ryoku.Media.toggle()
                Keys.onSpacePressed: Ryoku.Media.toggle()
                Keys.onLeftPressed: root.seek(-5)
                Keys.onRightPressed: root.seek(5)
            }
            Dial { size: 46; icon: "skip_next"; tip: I18n.tr("Next"); anchors.verticalCenter: parent.verticalCenter; opacity: root.p?.canGoNext ? 1 : 0.4; onClicked: root.p?.next() }
            Dial {
                size: 38; anchors.verticalCenter: parent.verticalCenter; tip: I18n.tr("Repeat")
                visible: root.p?.loopSupported ?? false
                icon: root.p?.loopState === MprisLoopState.Track ? "repeat_one" : "repeat"
                on: visible && root.p.loopState !== MprisLoopState.None
                onClicked: root.p.loopState = root.p.loopState === MprisLoopState.None ? MprisLoopState.Playlist : root.p.loopState === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None
            }
        }

        // ---- which player
        Flow {
            width: parent.width; spacing: Look.px(6)
            visible: root.players.length > 1
            Repeater {
                model: root.players
                Rectangle {
                    required property var modelData
                    readonly property bool on: modelData === root.p
                    width: Math.min(who.implicitWidth + Look.px(26), stack.width); height: Look.px(28); radius: height / 2
                    color: on ? Look.voltA : hit.containsMouse ? Look.rim : Look.shell
                    activeFocusOnTab: true
                    border.width: activeFocus ? Look.px(3) : 0; border.color: Look.paper
                    Keys.onReturnPressed: Ryoku.Media.choose(modelData)
                    Accessible.role: Accessible.Button; Accessible.name: modelData.identity
                    Say { id: who; anchors.centerIn: parent; width: Math.min(implicitWidth, parent.width - Look.px(16)); voice: "act"; size: 12; text: parent.modelData.identity; color: parent.on ? Look.onVolt : Look.paper }
                    MouseArea { id: hit; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Ryoku.Media.choose(parent.modelData) }
                }
            }
        }
    }
}
