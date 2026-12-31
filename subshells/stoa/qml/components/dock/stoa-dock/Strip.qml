import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import stage as Shared
import shell.modules.stage.frame
import "../../../kit"

// The row of apps on the free side of the poster.
PanelWindow {
    id: win
    property bool stageEditing: false
    readonly property string output: screen?.name ?? ""
    readonly property var apps: Ryoku.Dock.resolve(Ryoku.Dock.pinnedOrStarter())
    readonly property int pins: Ryoku.Dock.pinnedOrStarter().length
    // the poster's own reserved strip already narrows this window; only what it does not reserve is left to skip
    readonly property real stageW: Math.max(0, Stagehand.stageWidth(output) - ((screen?.width ?? width) - width))
    readonly property real pitch: Math.min(Look.px(62) * Prefs.dockSize, Math.floor((width - stageW - Look.px(60)) / Math.max(1, apps.length + 1.3)))
    readonly property real tall: Math.round(Look.px(64) * Prefs.dockSize)
    readonly property real gap: Look.px(10)

    // ---- when it shows
    readonly property bool fixed: Prefs.dock === "always"
    readonly property bool bare: { const ws = Wm.workspaces.find(w => w.active && w.output === win.output); return !Prefs.board && !!ws && !Wm.windows.some(w => w.workspace === ws.id) }
    readonly property bool fullscreen: Wm.outputHasFullscreen(output)
    property bool held: false
    readonly property bool near: peek.hovered || over.hovered || room.hovered
    onNearChanged: near ? (linger.stop(), held = true) : linger.restart()
    Timer { id: linger; interval: 420; onTriggered: win.held = false }
    readonly property bool revealed: stageEditing || held || menuFor !== "" || dragFrom >= 0 || (!fullscreen && (fixed || bare))
    property real rise: revealed ? 1 : 0
    Behavior on rise { NumberAnimation { duration: win.revealed ? Look.swift : Look.ms(150); easing.type: Easing.BezierSpline; easing.bezierCurve: win.revealed ? Look.enter : Look.leave } }

    property string menuFor: ""
    property real menuAt: 0
    property int dragFrom: -1
    property int dragTo: -1
    function openMenu(id, centre) { win.menuAt = centre; win.menuFor = id }
    function nameOf(id) { return Ryoku.Dock.entryFor(id)?.name ?? id }
    function wants(id) { const urgent = Wm.workspaces.filter(w => w.urgent).map(w => w.id); return urgent.length > 0 && Wm.windows.some(w => urgent.includes(w.workspace) && Ryoku.Dock.sameApp(Ryoku.Dock.classOf(w), id)) }

    color: "transparent"
    anchors { left: true; right: true; bottom: true }
    WlrLayershell.namespace: "stoa-dock"
    WlrLayershell.layer: stageEditing ? WlrLayer.Overlay : WlrLayer.Top
    WlrLayershell.keyboardFocus: menuFor !== "" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusiveZone: fixed ? tall + gap * 2 : 0
    implicitHeight: frameLayer.extent
    function publish() { Shared.GlobalStates.setDockInset(win.output, win.exclusiveZone > 0 ? "bottom" : "", win.exclusiveZone) }
    onExclusiveZoneChanged: publish()
    Component.onCompleted: publish()
    Component.onDestruction: Shared.GlobalStates.setDockInset(win.output, "", 0)

    StageFramedLayer {
        id: frameLayer
        screenName: win.output; edge: "bottom"; restThickness: win.tall + Look.px(200)
        screenWidth: win.screen?.width ?? 1920; screenHeight: win.screen?.height ?? 1080
        originX: screenWidth - win.width; originY: screenHeight - win.height
        MouseArea { anchors.fill: parent; visible: win.menuFor !== ""; acceptedButtons: Qt.AllButtons; onPressed: win.menuFor = "" }
        Slip {
            id: slab
            width: row.width + Look.px(16); height: win.tall
            x: Math.round(Math.max(win.stageW + Look.px(10), Math.min(parent.width - width - Look.px(10), win.stageW + (parent.width - win.stageW - width) / 2)))
            y: parent.height - (height + win.gap) * win.rise + (1 - win.rise) * Look.px(10)
            Behavior on width { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
            HoverHandler { id: over; margin: win.gap }
            Row {
                id: row
                x: Look.px(8); height: parent.height
                Item {
                    width: win.pitch; height: row.height
                    Accessible.role: Accessible.Button; Accessible.name: I18n.tr("All apps")
                    Spark { id: star; width: Math.min(parent.width, parent.height) * 0.46; anchors.centerIn: parent; rotation: all.containsMouse ? 90 : 0; Behavior on rotation { NumberAnimation { duration: Look.swift; easing.type: Easing.OutBack } } }
                    Press { id: all; anchors.fill: parent; onActed: { star.wink(); Ryoku.ShellState.requestSurface("launcher", win.output) } }
                    Tag { text: I18n.tr("All apps"); shown: all.containsMouse && win.menuFor === "" }
                }
                Item { width: Look.px(12); height: row.height; Rectangle { anchors.centerIn: parent; width: 1; height: parent.height * 0.6; color: Look.line } }
                Item {
                    id: shelf
                    width: win.apps.length * win.pitch; height: row.height
                    Repeater {
                        model: ScriptModel { values: win.apps }
                        AppKey {
                            id: key
                            required property string modelData
                            required property int index
                            appId: modelData; name: win.nameOf(modelData); width: win.pitch; height: shelf.height; order: index
                            // while one is carried, the others step aside for it
                            readonly property int spot: win.dragFrom < 0 || index === win.dragFrom ? index : index > win.dragFrom && index <= win.dragTo ? index - 1 : index < win.dragFrom && index >= win.dragTo ? index + 1 : index
                            x: carried ? shift + index * win.pitch : spot * win.pitch
                            movable: index < win.pins; attention: win.wants(modelData); menuOpen: win.menuFor !== ""
                            onCarry: { win.dragFrom = key.index; win.dragTo = Math.max(0, Math.min(win.pins - 1, Math.round(key.x / win.pitch))) }
                            onDropped: { const from = win.dragFrom, to = win.dragTo; win.dragFrom = -1; win.dragTo = -1; Ryoku.Dock.movePinned(from, to) }
                            onMenuAsked: win.openMenu(modelData, slab.x + row.x + shelf.x + index * win.pitch + win.pitch / 2)
                        }
                    }
                }
            }
        }
        Menu {
            id: menu
            appId: win.menuFor; name: win.menuFor ? win.nameOf(win.menuFor) : ""
            x: Math.round(Math.max(Look.px(10), Math.min(parent.width - width - Look.px(10), win.menuAt - width / 2))); y: slab.y - height - Look.px(14)
            onDone: win.menuFor = ""
            HoverHandler { id: onMenu; margin: Look.px(20) }
        }
        // a click on another surface never arrives here, so walking away closes it
        Timer { running: win.menuFor !== "" && !win.near && !onMenu.hovered; interval: 900; onTriggered: win.menuFor = "" }
        Item { id: edge; width: slab.width; height: Look.px(3); x: slab.x; anchors.bottom: parent.bottom; HoverHandler { id: peek } }
        // keeps the dock up while the pointer crosses the gap under it
        Item { x: slab.x; width: slab.width; y: slab.y + slab.height; height: Math.max(0, parent.height - y); HoverHandler { id: room } }
    }
    readonly property rect slabRect: frameLayer.maskRect(slab.x, slab.y - Look.px(6), slab.width, frameLayer.extent - slab.y + Look.px(6))
    readonly property rect edgeRect: frameLayer.maskRect(edge.x, edge.y, edge.width, edge.height)
    mask: menuFor !== "" ? null : closedMask
    Region {
        id: closedMask
        Region { x: win.slabRect.x; y: win.slabRect.y; width: win.slabRect.width; height: win.revealed ? win.slabRect.height : 0 }
        Region { x: win.edgeRect.x; y: win.edgeRect.y; width: win.edgeRect.width; height: win.edgeRect.height }
    }
}
