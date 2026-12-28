pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.waffle.looks

ColumnLayout {
    id: root
    spacing: 0
    signal allAppsClicked()
    readonly property var options: Config.options?.waffles?.startMenu ?? ({})
    readonly property var pinnedApps: Config.options?.apps?.pinned ?? []
    readonly property bool showLabels: root.options.showLabels ?? true
    readonly property real textScale: Math.max(0.8, Math.min(1.5, root.options.scale ?? 1))
    readonly property bool showRunning: (root.options.layout ?? "balanced") === "balanced" && height >= Lattice.s(300)
    readonly property bool inlineApps: root.showRunning && height >= Lattice.s(320)
    readonly property var openApps: TaskbarApps.apps.filter(app => (app?.toplevels?.length ?? 0) > 0)
        .slice(0, root.height >= Lattice.s(480) ? 4 : root.height >= Lattice.s(400) ? 2 : 1)

    function close(): void { GlobalStates.searchOpen = false }
    function focusApp(app: var): void {
        const toplevel = app?.toplevels?.[0] ?? null
        const niriId = Number(toplevel?.niriWindowId ?? -1)
        if (CompositorService.isNiri && niriId > 0) NiriService.focusWindow(niriId)
        else toplevel?.activate()
        root.close()
    }
    function launch(id: string): void {
        const entry = DesktopEntries.heuristicLookup(id)
        if (entry) { AppSearch.launchEntry(entry); root.close() }
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.leftMargin: Lattice.space6
        Layout.rightMargin: root.inlineApps ? Lattice.space4 : Lattice.space6
        Layout.bottomMargin: Lattice.space3
        spacing: Lattice.s(10)

        RowLayout {
            Layout.fillWidth: true
            LText { Layout.leftMargin: Lattice.space4; text: appList.item?.pastPins || !root.pinnedApps.length && root.inlineApps ? Translation.tr("All apps") : Translation.tr("Pinned"); strong: true; Layout.fillWidth: true }
            LButton {
                visible: !root.inlineApps
                text: Translation.tr("All apps")
                icon: "chevron-right"
                onClicked: root.allAppsClicked()
            }
        }

        Component {
            id: pinnedGrid
            GridView {
                id: pins
                implicitHeight: Math.ceil(count / columns) * cellHeight
                interactive: !root.inlineApps
                readonly property int columns: Math.max(1, Math.min(Math.max(3, Math.min(8, root.options.columns ?? 6)), Math.floor(width / Lattice.s(76))))
                cellWidth: Math.floor(width / columns)
                cellHeight: root.showLabels ? Lattice.s(76 + 20 * root.textScale) : Lattice.s(64)
                model: root.pinnedApps
                clip: true
                reuseItems: true
                boundsBehavior: Flickable.StopAtBounds
                keyNavigationEnabled: true
                currentIndex: count > 0 ? 0 : -1
                ScrollBar.vertical: LScrollBar {}

                function focusIndex(next: int): void {
                    if (!count) return
                    currentIndex = Math.max(0, Math.min(count - 1, next))
                    positionViewAtIndex(currentIndex, GridView.Contain)
                    currentItem?.forceActiveFocus()
                }

                delegate: LButton {
                    id: tile
                    required property string modelData
                    required property int index
                    readonly property var entry: DesktopEntries.heuristicLookup(tile.modelData)
                    width: pins.cellWidth - Lattice.space2
                    height: pins.cellHeight - Lattice.space2
                    kind: "subtle"
                    radius: Lattice.radiusCard
                    tip: tile.entry?.name ?? tile.modelData
                    showTip: !root.showLabels || pinName.truncated
                    activeFocusOnTab: activeFocus || tile.index === pins.currentIndex
                    onClicked: { pins.currentIndex = tile.index; root.launch(tile.modelData) }
                    onContextRequested: { appMenu.appId = tile.modelData; appMenu.popupFrom(tile) }
                    Keys.onLeftPressed: pins.focusIndex(tile.index - 1)
                    Keys.onRightPressed: pins.focusIndex(tile.index + 1)
                    Keys.onUpPressed: pins.focusIndex(tile.index - pins.columns)
                    Keys.onDownPressed: pins.focusIndex(tile.index + pins.columns)
                    Keys.onPressed: event => {
                        if (event.key === Qt.Key_Home) pins.focusIndex(0)
                        else if (event.key === Qt.Key_End) pins.focusIndex(pins.count - 1)
                        else return
                        event.accepted = true
                    }
                    ColumnLayout {
                        anchors.centerIn: parent
                        width: parent.width - Lattice.space3
                        spacing: Lattice.space3
                        LAppIcon { appId: tile.modelData; size: Lattice.s(36); Layout.alignment: Qt.AlignHCenter }
                        LText {
                            id: pinName
                            visible: root.showLabels
                            Layout.fillWidth: true
                            text: tile.tip
                            kind: "caption"
                            font.pixelSize: Math.round(Lattice.caption * root.textScale)
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }
                }
                LText {
                    visible: pins.count === 0
                    anchors.centerIn: parent
                    width: parent.width
                    text: Translation.tr("Pin apps from All apps")
                    color: Lattice.textSecondary
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                }
            }
        }

        Loader {
            active: !root.inlineApps
            visible: active
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: Lattice.s(80)
            sourceComponent: pinnedGrid
        }

        Loader {
            id: appList
            active: root.inlineApps
            visible: active
            Layout.fillWidth: true
            Layout.fillHeight: true
            sourceComponent: AllAppsContent {
                embedded: true
                pinnedHeader: ColumnLayout {
                    width: ListView.view.width
                    spacing: Lattice.space3
                    Loader {
                        active: root.pinnedApps.length > 0
                        visible: active
                        Layout.fillWidth: true
                        Layout.preferredHeight: item?.implicitHeight ?? 0
                        sourceComponent: pinnedGrid
                    }
                    RowLayout {
                        visible: root.inlineApps
                        Layout.fillWidth: true
                        LButton { kind: "subtle"; text: Translation.tr("All apps"); icon: "chevron-right"; onClicked: root.allAppsClicked() }
                        Item { Layout.fillWidth: true }
                        LText { visible: root.openApps.length > 0; text: Translation.tr("Running apps"); kind: "caption"; color: Lattice.textSecondary }
                        Repeater {
                            model: root.inlineApps ? root.openApps : []
                            LButton {
                                id: task
                                required property var modelData
                                readonly property string appId: task.modelData?.appId ?? ""
                                kind: "subtle"
                                tip: DesktopEntries.heuristicLookup(task.appId)?.name ?? task.appId
                                onClicked: root.focusApp(task.modelData)
                                LAppIcon { anchors.centerIn: parent; appId: task.appId; size: Lattice.s(20) }
                            }
                        }
                    }
                }
            }
        }
        LText {
            visible: !root.inlineApps && root.showRunning
            Layout.fillWidth: true
            text: Translation.tr("Running apps")
            strong: true
        }
        GridLayout {
            visible: !root.inlineApps && root.showRunning && root.openApps.length > 0
            Layout.fillWidth: true
            columns: width < Lattice.s(420) ? 1 : 2
            rowSpacing: Lattice.space2
            columnSpacing: Lattice.space3
            Repeater {
                model: root.inlineApps ? [] : root.openApps
                LButton {
                    id: running
                    required property var modelData
                    readonly property string appId: running.modelData?.appId ?? ""
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    implicitHeight: Lattice.s(48)
                    kind: "subtle"
                    tip: DesktopEntries.heuristicLookup(running.appId)?.name ?? running.appId
                    onClicked: root.focusApp(running.modelData)
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: Lattice.space3
                        spacing: Lattice.space3
                        LAppIcon { appId: running.appId; size: Lattice.s(28) }
                        LText { Layout.fillWidth: true; text: running.tip }
                    }
                }
            }
        }
        LText {
            visible: !root.inlineApps && root.showRunning && root.openApps.length === 0
            Layout.fillWidth: true
            Layout.bottomMargin: Lattice.space3
            text: Translation.tr("Apps you open show up here")
            color: Lattice.textSecondary
            wrapMode: Text.WordWrap
        }
    }

    StartFooter { Layout.fillWidth: true }

    LContextMenu {
        id: appMenu
        property string appId: ""
        namespace: "waffle-start-app-menu"
        rows: [
            { label: Translation.tr("Open"), icon: "open", run: () => root.launch(appMenu.appId) },
            { label: Translation.tr("Move to front"), icon: "arrow-up", run: () => Config.setNestedValue("apps.pinned", [appMenu.appId].concat(root.pinnedApps.filter(id => id !== appMenu.appId))) },
            { label: Translation.tr("Unpin"), icon: "pin-off", run: () => Config.setNestedValue("apps.pinned", root.pinnedApps.filter(id => id !== appMenu.appId)) }
        ]
    }
}
