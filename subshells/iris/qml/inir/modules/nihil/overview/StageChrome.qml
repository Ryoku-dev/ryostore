pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.modules.common
import inir.services
import inir.modules.nihil.style
import inir.modules.nihil.state

// NiHiL's parts over the compositor's own overview, on one screen. The compositor draws the workspaces and the live
// windows (their motion, drags between workspaces, a window opening or closing), so nothing here can lag behind them.
// This surface holds the search line, the dash and the workspace index; its input mask is only those parts, so a
// window can be dragged anywhere around them.
PanelWindow {
    id: root

    required property var modelData
    readonly property string output: root.modelData.name
    required property bool open
    required property real shown

    readonly property var nihil: Config.options?.nihil
    readonly property var modules: root.nihil?.modules
    readonly property var barOutputs: Array.from(root.nihil?.panel?.screenList ?? [])
    readonly property bool panelShown: (Config.options?.enabledPanels ?? []).includes("nBar") && (root.modules?.panel ?? true)
        && (GlobalStates.barOpen ?? true) && !GlobalStates.widgetEditMode
        && (root.barOutputs.length === 0 || root.barOutputs.includes(root.output))
        && (root.nihil?.panel?.visibility ?? "always") !== "hidden"
    // The bar stays beside the overview, which keeps clear of its edge.
    readonly property real bar: root.panelShown ? NihilStyle.barSpace : 0
    readonly property real top: NihilStyle.barEdge === "top" ? root.bar : 0
    readonly property real bottom: NihilStyle.barEdge === "bottom" ? root.bar : 0
    readonly property real lead: NihilStyle.barEdge === "left" ? root.bar : 0
    readonly property real trail: NihilStyle.barEdge === "right" ? root.bar : 0
    readonly property real roomHeight: root.height - root.top - root.bottom
    readonly property real margin: NihilStyle.s(18)
    // The room the compositor leaves around the workspace it zooms out, measured from the screen's edges. Each part
    // sits in the middle of its band, so it keeps clear of the workspace while there is room for it.
    readonly property real aside: root.width * (1 - NihilState.stageZoom) / 2
    readonly property real above: root.height * (1 - NihilState.stageZoom) / 2
    function inBand(band: real, size: real): real {
        return Math.max(NihilStyle.s(6), (band - size) / 2)
    }
    // On the dock's own edge the dash would be a second dock: the dock stays through the overview and the dash steps aside.
    // On another edge the dash takes over and the dock leaves (NihilDock).
    readonly property string dockEdge: ["left", "right"].includes(root.nihil?.dock?.position) ? root.nihil.dock.position : "bottom"
    readonly property bool dockHere: (root.modules?.dock ?? true)
        && ((root.nihil?.dock?.screenList ?? []).length === 0 || Array.from(root.nihil.dock.screenList).includes(root.output))
    readonly property string dashPlace: root.nihil?.dash?.position ?? "left"
    readonly property string dashAt: (root.modules?.dash ?? true) && !(root.dockHere && root.dashPlace === root.dockEdge)
        ? root.dashPlace : "hidden"
    readonly property bool indexShown: (root.modules?.thumbnails ?? true)
    readonly property string indexAt: root.dashAt === "right" ? "left" : "right"
    readonly property real entryHeight: Math.min(NihilStyle.s(42), Math.floor(root.above - root.top - NihilStyle.s(12)))
    readonly property bool entryShown: (root.modules?.search ?? true) && (root.nihil?.search?.showEntry ?? true)
        && root.entryHeight >= NihilStyle.s(34)

    readonly property var workspaces: NihilState.workspacesOn(root.output)
    readonly property int activeIndex: NihilState.activeIndexOn(root.output)
    readonly property var activeWindows: NihilState.windowsOn(root.workspaces[root.activeIndex]?.id)
    // The column the workspace keeps in front. While the sheet holds the keys no window has the focus, so this is it.
    readonly property var activeWindowId: root.workspaces[root.activeIndex]?.active_window_id ?? null

    screen: root.modelData
    visible: root.open || root.shown > 0.01
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "quickshell:nihil-stage"
    anchors { top: true; bottom: true; left: true; right: true }
    mask: Region {
        Region { item: menu.visible ? menu : null }
        Region { item: entryGlass }
        Region { item: dash }
        Region { item: index }
    }
    BackgroundEffect.blurRegion: CompositorService.blurRegions && NihilStyle.nativeBlurAvailable && root.open ? glassZone : null
    Region {
        id: glassZone
        regions: [entryGlass.region, dash.region, menu.region]
    }

    // The keys come from the sheet, which holds them through the overview and the launcher a letter opens.
    Connections {
        target: NihilState
        enabled: root.open
        function onOverviewKey(output: string, event: var): void {
            if (output === root.output) root.press(event)
        }
    }
    function press(event: var): void {
        const pages = root.nihil?.overview?.pageShortcuts ?? true
        switch (event.key) {
        case Qt.Key_Escape:
        case Qt.Key_Return:
        case Qt.Key_Enter: NihilState.closeOverview(); break
        case Qt.Key_Left: NiriService.focusColumnLeft(); break
        case Qt.Key_Right: NiriService.focusColumnRight(); break
        case Qt.Key_Tab: root.stepWindow(1); break
        case Qt.Key_Backtab: root.stepWindow(-1); break
        case Qt.Key_Up: NiriService.focusWorkspaceUp(); break
        case Qt.Key_Down: NiriService.focusWorkspaceDown(); break
        case Qt.Key_PageUp: if (pages) NihilState.stepWorkspace(root.output, -1); break
        case Qt.Key_PageDown: if (pages) NihilState.stepWorkspace(root.output, 1); break
        case Qt.Key_Delete: {
            if (root.activeWindowId !== null) NiriService.closeWindow(root.activeWindowId)
            break
        }
        default:
            if ((root.modules?.search ?? true) && event.text.length === 1 && event.text.trim().length === 1
                    && !(event.modifiers & Qt.ControlModifier)) {
                NihilState.setQuery(NihilState.query + event.text)
                break
            }
            return
        }
        event.accepted = true
    }

    function stepWindow(by: int): void {
        const list = root.activeWindows
        if (list.length === 0) return
        const at = list.findIndex(win => win.id === root.activeWindowId)
        NiriService.focusWindow(list[at < 0 ? (by < 0 ? list.length - 1 : 0) : (at + by + list.length) % list.length].id)
    }

    Item {
        anchors.fill: parent
        opacity: root.shown

        // The search line, at the head of the page.
        NGlass {
            id: entryGlass
            visible: root.entryShown
            x: root.lead + (root.width - root.lead - root.trail - width) / 2
            y: root.top + root.inBand(root.above - root.top, height) + (1 - root.shown) * -NihilStyle.s(16)
            width: NihilStyle.s(440) * (root.nihil?.search?.width ?? 1)
            height: root.entryHeight
            radius: height / 2
            followPointer: true
            NField {
                anchors.fill: parent
                color: "transparent"
                radius: parent.radius
                glyph: "search"
                placeholder: Translation.tr("Search apps, windows and files")
                value: NihilState.query
                // Every letter typed over the windows lands here and opens the search over them.
                live: root.open && (root.modules?.search ?? true)
            }
            // A click on a live line leaves it as it is: the caret stays, the overview with it.
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.IBeamCursor
            }
        }
        Dash {
            id: dash
            output: root.output
            visible: root.dashAt !== "hidden"
            room: dash.vertical ? root.roomHeight - root.margin * 2 : root.width - root.lead - root.trail - root.margin * 2
            readonly property real slide: (1 - root.shown) * NihilStyle.s(28)
            // On whole pixels: centred in an odd span it stood half a pixel off, and every icon in it drew soft.
            x: Math.round(dash.vertical ? (root.dashAt === "left" ? root.lead + root.inBand(root.aside - root.lead, width) - dash.slide
                    : root.width - root.trail - width - root.inBand(root.aside - root.trail, width) + dash.slide)
                : root.lead + (root.width - root.lead - root.trail - width) / 2)
            // At the top it stands under the search line.
            y: Math.round(dash.vertical ? root.top + (root.roomHeight - height) / 2
                : root.dashAt === "top" ? (root.entryShown ? entryGlass.y + entryGlass.height + NihilStyle.s(8) : root.top + root.inBand(root.above - root.top, height))
                : root.height - root.bottom - height - root.inBand(root.above - root.bottom, height) + dash.slide)
            onMenuAsked: (app, at) => { menu.at = at; menu.app = app }
        }

        WorkspaceIndex {
            id: index
            visible: root.indexShown
            output: root.output
            readonly property real slide: (1 - root.shown) * NihilStyle.s(28)
            readonly property real band: root.aside - (root.indexAt === "right" ? root.trail : root.lead)
            room: index.band - root.margin * 2
            x: Math.round(root.indexAt === "right" ? root.width - root.trail - width - root.inBand(index.band, width) + index.slide
                : root.lead + root.inBand(index.band, width) - index.slide)
            y: Math.round(root.top + (root.roomHeight - height) / 2)
        }

        DashMenu {
            id: menu
            output: root.output
        }
    }
}
