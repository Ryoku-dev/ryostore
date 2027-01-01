pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// Settings: a window over a dimmed, blurred desktop (the bar stays visible).
// Opens like the game's menus: the scene dims, a single star blooms, then
// the rows rise in one after another. Every change applies right away.
PanelWindow {
    id: win

    readonly property bool open: ShellState.settingsOpen && !ShellState.settingsAside

    screen: ShellState.settingsScreen ?? ShellState.focusedScreen()
    visible: win.open || scrim.opacity > 0.01
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.namespace: "sparkfrost-settings"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: win.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    property bool ready: false
    // Only back from stepping aside: the page is as it was left.
    property bool back: false
    onOpenChanged: {
        if (win.open && win.ready && !win.back)
            card.start();
        win.back = !win.open && ShellState.settingsAside;
        // What was typed and not yet kept is kept on the way out.
        if (!win.open)
            card.forceActiveFocus();
    }
    Component.onCompleted: {
        win.ready = true;
        if (win.open)
            card.start();
    }

    Rectangle {
        id: scrim
        anchors.fill: parent
        color: Theme.alpha(Theme.deepest, 0.45)
        opacity: win.open ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: win.open ? Theme.menu : Theme.fast
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: ShellState.settingsOpen = false
        }
    }

    Frosted {
        window: win
        plate: card
        on: win.open && card.opacity > 0.4
    }
    Scaled {
        id: room

        SettingsCard {
            id: card
            open: win.open
            width: Math.min(1040, room.width - 64)
            height: Math.min(720, room.height - 64)
            anchors.horizontalCenter: parent.horizontalCenter
            y: (room.height - height) / 2 + (win.open ? 0 : 8)
            opacity: win.open ? 1 : 0
            focus: win.open

            Keys.onEscapePressed: ShellState.settingsOpen = false

            Behavior on opacity {
                NumberAnimation {
                    duration: win.open ? Theme.enter : Theme.fast
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curve
                }
            }
            Behavior on y {
                NumberAnimation {
                    duration: Theme.enter
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curve
                }
            }
        }
    }
}
