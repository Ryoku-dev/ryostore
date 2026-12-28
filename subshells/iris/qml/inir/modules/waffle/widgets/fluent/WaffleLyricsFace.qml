pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.waffle.looks
import "../../../common/functions/LyricsMath.js" as LyricsMath

// The song sung along: the line before, small and dim; the sung line large, its words lighting as they are sung; the
// next line waiting under it; the song at the foot. An instrumental stretch is three dots; paused, it all dims.
WaffleWidgetFace {
    id: root

    readonly property var player: MprisController.activePlayer
    readonly property string title: MprisController.titleOf(root.player) ?? ""
    readonly property string artist: MprisController.artistOf(root.player) ?? ""
    readonly property bool hasPlayer: root.player !== null && root.title.length > 0
    readonly property bool wanted: root.moving && root.hasPlayer
    onWantedChanged: root.wanted ? LyricsService.subscribe(root) : LyricsService.unsubscribe(root)
    Component.onCompleted: if (root.wanted) LyricsService.subscribe(root)
    Component.onDestruction: LyricsService.unsubscribe(root)

    readonly property string status: LyricsService.status
    readonly property var lines: root.status === "ok" ? LyricsService.lyricsLines : []
    readonly property bool instrumental: root.lines.length > 0 && LyricsMath.isNotice(root.lines)
    readonly property var stageLines: root.instrumental ? [] : LyricsMath.stage(root.lines)
    readonly property bool singing: root.hasPlayer && root.stageLines.length > 0
    readonly property bool paused: !LyricsService.playing

    // The song's time, read ten times a second while it plays and shows; held otherwise, so nothing ticks.
    property real songTime: 0
    function tick(): void { root.songTime = LyricsService.clockAt(Date.now()) }
    readonly property var clockState: [LyricsService.clockPos, LyricsService.clockMs, LyricsService.playing, root.moving, root.singing]
    onClockStateChanged: root.tick()
    Timer {
        interval: 100
        repeat: true
        running: root.singing && root.moving && LyricsService.playing
        onTriggered: root.tick()
    }

    readonly property int at: root.singing ? LyricsMath.indexAt(root.stageLines, root.songTime) : -1
    readonly property var line: root.at >= 0 ? root.stageLines[root.at] : null
    readonly property bool gap: root.singing && (root.line === null || root.line.gap)
    function wordsNear(from: int, step: int): string {
        for (let i = from; i >= 0 && i < root.stageLines.length; i += step) {
            if (!root.stageLines[i].gap)
                return root.stageLines[i].text
        }
        return ""
    }
    readonly property string before: root.singing ? root.wordsNear(root.at - 1, -1) : ""
    readonly property string after: root.singing ? root.wordsNear(root.at + 1, 1) : ""
    readonly property string now: root.line && !root.line.gap ? root.line.text : ""
    readonly property int sung: root.line && !root.line.gap ? Math.round(LyricsMath.sungTo(root.line.words, root.songTime)) : 0

    function escaped(text: string): string {
        return text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
    }

    FaceBlank {
        face: root
        visible: !root.singing
        glyph: root.instrumental ? "music_note" : root.status === "offline" ? "wifi" : "music"
        title: !root.hasPlayer ? Translation.tr("Play something with words")
            : root.instrumental ? Translation.tr("Instrumental")
            : root.status === "offline" ? Translation.tr("Offline")
            : root.status === "loading" || root.status === "idle" ? Translation.tr("Finding the words…")
            : Translation.tr("No lyrics for this song")
        detail: root.hasPlayer ? root.title : ""
    }

    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: root.small ? 0 : -root.dp(10)
        visible: root.singing
        opacity: root.paused ? 0.55 : 1
        spacing: root.dp(root.small ? 6 : 10)
        Behavior on opacity { NumberAnimation { duration: Looks.effectiveDuration(180) } }

        FaceText {
            width: parent.width
            visible: !root.small && root.before.length > 0
            text: root.before
            font.pixelSize: root.dp(14)
            color: root.foregroundTertiary
        }
        FaceText {
            width: parent.width
            visible: !root.gap
            textFormat: Text.StyledText
            text: "<font color='" + root.foreground + "'>" + root.escaped(root.now.slice(0, root.sung)) + "</font>"
                + "<font color='" + root.foregroundTertiary + "'>" + root.escaped(root.now.slice(root.sung)) + "</font>"
            wrapMode: Text.Wrap
            maximumLineCount: root.small ? 3 : root.large ? 4 : 2
            font.pixelSize: root.dp(root.small ? 17 : root.medium ? 22 : 30)
            font.weight: Font.DemiBold
            lineHeight: 1.05
        }
        Row {
            visible: root.gap
            height: root.dp(root.small ? 24 : 30)
            spacing: root.dp(8)
            Repeater {
                model: 3
                delegate: Rectangle {
                    required property int index
                    readonly property real lit: root.line && root.line.until > root.line.time
                        ? (root.songTime - root.line.time) / (root.line.until - root.line.time) * 3 - index : 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: root.dp(9)
                    height: width
                    radius: width / 2
                    color: lit > 0 ? root.accent : Qt.alpha(root.foreground, 0.22)
                    Behavior on color { ColorAnimation { duration: Looks.effectiveDuration(100) } }
                }
            }
        }
        FaceText {
            width: parent.width
            visible: root.after.length > 0
            text: root.after
            font.pixelSize: root.dp(root.small ? 13 : 15)
            color: root.foregroundSecondary
        }
    }

    FaceText {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        visible: root.singing && !root.small
        text: root.artist.length > 0 ? root.title + " · " + root.artist : root.title
        font.pixelSize: root.dp(12)
        color: root.accent
    }
}
