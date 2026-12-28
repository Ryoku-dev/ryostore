pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.common.functions
import inir.modules.waffle.looks
import inir.modules.waffle.bar

BarButton {
    id: root

    required property var appEntry
    property var preview: null
    readonly property var desktopEntry: AppSearch.lookupDesktopEntry(root.appEntry.appId)
    readonly property string name: root.desktopEntry?.name ?? StringUtils.toTitleCase(root.appEntry.appId)
    readonly property bool active: root.appEntry.toplevels.some(t => t.activated)
    readonly property bool hasWindows: root.appEntry.toplevels.length > 0
    readonly property bool urgent: CompositorService.isNiri
        && (NiriService.windows ?? []).some(w => w.is_urgent && root.appEntry.toplevels.some(t => t.niriWindowId === w.id))
    readonly property int minimizedCount: MinimizedWindows.countMinimizedForApp(root.appEntry.appId)
    readonly property var shown: root.appEntry.toplevels.filter(t => !MinimizedWindows.isMinimized(t.niriWindowId))
    readonly property int focusedIndex: {
        if (!root.active || root.shown.length <= 1) return 0
        if (CompositorService.isNiri) {
            const windows = NiriService.windows ?? []
            const order = root.shown.map(t => ({
                col: windows.find(w => w.id === t.niriWindowId)?.layout?.pos_in_scrolling_layout?.[0] ?? 999999,
                activated: t.activated
            })).sort((a, b) => a.col - b.col)
            const i = order.findIndex(w => w.activated)
            if (i >= 0) return i
        }
        return Math.max(0, root.shown.findIndex(t => t.activated))
    }

    function windowIds(): var {
        return root.appEntry.toplevels.map(t => Number(t?.niriWindowId ?? -1)).filter(id => id > 0)
    }
    function launch(): void {
        if (root.desktopEntry) AppSearch.launchEntry(root.desktopEntry)
    }
    function scratchpadRows(): var {
        const id = root.appEntry.toplevels.length === 1 ? root.appEntry.toplevels[0]?.niriWindowId : undefined
        const win = NiriService.scratchpadAvailable === true && id !== undefined ? (NiriService.windows ?? []).find(w => w.id === id) : null
        if (!win) return []
        return [{
            label: win.scratchpad ? Translation.tr("Back to its workspace") : Translation.tr("Send to scratchpad"),
            icon: win.scratchpad ? "arrow-enter-left" : "panel-left-contract",
            run: () => win.scratchpad ? NiriService.restoreWindowFromScratchpad(id) : NiriService.moveWindowToScratchpad(id)
        }]
    }
    function actionIcon(action: var): string {
        const words = `${action?.name ?? ""} ${action?.icon ?? ""}`.toLowerCase()
        if (/private|incognito/.test(words)) return "shield"
        if (/new|add/.test(words)) return "add"
        if (/settings|preferences/.test(words)) return "settings"
        if (/quit|exit|close/.test(words)) return "close"
        if (/open|launch/.test(words)) return "open_in_new"
        return "app-generic"
    }
    function menuRows(): var {
        const actions = (root.desktopEntry?.actions ?? []).map(action => ({
            label: action.name,
            icon: root.actionIcon(action),
            run: () => AppSearch.launchDesktopAction(root.desktopEntry, action)
        }))
        const many = root.appEntry.toplevels.length > 1
        return [
            ...actions,
            ...(actions.length > 0 ? [{ line: true }] : []),
            { label: root.name, image: picture.source, run: () => root.launch() },
            {
                label: root.appEntry.pinned ? Translation.tr("Unpin from taskbar") : Translation.tr("Pin to taskbar"),
                icon: root.appEntry.pinned ? "keep_off" : "keep",
                run: () => TaskbarApps.togglePin(root.appEntry.appId)
            },
            ...root.scratchpadRows(),
            ...(CompositorService.isNiri && root.hasWindows ? [{
                label: many ? Translation.tr("Move all down") : Translation.tr("Move down"),
                icon: "arrow_downward",
                run: () => root.windowIds().forEach(id => MinimizedWindows.minimize(id))
            }] : []),
            ...(root.hasWindows ? [{
                label: many ? Translation.tr("Close all windows") : Translation.tr("Close window"),
                icon: "close",
                run: () => root.appEntry.toplevels.forEach(t => CompositorService.isNiri && t?.niriWindowId ? NiriService.closeWindow(t.niriWindowId) : t?.close())
            }] : [])
        ]
    }

    checked: root.active
    squeeze: true
    fill: root.held ? Lattice.subtlePressed
        : root.urgent ? Lattice.criticalQuiet
        : root.checked ? Lattice.selected
        : root.hovered ? Lattice.subtleHover : "transparent"
    tip: root.name
    tipWhen: !root.hasWindows && !menu.open

    onClicked: {
        wait.stop()
        if (CompositorService.isNiri) {
            const ids = root.windowIds()
            const calling = root.urgent ? (NiriService.windows ?? []).find(w => w.is_urgent && ids.includes(w.id)) : null
            if (calling) return NiriService.focusWindow(calling.id)
            if (root.active && ids.length > 0) return MinimizedWindows.minimize(root.appEntry.toplevels.find(t => t.activated)?.niriWindowId ?? ids[0])
            if (root.minimizedCount > 0) return MinimizedWindows.restoreLatestForApp(root.appEntry.appId)
            if (ids.length > 0) return NiriService.focusWindow(ids[0])
        } else if (root.hasWindows) {
            return root.appEntry.toplevels[0]?.activate()
        }
        root.launch()
    }
    onMiddleClicked: root.launch()
    onContextRequested: {
        wait.stop()
        root.preview?.close()
        menu.rows = root.menuRows()
        menu.popupFrom(root)
    }

    Timer {
        id: wait
        interval: 400
        running: root.hovered && root.hasWindows && !menu.open
        onTriggered: root.preview?.show(root.appEntry, root)
    }

    LAppIcon {
        id: picture
        anchors.centerIn: parent
        appId: root.appEntry.appId
        label: root.name
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: Lattice.barBottom ? parent.bottom : undefined
        anchors.top: Lattice.barBottom ? undefined : parent.top
        anchors.margins: Lattice.s(6)
        spacing: Lattice.space1
        visible: root.hasWindows || root.minimizedCount > 0

        Repeater {
            model: Math.min(root.shown.length, 5)
            Rectangle {
                required property int index
                readonly property bool focused: root.active && index === root.focusedIndex
                width: focused ? Lattice.s(16) : Lattice.s(6)
                height: Lattice.s(3)
                radius: height / 2
                color: root.urgent ? Lattice.critical : focused ? Lattice.accent : Lattice.strong
                Behavior on width { NumberAnimation { duration: Lattice.calm; easing.type: Easing.BezierSpline; easing.bezierCurve: Lattice.decelerate } }
                Behavior on color { ColorAnimation { duration: Lattice.quick } }
            }
        }
        Repeater {
            model: Math.min(root.minimizedCount, 3)
            Rectangle {
                width: Lattice.s(6)
                height: Lattice.s(3)
                radius: height / 2
                color: Lattice.textDisabled
            }
        }
    }

    LContextMenu {
        id: menu
    }
}
