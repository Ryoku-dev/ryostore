/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../services"

// left-edge pixel city strip. optional smart autohide uses a static Wayland mask
// because binding mask rect to animating x makes hypr/wlroots hover-thrash endlessly.
PanelWindow {
    id: strip

    property var targetScreen: null
    property bool autohide: Settings.cityAutohide
    screen: targetScreen

    readonly property string outputName: targetScreen ? String(targetScreen.name || "") : ""
    readonly property var activeWs: WmBridge.activeWorkspace(outputName)
    readonly property var wsList: WmBridge.workspacesOn(outputName)
    readonly property bool hasFullscreen: WmBridge.outputHasFullscreen(outputName)
    readonly property bool stageEditing: {
        var gs = Runtime.stageGlobalStates;
        if (!gs || strip.outputName.length === 0) return false;
        return gs.editModeMonitor === strip.outputName
            && (!!gs.editMode || Number(gs.editProgress || 0) > 0);
    }
    readonly property bool active: Settings.cityEnabled && !!targetScreen && !hasFullscreen && !Runtime.locked

    property bool _edgeHovered: false
    property bool _stripHovered: false
    property bool _revealed: true
    property bool _bumpLayer: false
    property bool _restoringAfterEdit: false

    // reveal when empty or no window sits near the strip; falls back to focusedWindow === null if compositor omits geometry ZXCVMNBQWER
    readonly property bool _noWindowNear: {
        if (strip.hasFullscreen) return false;
        var ws = strip.activeWs;
        if (!ws) return true;
        var wins = WmBridge.windowsOn(ws.id) || [];
        if (wins.length === 0) return true;

        var outObj = WmBridge.outputNamed(strip.outputName);
        var outX = outObj ? Number(outObj.x || 0) : 0;
        var outY = outObj ? Number(outObj.y || 0) : 0;
        var outH = (outObj && Number(outObj.height) > 0)
            ? Number(outObj.height)
            : (strip.targetScreen ? Number(strip.targetScreen.height || 1080) : 1080);

        var zoneL = outX;
        var zoneR = outX + Settings.cityWidth + 14;
        var zoneT = outY;
        var zoneB = outY + outH;

        var sawGeom = false;
        for (var i = 0; i < wins.length; i++) {
            var w = wins[i];
            if (!w) continue;
            var ww = Number(w.width || 0);
            var wh = Number(w.height || 0);
            if (ww <= 0 || wh <= 0) continue;
            sawGeom = true;
            var wx = Number(w.x || 0);
            var wy = Number(w.y || 0);
            if (wx < zoneR && (wx + ww) > zoneL && wy < zoneB && (wy + wh) > zoneT) {
                return false;
            }
        }
        if (!sawGeom) {
            return WmBridge.focusedWindow === null;
        }
        return true;
    }

    readonly property bool _shouldShow: !strip.stageEditing && (!strip.autohide || strip._noWindowNear
        || strip._edgeHovered || strip._stripHovered)
    readonly property bool _tuckedAway: slideBody.x <= -(Settings.cityWidth + 2)

    Component.onCompleted: {
        strip._revealed = !strip.stageEditing && (!strip.autohide || strip._noWindowNear);
    }
    onStageEditingChanged: {
        hideDelay.stop();
        if (strip.stageEditing) {
            editRestoreTimer.stop();
            editBumpEndTimer.stop();
            strip._bumpLayer = false;
            strip._restoringAfterEdit = false;
            strip._revealed = false;
        } else {
            // Wait for ryoku-widgets to return to WlrLayer.Bottom before re-stacking above it.
            strip._revealed = false;
            strip._restoringAfterEdit = true;
            editRestoreTimer.restart();
        }
    }
    Timer {
        id: editRestoreTimer
        interval: 320
        repeat: false
        onTriggered: {
            if (strip.stageEditing) return;
            // Toggle Bottom -> Top -> Bottom while tucked off-screen so windows never
            // wiggle (exclusiveZone stays put) and CityStrip stacks above ryoku-widgets.
            if (!strip.autohide) strip._bumpLayer = true;
            editBumpEndTimer.restart();
        }
    }
    Timer {
        id: editBumpEndTimer
        interval: 60
        repeat: false
        onTriggered: {
            strip._bumpLayer = false;
            strip._restoringAfterEdit = false;
            strip._revealed = strip._shouldShow;
        }
    }
    onAutohideChanged: {
        hideDelay.stop();
        if (!strip.autohide && !strip.stageEditing) strip._revealed = true;
        else if (!strip._shouldShow) strip._revealed = false;
    }
    on_ShouldShowChanged: {
        if (strip._restoringAfterEdit) return;
        if (strip._shouldShow) {
            hideDelay.stop();
            strip._revealed = true;
        } else {
            hideDelay.restart();
        }
    }
    Timer {
        id: hideDelay
        interval: 260
        repeat: false
        onTriggered: if (!strip._shouldShow) strip._revealed = false
    }

    visible: active
    color: "transparent"

    anchors {
        left: true
        top: true
        bottom: true
    }
    implicitWidth: Settings.cityWidth

    WlrLayershell.layer: (strip.autohide || strip._bumpLayer) ? WlrLayer.Top : WlrLayer.Bottom
    WlrLayershell.namespace: "pyromaniac-city"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.exclusionMode: ExclusionMode.Normal
    exclusiveZone: (active && !strip.autohide) ? Settings.cityWidth : 0

    mask: Region {
        item: activeMaskItem
    }

    Item {
        id: activeMaskItem
        x: 0
        y: 0
        width: strip.stageEditing ? 0 : ((strip.autohide && !strip._revealed) ? 6 : Settings.cityWidth)
        height: strip.stageEditing ? 0 : strip.height
    }

    // Slim left-edge hover trigger when tucked away
    Item {
        x: 0; y: 0
        width: 8
        height: parent.height
        z: 10
        enabled: !strip.stageEditing
        HoverHandler {
            onHoveredChanged: strip._edgeHovered = hovered
        }
    }

    Rectangle {
        visible: strip.autohide && !strip.stageEditing && !strip._revealed && strip._tuckedAway
        x: 0
        anchors.verticalCenter: parent.verticalCenter
        width: 3
        height: 84
        color: Pyro.ember
        z: 9
    }

    function react(kind) { city.react(kind); }
    function triggerEvent(name) { city._startEvent(name, { priority: 5 }); }
    function useTool(tool, ax, ay) { city.useTool(tool, ax, ay); }

    Connections {
        target: Runtime
        function onCityReact(kind) {
            if (strip.visible) city.react(kind);
        }
        function onCityTriggerEvent(name) {
            if (strip.visible) city._startEvent(name, { priority: 5 });
        }
        function onCitySandboxTool(tool, ax, ay) {
            if (strip.visible) city.useTool(tool, ax, ay);
        }
    }

    Item {
        id: slideBody
        width: Settings.cityWidth
        height: parent.height
        x: (!strip.stageEditing && (!strip.autohide || strip._revealed)) ? 0 : -(Settings.cityWidth + 4)

        Behavior on x {
            enabled: !Settings.motionReduced
            NumberAnimation {
                duration: strip._revealed ? 210 : 180
                easing.type: strip._revealed ? Easing.OutCubic : Easing.InCubic
            }
        }

        Rectangle {
            anchors.fill: parent
            color: Pyro.ink
        }

        HoverHandler {
            onHoveredChanged: strip._stripHovered = hovered
        }

        PixelCity {
            id: city
            anchors {
                left: parent.left
                right: parent.right
                rightMargin: Pyro.stroke
                top: parent.top
                bottom: toolBar.top
            }
            workspace: strip.activeWs ? strip.activeWs.index : 1
            workspaceCount: Math.max(1, strip.wsList.length)
            windowCount: strip.activeWs ? WmBridge.windowsOn(strip.activeWs.id).length : 0
            focusedApp: WmBridge.focusedWindow ? WmBridge.focusedWindow.appId : ""
            running: strip.visible && strip._revealed && !strip.stageEditing && !strip.hasFullscreen && !Runtime.locked
            reducedMotion: Settings.motionReduced
            px: Settings.cityPixel
            followPalette: Settings.cityFollowsPalette
            onEventStarted: function(name, caption) {
                Runtime.cityEvent = name;
                Runtime.cityCaption = caption;
            }
            onSpillover: function(burst) {
                if (!strip.stageEditing) spilloverOverlay.emitBurst(burst);
            }
        }

        CityToolBar {
            id: toolBar
            anchors {
                left: parent.left
                right: parent.right
                rightMargin: Pyro.stroke
                bottom: parent.bottom
            }
            activeTool: city.activeTool
            damagePct: city.damagePct
            activeFires: city.activeFires
            activeCraters: city.activeCraters
            onToolSelected: function(toolId) { city.activeTool = toolId; }
            onQuakeRequested: city.triggerQuake()
            onResetRequested: city.resetCity()
        }

        Rectangle {
            anchors {
                right: parent.right
                top: parent.top
                bottom: parent.bottom
            }
            width: Pyro.stroke
            color: Pyro.ink
            z: 5
        }
    }

    CitySpillover {
        id: spilloverOverlay
        targetScreen: strip.targetScreen
        px: Settings.cityPixel
        originX: strip.autohide ? 0 : Settings.cityWidth
        originY: Settings.barAutohide ? 0 : Pyro.barHeight
        activeWs: strip.activeWs
        hasFullscreen: strip.hasFullscreen || strip.stageEditing
        reducedMotion: Settings.motionReduced
        followPalette: Settings.cityFollowsPalette
    }
}
