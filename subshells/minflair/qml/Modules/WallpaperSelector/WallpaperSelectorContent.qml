import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Qt.labs.folderlistmodel
import Quickshell.Widgets
import "../../Core"
import "../../Core/Components"
import "../../Core/Services"
import "Components"

Item {
    id: root

    property var widget: null
    property string searchText: ""
    property alias initialFocusItem: searchField
    property int visibleCards: 4
    readonly property int cardItemWidth: 240
    readonly property int cardItemHeight: 162
    readonly property int searchBarHeight: 38
    readonly property int cardSpacing: Constants.sizeLg
    readonly property int layoutSpacing: Constants.sizeLg

    function ensureVisible(index) {
        if (index < 0 || index >= filteredModel.count)
            return ;

        let spacing = root.cardSpacing;
        let step = root.cardItemWidth + spacing;
        let cardsPerView = root.visibleCards;
        let maxScroll = Math.max(0, (filteredModel.count - cardsPerView) * step);
        let currentX = wallView.contentX;
        let firstVisibleIndex = Math.floor((currentX + 5) / step);
        let lastVisibleIndex = firstVisibleIndex + cardsPerView - 1;
        let targetX = currentX;
        if (index < firstVisibleIndex)
            targetX = index * step;
        else if (index > lastVisibleIndex)
            targetX = (index - cardsPerView + 1) * step;
        targetX = Math.max(0, Math.min(targetX, maxScroll));
        if (Math.abs(targetX - currentX) > 1) {
            scrollAnim.stop();
            scrollAnim.from = currentX;
            scrollAnim.to = targetX;
            scrollAnim.start();
        }
    }

    function selectIndex(idx) {
        if (filteredModel.count === 0)
            return ;

        let newIdx = Math.max(0, Math.min(idx, filteredModel.count - 1));
        wallView.currentIndex = newIdx;
        root.ensureVisible(newIdx);
    }

    function handleKey(event) {
        if (event.key === Qt.Key_Right) {
            root.selectIndex(wallView.currentIndex + 1);
            event.accepted = true;
        } else if (event.key === Qt.Key_Left) {
            root.selectIndex(wallView.currentIndex - 1);
            event.accepted = true;
        } else if (event.key === Qt.Key_Down || event.key === Qt.Key_PageDown) {
            root.selectIndex(wallView.currentIndex + 4);
            event.accepted = true;
        } else if (event.key === Qt.Key_Up || event.key === Qt.Key_PageUp) {
            root.selectIndex(wallView.currentIndex - 4);
            event.accepted = true;
        } else if (event.key === Qt.Key_Home) {
            root.selectIndex(0);
            event.accepted = true;
        } else if (event.key === Qt.Key_End) {
            root.selectIndex(filteredModel.count - 1);
            event.accepted = true;
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            let idx = wallView.currentIndex >= 0 ? wallView.currentIndex : 0;
            if (filteredModel.count > idx) {
                let wall = filteredModel.get(idx);
                setWallpaper(wall.rawPath);
                event.accepted = true;
            }
        } else if (event.key === Qt.Key_Escape) {
            if (root.widget && root.widget.close !== undefined)
                root.widget.close();
            else if (root.widget && root.widget.isOpen !== undefined)
                root.widget.isOpen = false;
            else
                AppState.activeWidget = "";
            event.accepted = true;
        }
    }

    function filterWallpapers(query) {
        scrollAnim.stop();
        wallView.contentX = 0;
        filteredModel.clear();
        query = query.toLowerCase();
        for (let i = 0; i < wallModel.count; i++) {
            let wall = wallModel.get(i);
            if (wall.name.toLowerCase().includes(query))
                filteredModel.append(wall);

        }
        if (WallpaperManager.currentWallpaper) {
            for (let j = 0; j < filteredModel.count; j++) {
                if (filteredModel.get(j).name === WallpaperManager.currentWallpaper) {
                    wallView.currentIndex = j;
                    let spacing = Constants.sizeLg;
                    let step = root.cardItemWidth + spacing;
                    let cardsPerView = 4;
                    let maxScroll = Math.max(0, (filteredModel.count - cardsPerView) * step);
                    let initialX = (j >= cardsPerView) ? ((j - cardsPerView + 1) * step) : 0;
                    wallView.contentX = Math.max(0, Math.min(initialX, maxScroll));
                    return ;
                }
            }
        }
        if (filteredModel.count > 0)
            wallView.currentIndex = 0;
        else
            wallView.currentIndex = -1;
    }

    function setWallpaper(targetPath) {
        if (!targetPath)
            return ;

        let parts = targetPath.split('/');
        let wallName = parts[parts.length - 1];
        WallpaperManager.applyWallpaperWithSync(wallName, targetPath);
        if (root.widget && root.widget.close !== undefined)
            root.widget.close();
        else if (root.widget && root.widget.isOpen !== undefined)
            root.widget.isOpen = false;
        else
            AppState.activeWidget = "";
    }

    function resetWallpaperSelector() {
        scrollAnim.stop();
        wallView.contentX = 0;
        searchField.text = "";
        if (wallModel.count > 0)
            filterWallpapers("");

        root.syncWallpapers();
        searchField.forceActiveFocus();
    }

    implicitWidth: (visibleCards * cardItemWidth) + Math.max(0, (visibleCards - 1) * cardSpacing)
    implicitHeight: searchBarHeight + layoutSpacing + cardItemHeight
    width: implicitWidth
    height: implicitHeight
    focus: true
    Keys.priority: Keys.BeforeItem
    Keys.onPressed: (event) => {
        return root.handleKey(event);
    }
    Component.onCompleted: {
        resetWallpaperSelector();
    }

    NumberAnimation {
        id: scrollAnim

        target: wallView
        property: "contentX"
        duration: Constants.animSlow
        easing.type: Easing.OutQuint
    }

    ListModel {
        id: wallModel
    }

    ListModel {
        id: filteredModel
    }

    // Wallpapers are listed from the folder itself (no shell scan); applying
    // goes through WallpaperManager, which hands the file to Ryogami.
    function syncWallpapers() {
        let lines = [];
        for (let n = 0; n < wallFolder.count; n++) {
            let rawPath = String(wallFolder.get(n, "filePath"));
            lines.push({
                "filePath": "file://" + rawPath,
                "rawPath": rawPath,
                "name": String(wallFolder.get(n, "fileName"))
            });
        }
        if (wallFolder.status === FolderListModel.Ready) {
            let sortedLines = lines.sort(function(a, b) {
                return a.name.localeCompare(b.name);
            });
            let changed = (sortedLines.length !== wallModel.count);
            if (!changed) {
                for (let k = 0; k < sortedLines.length; k++) {
                    if (sortedLines[k].rawPath !== wallModel.get(k).rawPath) {
                        changed = true;
                        break;
                    }
                }
            }
            if (changed || wallModel.count === 0) {
                wallModel.clear();
                for (let i = 0; i < sortedLines.length; i++) {
                    wallModel.append(sortedLines[i]);
                }
                filterWallpapers(searchField.text);
            }
        }
    }

    FolderListModel {
        id: wallFolder

        folder: "file://" + WallpaperManager.wallpaperDirectory
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.gif"]
        caseSensitive: false
        showDirs: false
        onStatusChanged: root.syncWallpapers()
        onCountChanged: root.syncWallpapers()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: root.layoutSpacing

        Item {
            id: topSearchContainer

            Layout.fillWidth: true
            Layout.preferredHeight: 38
            visible: !SettingsService.barConvexMode
        }

        Item {
            id: wallContainer

            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: root.cardItemHeight

            GhostEmptyState {
                anchors.centerIn: parent
                visible: filteredModel.count === 0 && wallFolder.status !== FolderListModel.Loading
                text: searchField.text === "" ? "No wallpapers in " + WallpaperManager.wallpaperDirectory : "No wallpapers found"
                isAnimating: visible
            }

            ListView {
                id: wallView

                anchors.fill: parent
                orientation: ListView.Horizontal
                spacing: Constants.sizeLg
                clip: true
                model: filteredModel
                currentIndex: -1
                highlightFollowsCurrentItem: false
                boundsBehavior: Flickable.StopAtBounds
                flickableDirection: Flickable.HorizontalFlick
                visible: filteredModel.count > 0

                add: Transition {
                    NumberAnimation {
                        properties: "opacity"
                        from: 0
                        to: 1
                        duration: Constants.animNormal
                        easing.type: Easing.OutQuint
                    }

                }

                populate: Transition {
                    NumberAnimation {
                        properties: "opacity"
                        from: 0
                        to: 1
                        duration: Constants.animNormal
                        easing.type: Easing.OutQuint
                    }

                }

                delegate: WallpaperCardDelegate {
                    selectorRoot: root
                    targetView: wallView
                }

                ScrollBar.horizontal: ScrollBar {
                    policy: ScrollBar.AlwaysOff
                }

            }

        }

        Item {
            id: bottomSearchContainer

            Layout.fillWidth: true
            Layout.preferredHeight: 38
            visible: SettingsService.barConvexMode
        }

    }

    ThemedSearchBar {
        id: searchField

        parent: SettingsService.barConvexMode ? bottomSearchContainer : topSearchContainer
        anchors.fill: parent
        preferredHeight: 38
        placeholderText: "Search wallpapers..."
        customSize: Constants.sizeMd
        onSearchRequested: (text) => {
            return root.filterWallpapers(text);
        }
        textField.Keys.onPressed: (event) => {
            return root.handleKey(event);
        }
    }

}
