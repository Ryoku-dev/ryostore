pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

Pane {
    id: root
    readonly property bool wanted: root.live && root.visible
    readonly property var lines: Array.from(LyricsService.lyricsLines ?? [])
    readonly property int here: LyricsService.activeIndex
    onWantedChanged: root.wanted ? LyricsService.subscribe(root) : LyricsService.unsubscribe(root)
    Component.onCompleted: if (root.wanted) LyricsService.subscribe(root)
    Component.onDestruction: LyricsService.unsubscribe(root)
    drawing: "mic"
    empty: root.lines.length === 0 ? Translation.tr(MprisController.activePlayer ? "No lyrics for this song" : "Nothing playing") : ""
    ListView {
        id: list
        anchors.fill: parent
        visible: root.lines.length > 0
        clip: true
        interactive: false
        pixelAligned: true
        model: root.lines.length
        currentIndex: root.here
        // The line being sung stays in the middle.
        preferredHighlightBegin: Math.floor(root.rows / 2) * Tui.ch
        preferredHighlightEnd: preferredHighlightBegin + Tui.ch
        highlightRangeMode: ListView.StrictlyEnforceRange
        highlightMoveDuration: Tui.ms(260)
        delegate: TText {
            required property int index
            readonly property var line: root.lines[index]
            readonly property int far: Math.abs(index - root.here)
            width: list.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            maximumLineCount: 5
            say: String(line?.text ?? line ?? "")
            color: far === 0 ? Tui.accent : far > 3 ? Tui.dim : Tui.soft
            font.bold: far === 0
        }
    }
}
