pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import "../../../common/functions/LyricsMath.js" as LyricsMath

// The song's words, large, one line after another: the sung one in full ink near the top, what is left and what is gone
// fading with their distance. The page follows the song until the hand scrolls it; a line under the hand is a place to go to.
Item {
    id: root

    property bool live: true
    property color ink: IrisTone.song.ink
    property int size: Math.round(IrisStyle.typeDotS)
    // Where the sung line rests, 0..1 of the height.
    property real rest: 0.28
    signal seekRequested(real seconds)

    readonly property bool wanted: root.live && root.visible
    onWantedChanged: {
        if (!root.wanted) { LyricsService.unsubscribe(root); return }
        LyricsService.subscribe(root)
        Qt.callLater(root.follow)
    }
    Component.onCompleted: if (root.wanted) { LyricsService.subscribe(root); Qt.callLater(root.follow) }
    Component.onDestruction: LyricsService.unsubscribe(root)

    readonly property var lines: LyricsService.status === "ok" && !LyricsMath.isNotice(LyricsService.lyricsLines) ? LyricsService.lyricsLines : []
    readonly property int at: LyricsService.activeIndex
    readonly property bool found: root.lines.length > 0
    readonly property bool looking: LyricsService.status === "loading" || LyricsService.status === "idle"
    property bool wandering: false
    Timer { id: wander; interval: 3200; onTriggered: { root.wandering = false; root.follow() } }
    function follow(): void {
        if (root.wandering || !root.found) return
        glide.stop()
        // Opened in the middle of a song, its line has not been laid out yet: go to it first.
        if (!list.itemAtIndex(Math.max(0, root.at))) list.positionViewAtIndex(Math.max(0, root.at), ListView.Center)
        const y = list.itemAtIndex(Math.max(0, root.at))?.y ?? list.contentY
        const last = Math.max(list.originY, list.originY + list.contentHeight + list.bottomMargin - list.height)
        glide.to = Math.max(list.originY - list.topMargin, Math.min(last, y - root.height * root.rest))
        glide.start()
    }
    onAtChanged: root.follow()
    onLinesChanged: { root.wandering = false; Qt.callLater(() => { list.positionViewAtBeginning(); root.follow() }) }

    ListView {
        id: list
        anchors.fill: parent
        visible: root.found
        clip: true
        model: root.lines
        topMargin: Math.round(root.height * root.rest * 0.4)
        bottomMargin: Math.round(root.height * 0.5)
        cacheBuffer: 400
        boundsBehavior: Flickable.StopAtBounds
        spacing: Math.round(root.size * 0.62)
        onMovementStarted: { glide.stop(); root.wandering = true; wander.restart() }
        onMovementEnded: wander.restart()
        NumberAnimation { id: glide; target: list; property: "contentY"; duration: IrisStyle.duration(620); easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.moveCurve }
        WheelHandler { onWheel: event => { root.wandering = true; wander.restart(); event.accepted = false } }
        delegate: Item {
            id: line
            required property int index
            required property var modelData
            readonly property int far: Math.abs(line.index - root.at)
            readonly property bool sung: line.index === root.at
            width: ListView.view.width
            height: words.height
            opacity: line.sung ? 1 : root.wandering || hover.containsMouse ? 0.72 : root.at < 0 ? 0.5 : Math.max(0.24, 0.5 - 0.06 * (line.far - 1))
            Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(380); easing.type: Easing.InOutQuad } }
            IrisText {
                id: words
                width: parent.width
                // A line dissolves before the edge would cut it.
                opacity: Math.max(0, Math.min(1, Math.min(line.y - list.contentY, list.contentY + list.height - line.y - line.height) / root.size))
                wrapMode: Text.WordWrap
                text: String(line.modelData?.text ?? "").length > 0 ? line.modelData.text : "♪"
                color: root.ink
                font.family: IrisStyle.fontTitle
                font.pixelSize: root.size
                font.weight: IrisStyle.weight(Font.Bold)
            }
            MouseArea {
                id: hover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: { root.wandering = false; root.seekRequested(Number(line.modelData?.time ?? 0)) }
            }
        }
    }
    AlbumWords {
        anchors.centerIn: parent
        width: Math.min(implicitWidth, parent.width)
        visible: !root.found
        voice: "detail"
        color: root.ink
        opacity: 0.7
        text: root.looking ? Translation.tr("Looking for lyrics") : Translation.tr("No lyrics for this song")
    }
}
