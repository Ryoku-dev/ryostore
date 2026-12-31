pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.functions
import inir.modules.waffle.looks

WBarAttachedPanelContent {
    id: root
    nativeBackdrop: true
    blurPieces: [startPane.region]

    readonly property bool searching: LauncherSearch.query.length > 0
    property bool showAllApps: false
    readonly property string sizePreset: Config.options?.waffles?.startMenu?.sizePreset ?? "normal"
    readonly property int bodyWidth: Math.min(Math.max(240, root._screenW - Lattice.s(48)),
        Lattice.s(({ mini: 360, compact: 460, normal: 660, large: 680, wide: 780 })[root.sizePreset] ?? 600))
    readonly property int bodyHeight: Math.min(Math.max(180, root._screenH - Lattice.s(180)),
        Lattice.s(({ mini: 340, compact: 420, normal: 646, large: 684, wide: 520 })[root.sizePreset] ?? 520))

    function applyDevDestination(): void {
        const view = DevNavigation.requestedView || "start"
        showAllApps = view === "all-apps" || (view === "start" && (Config.options?.waffles?.startMenu?.layout ?? "balanced") === "apps")
        if (view === "search" && LauncherSearch.query.length === 0)
            LauncherSearch.query = "a"
        // With no destination asked, what it opens with stays: a prefix, or letters typed in the overview.
        else if (view !== "search" && DevNavigation.requestedView)
            LauncherSearch.query = ""
    }

    Component.onCompleted: applyDevDestination()

    Connections {
        target: DevNavigation
        function onRequestedViewChanged() { root.applyDevDestination() }
    }

    StartMenuContext { id: context }

    function edit(text: string, cursor: int): void {
        LauncherSearch.query = text
        searchBar.input.cursorPosition = cursor
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) return;

        if (event.key === Qt.Key_Backspace) {
            searchBar.forceFocus();
            const text = LauncherSearch.query;
            const pos = searchBar.input.cursorPosition;
            if (pos > 0) {
                const left = text.slice(0, pos);
                const match = (event.modifiers & Qt.ControlModifier) ? left.match(/(\s*\S+)\s*$/) : null;
                const deleteLen = match ? match[0].length : 1;
                root.edit(text.slice(0, pos - deleteLen) + text.slice(pos), pos - deleteLen);
            }
            event.accepted = true;
            return;
        }

        if (event.text && event.text.length === 1 &&
            event.key !== Qt.Key_Enter && event.key !== Qt.Key_Return &&
            event.key !== Qt.Key_Delete && event.text.charCodeAt(0) >= 0x20) {
            if (!searchBar.input.activeFocus) {
                searchBar.forceFocus();
                root.edit(LauncherSearch.query + event.text, LauncherSearch.query.length + 1);
                event.accepted = true;
                context.setCurrentIndex(0);
            }
        }

        if (root.searching && event.key === Qt.Key_Down) {
            const maxIndex = Math.max(0, (searchPageLoader.item?.resultCount ?? 0) - 1);
            const next = Math.min(context.currentIndex + 1, maxIndex);
            if (next !== context.currentIndex) Audio.playEvent("navigate");
            context.setCurrentIndex(next);
            event.accepted = true;
        } else if (root.searching && event.key === Qt.Key_Up) {
            if (context.currentIndex > 0) Audio.playEvent("navigate");
            context.setCurrentIndex(Math.max(context.currentIndex - 1, 0));
            event.accepted = true;
        }
    }

    contentItem: LSurface {
        id: startPane
        level: "canvas"
        color: Lattice.panel
        implicitWidth: column.implicitWidth
        implicitHeight: column.implicitHeight

        ColumnLayout {
            id: column
            anchors.fill: parent
            spacing: 0

            SearchBar {
                id: searchBar
                Layout.fillWidth: true
                implicitWidth: root.bodyWidth
                horizontalPadding: Lattice.space7
                verticalPadding: Lattice.space7
                focus: true
                onAccepted: {
                    Audio.playEvent("select")
                    context.accepted()
                }
            }

            Item {
                implicitHeight: root.bodyHeight
                implicitWidth: root.bodyWidth
                Layout.fillWidth: true
                clip: true

                WPageLoader {
                    id: startPageLoader
                    anchors.fill: parent
                    shown: !root.searching && !root.showAllApps
                    sourceComponent: StartPageContent {
                        onAllAppsClicked: root.showAllApps = true
                    }
                }

                WPageLoader {
                    id: searchPageLoader
                    anchors.fill: parent
                    shown: root.searching
                    sourceComponent: SearchPageContent { context: context }
                }

                WPageLoader {
                    id: allAppsLoader
                    anchors.fill: parent
                    shown: root.showAllApps && !root.searching
                    sourceComponent: AllAppsContent { onBack: root.showAllApps = false }
                }
            }
        }
    }

    Keys.onEscapePressed: {
        if (root.showAllApps && !root.searching)
            allAppsLoader.item?.leave()
        else
            root.close()
    }
}
