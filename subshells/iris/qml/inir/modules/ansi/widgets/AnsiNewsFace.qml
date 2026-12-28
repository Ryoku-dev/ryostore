pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.services.deferred
import inir.modules.ansi.style

// Headlines, whole: one at a time in a small pane, as many as fit in the others. The next ones come by themselves.
AnsiFace {
    id: root
    readonly property var stories: Array.from(NewsService.articles ?? [])
    readonly property bool told: Boolean(root.pick("showMeta", true))
    readonly property int beat: Number(root.pick("rotateSeconds", 45)) || 45
    property int at: 0
    readonly property var story: root.stories[root.at % Math.max(1, root.stories.length)] ?? null
    readonly property int each: root.told ? 3 : 2
    readonly property int fits: Math.max(1, Math.floor((root.rows + 1) / (root.each + 1)))
    title: Translation.tr("News")
    readonly property bool listed: root.cols >= 36
    status: root.stories.length === 0 ? "" : root.listed ? String(root.stories.length) : (root.at % root.stories.length + 1) + "/" + root.stories.length
    Component.onCompleted: NewsService.fetch("top", "")
    function meta(story: var): string { return [story?.source ?? "", NewsService.formatTime(story?.timestamp ?? 0)].filter(part => part).join("  ") }
    function turn(by: int): void { root.at = (root.at + by + root.stories.length) % Math.max(1, root.stories.length) }
    Timer { interval: root.beat * 1000; repeat: true; running: root.moving && root.stories.length > 1; onTriggered: root.turn(root.listed ? root.fits : 1) }

    TText {
        anchors.centerIn: parent
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        maximumLineCount: 3
        visible: root.stories.length === 0
        label: true
        say: NewsService.loading ? Translation.tr("Reading…") : NewsService.lastError.length > 0 ? NewsService.lastError : Translation.tr("No news")
        color: Tui.dim
    }
    component Story: THand {
        id: item
        property var story: null
        property int most: 2
        height: words.lineCount * Tui.ch + (root.told ? Tui.ch : 0)
        Accessible.role: Accessible.Link
        Accessible.name: item.story?.title ?? ""
        onClicked: NewsService.openArticle(item.story)
        TText {
            id: words
            width: parent.width
            wrapMode: Text.WordWrap
            maximumLineCount: item.most
            say: item.story?.title ?? ""
            font.underline: item.over
        }
        TText { visible: root.told; y: words.lineCount * Tui.ch; width: parent.width; say: root.meta(item.story); color: Tui.dim }
    }
    Story {
        visible: !root.listed && root.story !== null
        width: parent.width
        most: Math.max(1, root.rows - (root.told ? 1 : 0) - 1)
        story: root.story
    }
    Row {
        visible: !root.listed && root.stories.length > 1
        anchors { right: parent.right; bottom: parent.bottom }
        TButton { plain: true; raw: true; focusable: false; label: "<"; name: Translation.tr("Previous"); onClicked: root.turn(-1) }
        TButton { plain: true; raw: true; focusable: false; label: ">"; name: Translation.tr("Next"); onClicked: root.turn(1) }
    }
    Column {
        visible: root.listed
        width: parent.width
        spacing: Tui.ch
        Repeater {
            model: root.listed ? Array.from({ length: Math.min(root.fits, root.stories.length) }, (none, i) => root.stories[(root.at + i) % root.stories.length]) : []
            Story { required property var modelData; width: parent.width; story: modelData }
        }
    }
}
