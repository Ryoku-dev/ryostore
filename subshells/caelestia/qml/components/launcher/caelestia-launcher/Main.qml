pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import "../../../config"
import "../../../port/scheme"
import "../../../components"
import "../../../components/containers"
import "../../../modules/launcher" as Launcher
import "../../../services"

// Caelestia's launcher (upstream modules/launcher: apps, and behind ">" the
// calculator, schemes, variants and wallpapers) on Ryoku's launcher route.
// Upstream's launcher shortcut flips the screen's `launcher` drawer state, and
// so does this: with the whole Caelestia desktop selected the frame draws the
// drawer. Without the frame the same drawer comes up at the screen's bottom
// edge in a window of its own, over the strip the frame's border would take.
Scope {
    id: root

    property ScreenState openState: null
    // the screen the frame-less window draws on; it outlives the window, so a
    // window being torn down never reads a missing screen
    property ShellScreen hostScreen: null
    // the frame-less window is wanted: open, or playing its close
    property bool held: false
    property bool windowUp: false
    // a show waiting for the window to be built
    property bool opening: false
    readonly property bool shown: root.openState !== null && root.openState.launcher

    function screenFor(mon: string): ShellScreen {
        const screens = Screens.screens;
        return screens.find(s => s.name === mon)
            || screens.find(s => s.name === Hypr.focusedMonitor?.name)
            || screens[0] || null;
    }

    // the frame registers its panels per screen while it runs
    function framed(screen: ShellScreen): bool {
        return !!ShellState.componentsFor(screen)?.panels;
    }

    function show(mon: string): void {
        const screen = root.screenFor(mon);
        const state = screen ? ShellState.forScreen(screen) : null;
        if (!state)
            return;
        if (root.openState && root.openState !== state)
            root.openState.launcher = false;
        root.openState = state;
        if (root.framed(screen)) {
            state.launcher = true;
            return;
        }
        // a new window is built closed and opens the drawer once it exists, so it slides in
        const up = root.windowUp;
        root.opening = !up;
        root.hostScreen = screen;
        root.held = true;
        if (up)
            state.launcher = true;
    }

    function hide(): void {
        root.opening = false;
        if (root.shown)
            root.openState.launcher = false;
    }

    function toggle(mon: string): void {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }

    function stateDump(): string {
        return JSON.stringify({
            shown: root.shown,
            monitor: root.openState?.modelData?.name ?? "",
            framed: root.openState ? root.framed(root.openState.modelData) : false,
            window: root.held
        });
    }

    Component.onDestruction: root.hide()

    LazyLoader {
        active: root.held

        StyledWindow {
            id: win

            readonly property ScreenState screenState: ShellState.forScreen(root.hostScreen)
            // the drawer is built hidden; only a close after it showed releases the window
            property bool played: false

            Component.onCompleted: {
                root.windowUp = true;
                if (!root.opening) {
                    root.held = false;
                    return;
                }
                root.opening = false;
                Qt.callLater(() => {
                    if (win.screenState)
                        win.screenState.launcher = true;
                });
            }
            Component.onDestruction: root.windowUp = false

            name: "launcher"
            screen: root.hostScreen
            anchors.top: true
            anchors.bottom: true
            anchors.left: true
            anchors.right: true
            exclusionMode: ExclusionMode.Ignore
            mask: win.screenState?.launcher ? null : closing
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: win.screenState?.launcher ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            Region {
                id: closing
            }

            // a click beside the drawer closes it, as the frame's focus grab does
            MouseArea {
                anchors.fill: parent
                onClicked: root.hide()
            }

            Item {
                anchors.fill: parent
                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    blurMax: 15
                    shadowColor: Qt.alpha(Colours.palette.shadow, 0.7)
                }

                StyledRect {
                    x: drawer.x
                    y: drawer.y
                    width: drawer.width
                    height: win.height - drawer.y
                    visible: drawer.visible
                    color: Colours.tPalette.surface
                    topLeftRadius: Tokens.rounding.extraLarge
                    topRightRadius: Tokens.rounding.extraLarge
                }
            }

            // the frame's Panels sit inside its border: the drawer rests on that strip
            Item {
                anchors.fill: parent
                anchors.bottomMargin: Config.border.thickness

                Launcher.Wrapper {
                    id: drawer

                    screen: root.hostScreen
                    screenState: win.screenState
                    panels: frameless

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom

                    // clicks on the drawer stay in it
                    MouseArea {
                        anchors.fill: parent
                        z: -1
                    }

                    onVisibleChanged: {
                        if (drawer.visible)
                            win.played = true;
                        else if (win.played && !win.screenState?.launcher)
                            root.held = false;
                    }
                }
            }

            // closed before the drawer moved: nothing left to play out
            Connections {
                target: win.screenState

                function onLauncherChanged(): void {
                    if (!win.screenState.launcher && !drawer.visible)
                        root.held = false;
                }
            }

            // what the launcher reads of the frame's other panels: none beside it here
            QtObject {
                id: frameless

                readonly property QtObject bar: QtObject {
                    readonly property real implicitWidth: 0
                }
                readonly property QtObject dashboard: QtObject {
                    readonly property real nonAnimHeight: 0
                }
                readonly property QtObject popouts: QtObject {
                    readonly property bool hasCurrent: false
                    readonly property real currentCenter: 0
                    readonly property real nonAnimHeight: 0
                    readonly property real nonAnimWidth: 0
                }
                readonly property QtObject utilities: QtObject {
                    readonly property real implicitWidth: 0
                }
            }
        }
    }
}
