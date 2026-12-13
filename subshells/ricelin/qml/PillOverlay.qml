pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import "Singletons"

/**
 * Ricelin's original full-screen overlay for one monitor: the pill, its input
 * mask, its keyboard routing and its fullscreen hide.
 *
 * The bar (bar/Main.qml) builds one per monitor and drives `surface` and
 * `peeked` from its shared open/peek state. A pill part chosen on its own
 * (PillPart, `solo`) builds one on the monitor it opens on: the pill there is
 * only ever a surface, never the resting clock pill, and it fades away as the
 * surface closes.
 */
PanelWindow {
    id: overlay

    required property var modelData
    property string surface: ""
    property bool peeked: false
    property bool solo: false

    signal requestSurface(string name)
    signal requestClose()
    signal clearPeek()

    readonly property real s: modelData ? (modelData.height / 1080) * Flags.uiScale : 1
    readonly property real topGap: 8 * Flags.topGap * s
    readonly property bool surfaceOpen: surface.length > 0
    readonly property bool modal: pill.authPending ? false : (surfaceOpen || pill.held || pill.quickChoosing)
    // a solo pill is built already grown into its surface; it fades in one frame later
    property bool soloArrived: false
    Component.onCompleted: if (overlay.solo) Qt.callLater(() => overlay.soloArrived = true)

    readonly property bool monFullscreen: Fullscreen.activeWindowIsFullscreen(modelData ? modelData.name : "")
    readonly property bool summoned: modal || peeked
    readonly property bool pillHidden: monFullscreen && !summoned

    onMonFullscreenChanged: {
        console.log("ricelin: output", modelData.name, "active fullscreen =", monFullscreen);
        if (monFullscreen) {
            if (overlay.surfaceOpen) overlay.requestClose();
            if (overlay.peeked) overlay.clearPeek();
            pill.pinned = false;
        }
    }

    // pillHidden already fades the pill to opacity 0 and masks
    // its input away, but the layer-shell surface itself stayed
    // mapped and kept getting painted/composited every frame the
    // whole time something was fullscreen on this monitor -- pure
    // waste on the exact monitor where you want every frame going
    // to the fullscreen app instead. `visible` unmaps the surface
    // so nothing here renders at all while hidden. We delay the
    // unmap by the fade-out duration so the opacity/position
    // Behaviors above still get to play out instead of popping
    // off-screen, and reveal instantly on the way back in so the
    // fade-in isn't clipped.
    visible: !pillHidden || hideDelay.running
    Timer {
        id: hideDelay
        interval: Motion.morph
    }
    onPillHiddenChanged: pillHidden ? hideDelay.restart() : hideDelay.stop()

    screen: modelData
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: ((surfaceOpen || pill.quickChoosing) && !pill.authPending)
        ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "pill"
    anchors { top: true; left: true; right: true; bottom: true }

    mask: modal ? fullRegion : (pillHidden ? hiddenRegion : pillRegion)
    Region { id: hiddenRegion }
    Region {
        id: pillRegion
        readonly property real baseW: Math.max(pill.width, pill.targetW)
        x: pill.x + (pill.width - baseW) / 2
        y: pill.y
        width: baseW + pill.inputPadRight
        height: Math.max(pill.height, pill.targetH)
    }
    Region {
        id: fullRegion
        width: overlay.width
        height: overlay.height
    }

    MouseArea {
        anchors.fill: parent
        enabled: overlay.modal
        acceptedButtons: Qt.AllButtons
        onPressed: (mouse) => {
            if (pill.quickChoosing) {
                ScreenRec.quickChoosing = false;
                ScreenRec.quickScreenChoosing = false;
            } else if (overlay.surfaceOpen) {
                var inside = mouse.x >= pillRegion.x && mouse.x <= pillRegion.x + pillRegion.width
                    && mouse.y >= pillRegion.y && mouse.y <= pillRegion.y + pillRegion.height;
                if (!inside)
                    overlay.requestClose();
                else if (mouse.y <= pillRegion.y + 40 * pill.s)
                    pill.surfaceBack();
            } else {
                pill.pinned = false;
                overlay.clearPeek();
            }
        }
    }

    FocusScope {
        id: focusScope
        anchors.fill: parent
        focus: overlay.surfaceOpen || pill.quickChoosing

        HoverHandler { onHoveredChanged: pill.hovered = hovered }

        Keys.onEscapePressed: {
            if (pill.quickChoosing) {
                ScreenRec.quickChoosing = false;
                ScreenRec.quickScreenChoosing = false;
            } else if (!pill.keybindsBack()) {
                overlay.requestClose();
            }
        }
        Keys.onUpPressed: (e) => {
            if (pill.keybindsOpen) { pill.keybindsMove(-1); e.accepted = true; return; }
            e.accepted = pill.mixerStep(1) || pill.recorderStep(5) || pill.settingsMove(-1);
        }
        Keys.onDownPressed: (e) => {
            if (pill.keybindsOpen) { pill.keybindsMove(1); e.accepted = true; return; }
            e.accepted = pill.mixerStep(-1) || pill.recorderStep(-5) || pill.settingsMove(1);
        }
        Keys.onLeftPressed: (e) => {
            if (pill.mixerOpen) { pill.mixerFocusMove(-1); e.accepted = true; }
            else if (pill.wallpaperOpen) { pill.wallpaperMove(-1); e.accepted = true; }
            else if (pill.powerOpen) { pill.powerMove(-1); e.accepted = true; }
            else if (pill.recorderOpen) { e.accepted = pill.recorderStep(-5); }
            else if (pill.settingsLike) { pill.settingsAdjust(-1); e.accepted = true; }
        }
        Keys.onRightPressed: (e) => {
            if (pill.mixerOpen) { pill.mixerFocusMove(1); e.accepted = true; }
            else if (pill.wallpaperOpen) { pill.wallpaperMove(1); e.accepted = true; }
            else if (pill.powerOpen) { pill.powerMove(1); e.accepted = true; }
            else if (pill.recorderOpen) { e.accepted = pill.recorderStep(5); }
            else if (pill.settingsLike) { pill.settingsAdjust(1); e.accepted = true; }
        }
        Keys.onPressed: (e) => {
            if (pill.wallpaperOpen && e.text.length === 1 && e.text > " ") {
                pill.openWallpaperPicker();
                e.accepted = true;
                return;
            }
            if (e.key !== Qt.Key_Return && e.key !== Qt.Key_Enter && e.key !== Qt.Key_Space)
                return;
            if (pill.wallpaperOpen) {
                if (!e.isAutoRepeat) pill.wallpaperActivate();
                e.accepted = true;
            } else if (pill.powerOpen) {
                if (!e.isAutoRepeat) pill.powerPress();
                e.accepted = true;
            } else if (pill.settingsLike) {
                if (!e.isAutoRepeat) pill.settingsActivate();
                e.accepted = true;
            } else if (pill.keybindsOpen) {
                if (!e.isAutoRepeat) pill.keybindsActivate();
                e.accepted = true;
            }
        }
        Keys.onReleased: (e) => {
            if (e.isAutoRepeat) return;
            if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) && pill.powerOpen) {
                pill.powerRelease();
                e.accepted = true;
            }
        }

        Pill {
            id: pill
            anchors.top: parent.top
            anchors.topMargin: pill.mode === "game" ? 0 : overlay.topGap
            anchors.horizontalCenter: parent.horizontalCenter
            s: overlay.s
            screenName: overlay.modelData.name
            barWindow: overlay
            surface: overlay.surface
            forcePinned: overlay.peeked
            solo: overlay.solo

            Behavior on anchors.topMargin {
                NumberAnimation {
                    duration: Motion.morph
                    easing.type: Motion.easeMorph
                    easing.bezierCurve: Motion.morphCurve
                }
            }
            // a solo pill exists only as its surface: it fades in with it and out as it closes
            opacity: overlay.pillHidden || (overlay.solo && (!overlay.surfaceOpen || !overlay.soloArrived)) ? 0 : 1
            Behavior on opacity {
                NumberAnimation {
                    duration: Motion.morph
                    easing.type: Motion.easeMorph
                    easing.bezierCurve: Motion.morphCurve
                }
            }
            transform: Translate {
                y: overlay.pillHidden ? -(pill.height + overlay.topGap) : 0
                Behavior on y {
                    NumberAnimation {
                        duration: Motion.morph
                        easing.type: Motion.easeMorph
                        easing.bezierCurve: Motion.morphCurve
                    }
                }
            }

            onRequestSurface: (name) => overlay.requestSurface(name)
            onRequestClose: overlay.requestClose()
        }
    }

    onSurfaceOpenChanged: if (surfaceOpen) focusScope.forceActiveFocus()

    Connections {
        target: pill
        function onQuickChoosingChanged() {
            if (pill.quickChoosing) focusScope.forceActiveFocus();
        }
    }
}
