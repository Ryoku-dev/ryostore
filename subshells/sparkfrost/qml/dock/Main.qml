pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// The dock of one screen. Inside Ryoku it is one of its docks (Settings >
// Dock) and gets these three from it; `surface` is its window. On its own,
// Docks.qml makes one for each screen.
Item {
    id: root

    required property var screen
    property bool surfaceVisible: true
    property bool stageEditing: false
    readonly property var surface: win

    readonly property string output: root.screen?.name ?? ""
    readonly property string edge: Docked.edge
    readonly property bool upright: root.edge === "left" || root.edge === "right"
    readonly property real zoom: Theme.zoom
    // What is open over it: { kind: "games" | "menu", key, at }.
    property var pop: null

    width: 0
    height: 0

    Component.onCompleted: {
        ShellState.host(root, true);
        Hikari.on;
        warm.start();
    }
    Component.onDestruction: ShellState.host(root, false)
    // The games' names and covers, once the desktop has settled.
    Timer {
        id: warm
        interval: 4000
        onTriggered: Apps.begin()
    }

    // ── Shown or away
    // Only a window over the whole screen keeps it away; beside a maximized
    // one it comes to the pointer as anywhere else.
    readonly property bool full: Compositor.covers(root.output)
    readonly property bool wanted: root.stageEditing || ShellState.windowsOn !== root.output && (!Docked.hides || (!root.full && (near.hovered || plate.held || root.pop !== null || Docked.showEmpty && Docked.bare(root.output))))
    // Shown at first, so that one knows it is there; then it goes as asked.
    property bool out: true
    Timer {
        interval: 2500
        running: true
        onTriggered: if (!root.wanted)
            away.restart()
    }
    onWantedChanged: {
        if (root.wanted) {
            away.stop();
            root.out = true;
        } else {
            away.restart();
        }
    }
    Timer {
        id: away
        interval: 420
        onTriggered: root.out = root.wanted
    }

    PanelWindow {
        id: win

        screen: root.screen
        visible: root.surfaceVisible && !(ShellState.quiet && Settings.o.gameHideBar)
        anchors {
            bottom: root.edge !== "top"
            top: root.edge !== "bottom"
            left: root.edge !== "right"
            right: root.edge !== "left"
        }
        // The plate, the gap under it, and room for the icon that grows and
        // for its name.
        readonly property real thick: Math.round((plate.depth + Docked.gap + (root.upright ? 210 : 46)) * root.zoom)
        readonly property real extent: stage.item?.extent ?? win.thick
        implicitHeight: root.upright ? 0 : win.extent
        implicitWidth: root.upright ? win.extent : 0
        exclusionMode: Docked.hides ? ExclusionMode.Ignore : ExclusionMode.Normal
        exclusiveZone: Docked.hides ? 0 : Math.round((plate.depth + Docked.gap) * root.zoom)
        color: "transparent"
        WlrLayershell.namespace: "sparkfrost-dock"
        WlrLayershell.layer: root.stageEditing ? WlrLayer.Overlay : root.full ? WlrLayer.Bottom : WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        // Only the plate takes the pointer, and with it away a line along
        // the edge of the screen.
        mask: Region {
            x: win.area.x
            y: win.area.y
            width: win.area.width
            height: win.area.height
        }
        readonly property rect area: {
            const z = root.zoom, h = touch, r = Qt.rect(h.x * z, h.y * z, h.width * z, h.height * z);
            const m = stage.item?.framed ? stage.item.maskRect(r.x, r.y, r.width, r.height) : r;
            return Qt.rect(Math.floor(m.x), Math.floor(m.y), Math.ceil(m.width), Math.ceil(m.height));
        }

        Item {
            id: base
            anchors.fill: parent
        }
        Loader {
            id: stage
            anchors.fill: parent
            active: Host.inRyoku && root.stageEditing
            source: active ? Qt.resolvedUrl("StageRoom.qml") : ""
            onLoaded: {
                const it = stage.item;
                it.screenName = root.output;
                it.edge = Qt.binding(() => root.edge);
                it.restThickness = Qt.binding(() => win.thick);
                it.screenWidth = Qt.binding(() => root.screen?.width ?? 1920);
                it.screenHeight = Qt.binding(() => root.screen?.height ?? 1080);
                it.originX = Qt.binding(() => root.edge === "right" ? it.screenWidth - win.width : 0);
                it.originY = Qt.binding(() => root.edge === "bottom" || root.upright ? it.screenHeight - win.height : 0);
            }
        }
        Frosted {
            window: win
            plate: plate
            on: root.out
        }
        Scaled {
            id: room
            parent: stage.item?.rest ?? base

            // Where the pointer counts as on the dock.
            Item {
                id: touch
                readonly property real reach: root.out ? plate.depth + Docked.gap : 3
                x: root.edge === "left" ? 0 : root.edge === "right" ? room.width - width : plate.x - 6
                y: root.edge === "top" ? 0 : root.edge === "bottom" ? room.height - height : plate.y - 6
                width: root.upright ? reach : plate.width + 12
                height: root.upright ? plate.height + 12 : reach

                HoverHandler {
                    id: near
                }
            }
            Loader {
                active: way.moving
                sourceComponent: DockFall {
                    face: plate
                    edge: root.edge
                    gap: Docked.gap
                    come: way.come
                    go: way.go
                    leaving: way.leaving ? 1 : 0
                    seed: way.seed
                    at: way.at
                }
            }
            DockPlate {
                id: plate

                // As ice or ink it stays in its place (DockFall); else it slides.
                readonly property real hide: way.flows ? 0 : (plate.depth + Docked.gap + 4) * (1 - plate.shown)
                property real shown: root.out ? 1 : 0

                Behavior on shown {
                    enabled: Theme.k > 0 && !way.flows
                    NumberAnimation {
                        duration: root.out ? Theme.t300 : Theme.t200
                        easing.type: root.out ? Easing.OutCubic : Easing.InCubic
                    }
                }
                edge: root.edge
                screen: root.screen
                most: (root.upright ? room.height : room.width) - 24
                open: root.pop
                x: root.edge === "left" ? Docked.gap - hide : root.edge === "right" ? room.width - width - Docked.gap + hide : (room.width - width) / 2
                y: root.edge === "top" ? Docked.gap - hide : root.edge === "bottom" ? room.height - height - Docked.gap + hide : (room.height - height) / 2
                visible: way.flows ? way.there : shown > 0
                onAsked: (kind, key, at) => {
                    if (root.pop && root.pop.kind === kind && root.pop.key === key) {
                        root.pop = null;
                        return;
                    }
                    ShellState.closeAll();
                    root.pop = {
                        kind: kind,
                        key: key,
                        at: at
                    };
                }
            }
        }
    }

    // ── The way in and out
    // Ice cracks and drops off the edge, and icicles grow into the next dock;
    // ink runs off, and wells up again. Turned back half way, it goes back the
    // way it came.
    QtObject {
        id: way
        property bool flows: way.can
        readonly property bool can: Theme.k > 0 && GraphicsInfo.api !== GraphicsInfo.Software && !ShellState.quiet
        // 0 gone, 1 there: how far the coming, or the leaving, has got.
        property real come: 1
        property real go: 0
        property bool leaving: false
        property bool moving: false
        property real seed: 0
        property real at: 0
        readonly property bool there: way.moving || root.out
        readonly property int longIn: Math.round(620 * Theme.k)
        readonly property int longOut: Math.round((Theme.ryoku ? 720 : 680) * Theme.k)
    }
    Connections {
        target: root
        function onOutChanged() {
            if (!way.moving)
                way.flows = way.can;
            if (!way.flows)
                return;
            if (!way.moving) {
                way.leaving = !root.out;
                way.seed = Math.floor(Math.random() * 60);
                way.at = plate.spot > 0 && plate.spot < plate.span ? plate.spot : plate.span / 2;
                way.come = way.leaving ? 1 : 0;
                way.go = 0;
                way.moving = true;
            }
            run.stop();
            const to = way.leaving ? (root.out ? 0 : 1) : (root.out ? 1 : 0);
            run.property = way.leaving ? "go" : "come";
            run.to = to;
            run.duration = Math.max(1, Math.round((way.leaving ? way.longOut : way.longIn) * Math.abs(to - (way.leaving ? way.go : way.come))));
            run.start();
        }
    }
    NumberAnimation {
        id: run
        target: way
        onFinished: way.moving = false
    }

    DockPop {
        screen: root.screen
        edge: root.edge
        what: root.pop
        clear: plate.depth + Docked.gap + 10
        dockLength: plate.length
        // Beside the bar a dock that stays has less than the whole height.
        shift: root.upright && !Docked.hides && win.height > 0 ? Math.max(0, (root.screen?.height ?? win.height) - win.height) / 2 / root.zoom : 0
        onDismissed: root.pop = null
    }
    Connections {
        target: ShellState
        // The launcher, the wallpapers, the power menu, the guide.
        function onFronted() {
            root.pop = null;
        }
        function onOpenPanelChanged() {
            if (ShellState.openPanel !== "")
                root.pop = null;
        }
        function onSettingsOpenChanged() {
            if (ShellState.settingsOpen)
                root.pop = null;
        }
        function onWindowsOnChanged() {
            if (ShellState.windowsOn !== "")
                root.pop = null;
        }
    }
}
