pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.services.deferred
import inir.modules.waffle.looks

// The story on now: its title as large as the room holds, where it comes from and when, keys to the one before and
// after; large lists what comes next under it. A press opens the story.
WaffleWidgetFace {
    id: root

    readonly property var articles: NewsService.articles ?? []
    readonly property int count: root.articles.length
    readonly property int at: root.count > 0 ? (root.widget.headlineIndex ?? 0) % root.count : 0
    readonly property var story: root.count > 0 ? root.articles[root.at] : null
    readonly property var next: Array.from(root.widget.upcomingArticles ?? []).slice(0, 3)

    function meta(article: var): string {
        if (!article) return ""
        return [String(article.source ?? ""), NewsService.formatTime(article.timestamp)].filter(value => value && value.length > 0).join(" · ")
    }

    FaceHead {
        id: head
        face: root
        glyph: "globe"
        title: Translation.tr("News")
        trailing: root.count > 1 && !root.small ? (root.at + 1) + " / " + root.count : ""

        FaceKey {
            face: root
            visible: root.count > 1 && !root.small
            implicitWidth: root.dp(24)
            implicitHeight: root.dp(24)
            glyph: "chevron_left"
            glyphSize: root.dp(13)
            Accessible.name: Translation.tr("Previous")
            onClicked: root.widget._moveHeadline(-1)
        }
        FaceKey {
            face: root
            visible: root.count > 1 && !root.small
            implicitWidth: root.dp(24)
            implicitHeight: root.dp(24)
            glyph: "chevron_right"
            glyphSize: root.dp(13)
            Accessible.name: Translation.tr("Next")
            onClicked: root.widget._moveHeadline(1)
        }
    }

    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: head.height / 2
        width: parent.width
        visible: root.count === 0
        spacing: root.dp(10)

        FaceBlank {
            anchors.centerIn: undefined
            face: root
            glyph: !Network.online ? "wifi" : NewsService.loading ? "globe" : "warning"
            title: !Network.online ? Translation.tr("Offline") : NewsService.loading ? Translation.tr("Loading…") : Translation.tr("No stories")
            detail: !Network.online ? String(Network.offlineReason ?? "") : String(NewsService.lastError ?? "")
        }
        FaceKey {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: !NewsService.loading && !root.small
            face: root
            glyph: "restart"
            label: Translation.tr("Try again")
            onClicked: root.widget._fetch(true)
        }
    }

    MouseArea {
        id: lead
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: head.bottom
        anchors.topMargin: root.dp(8)
        height: root.large ? (parent.height - head.height) * 0.36 : parent.height - head.height - root.dp(8)
        visible: root.story !== null
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        Accessible.role: Accessible.Link
        Accessible.name: title.text
        onClicked: NewsService.openArticle(root.story)

        FaceText {
            id: title
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: source.visible ? source.top : parent.bottom
            anchors.bottomMargin: root.dp(4)
            text: String(root.story?.title ?? "")
            wrapMode: Text.Wrap
            maximumLineCount: Math.max(1, Math.floor(height / Math.max(1, font.pixelSize * 1.25)))
            verticalAlignment: Text.AlignTop
            font.pixelSize: root.dp(root.small ? 15 : root.medium ? 18 : 20)
            font.weight: Font.DemiBold
            lineHeight: 1.08
            color: lead.containsMouse ? root.accent : root.foreground
            Behavior on color { ColorAnimation { duration: Looks.effectiveDuration(100) } }
        }
        FaceText {
            id: source
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            visible: root.widget.showMeta ?? true
            text: root.meta(root.story)
            font.pixelSize: root.dp(12)
            color: root.foregroundTertiary
        }
    }

    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        visible: root.large && root.story !== null

        Repeater {
            model: root.large ? root.next : []

            delegate: MouseArea {
                id: item
                required property var modelData

                width: parent.width
                height: Math.min(root.dp(56), Math.max(0, (root.contentHeight - lead.y - lead.height - root.dp(6)) / Math.max(1, root.next.length)))
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Link
                Accessible.name: String(item.modelData.title ?? "")
                onClicked: NewsService.openArticle(item.modelData)

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Qt.alpha(root.foreground, 0.08)
                }
                Column {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: root.dp(2)
                    FaceText {
                        width: parent.width
                        text: String(item.modelData.title ?? "")
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        font.pixelSize: root.dp(13)
                        font.weight: Font.Medium
                        color: item.containsMouse ? root.accent : root.foreground
                    }
                    FaceText {
                        width: parent.width
                        text: root.meta(item.modelData)
                        font.pixelSize: root.dp(11)
                        color: root.foregroundTertiary
                    }
                }
            }
        }
    }
}
