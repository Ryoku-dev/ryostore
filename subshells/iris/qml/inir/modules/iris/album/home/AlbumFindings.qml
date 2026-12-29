pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import inir
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.models
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.album.kit

// What Home finds for the words typed: the list, and beside it the one that Enter would take, shown whole.
Item {
    id: root

    required property var search
    property bool live: false
    readonly property real d: IrisStyle.density
    readonly property bool wide: root.width >= Math.round(980 * root.d)
    readonly property real listWidth: list.width
    readonly property var chosen: root.search.keyedResults[root.search.selectedIndex] ?? null
    function take(index: int): void { root.search.selectedIndex = index; root.search.executeSelected() }

    Rectangle { width: 1; height: Math.min(list.height, list.contentHeight - Math.round(30 * root.d)); y: Math.round(30 * root.d); visible: list.count > 0; color: IrisTone.line }
    ListView {
        id: list
        width: root.wide ? Math.round(root.width - 456 * root.d) : root.width
        height: root.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        bottomMargin: Math.round(40 * root.d)
        currentIndex: root.search.selectedIndex
        highlightFollowsCurrentItem: false
        keyNavigationEnabled: false
        cacheBuffer: Math.round(200 * root.d)
        IrisScrollFeel {}
        onContentYChanged: if (contentY + height > contentHeight - 160 * root.d) root.search.loadMoreClipboard()
        onCurrentIndexChanged: list.positionViewAtIndex(list.currentIndex, ListView.Contain)
        model: ScriptModel { objectProp: "rowKey"; values: root.live ? root.search.keyedResults : [] }
        delegate: Item {
            id: cell
            required property var modelData
            readonly property int at: cell.modelData.resultIndex
            readonly property bool lead: cell.at === 0 && !root.search.clipboardMode
            readonly property bool headed: cell.at === 0 || root.search.sectionAt(cell.at) !== root.search.sectionAt(cell.at - 1)
            readonly property real from: cell.headed ? Math.round((cell.at === 0 ? 30 : 44) * root.d) : 0
            width: list.width
            height: cell.from + Math.round((cell.lead ? 72 : 56) * root.d)
            AlbumWords {
                visible: cell.headed
                x: Math.round(14 * root.d)
                height: cell.from
                bottomPadding: Math.round(6 * root.d)
                verticalAlignment: Text.AlignBottom
                text: visible ? root.search.sectionAt(cell.at) : ""
                color: IrisTone.ink2
            }
            Rectangle {
                y: cell.from
                width: parent.width
                height: parent.height - cell.from
                color: "transparent"
                // The rail marks where you are, as in Settings.
                Rectangle { width: Math.round(3 * root.d); height: parent.height; color: IrisTone.ink }
                opacity: root.search.selectedIndex === cell.at ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(110); easing.type: IrisStyle.feedbackEasing } }
            }
            AlbumFinding {
                y: cell.from
                width: parent.width
                height: parent.height - cell.from
                entry: cell.modelData
                search: root.search
                lead: cell.lead
                chosen: root.search.selectedIndex === cell.at
                onTaken: root.take(cell.at)
                onDropped: { Cliphist.deleteEntry(String(cell.modelData.rawValue ?? "")); root.search.selectedIndex = Math.max(0, Math.min(root.search.selectedIndex, root.search.visibleResults.length - 2)) }
            }
        }
    }
    AlbumWords {
        x: Math.round(14 * root.d)
        y: Math.round(34 * root.d)
        width: list.width
        visible: root.live && !root.search.browsing && root.search.keyedResults.length === 0
        wrapMode: Text.WordWrap
        text: root.search.clipboardMode && LauncherSearch.query.trim().length < 2 ? Translation.tr("Clipboard is empty") : root.search.actionMode ? Translation.tr("Nothing by that name. Fewer letters find more.") : Translation.tr("No results. Try fewer letters, or / for every action.")
        color: IrisTone.ink2
        font.pixelSize: IrisStyle.typeHeadline
    }

    // The chosen one, whole: the thing itself, its name, and everything it can do, on the page.
    Item {
        id: stage
        readonly property var entry: root.chosen
        readonly property bool app: stage.entry?.iconType === LauncherSearchResult.IconType.System
        readonly property bool image: root.search.clipboardMode && Cliphist.entryIsImage(String(stage.entry?.rawValue ?? ""))
        visible: root.wide && stage.entry !== null
        x: list.width + Math.round(36 * root.d)
        y: Math.round(30 * root.d)
        width: root.width - x
        height: Math.min(root.height - y - Math.round(40 * root.d), told.y + told.height + Math.round(26 * root.d))
        Item {
            id: figure
            width: parent.width
            height: Math.round((stage.image || stage.app ? 168 : 120) * root.d)
            Loader {
                anchors.verticalCenter: parent.verticalCenter
                active: stage.app && !root.search.clipboardMode
                sourceComponent: AlbumAppIcon { icon: stage.entry?.iconName ?? ""; name: stage.entry?.name ?? ""; size: Math.round(132 * root.d) }
            }
            Loader {
                anchors.verticalCenter: parent.verticalCenter
                active: stage.image
                sourceComponent: CliphistImage { entry: String(stage.entry?.rawValue ?? ""); maxWidth: figure.width; maxHeight: figure.height - Math.round(24 * root.d); color: "transparent"; radius: IrisStyle.radiusCard }
            }
            MaterialSymbol {
                anchors.verticalCenter: parent.verticalCenter
                visible: !stage.app && !stage.image && stage.entry?.iconType !== LauncherSearchResult.IconType.Text
                text: root.search.clipboardMode ? root.search.clipMark(String(stage.entry?.name ?? "")).glyph : stage.entry?.iconName || "search"
                fill: 1
                iconSize: Math.round(84 * root.d)
                color: IrisTone.ink
            }
            IrisText {
                anchors.verticalCenter: parent.verticalCenter
                visible: stage.entry?.iconType === LauncherSearchResult.IconType.Text
                text: stage.entry?.iconName ?? ""
                font.pixelSize: Math.round(96 * root.d)
            }
        }
        Column {
            id: told
            y: figure.height
            width: parent.width
            spacing: Math.round(4 * root.d)
            AlbumWords {
                width: parent.width
                voice: "page"
                text: stage.image ? Translation.tr("Image") : String(stage.entry?.name ?? "")
                wrapMode: Text.Wrap
                maximumLineCount: root.search.clipboardMode ? 8 : 2
                color: IrisTone.ink
                font.pixelSize: root.search.clipboardMode && !stage.image ? IrisStyle.typeHeadline : IrisStyle.typeTitleL
            }
            AlbumWords {
                width: parent.width
                visible: text.length > 0 && !root.search.clipboardMode
                text: String(stage.entry?.comment || stage.entry?.genericName || stage.entry?.type || "")
                wrapMode: Text.WordWrap
                maximumLineCount: 3
                color: IrisTone.ink2
                font.weight: IrisStyle.weight(Font.Normal)
            }
            Item { width: 1; height: Math.round(12 * root.d) }
            AlbumButton {
                width: parent.width
                visible: String(stage.entry?.verb ?? "").length > 0
                text: String(stage.entry?.verb ?? "")
                hint: "↵"
                lead: true
                onClicked: root.search.executeSelected()
            }
            Repeater {
                model: ScriptModel { values: root.search.clipboardMode ? [] : Array.from(stage.entry?.actions ?? []).slice(0, 4) }
                delegate: AlbumButton {
                    required property var modelData
                    width: told.width
                    text: String(modelData?.name ?? "")
                    onClicked: { modelData.execute?.(); GlobalStates.searchOpen = false }
                }
            }
        }
    }
}
