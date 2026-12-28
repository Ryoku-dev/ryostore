pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.ansi.style

// What plays, on the line. Its sign stops it, its words open the pane, a line under them tells how far it is, and with
// more than one player the count at its end goes round them.
BarPart {
    id: root
    property int up: 0
    signal opened()

    readonly property var options: Config.options?.ansi?.bar?.media
    readonly property var player: MprisController.activePlayer
    readonly property var players: Array.from(MprisController.selectablePlayers ?? [])
    readonly property bool several: root.players.length > 1
    readonly property bool playing: MprisController.isPlaying
    readonly property bool keys: root.options?.keys ?? false
    readonly property string song: [MprisController.titleOf(root.player), (root.options?.artist ?? true) ? MprisController.artistOf(root.player) : ""].filter(part => part).join(" - ")
    readonly property string count: root.several ? (Math.max(0, root.players.indexOf(root.player)) + 1) + "/" + root.players.length : ""
    readonly property int lead: root.keys ? 9 : 3
    readonly property int tail: root.several ? root.count.length + 2 : 0
    // For a moment the words tell what the wheel did: which player it is now, or how loud.
    property string told: ""
    function tell(words: string): void { root.told = words; quiet.restart() }
    Timer { id: quiet; interval: 1300; onTriggered: root.told = "" }

    function go(by: int): void { if (MprisController.stepPlayer(by)) root.tell(MprisController.playerDisplayName(MprisController.activePlayer)) }
    function louder(by: int): void {
        const next = Tui.clamp(MprisController.volume + by * 0.05, 0, 1)
        MprisController.setVolume(next)
        root.tell(Tui.say(Translation.tr("Volume")) + " " + Math.round(next * 100) + "%")
    }
    onTurned: by => {
        const what = root.options?.wheel ?? "songs"
        if (what === "players") root.go(-by)
        else if (what === "volume") root.louder(by)
        else if (by > 0) MprisController.previous()
        else MprisController.next()
    }

    wanted: root.player !== null && root.song.length > 0
    elastic: true
    shrinks: true
    own: root.lead + Math.max(root.song.length, root.told.length) + root.tail
    least: root.lead + 9 + root.tail
    most: root.lead + Math.round(Tui.clamp(Number(root.options?.length ?? 40), 8, 100)) + root.tail
    value: root.song
    tone: root.playing ? Tui.fg : Tui.dim

    property real gone: 0
    readonly property bool timed: (root.options?.progress ?? true) && root.wanted
    function read(): void { const whole = MprisController.lengthOf(root.player); root.gone = whole > 0 ? Tui.clamp(MprisController.positionOf(root.player) / whole, 0, 1) : 0 }
    onSongChanged: root.read()
    Timer { interval: 1000; repeat: true; running: root.timed && root.playing; triggeredOnStart: true; onTriggered: root.read() }

    component Sign: BarPiece {
        id: sign
        property string word: ""
        property color ink: root.accent
        up: root.up
        width: (sign.word.length + 1) * Tui.cw
        TText { elide: Text.ElideNone; say: sign.word; font.bold: true; color: sign.containsMouse ? Tui.fg : sign.ink }
    }
    Row {
        y: -root.up
        Sign { visible: root.keys; word: "<<"; enabled: MprisController.canGoPrevious; Accessible.name: Translation.tr("Previous"); onClicked: MprisController.previous() }
        Sign { word: root.playing ? "|>" : "||"; ink: root.playing ? root.accent : Tui.dim; Accessible.name: Translation.tr("Play or pause"); onClicked: MprisController.togglePlaying() }
        Sign { visible: root.keys; word: ">>"; enabled: MprisController.canGoNext; Accessible.name: Translation.tr("Next"); onClicked: MprisController.next() }
        BarPiece {
            id: words
            up: root.up
            width: Math.max(0, root.cols - root.lead - root.tail) * Tui.cw
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            onClicked: mouse => mouse.button === Qt.LeftButton ? root.opened() : MprisController.togglePlaying()
            Accessible.name: root.label + " " + root.song
            TText { id: face; width: parent.width; say: root.told.length > 0 ? root.told : root.song; color: root.told.length > 0 || root.open ? root.accent : root.ink }
            Rectangle {
                visible: root.timed && root.gone > 0
                y: Tui.ch - height
                width: Math.round(Math.min(face.implicitWidth, words.width) * root.gone)
                height: Math.max(1, Math.round(Tui.ch / 14))
                color: root.playing ? root.accent : Tui.dim
            }
        }
        BarPiece {
            id: other
            visible: root.several
            up: root.up
            width: root.tail * Tui.cw
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            property real travel: 0
            onClicked: mouse => root.go(mouse.button === Qt.RightButton ? -1 : 1)
            onWheel: wheel => { other.travel += wheel.angleDelta.y; if (Math.abs(other.travel) < 120) return; root.go(other.travel > 0 ? -1 : 1); other.travel = 0 }
            Accessible.name: Translation.tr("Player") + " " + root.count
            Rectangle { x: Tui.cw; width: parent.width - Tui.cw; height: parent.height; color: other.containsMouse ? Tui.accent : Tui.cursorRow }
            TText { x: Math.round(Tui.cw * 1.5); elide: Text.ElideNone; say: root.count; color: other.containsMouse ? Tui.inkOnAccent : root.playing ? Tui.fg : Tui.soft }
        }
    }
}
