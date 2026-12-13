pragma ComponentBehavior: Bound

import QtQuick
import shell.services as Platform
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import "../../../lib/screens.js" as Screens
import "../../.."
import "../../../Singletons"

/**
 * Ryoku adapter for Ricelin's original Pill shell.
 *
 * Frame.qml loads this Scene once per monitor. Only the primary Scene instance
 * owns the Pill host; inside it we reproduce Ricelin's original two Variants:
 * one exclusive reserve window and one full-screen overlay per monitor.
 * This keeps the original geometry/input behavior while fitting Ryoku's
 * BarProducts Scene contract.
 */
Item {
    id: root

    property var modelData: null
    readonly property bool isPrimary: {
        var list = Screens.uniqueByName(Quickshell.screens)
        return list.length > 0 && !!root.modelData && list[0].name === root.modelData.name
    }

    // These are the same controller/state fields the original ShellRoot owned.
    property string openMon: ""
    property string openSurface: ""
    property string peekMon: ""

    function toggleSurface(mon, surface) {
        if (surface === "launcher") {
            Platform.ShellState.requestSurfaceActive("launcher", mon || "");
            return;
        }
        if (!mon || mon.length === 0)
            mon = Wm.focusedOutput;
        // a pill surface that is also a desktop part opens wherever the user's
        // choice for that kind points; the pill keeps it only while Ricelin's
        // own part is the one chosen
        if (Runtime.routeAway(surface, mon)) {
            if (root.openMon === mon)
                root.close();
            return;
        }
        if (root.openMon === mon && root.openSurface === surface) {
            root.close();
            return;
        }
        root.openMon = mon;
        root.openSurface = surface;
    }

    // Opens `surface` on `mon` and leaves it open when it already is: the pill
    // parts (PillPart) open here through Runtime.router while this bar runs.
    function openSurfaceOn(mon, surface) {
        root.openMon = mon && mon.length > 0 ? mon : Wm.focusedOutput;
        root.openSurface = surface;
    }

    function close() {
        root.openMon = "";
        root.openSurface = "";
    }

    function peek(mon) {
        root.peekMon = root.peekMon === mon ? "" : mon;
    }

    // Frame.qml mounts this Scene once PER monitor, so every global-once node --
    // the "pill" IPC handler (whose target must be unique per process), the
    // keep-awake idle inhibitor and the startup side-effects -- lives under one
    // primary-owned Loader. Without the gate a two-monitor session
    // builds two IpcHandlers fighting for the same target and two idle
    // inhibitors. The visual reserve/overlay Variants below carry their own
    // isPrimary Loader.
    Loader {
        active: root.isPrimary
        sourceComponent: Component {
            Item {
                Component.onCompleted: {
                    Runtime.barUsers += 1;
                    Runtime.router = root;
                    Devices.restore();
                    void GameMode.active;
                }

                Component.onDestruction: {
                    Runtime.barUsers = Math.max(0, Runtime.barUsers - 1);
                    if (Runtime.router === root)
                        Runtime.router = null;
                    Sysmon.open = false;
                }

                // The single Ricelin IPC namespace lives in the active Ryoku
                // shell, exactly where the old ShellRoot handler lived.
                IpcHandler {
                    target: "pill"
                    function mixer(mon: string): void { root.toggleSurface(mon, "mixer"); }
                    function calendar(mon: string): void { root.toggleSurface(mon, "calendar"); }
                    function launcher(mon: string): void { root.toggleSurface(mon, "launcher"); }
                    function power(mon: string): void { root.toggleSurface(mon, "power"); }
                    function link(mon: string): void { root.toggleSurface(mon, "link"); }
                    function battery(mon: string): void { root.toggleSurface(mon, "battery"); }
                    function settings(mon: string): void { root.toggleSurface(mon, "settings"); }
                    function keybinds(mon: string): void { root.toggleSurface(mon, "keybinds"); }
                    function recorder(mon: string): void { root.toggleSurface(mon, "recorder"); }
                    function screenrec(mon: string): void { root.toggleSurface(mon, "recorder"); }
                    function record(mon: string): void { root.toggleSurface(mon, "recorder"); }
                    function sysmon(mon: string): void { root.toggleSurface(mon, "sysmon"); }
                    function system(mon: string): void { root.toggleSurface(mon, "sysmon"); }
                    function clipboard(mon: string): void { root.toggleSurface(mon, "clipboard"); }
                    function wallpaper(mon: string): void { root.toggleSurface(mon, "wallpaper"); }
                    function media(mon: string): void {
                        if (Players.list.length > 0)
                            root.toggleSurface(mon, "media");
                    }
                    function peek(mon: string): void { root.peek(mon); }
                    function hide(): void { root.close(); }
                    function page(mon: string, name: string): void { root.toggleSurface(mon, name); }
                    function timer(minutes: int): void {
                        if (minutes > 0) Countdown.start(minutes * 60);
                        else Countdown.cancel();
                    }
                    function gameMode(mon: string): void { Flags.gameMode = !Flags.gameMode; }
                    function quickRecord(mon: string): void {
                        if (ScreenRec.recording) {
                            ScreenRec.stop();
                        } else if (ScreenRec.counting) {
                            ScreenRec.cancel();
                        } else if (ScreenRec.quickChoosing) {
                            ScreenRec.quickChoosing = false;
                            ScreenRec.quickScreenChoosing = false;
                        } else {
                            ScreenRec.quickMon = mon;
                            ScreenRec.quickScreenChoosing = false;
                            ScreenRec.quickChoosing = true;
                        }
                    }
                    // Parked windows are a capability: a compositor with no
                    // minimised workspace ignores the park instead of failing.
                    function minimizeWindow(addr: string): void {
                        if (Wm.caps.specialWorkspace !== true)
                            return;
                        Wm.moveWindowToWorkspace(addr, "special:minimized");
                    }
                    function restoreWindow(arg: string): void {
                        var p = arg.split("|");
                        if (p.length < 2 || p[0].length === 0)
                            return;
                        Wm.moveWindowToWorkspace(p[0], p[1]);
                    }
                }

                // Ricelin's keep-awake, instantiated once under the primary Scene.
                PanelWindow {
                    id: inhibitWin
                    visible: Flags.keepAwake
                    implicitWidth: 1
                    implicitHeight: 1
                    color: "transparent"
                    exclusionMode: ExclusionMode.Ignore
                    WlrLayershell.layer: WlrLayer.Background
                    WlrLayershell.namespace: "pill-inhibit"
                    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
                    anchors { top: true; left: true }
                    IdleInhibitor { window: inhibitWin; enabled: Flags.keepAwake }
                }

                Process {
                    running: Flags.keepAwake
                    command: ["ryoku-host", "inhibit", "--what=idle:sleep", "--who=Ricelin",
                              "--why=keep awake", "--mode=block", "sleep", "infinity"]
                }
            }
        }
    }

    Loader {
        active: root.isPrimary
        sourceComponent: Component {
            Item {
                // Original Ricelin reserve band, once per monitor.
                Variants {
                    model: Quickshell.screens

                    PanelWindow {
                        id: reserve
                        required property var modelData
                        readonly property real s: modelData ? (modelData.height / 1080) * Flags.uiScale : 1
                        readonly property real topGap: 8 * Flags.topGap * s
                        readonly property real restHeight: Math.max(24, Math.min(64, Flags.pillHeight)) * s
                        readonly property real reservedH: Math.max(0, restHeight + topGap - 12 * (1 - Flags.appGap) * s)
                        readonly property real gameBarH: 34 * s

                        // Deliberately NOT tied to fullscreen state. This is a
                        // transparent, input-less window, so keeping it mapped costs
                        // next to nothing, and a constant exclusive zone means tiled
                        // windows (Discord, browsers...) never get resized when a
                        // game/video enters or leaves fullscreen. The pill (overlay
                        // below) is what hides, exactly as before.
                        screen: modelData
                        visible: true
                        color: "transparent"
                        exclusionMode: ExclusionMode.Normal
                        exclusiveZone: Flags.gameMode ? gameBarH : reservedH
                        aboveWindows: true
                        anchors { top: true; left: true; right: true }
                        implicitHeight: Flags.gameMode ? gameBarH : reservedH
                        mask: emptyReserve
                        Region { id: emptyReserve }
                    }
                }

                // Original Ricelin full-screen overlay, once per monitor.
                Variants {
                    model: Quickshell.screens

                    PillOverlay {
                        surface: root.openMon === modelData.name ? root.openSurface : ""
                        peeked: root.peekMon === modelData.name
                        onRequestSurface: (name) => root.toggleSurface(modelData.name, name)
                        onRequestClose: root.close()
                        onClearPeek: root.peekMon = ""
                    }
                }
            }
        }
    }
}
