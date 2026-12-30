import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import stage as Shared
import shell.modules.stage.frame
import "../../../kit"

// The phone menu's glyph row: a black slab of apps on the free side of the stage.
PanelWindow {
    id: win
    property bool stageEditing: false
    readonly property string output: screen?.name ?? ""

    readonly property var apps: Ryoku.Dock.resolve(Ryoku.Dock.pinnedOrStarter())
    readonly property int pins: Ryoku.Dock.pinnedOrStarter().length
    // the stage's own reserved strip already narrows this window; only what it does not reserve is left to skip
    readonly property real stageW: Math.max(0, Stagehand.stageWidth(output) - ((screen?.width ?? width) - width))
    // tiles shrink before the row would leave the free side of the screen
    readonly property real pitch: Math.min(Look.px(82) * Prefs.dockSize, Math.floor((width - stageW - Look.px(60)) / Math.max(1, apps.length + (Prefs.dockAgent ? 2.6 : 1.3))))
    readonly property real tall: Math.round(Look.px(82) * Prefs.dockSize)
    readonly property real gap: Look.px(8)

    // ---- when it shows
    readonly property bool fixed: Prefs.dock === "always"
    readonly property bool bare: {
        const ws = Wm.workspaces.find(w => w.active && w.output === win.output);
        return !!ws && !Wm.windows.some(w => w.workspace === ws.id);
    }
    readonly property bool fullscreen: Wm.outputHasFullscreen(output)
    property bool held: false
    readonly property bool near: peek.hovered || over.hovered || room.hovered
    onNearChanged: near ? (linger.stop(), held = true) : linger.restart()
    Timer { id: linger; interval: 420; onTriggered: win.held = false }
    readonly property bool revealed: stageEditing || held || menuFor !== "" || dragFrom >= 0 || (!fullscreen && (fixed || bare))
    property real rise: revealed ? 1 : 0
    Behavior on rise { NumberAnimation { duration: win.revealed ? Look.quick : Look.ms(150); easing.type: Easing.BezierSpline; easing.bezierCurve: win.revealed ? Look.enter : Look.leave } }

    property string menuFor: ""
    property real menuAt: 0
    property int dragFrom: -1
    property int dragTo: -1
    function openMenu(id, centre) { win.menuAt = centre; win.menuFor = id }
    function nameOf(id) { return Ryoku.Dock.entryFor(id)?.name ?? id }
    function wants(id) {
        const urgent = Wm.workspaces.filter(w => w.urgent).map(w => w.id);
        return urgent.length > 0 && Wm.windows.some(w => urgent.includes(w.workspace) && Ryoku.Dock.sameApp(Ryoku.Dock.classOf(w), id));
    }

    color: "transparent"
    anchors { left: true; right: true; bottom: true }
    WlrLayershell.namespace: "eridu-dock"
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
        screenName: win.output
        edge: "bottom"
        restThickness: win.tall + Look.px(230)
        screenWidth: win.screen?.width ?? 1920
        screenHeight: win.screen?.height ?? 1080
        originX: screenWidth - win.width
        originY: screenHeight - win.height

        MouseArea { anchors.fill: parent; visible: win.menuFor !== ""; acceptedButtons: Qt.AllButtons; onPressed: win.menuFor = "" }

        Item {
            id: slab
            width: row.width + Look.px(20); height: win.tall
            x: Math.round(Math.max(win.stageW + Look.px(10), Math.min(parent.width - width - Look.px(10), win.stageW + (parent.width - win.stageW - width) / 2)))
            y: parent.height - (height + win.gap) * win.rise + (1 - win.rise) * Look.px(20)
            Behavior on width { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
            HoverHandler { id: over; margin: win.gap }

            Rectangle { anchors.fill: parent; radius: Look.px(26); color: Look.hair }
            Rectangle { anchors.fill: parent; anchors.margins: 1; radius: Look.px(25); color: Look.rim }
            Rectangle { anchors.fill: parent; anchors.margins: Look.px(5); radius: Look.px(21); color: Look.void_; Pattern { anchors.fill: parent; anchors.margins: Look.px(8); strength: 0.04 } }

            Row {
                id: row
                x: Look.px(10); height: parent.height

                // the phone's "more": every app
                Item {
                    width: win.pitch; height: row.height
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button; Accessible.name: I18n.tr("All apps")
                    Rectangle { anchors.fill: parent; anchors.margins: Look.px(9); radius: Look.px(14); color: Look.volt; opacity: allKey.flash; visible: opacity > 0.01 }
                    Grid {
                        anchors.centerIn: parent
                        columns: 3; spacing: Look.px(4)
                        scale: allKey.containsMouse ? 1.14 : 1
                        Behavior on scale { NumberAnimation { duration: Look.snap; easing.type: Easing.OutBack } }
                        Repeater { model: 9; Rectangle { width: Look.px(9); height: width; radius: width / 2; color: allKey.flash > 0.3 ? Look.onVolt : Look.paper } }
                    }
                    Press { id: allKey; anchors.fill: parent; onActed: Ryoku.ShellState.requestSurface("launcher", win.output) }
                    Label { text: I18n.tr("All apps"); shown: Prefs.dockNames && allKey.containsMouse && win.menuFor === "" }
                }
                Item { width: Look.px(14); height: row.height; Rectangle { anchors.centerIn: parent; width: Look.px(3); height: parent.height * 0.5; radius: width / 2; color: Look.rim } }

                Item {
                    id: shelf
                    width: win.apps.length * win.pitch; height: row.height
                    Repeater {
                        model: ScriptModel { values: win.apps }
                        AppKey {
                            id: key
                            required property string modelData
                            required property int index
                            appId: modelData
                            name: win.nameOf(modelData)
                            width: win.pitch; height: shelf.height
                            // while one is carried, the others step aside for it
                            readonly property int spot: win.dragFrom < 0 || index === win.dragFrom ? index
                                : index > win.dragFrom && index <= win.dragTo ? index - 1
                                : index < win.dragFrom && index >= win.dragTo ? index + 1 : index
                            x: carried ? shift + index * win.pitch : spot * win.pitch
                            movable: index < win.pins
                            divided: index > 0
                            attention: win.wants(modelData)
                            menuOpen: win.menuFor !== ""
                            onCarry: {
                                win.dragFrom = key.index;
                                win.dragTo = Math.max(0, Math.min(win.pins - 1, Math.round(key.x / win.pitch)));
                            }
                            onDropped: {
                                const from = win.dragFrom, to = win.dragTo;
                                win.dragFrom = -1; win.dragTo = -1;
                                Ryoku.Dock.movePinned(from, to);
                            }
                            onMenuAsked: win.openMenu(modelData, slab.x + row.x + shelf.x + index * win.pitch + win.pitch / 2)
                        }
                    }
                }

                // the last key is the agent: a tap says hello, the other button opens the agent screen
                Item { visible: Prefs.dockAgent; width: Look.px(14); height: row.height; Rectangle { anchors.centerIn: parent; width: Look.px(3); height: parent.height * 0.5; radius: width / 2; color: Look.rim } }
                Item {
                    visible: Prefs.dockAgent
                    width: win.pitch; height: row.height
                    ClippingRectangle {
                        anchors.centerIn: parent
                        width: Math.round(Math.min(parent.width, parent.height) * 0.72); height: width; radius: Look.px(15)
                        color: Agents.accent
                        border.width: Look.px(3); border.color: agentKey.containsMouse ? Look.voltA : Look.hair
                        scale: (agentKey.containsMouse ? 1.1 : 1) * (agentKey.pressed ? 0.92 : 1)
                        rotation: agentKey.containsMouse ? -5 : 0
                        Behavior on scale { NumberAnimation { duration: Look.snap; easing.type: Easing.OutBack } }
                        Behavior on rotation { NumberAnimation { duration: Look.snap; easing.type: Easing.OutBack } }
                        Pattern { anchors.fill: parent; kind: "hatch"; strength: 0.12 }
                        Image {
                            source: Agents.current.id ? Qt.resolvedUrl("../../../select/faces/" + Agents.current.id + ".webp") : ""
                            width: parent.width / 0.6; height: width * 1.25
                            x: parent.width / 2 - width * 0.56; y: parent.height / 2 - height * 0.48
                            sourceSize: Qt.size(360, 450); mipmap: true; asynchronous: true
                        }
                    }
                    Press {
                        id: agentKey
                        anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton
                        Accessible.role: Accessible.Button; Accessible.name: Agents.current.name
                        onActed: m => m && m.button === Qt.RightButton || !Agents.has ? Stagehand.openSelect(win.output) : Stagehand.cue("hello")
                    }
                    Label { text: Agents.current.name; shown: Prefs.dockNames && agentKey.containsMouse && win.menuFor === "" }
                }
            }
        }

        Menu {
            id: menu
            appId: win.menuFor
            name: win.menuFor ? win.nameOf(win.menuFor) : ""
            x: Math.round(Math.max(Look.px(10), Math.min(parent.width - width - Look.px(10), win.menuAt - width / 2)))
            y: slab.y - height - Look.px(20)
            onDone: win.menuFor = ""
            HoverHandler { id: onMenu; margin: Look.px(20) }
        }
        // a click on another surface never arrives here, so walking away closes it
        Timer { running: win.menuFor !== "" && !win.near && !onMenu.hovered; interval: 900; onTriggered: win.menuFor = "" }

        Item { id: edge; width: slab.width; height: Look.px(3); x: slab.x; anchors.bottom: parent.bottom; HoverHandler { id: peek } }
        // keeps the dock up while the pointer crosses the gap under the slab
        Item { x: slab.x; width: slab.width; y: slab.y + slab.height; height: Math.max(0, parent.height - y); HoverHandler { id: room } }
    }

    readonly property rect slabRect: frameLayer.maskRect(slab.x, slab.y - Look.px(14), slab.width, frameLayer.extent - slab.y + Look.px(14))
    readonly property rect edgeRect: frameLayer.maskRect(edge.x, edge.y, edge.width, edge.height)
    mask: menuFor !== "" ? null : closedMask
    Region {
        id: closedMask
        Region { x: win.slabRect.x; y: win.slabRect.y; width: win.slabRect.width; height: win.revealed ? win.slabRect.height : 0 }
        Region { x: win.edgeRect.x; y: win.edgeRect.y; width: win.edgeRect.width; height: win.edgeRect.height }
    }
}
