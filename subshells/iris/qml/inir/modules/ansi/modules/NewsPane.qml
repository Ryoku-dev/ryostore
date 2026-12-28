pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.services.deferred
import inir.modules.ansi.style

Pane {
    id: root
    property int topic: -1      // -1 the front page
    readonly property var lines: Array.from(NewsService.articles ?? [])
    readonly property string topicName: root.topic < 0 ? "" : NewsService.topics[root.topic]
    status: NewsService.loading ? Translation.tr("Reading…") : root.topic < 0 ? Translation.tr("Headlines") : Translation.tr(root.topicName.charAt(0) + root.topicName.slice(1).toLowerCase())
    drawing: NewsService.loading ? "" : "antenna"
    empty: root.lines.length > 0 ? "" : NewsService.loading ? Translation.tr("Reading…") : NewsService.lastError.length > 0 ? NewsService.lastError : Translation.tr("No news")
    hints: "⏎ " + Translation.tr("Open") + "  ←→ " + Translation.tr("Topic") + "  r " + Translation.tr("Refresh")
    function read(): void { root.topic < 0 ? NewsService.fetch("top", "") : NewsService.fetch("topic", root.topicName) }
    Component.onCompleted: root.read()
    onTopicChanged: root.read()
    function key(event: var): bool {
        const many = NewsService.topics.length + 1
        if (event.key === Qt.Key_Right || event.key === Qt.Key_L) { root.topic = (root.topic + 2) % many - 1; return true }
        if (event.key === Qt.Key_Left || event.key === Qt.Key_H) { root.topic = (root.topic + many) % many - 1; return true }
        if (event.key === Qt.Key_R) { root.topic < 0 ? NewsService.refresh("top", "") : NewsService.refresh("topic", root.topicName); return true }
        return list.key(event)
    }
    TList {
        id: list
        anchors.fill: parent
        active: root.active
        total: root.lines.length
        onUsed: index => { NewsService.openArticle(root.lines[index]); root.done() }
        delegate: TRow {
            readonly property var story: root.lines[index] ?? null
            lead: Tui.padLeft(index + 1, 2)
            words: story?.title ?? ""
            end: root.cols >= 60 ? [story?.source ?? "", NewsService.formatTime(story?.timestamp ?? 0)].filter(s => s).join("  ") : ""
        }
    }
}
