pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.modules.common
import inir.services
import inir.modules.ansi.bar
import inir.modules.ansi.state
import inir.modules.ansi.style

// The dock (DockShelf) on the foot or a side of each screen: always there, on an empty workspace, or only while the
// pointer is at the edge.
Scope {
    id: root
    readonly property var options: Config.options?.ansi?.dock
    readonly property string visibility: Tui.oneOf(root.options?.visibility ?? "desktop", ["desktop", "always", "hover"])
    readonly property string edge: Tui.oneOf(root.options?.edge ?? "bottom", ["bottom", "left", "right"])
    readonly property string align: Tui.oneOf(root.options?.align ?? "center", ["center", "start", "end"])
    readonly property var outputs: Array.from(root.options?.screenList ?? [])

    // Layers keep the order they came in: after a status line comes back to the foot, a new dock stands on it.
    readonly property string footed: Quickshell.screens.filter(screen => AnsiBars.on("bottom", screen.name)).map(screen => screen.name).join()
    property var under: null
    onFootedChanged: settle.restart()
    Timer { id: settle; interval: 120; onTriggered: root.under = root.footed.split(",") }

    Component.onCompleted: { CompositorService.acquireSortingConsumer(root); root.under = root.footed.split(",") }
    Component.onDestruction: CompositorService.releaseSortingConsumer(root)

    Variants {
        // A dock that changes edge is another window: a live one is never anchored again.
        model: root.under === null ? [] : Quickshell.screens.filter(screen => root.outputs.length === 0 || root.outputs.includes(screen.name)).map(screen => ({ screen: screen, edge: root.edge, foot: root.under.includes(screen.name) }))
        PanelWindow {
            id: dock
            required property var modelData
            readonly property string output: dock.modelData.screen.name
            readonly property string edge: dock.modelData.edge
            readonly property bool upright: dock.edge !== "bottom"
            readonly property int margin: Math.round(Tui.clamp(Number(root.options?.margin ?? 6), 0, 60))
            readonly property int space: (dock.upright ? shelf.implicitWidth : shelf.implicitHeight) + dock.margin
            // Beside it, the name of the app under the pointer.
            readonly property int air: root.options?.names ?? true ? (dock.upright ? Tui.cw * 32 : Tui.ch + Tui.cw * 2) : 0
            readonly property bool blocked: GlobalStates.widgetEditMode || GameMode.hasFullscreenOnOutput(dock.output) || shelf.empty
            readonly property bool wanted: !dock.blocked && (root.visibility === "always" || pointer.hovered || menu.output === dock.output && menu.open || peek.output === dock.output && peek.open
                || root.visibility === "desktop" && CompositorService.workspaceEmptyOnOutput(dock.output))
            property bool here: false
            onWantedChanged: { if (dock.wanted) { leave.stop(); dock.here = true } else if (dock.blocked) dock.here = false; else leave.restart() }
            Component.onCompleted: dock.here = dock.wanted
            Timer { id: leave; interval: 400; onTriggered: dock.here = dock.wanted }

            screen: dock.modelData.screen
            color: "transparent"
            anchors { bottom: true; left: dock.edge !== "right"; right: dock.edge !== "left"; top: dock.upright }
            implicitHeight: dock.space + dock.air
            implicitWidth: dock.space + dock.air
            exclusiveZone: root.visibility === "always" && !dock.blocked ? dock.space : 0
            WlrLayershell.namespace: "quickshell:ansi-dock"
            WlrLayershell.layer: WlrLayer.Top
            mask: Region { item: dock.blocked ? null : dock.here ? zone : rim }
            BackgroundEffect.blurRegion: CompositorService.blurRegions && Tui.nativeBlur && reveal.blurs && shelf.ground !== "none" ? reveal.region : null

            // The app under the pointer shows its windows.
            readonly property var hinted: dock.here && !menu.open && shelf.carried.length === 0 ? shelf.pointedApp : null
            onHintedChanged: dock.hinted ? peek.point(dock.hinted, (dock.upright ? AnsiBars.kept("top", dock.output) + reveal.y : reveal.x) + shelf.pointedAt, dock.screen, dock.space, dock.edge) : peek.leave()

            // Where it rests, so what is arranged on the desktop keeps clear of it.
            readonly property var body: dock.blocked && !GlobalStates.widgetEditMode || shelf.empty ? [] : [{ id: "dock", name: Translation.tr("Dock"),
                x: dock.edge === "right" ? dock.screen.width - dock.space : reveal.x,
                y: dock.upright ? AnsiBars.kept("top", dock.output) + reveal.y : dock.screen.height - AnsiBars.kept("bottom", dock.output) - dock.space, w: reveal.width, h: reveal.height, radius: 0 }]
            onBodyChanged: DesktopArrange.setBodies(dock.output, "dock", dock.body)
            readonly property int out: dock.here && !dock.upright ? dock.space : 0
            onOutChanged: AnsiBars.setDock(dock.output, dock.out)
            Component.onDestruction: { DesktopArrange.setBodies(dock.output, "dock", []); AnsiBars.setDock(dock.output, 0) }

            Item {
                id: desk
                anchors.fill: parent
                HoverHandler { id: pointer }
                function place(room: real, extent: real): real {
                    return root.align === "start" ? Tui.cw : root.align === "end" ? room - extent - Tui.cw : Math.round((room - extent) / 2)
                }
                // The body and what is between it and the edge of the screen; hidden, a rim of it.
                Item {
                    id: zone
                    x: dock.edge === "left" ? 0 : reveal.x
                    y: reveal.y
                    width: dock.edge === "bottom" ? reveal.width : dock.space
                    height: dock.edge === "bottom" ? dock.space : reveal.height
                    MouseArea {
                        anchors.fill: parent
                        enabled: dock.here
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                        onClicked: mouse => shelf.pressAt(dock.upright ? mouse.y : mouse.x, mouse.button)
                    }
                }
                Item {
                    id: rim
                    x: dock.edge === "right" ? parent.width - width : zone.x
                    y: dock.upright ? zone.y : parent.height - height
                    width: dock.upright ? 3 : zone.width
                    height: dock.upright ? zone.height : 3
                }
                TReveal {
                    id: reveal
                    open: dock.here
                    upward: !dock.upright
                    x: dock.edge === "bottom" ? desk.place(desk.width, width) : dock.edge === "left" ? dock.margin : desk.width - dock.space
                    y: dock.upright ? desk.place(desk.height, height) : desk.height - dock.space
                    width: shelf.implicitWidth
                    height: shelf.implicitHeight
                    DockShelf {
                        id: shelf
                        anchors.fill: parent
                        edge: dock.edge
                        room: (dock.upright ? dock.height : dock.screen.width) - Tui.cw * 2
                        onMenuAsked: (app, at) => { peek.shut(); menu.show(app, (dock.upright ? AnsiBars.kept("top", dock.output) + reveal.y : reveal.x) + at, dock.screen, dock.space, dock.edge) }
                        onLauncherAsked: AnsiState.fromBar("launcher", dock.output, -1, "bottom")
                    }
                }
                TBox {
                    id: tag
                    readonly property real middle: (dock.upright ? reveal.y : reveal.x) + shelf.pointedAt
                    visible: dock.here && dock.air > 0 && shelf.look !== "names" && shelf.pointed.length > 0 && shelf.carried.length === 0 && !menu.open && !peek.open
                    tight: true
                    width: Math.min(28, said.say.length + 3) * Tui.cw
                    height: Tui.ch + Tui.cw
                    x: dock.upright ? (dock.edge === "left" ? dock.space + Math.round(Tui.cw / 2) : reveal.x - width - Math.round(Tui.cw / 2)) : Math.round(Math.max(0, Math.min(desk.width - width, middle - width / 2)))
                    y: dock.upright ? Math.round(middle - height / 2) : reveal.y - height - Math.round(Tui.cw / 2)
                    TText { id: said; x: Math.round(Tui.cw * 1.5); y: Math.round(Tui.cw / 2); width: parent.width - x * 2; say: shelf.pointed }
                }
            }
        }
    }

    DockWindows { id: peek }

    // An app's own menu: its windows, a new one, and its place on the dock; beside the apps, the dock's own.
    Scope {
        id: menu
        property var app: null
        property real at: 0
        property real foot: 0
        property string edge: "bottom"
        property var screen: null
        readonly property string output: menu.screen?.name ?? ""
        property bool open: false
        property bool held: false
        function show(app: var, at: real, screen: var, foot: real, edge: string): void {
            menu.app = app; menu.at = at; menu.screen = screen; menu.foot = foot; menu.edge = edge
            menu.held = true
            menu.open = true
        }
        readonly property var entries: {
            const own = { text: Translation.tr("Dock settings"), run: () => GlobalStates.openSettingsAt("dock", undefined) }
            if (!menu.app) return [["desktop", Translation.tr("On an empty workspace")], ["always", Translation.tr("Always")], ["hover", Translation.tr("At the pointer")]]
                .map(way => ({ text: way[1], on: root.visibility === way[0], run: () => Config.setNestedValue("ansi.dock.visibility", way[0]) })).concat([{ line: true }, own])
            const windows = menu.app.toplevels ?? []
            const entry = AppSearch.lookupDesktopEntry(menu.app.appId)
            const rows = windows.map(win => ({ text: String(win.title || menu.app.appId), raw: true, on: win.activated === true, run: () => win.activate() }))
            if (rows.length > 0) rows.push({ line: true })
            if (entry) rows.push({ text: Translation.tr("New window"), run: () => AppSearch.launchEntry(entry) })
            rows.push({ text: menu.app.pinned ? Translation.tr("Unpin") : Translation.tr("Pin to dock"), run: () => TaskbarApps.togglePin(menu.app.appId) })
            if (windows.length > 0) rows.push({ line: true }, { text: windows.length > 1 ? Translation.tr("Close all windows") : Translation.tr("Close window"), danger: true, run: () => windows.forEach(win => win.close()) })
            rows.push({ line: true }, own)
            return rows
        }
        LazyLoader {
            active: menu.held
            component: TWindow {
                id: window
                open: menu.open
                screen: menu.screen
                namespace: "ansi-menu"
                shown: fold.shown
                blurs: fold.blurs ? [fold.region] : []
                onDismissed: menu.open = false
                TReveal {
                    id: fold
                    open: menu.open
                    upward: menu.edge === "bottom"
                    x: menu.edge === "left" ? menu.foot : menu.edge === "right" ? window.width - menu.foot - width : Tui.snapW(Math.max(Tui.cw, Math.min(window.width - width - Tui.cw, menu.at - width / 2)))
                    y: menu.edge === "bottom" ? window.height - AnsiBars.kept("bottom", menu.output) - menu.foot - height : Math.round(Math.max(Tui.cw, Math.min(window.height - height - Tui.cw, menu.at - height / 2)))
                    width: list.implicitWidth
                    height: list.implicitHeight
                    onGone: { menu.held = false; menu.app = null }
                    TMenu {
                        id: list
                        width: implicitWidth
                        height: implicitHeight
                        title: menu.app ? AppSearch.lookupDesktopEntry(menu.app.appId)?.name ?? menu.app.appId : Translation.tr("Dock")
                        entries: menu.entries
                        onFinished: menu.open = false
                        Component.onCompleted: { forceActiveFocus(); reset() }
                    }
                }
            }
        }
    }
}
