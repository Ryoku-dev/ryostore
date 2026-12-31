import QtQuick
import Quickshell.Services.Mpris
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The cover as a print with the title over it, then the live line, the position and the keys.
Item {
    id: root
    property var extra: null
    signal closeAsked()
    implicitWidth: Look.px(380); implicitHeight: col.height + Look.px(30)
    readonly property var p: Ryoku.Media.player
    readonly property bool has: Ryoku.Media.present
    readonly property var players: Ryoku.Media.playerSet.filter(Ryoku.Media.isCandidate)
    readonly property real length: has && p.lengthSupported ? p.length : 0
    function clock(s) { const v = Math.max(0, Math.floor(s)); return Math.floor(v / 60) + ":" + String(v % 60).padStart(2, "0") }
    Component.onCompleted: keys.forceActiveFocus()
    Timer { interval: 500; repeat: true; running: Ryoku.Media.playing; triggeredOnStart: true; onTriggered: root.p?.positionChanged() }
    Column {
        id: col
        x: Look.px(14); y: Look.px(14); width: parent.width - 2 * x; spacing: Look.px(12)
        Item {
            width: parent.width; height: width * 0.86
            readonly property bool art: root.has && !!root.p.trackArtUrl
            Etching { id: cover; anchors.fill: parent; source: parent.art ? root.p.trackArtUrl : Look.art("hand"); how: parent.art && Prefs.prints !== "colour" ? Prefs.prints : "photo"; colour: Prefs.prints === "colour" && parent.art ? 1 : 0; wide: 700; tear: slip.t }
            QtObject { id: slip; property real t: 0 }
            SequentialAnimation { id: jolt; onRunningChanged: Look.boil(root, running); NumberAnimation { target: slip; property: "t"; from: 0; to: 0.8; duration: 60 } PauseAnimation { duration: 240 } NumberAnimation { target: slip; property: "t"; to: 0; duration: 160 } }
            Connections { target: Ryoku.Media; function onLineChanged() { if (!Look.still) jolt.restart() } }
            Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: parent.height * 0.62; gradient: Gradient { GradientStop { position: 0; color: Look.alpha(Look.ground, 0) } GradientStop { position: 0.85; color: Look.alpha(Look.ground, 0.94) } } }
            Column {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: Look.px(8) }
                Say { width: parent.width; voice: "gothic"; size: 54; minimumPixelSize: Look.px(26); fontSizeMode: Text.HorizontalFit; text: root.has ? root.p.trackTitle : I18n.tr("Nothing playing") }
                Say { width: parent.width; voice: "serif"; size: 23; text: root.has ? Ryoku.Theme.joinArtists(root.p.trackArtists, root.p.trackArtist) || root.p.trackAlbum || "" : I18n.tr("Start a song and it is printed here.") }
            }
        }
        Item { width: parent.width; height: Look.px(40); Marks { anchors.fill: parent; arm: Look.px(7); thick: 1; ink: Look.dim } Wave { anchors.fill: parent; anchors.margins: Look.px(6) } }
        Column {
            width: parent.width; spacing: Look.px(4); visible: root.length > 0
            Rake { width: parent.width; height: Look.px(26); label: I18n.tr("Position"); to: root.length || 1; step: 0; value: root.p?.position ?? 0; onDone: v => { if (root.p?.canSeek) root.p.position = v } }
            Item { width: parent.width; height: Look.px(20); Say { voice: "gothic"; size: 18; text: root.clock(root.p?.position ?? 0) } Say { anchors.right: parent.right; voice: "gothic"; size: 18; color: Look.dim; text: root.clock(root.length) } }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; spacing: Look.px(8)
            Key { icon: "shuffle"; bare: true; visible: root.p?.shuffleSupported ?? false; on: root.p?.shuffle ?? false; onClicked: root.p.shuffle = !root.p.shuffle }
            Key { icon: "skip_previous"; enabled_: root.p?.canGoPrevious ?? false; onClicked: root.p.previous() }
            Key { id: keys; width: Look.px(116); icon: Ryoku.Media.playing ? "pause" : "play_arrow"; text: Ryoku.Media.playing ? I18n.tr("Pause") : I18n.tr("Play"); on: Ryoku.Media.playing; enabled_: root.p?.canTogglePlaying ?? false; onClicked: Ryoku.Media.toggle(); Keys.onLeftPressed: if (root.p?.canSeek) root.p.seek(-5); Keys.onRightPressed: if (root.p?.canSeek) root.p.seek(5) }
            Key { icon: "skip_next"; enabled_: root.p?.canGoNext ?? false; onClicked: root.p.next() }
            Key { bare: true; visible: root.p?.loopSupported ?? false; icon: root.p?.loopState === MprisLoopState.Track ? "repeat_one" : "repeat"; on: visible && root.p.loopState !== MprisLoopState.None; onClicked: root.p.loopState = root.p.loopState === MprisLoopState.None ? MprisLoopState.Playlist : root.p.loopState === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None }
        }
        Flow {
            width: parent.width; spacing: Look.px(6); visible: root.players.length > 1
            Repeater { model: root.players; Key { required property var modelData; pill: true; size: 10; text: modelData.identity; on: modelData === root.p; onClicked: Ryoku.Media.choose(modelData) } }
        }
    }
}
