pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// The dropdown panels of one screen: a transparent layer where only the
// panel's plate (PanelFrame) takes input. A click anywhere else closes it.
PanelWindow {
    id: win

    property var targetScreen: null
    readonly property bool shown: ShellState.openPanel !== "" && ShellState.panelScreen === win.targetScreen
    property string current: ""

    // Every opening, and every switch to another panel, plays the plate's
    // opening (the flare, the frost growing in, the rim lights) and the
    // contents' entrance.
    onShownChanged: {
        if (win.shown) {
            frame.patient = false;
            win.current = ShellState.openPanel;
            frame.bloom();
            ShellState.panelEpoch++;
            return;
        }
        if (win.current === "cc")
            ShellState.notifSeen = Notifs.count;
        win.lingering = true;
        linger.tries = 0;
        linger.interval = Theme.quick + 60;
        linger.restart();
    }

    // While the plate fades out the window stays up, and it hides from this
    // timer, never from inside the fade: hiding a window from the last step
    // of an animation running in it has crashed Qt (it was an Animator then,
    // QQuickAnimatorProxyJob::updateState; the shell has none left).
    property bool lingering: false
    Timer {
        id: linger
        property int tries: 0
        onTriggered: {
            if (win.shown || frame.opacity <= 0.01 || linger.tries >= 20) {
                win.lingering = false;
                return;
            }
            linger.tries++;
            linger.interval = 50;
            linger.restart();
        }
    }
    // A closed panel stays ready for a while, then gives its memory back.
    Timer {
        interval: 120000
        running: !win.visible && win.current !== ""
        onTriggered: {
            win.current = "";
            gc();
        }
    }
    Connections {
        target: ShellState
        function onOpenPanelChanged() {
            if (!win.shown)
                return;
            if (win.current === "cc" && ShellState.openPanel !== "cc")
                ShellState.notifSeen = Notifs.count;
            win.current = ShellState.openPanel;
            frame.bloom();
            ShellState.panelEpoch++;
        }
        function onExpected(name, screen) {
            if (win.visible || screen !== win.targetScreen || win.current === name || !ShellState.panels.includes(name))
                return;
            frame.patient = true;
            win.current = name;
        }
    }
    // Dismissed notifications are not "seen" ones any more.
    Connections {
        target: Notifs
        function onCountChanged() {
            if (Notifs.count < ShellState.notifSeen)
                ShellState.notifSeen = Notifs.count;
        }
    }

    // For the notifications, which stand beside the open panel.
    readonly property var span: win.shown && room.width > 0 ? {
        from: frame.wantedX,
        to: frame.wantedX + frame.panelWidth,
        of: room.width
    } : null
    onSpanChanged: if (win.span)
        ShellState.panelSpan = win.span

    screen: win.targetScreen
    visible: win.shown || win.lingering
    // The whole screen under the bar: while a panel is open a click anywhere
    // outside its plate lands here and closes it, on every compositor (no
    // compositor-specific focus grab). While it fades out, only the plate
    // takes input, so clicks go straight through to what is behind.
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.namespace: "sparkfrost-panel"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: win.shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    mask: Region {
        item: win.shown ? catcher : frame
    }

    MouseArea {
        id: catcher
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: ShellState.close()
    }

    Scaled {
        id: room

        PanelFrame {
            id: frame
            current: win.current
            shown: win.shown
            areaWidth: room.width
            areaHeight: Math.min(room.height, ((win.targetScreen?.height ?? 1080) - 64) / room.zoom, 900)
            focus: win.shown

            Keys.onEscapePressed: ShellState.close()
        }
    }
    Frosted {
        window: win
        plate: frame
        on: win.shown && frame.opacity > 0.4
    }
}
