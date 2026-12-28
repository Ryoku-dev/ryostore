pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.models
import inir.modules.waffle.looks

RowLayout {
    id: root

    property int maxResultsPerCategory: 4
    property int resultLimit: 20
    readonly property int resultCount: resultList.count
    property StartMenuContext context
    property int currentIndex: context.currentIndex
    readonly property int searchIconSize: Config.options?.waffles?.bar?.searchIconSize ?? 24
    readonly property int searchPreviewIconSize: Math.max(36, Math.round(root.searchIconSize * 2))
    readonly property int searchActionIconSize: Math.max(14, Math.round(root.searchIconSize * 0.58))
    readonly property bool filtered: (root.context?.categories ?? []).some(category => category.prefix !== "" && LauncherSearch.query.startsWith(category.prefix))

    spacing: Lattice.space2

    function focusFirstItem() {
        context.currentIndex = 0;
    }

    Connections {
        target: root.context
        function onAccepted() {
            resultList.currentItem?.execute();
        }
    }

    LContextMenu {
        id: actions
        namespace: "waffle-search-actions"
        function showFor(row: Item): void {
            const entry = row.entry
            const options = [{ label: entry.verb || Translation.tr("Open"), run: () => row.execute() }]
            if (entry.type === Translation.tr("App") && entry.id) {
                const pinned = Config.options?.apps?.pinned?.includes(entry.id)
                options.push({ label: pinned ? Translation.tr("Unpin from taskbar") : Translation.tr("Pin to taskbar"),
                    icon: pinned ? "pin-off" : "pin", run: () => TaskbarApps.togglePin(entry.id) })
            }
            for (const action of entry.actions ?? [])
                options.push({ label: action.name, run: () => action.execute() })
            rows = options
            popupFrom(row)
        }
    }

    ListView {
        id: resultList
        Layout.fillHeight: true
        Layout.fillWidth: true
        clip: true
        spacing: Lattice.space1
        boundsBehavior: Flickable.StopAtBounds
        currentIndex: root.context.currentIndex
        highlightFollowsCurrentItem: true
        highlightMoveDuration: Lattice.brisk
        highlightMoveVelocity: -1
        highlightResizeDuration: Lattice.brisk
        highlightResizeVelocity: -1
        ScrollBar.vertical: LScrollBar {}

        highlight: Rectangle {
            radius: Lattice.radiusControl
            color: Lattice.accentQuiet
            Rectangle {
                x: Lattice.space1
                anchors.verticalCenter: parent.verticalCenter
                width: Lattice.s(3)
                height: Lattice.s(16)
                radius: width / 2
                color: Lattice.accent
            }
        }

        section {
            criteria: ViewSection.FullString
            property: "category"
            labelPositioning: ViewSection.InlineLabels
            delegate: Item {
                id: header
                required property string section
                readonly property bool leading: header.section === (resultList.model[0]?.category ?? "")
                readonly property bool narrows: !root.filtered && header.section !== Translation.tr("Best match")
                width: (ListView.view?.width ?? 0) - Lattice.space3
                implicitHeight: Lattice.controlHeight + (header.leading ? 0 : Lattice.space3) + Lattice.space1

                RowLayout {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: Lattice.space1
                    height: Lattice.controlHeight
                    LText {
                        Layout.fillWidth: true
                        text: header.section
                        strong: true
                    }
                    LButton {
                        visible: header.narrows
                        text: Translation.tr("See all")
                        icon: "chevron-right"
                        onClicked: root.context.selectCategory(header.section)
                    }
                }
            }
        }

        model: {
            const allResults = LauncherSearch.results;
            if (allResults.length === 0) return [];

            const categoryCount = new Map();
            const categorizedResults = [];

            for (let i = 0; i < allResults.length; i++) {
                if (categorizedResults.length >= root.resultLimit) break;

                const entry = allResults[i];
                const type = entry.type;
                const count = categoryCount.get(type) ?? 0;

                if (count >= root.maxResultsPerCategory) continue;

                categorizedResults.push(Object.assign({}, entry, {
                    category: categorizedResults.length === 0
                        ? Translation.tr("Best match") : type
                }));
                categoryCount.set(type, count + 1);
            }
            return categorizedResults;
        }
        onModelChanged: {
            actions.close()
            root.focusFirstItem()
        }
        LEmpty {
            anchors.centerIn: parent
            width: Math.min(Lattice.s(300), parent.width)
            visible: resultList.count === 0
            icon: visible ? "search" : ""
            title: Translation.tr("No results")
        }

        delegate: SearchResultRow {
            id: resultRow
            required property int index
            required property var modelData
            entry: modelData
            onContextRequested: actions.showFor(resultRow)
            Accessible.selected: ListView.isCurrentItem
            width: (ListView.view?.width ?? 0) - Lattice.space3
        }
    }

    LSurface {
        id: preview
        readonly property var entry: resultList.model[resultList.currentIndex] ?? null
        readonly property bool app: preview.entry?.type === Translation.tr("App")
        readonly property string appId: preview.app ? (preview.entry?.id ?? "") : ""
        readonly property bool pinned: preview.app && (Config.options?.apps?.pinned?.includes(preview.appId) ?? false)
        level: "layer"
        visible: root.width >= Lattice.s(640) && !!entry
        Layout.fillHeight: true
        Layout.preferredWidth: Lattice.s(260)

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Lattice.space5
            spacing: Lattice.space2

            SearchEntryIcon {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: Lattice.space3
                Layout.bottomMargin: Lattice.space2
                entry: preview.entry
                iconSize: root.searchPreviewIconSize
            }
            LText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                maximumLineCount: 2
                text: preview.entry?.name ?? ""
                kind: "bodyLarge"
            }
            LText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: preview.entry?.type ?? ""
                kind: "caption"
                color: Lattice.textSecondary
            }
            LDivider {
                Layout.fillWidth: true
                Layout.topMargin: Lattice.space3
                Layout.bottomMargin: Lattice.space2
            }

            Repeater {
                model: {
                    const result = [
                        ({
                            name: preview.entry?.verb ?? Translation.tr("Open"),
                            iconName: preview.app ? "open_in_new" : "keyboard_return",
                            iconType: LauncherSearchResult.IconType.Material,
                            execute: () => preview.entry?.execute()
                        })
                    ];
                    if (preview.app) {
                        result.push({
                            name: preview.pinned ? Translation.tr("Unpin from taskbar") : Translation.tr("Pin to taskbar"),
                            iconName: preview.pinned ? "keep_off" : "keep",
                            iconType: LauncherSearchResult.IconType.Material,
                            execute: () => TaskbarApps.togglePin(preview.appId)
                        });
                    }
                    return result.concat(preview.entry?.actions ?? []);
                }
                delegate: LButton {
                    id: action
                    required property var modelData
                    Layout.fillWidth: true
                    kind: "subtle"
                    square: false
                    Accessible.name: action.modelData.name ?? ""
                    onClicked: action.modelData.execute()

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Lattice.space4
                        anchors.rightMargin: Lattice.space4
                        spacing: Lattice.space3
                        SearchEntryIcon {
                            entry: action.modelData
                            iconSize: root.searchActionIconSize
                        }
                        LText {
                            Layout.fillWidth: true
                            text: action.modelData.name ?? ""
                        }
                    }
                }
            }
            Item { Layout.fillHeight: true }
        }
    }
}
