pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir.modules.common
import inir.services
import inir.modules.ansi.bar
import inir.modules.ansi.style
import inir.modules.ansi.switcher

// The windows of the app under the pointer, each a pane beside the dock with its picture in it. A press goes to one; the
// middle button, or the x in its line, closes it.
Scope {
    id: root

    property string appId: ""
    property real at: 0             // the middle of its tile, along the screen
    property real foot: 0           // what the dock takes from its edge
    property string edge: "bottom"
    property var screen: null
    property bool open: false
    property bool held: false
    property bool inside: false     // the pointer is on a pane
    readonly property string output: root.screen?.name ?? ""
    readonly property var options: Config.options?.ansi?.dock
    readonly property string when: Tui.oneOf(root.options?.previews ?? "open", ["open", "several", "none"])
    readonly property var windows: Array.from(TaskbarApps.apps.find(app => app.appId === root.appId)?.toplevels ?? [])
        .map((win, i) => ({ id: Number(win.niriWindowId ?? NiriService.findNiriWindow(win)?.niriWindow?.id ?? -1 - i), top: win, appId: root.appId, title: String(win.title || root.appId), on: win.activated === true,
            space: (NiriService.allWorkspaces ?? []).find(space => space.id === win.niriWorkspaceId)?.idx ?? 0 })).sort((a, b) => a.id - b.id)

    function offers(app: var): bool { const count = app?.toplevels?.length ?? 0; return root.when === "open" ? count > 0 : root.when === "several" && count > 1 }
    function point(app: var, at: real, screen: var, foot: real, edge: string): void {
        if (!root.offers(app)) { root.leave(); return }
        late.stop()
        const turn = () => { root.appId = app.appId; root.at = at; root.screen = screen; root.foot = foot; root.edge = edge; root.held = true; root.open = true }
        if (root.open && root.screen === screen) { turn(); return }
        soon.turn = turn
        soon.restart()
    }
    function leave(): void { soon.stop(); if (root.open && !root.inside) late.restart() }
    function shut(): void { soon.stop(); late.stop(); root.inside = false; root.open = false }
    onInsideChanged: root.inside ? late.stop() : late.restart()
    onWindowsChanged: if (root.open && root.windows.length === 0) root.shut()
    Timer { id: soon; property var turn: null; interval: 220; onTriggered: soon.turn?.() }
    Timer { id: late; interval: 260; onTriggered: root.open = false }
    readonly property string pictured: root.open ? root.windows.filter(win => win.id >= 0).map(win => win.id).join() : ""
    onPicturedChanged: if (root.pictured.length > 0) shoot.restart()
    Timer { id: shoot; interval: 120; onTriggered: WindowPreviewService.captureForTaskView(root.windows.filter(win => win.id >= 0).map(win => win.id), 15000) }

    LazyLoader {
        active: root.held
        component: PanelWindow {
            id: window
            readonly property bool upright: root.edge !== "bottom"
            readonly property int gap: Math.round(Tui.cw / 2)
            readonly property int count: Math.max(1, root.windows.length)
            // As wide as they were asked to be, less when there are many, and never past the screen.
            readonly property int room: window.upright ? Tui.rows((root.screen?.height ?? 0) - window.over - window.under) : Tui.cols(root.screen?.width ?? 0) - 2
            readonly property int asked: Math.round(Tui.clamp(Number(root.options?.previewWidth ?? 30), 16, 60))
            readonly property int cols: window.upright ? window.asked : Math.max(16, Math.min(window.asked, Math.floor(window.room / window.count) - 1))
            function tall(cols: int): int { return Math.max(5, Math.round((cols - 2) * Tui.cw * 0.6 / Tui.ch) + 2) }
            readonly property int rows: window.tall(window.cols)
            readonly property int fits: Math.max(1, Math.floor(window.room / (window.upright ? window.rows + 1 : window.cols + 1)))
            readonly property int shown: Math.min(window.count, window.fits)
            readonly property int stepX: window.upright ? 0 : (window.cols + 1) * Tui.cw
            readonly property int stepY: window.upright ? window.rows * Tui.ch + Tui.cw : 0
            readonly property int extent: window.shown * (window.upright ? window.stepY : window.stepX) - Tui.cw

            screen: root.screen
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            anchors { bottom: true; left: root.edge !== "right"; right: root.edge !== "left"; top: window.upright }
            // The dock stands in this window too, under the panes: only they take the pointer.
            readonly property int clear: root.foot + window.gap
            readonly property int over: AnsiBars.kept("top", root.output)
            readonly property int under: AnsiBars.kept("bottom", root.output)
            // As large as it can need from the start: a compositor leaves one that grows on its edge where it was.
            implicitHeight: window.tall(window.asked) * Tui.ch + window.clear + window.under
            implicitWidth: window.asked * Tui.cw + window.clear
            WlrLayershell.namespace: "quickshell:ansi-dock"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region { item: root.open ? panes : null }
            BackgroundEffect.blurRegion: CompositorService.blurRegions && Tui.nativeBlur ? zone : null
            Region { id: zone; regions: Array.from({ length: each.count }, (_, i) => each.itemAt(i)).filter(item => item?.blurs).map(item => item.region) }

            Item {
                id: panes
                x: window.upright ? (root.edge === "left" ? window.clear : 0) : Tui.snapW(Math.max(Tui.cw, Math.min(window.width - window.extent - Tui.cw, root.at - window.extent / 2)))
                y: window.upright ? Math.round(Math.max(window.over, Math.min(window.height - window.under - window.extent, root.at - window.extent / 2))) : window.height - window.clear - window.under - height
                width: window.upright ? window.cols * Tui.cw : window.extent
                height: window.upright ? window.extent : window.rows * Tui.ch
                HoverHandler { onHoveredChanged: root.inside = hovered }
                Repeater {
                    id: each
                    model: ScriptModel { values: root.windows.slice(0, window.shown); objectProp: "id" }
                    TReveal {
                        id: pane
                        required property var modelData
                        required property int index
                        open: root.open
                        upward: !window.upright
                        x: pane.index * window.stepX
                        y: pane.index * window.stepY
                        width: window.cols * Tui.cw
                        height: window.rows * Tui.ch
                        onGone: if (!root.open) root.held = false
                        HoverHandler { id: over }
                        THand {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                            Accessible.role: Accessible.Button
                            Accessible.name: pane.modelData.title
                            onClicked: mouse => {
                                if (mouse.button === Qt.MiddleButton) { pane.modelData.top.close(); return }
                                if (pane.modelData.id >= 0) MinimizedWindows.reach(pane.modelData.id)
                                else pane.modelData.top.activate()
                                root.shut()
                            }
                        }
                        TFrame {
                            anchors.fill: parent
                            part: "dock"
                            ground: true
                            focused: over.hovered
                            raw: true
                            padX: 0
                            titleSide: "left"
                            title: pane.modelData.title
                            // The rest of them are in the app's menu.
                            status: pane.index === window.shown - 1 && window.count > window.shown ? "+" + (window.count - window.shown) : pane.modelData.on ? "*" : ""
                            footer: pane.modelData.space > 0 ? String(pane.modelData.space) : ""
                            footerRight: over.hovered ? "x " + Tui.say(Translation.tr("Close")) : ""
                            pressable: true
                            onHinted: pane.modelData.top.close()
                            WindowPicture { anchors.fill: parent; win: pane.modelData; plain: (root.options?.previewPictures ?? "picture") === "picture"; chosen: over.hovered || pane.modelData.on }
                        }
                    }
                }
            }
        }
    }
}
