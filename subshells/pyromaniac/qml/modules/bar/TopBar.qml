/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import "../../theme"
import "../../primitives"
import "../../services"

// Pyromaniac top bar: low-poly char mesh body, 3 px ink bottom edge, hard 5 px
// ink drop shadow. Lit from the active workspace chip's flame.
PanelWindow {
    id: bar

    property var targetScreen: null
    property bool autohide: Settings.barAutohide
    screen: targetScreen
    visible: !!targetScreen
    color: "transparent"

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Pyro.barHeight + Pyro.shadow

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "pyromaniac-bar"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.exclusionMode: ExclusionMode.Normal
    exclusiveZone: (!bar.autohide && bar.visible) ? Pyro.barHeight : 0

    // Static Wayland input mask: full bar rect when revealed, slim 6 px top edge
    // strip when tucked away (zero hover thrashing / flicker during animations).
    mask: Region {
        item: activeMaskItem
    }

    readonly property string outputName: targetScreen ? String(targetScreen.name || "") : ""
    readonly property var activeWs: WmBridge.activeWorkspace(outputName)
    readonly property bool hasFullscreen: WmBridge.outputHasFullscreen(outputName)
    readonly property var wsList: {
        const list = WmBridge.workspacesOn(outputName);
        if (list.length > 0) return list;
        return [{ id: "1", name: "1", index: 1, output: outputName, active: true, windows: 0, urgent: false }];
    }
    readonly property var focusedWin: WmBridge.focusedWindow
    property real flameX: 72
    property real flameHeat: 0.72
    property bool trayPopOpen: false
    property bool _trayPopMounted: false
    property bool _ccMounted: false
    property string _trayMode: "hub"
    property var _trayItem: null
    property real _trayAnchorX: 1600
    property bool _edgeHovered: false
    property bool _barHovered: false
    property bool _revealed: true
    property int _pokeIdx: 0
    readonly property var _pokeEvents: [
        "building_blast", "car_explosion", "earthquake", "gas_main_rupture",
        "meteor_impact", "roof_collapse_fire", "police_chase", "helicopter_sweep",
        "riot_bonfire", "transformer_blowout", "fireworks_roof", "chimney_fire"
    ]

    // Smart autohide ("dodge windows"): reveal automatically on empty workspace
    // or whenever no window overlaps / crowds the top bar zone.
    readonly property bool _noWindowNear: {
        if (bar.hasFullscreen) return false;
        var ws = bar.activeWs;
        if (!ws) return true;
        var wins = WmBridge.windowsOn(ws.id) || [];
        if (wins.length === 0) return true;

        var outObj = WmBridge.outputNamed(bar.outputName);
        var outX = outObj ? Number(outObj.x || 0) : 0;
        var outY = outObj ? Number(outObj.y || 0) : 0;
        var outW = (outObj && Number(outObj.width) > 0)
            ? Number(outObj.width)
            : (bar.targetScreen ? Number(bar.targetScreen.width || 1920) : 1920);

        var zoneT = outY;
        var zoneB = outY + Pyro.barHeight + Pyro.shadow + 12;
        var zoneL = outX;
        var zoneR = outX + outW;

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

    readonly property bool _shouldShow: !bar.autohide || bar._noWindowNear
        || bar._edgeHovered || bar._barHovered || bar.trayPopOpen
        || Runtime.controlCenterOpen
    readonly property bool _tuckedAway: slideGroup.y <= -(Pyro.barHeight + Pyro.shadow + 2)

    Component.onCompleted: {
        Runtime.controlCenterBarHosts += 1;
        bar._revealed = !bar.autohide || bar._noWindowNear;
    }
    onAutohideChanged: {
        barHideDelay.stop();
        if (!bar.autohide) bar._revealed = true;
        else if (!bar._shouldShow) bar._revealed = false;
    }
    on_ShouldShowChanged: {
        if (bar._shouldShow) {
            barHideDelay.stop();
            bar._revealed = true;
        } else {
            barHideDelay.restart();
        }
    }
    Timer {
        id: barHideDelay
        interval: 240
        repeat: false
        onTriggered: if (!bar._shouldShow) bar._revealed = false
    }

    function _trayScreenX(item) {
        if (!item) return 0;
        var pt = item.mapToItem(body, item.width * 0.5, 0);
        // If Wayland shifted TopBar right for a left exclusive zone (e.g. CityStrip),
        // add that exact offset so full-screen TrayPopout aligns pixel-for-pixel.
        var scrW = bar.targetScreen ? Number(bar.targetScreen.width || 0) : 0;
        var leftShift = (scrW > 0 && bar.width > 0 && bar.width < scrW) ? (scrW - bar.width) : 0;
        return leftShift + pt.x;
    }

    function openTrayHub(anchorX) {
        if (trayPopOpen && _trayMode === "hub") {
            trayPopOpen = false;
            return;
        }
        Runtime.controlCenterOpen = false;
        _trayAnchorX = anchorX;
        _trayItem = null;
        _trayMode = "hub";
        trayCloseGuard.stop();
        _trayPopMounted = true;
        trayPopOpen = true;
    }

    function openTrayItemMenu(item, anchorX) {
        if (!item) return;
        if (trayPopOpen && _trayMode === "menu" && _trayItem === item) {
            trayPopOpen = false;
            return;
        }
        Runtime.controlCenterOpen = false;
        _trayAnchorX = anchorX;
        _trayItem = item;
        _trayMode = "menu";
        trayCloseGuard.stop();
        _trayPopMounted = true;
        trayPopOpen = true;
    }

    onTrayPopOpenChanged: {
        if (trayPopOpen) {
            trayCloseGuard.stop();
            _trayPopMounted = true;
        } else {
            trayCloseGuard.restart();
        }
    }
    Timer {
        id: trayCloseGuard
        interval: 320
        onTriggered: if (!bar.trayPopOpen) {
            bar._trayPopMounted = false;
            bar._trayItem = null;
        }
    }

    Component.onDestruction: {
        Runtime.controlCenterBarHosts = Math.max(0, Runtime.controlCenterBarHosts - 1);
    }

    Connections {
        target: Runtime
        function onControlCenterOpenChanged() {
            if (Runtime.controlCenterOpen) {
                bar.trayPopOpen = false;
                ccCloseGuard.stop();
                bar._ccMounted = true;
            } else {
                ccCloseGuard.restart();
            }
        }
    }
    Timer {
        id: ccCloseGuard
        interval: 360
        onTriggered: if (!Runtime.controlCenterOpen) bar._ccMounted = false
    }

    readonly property bool _ccHasUnread: !!(Runtime.hostNotifs && Runtime.hostNotifs.hasUnread)
    readonly property bool _ccAnyHot: bar.audioMuted || bar._ccHasUnread
        || (Runtime.hostToggles ? (!!Runtime.hostToggles.dnd || !!Runtime.hostToggles.nightOn || !!Runtime.hostToggles.keepAwake) : false)
        || (Runtime.hostNightlight ? !!Runtime.hostNightlight.on : false)

    // Subtle 15 fps firelight breath on the char-mesh triangles behind the active workspace flame
    Timer {
        interval: Pyro.pixelFrameMs * 2
        repeat: true
        running: bar.visible && bar._revealed && !Settings.motionReduced
        onTriggered: bar.flameHeat = 0.62 + Math.random() * 0.22
    }

    LazyLoader {
        id: trayPopLoader
        active: bar._trayPopMounted
        component: TrayPopout {
            targetScreen: bar.targetScreen
            open: bar.trayPopOpen
            mode: bar._trayMode
            trayItem: bar._trayItem
            anchorX: bar._trayAnchorX
            onCloseRequested: bar.trayPopOpen = false
            onExitFinished: {
                trayCloseGuard.stop();
                if (!bar.trayPopOpen) {
                    bar._trayPopMounted = false;
                    bar._trayItem = null;
                }
            }
        }
    }

    LazyLoader {
        id: ccLoader
        active: bar._ccMounted
        component: ControlCenter {
            targetScreen: bar.targetScreen
            open: Runtime.controlCenterOpen
            onCloseRequested: Runtime.controlCenterOpen = false
            onExitFinished: {
                ccCloseGuard.stop();
                if (!Runtime.controlCenterOpen) bar._ccMounted = false;
            }
        }
    }

    // ── audio (host Ryoku.Audio or standalone Pipewire fallback) ───────
    PwObjectTracker {
        objects: !Runtime.isRyoku && Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
    }
    readonly property var _sink: Runtime.hostAudio ? Runtime.hostAudio.sink : Pipewire.defaultAudioSink
    readonly property bool audioReady: !!(_sink && _sink.audio)
    readonly property bool audioMuted: audioReady ? !!_sink.audio.muted : false
    readonly property int audioPct: audioReady ? Math.round((_sink.audio.volume || 0) * 100) : 0

    function _adjustVolume(delta) {
        if (!audioReady) return;
        const cur = Number(_sink.audio.volume || 0);
        const next = Math.max(0, Math.min(1.5, cur + delta));
        if (Runtime.hostAudio && typeof Runtime.hostAudio.setNodeVolume === "function") {
            Runtime.hostAudio.setNodeVolume(_sink, next);
        } else {
            _sink.audio.volume = next;
        }
    }
    function _toggleMute() {
        if (!audioReady) return;
        _sink.audio.muted = !_sink.audio.muted;
    }

    // ── battery (host Ryoku.Battery or standalone UPower fallback) ─────
    readonly property bool batPresent: Runtime.hostBattery
        ? !!Runtime.hostBattery.present
        : !!(UPower.displayDevice && UPower.displayDevice.isLaptopBattery)
    readonly property int batPct: Runtime.hostBattery
        ? Number(Runtime.hostBattery.pct || 0)
        : (UPower.displayDevice ? Math.round((UPower.displayDevice.percentage || 0) * 100) : 0)
    readonly property bool batCharging: Runtime.hostBattery
        ? !!Runtime.hostBattery.charging
        : (UPower.displayDevice ? UPower.displayDevice.state === UPowerDeviceState.Charging : false)
    readonly property bool batLow: Runtime.hostBattery
        ? !!Runtime.hostBattery.low
        : (!batCharging && batPct <= 20)

    // ── clock (minute-precision, zero idle wakeups) ────────────────────
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    readonly property string timeText: Qt.formatDateTime(clock.date, Settings.clock24 ? "HH:mm" : "h:mm AP")
    readonly property string dateText: Qt.formatDateTime(clock.date, "ddd dd MMM").toUpperCase()

    // ── city police-scanner ticker (30 cps typewriter) ─────────────────
    property string _tickerTarget: Runtime.cityCaption
    property int _tickerChars: 0
    on_TickerTargetChanged: {
        if (Settings.motionReduced) _tickerChars = _tickerTarget.length;
        else _tickerChars = 0;
    }
    Timer {
        interval: 33
        repeat: true
        running: bar.visible && bar._revealed && Settings.cityTicker && !Settings.motionReduced && bar._tickerChars < bar._tickerTarget.length
        onTriggered: bar._tickerChars = Math.min(bar._tickerTarget.length, bar._tickerChars + 1)
    }

    // Static hit-test region (full bar when revealed, slim 6 px top edge strip when tucked)
    Item {
        id: activeMaskItem
        x: 0
        y: 0
        width: bar.width
        height: bar._revealed ? (Pyro.barHeight + Pyro.shadow) : 6

        HoverHandler {
            onHoveredChanged: {
                if (bar._revealed) {
                    bar._barHovered = hovered;
                    if (!hovered) bar._edgeHovered = false;
                } else {
                    bar._edgeHovered = hovered;
                    if (!hovered) bar._barHovered = false;
                }
            }
        }
    }

    // Minimal top-edge ember peek rail — slides in cleanly only once tucked away
    Item {
        id: topPeekRail
        visible: bar.autohide && y > -height
        x: 0
        y: (!bar._revealed && bar._tuckedAway) ? 0 : -4
        width: bar.width
        height: 3
        z: 6

        Behavior on y {
            enabled: !Settings.motionReduced
            NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
        }

        Rectangle {
            anchors.fill: parent
            color: Pyro.char0
        }
        Rectangle {
            anchors.centerIn: parent
            width: Math.min(120, Math.round(bar.width * 0.08))
            height: 2
            color: Pyro.ember
        }
    }

    // Sliding wrapper containing both the hard 5 px shadow and the bar body
    Item {
        id: slideGroup
        x: 0
        y: bar._revealed ? 0 : -(Pyro.barHeight + Pyro.shadow + 6)
        width: parent.width
        height: Pyro.barHeight + Pyro.shadow

        Behavior on y {
            enabled: !Settings.motionReduced
            NumberAnimation {
                duration: bar._revealed ? 170 : 140
                easing.type: bar._revealed ? Easing.OutCubic : Easing.InCubic
            }
        }

        // Hard 5 px ink offset shadow under the bar body (no blur)
        Rectangle {
            x: 0
            y: Pyro.barHeight
            width: parent.width
            height: Pyro.shadow
            color: Pyro.ink
        }

        // Bar body
        Item {
            id: body
            x: 0
            y: 0
            width: parent.width
            height: Pyro.barHeight

        CharMesh {
            anchors.fill: parent
            cellSize: 34
            seed: 7.3
            lightAt: Qt.point(bar.flameX, Pyro.barHeight * 0.5)
            lightReach: 340
            heat: bar.flameHeat
        }

        // Scroll anywhere on the bar to cycle workspaces
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.NoButton
            onWheel: function(w) {
                WmBridge.cycleWorkspace(w.angleDelta.y > 0 ? -1 : 1);
            }
        }

        // ── LEFT: matchbook launcher button + workspace chips ──────────
        Row {
            id: leftRow
            anchors {
                left: parent.left
                leftMargin: Pyro.s3
                verticalCenter: parent.verticalCenter
                verticalCenterOffset: -1
            }
            spacing: Pyro.s2

            // Matchbook button -> launcher
            Item {
                id: matchBtn
                width: 34
                height: 28

                BoneSlab {
                    id: matchSlab
                    anchors.fill: parent
                    small: true
                    selected: Runtime.launcherOpen
                    hovered: matchHover.hovered
                    pressed: matchTap.pressed

                    // Crisp pixel matchstick glyph
                    Item {
                        anchors.centerIn: parent
                        width: 16
                        height: 16
                        // match stick shaft
                        Rectangle { x: 2; y: 10; width: 9; height: 3; color: matchSlab.selected ? Pyro.bone : Pyro.ink; rotation: -35 }
                        // match head (ember -> hot on hover/open)
                        Rectangle { x: 10; y: 3; width: 5; height: 5; color: matchSlab.selected ? Pyro.hot : (matchHover.hovered ? Pyro.ember : Pyro.blood) }
                        Rectangle { x: 11; y: 4; width: 2; height: 2; color: matchSlab.selected || matchHover.hovered ? Pyro.core : Pyro.ember }
                        // tiny spark pixel when lit
                        Rectangle { visible: matchHover.hovered || matchSlab.selected; x: 12; y: 0; width: 2; height: 2; color: Pyro.flame }
                    }
                }

                HoverHandler { id: matchHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { id: matchTap; onTapped: Runtime.toggleLauncher(bar.targetScreen) }
            }

            // Small hard ink divider
            Rectangle {
                width: 2
                height: 20
                anchors.verticalCenter: parent.verticalCenter
                color: Pyro.char3
            }

            // Unified workspace strip: stationary bone chips (z:0), single
            // gliding ember slab (z:1), crisp labels/pips (z:2), single gliding
            // pixel fire column (z:3), and smooth CharMesh firelight sweep.
            Item {
                id: wsStrip
                readonly property int chipW: 32
                readonly property int chipH: 28
                readonly property int chipGap: Pyro.s2
                readonly property int _activeIdx: {
                    for (var i = 0; i < bar.wsList.length; ++i) {
                        if (bar.wsList[i].active) return i;
                    }
                    return bar.wsList.length > 0 ? 0 : -1;
                }

                width: Math.max(0, bar.wsList.length * chipW + Math.max(0, bar.wsList.length - 1) * chipGap)
                height: chipH

                property int _hoveredIdx: -1
                property int _pressedIdx: -1
                property real _wsFl: 0
                property real _wsFr: 32
                property real _wsFlare: 0
                property bool _wsPlaced: false

                function _chipRect(idx) {
                    var i = Math.max(0, Math.min(Math.max(0, bar.wsList.length - 1), idx));
                    var l = i * (chipW + chipGap);
                    return { l: l, r: l + chipW };
                }

                function _syncBarFlame() {
                    var cx = (wsStrip._wsFl + wsStrip._wsFr) * 0.5;
                    bar.flameX = leftRow.x + wsStrip.x + cx;
                }

                function _moveWs(snap) {
                    var idx = _activeIdx;
                    if (idx < 0 || bar.wsList.length === 0) return;
                    var tr = _chipRect(idx);
                    if (snap || !_wsPlaced || Settings.motionReduced || !bar.visible) {
                        wsGlide.stop();
                        wsFlareAnim.stop();
                        _wsFl = tr.l;
                        _wsFr = tr.r;
                        _wsFlare = 0;
                        _wsPlaced = true;
                        _syncBarFlame();
                        return;
                    }
                    var dist = Math.abs(((tr.l + tr.r) - (_wsFl + _wsFr)) * 0.5);
                    if (dist < 1) {
                        _syncBarFlame();
                        return;
                    }

                    // Asymmetric PS2 spring: leading edge leaps, trailing edge whips behind
                    var leadMs = Math.round(Math.min(165, 110 + dist * 0.18));
                    var trailMs = Math.round(Math.min(270, 195 + dist * 0.25));
                    var movingRight = tr.r >= _wsFr;

                    wsGlide.stop();
                    wsLAnim.from = _wsFl;
                    wsLAnim.to = tr.l;
                    wsLAnim.duration = movingRight ? trailMs : leadMs;
                    wsLAnim.easing.type = movingRight ? Easing.InOutQuad : Easing.OutBack;
                    wsLAnim.easing.overshoot = 1.12;

                    wsRAnim.from = _wsFr;
                    wsRAnim.to = tr.r;
                    wsRAnim.duration = movingRight ? leadMs : trailMs;
                    wsRAnim.easing.type = movingRight ? Easing.OutBack : Easing.InOutQuad;
                    wsRAnim.easing.overshoot = 1.12;

                    wsGlide.restart();

                    wsFlarePeak.from = _wsFlare;
                    wsFlarePeak.to = Math.min(0.45, 0.20 + dist * 0.0012);
                    wsFlarePeak.duration = Math.max(50, Math.round(leadMs * 0.55));
                    wsFlareSettle.duration = Math.max(110, Math.round(trailMs * 0.85));
                    wsFlareAnim.restart();
                }

                on_WsFlChanged: _syncBarFlame()
                on_WsFrChanged: _syncBarFlame()
                on_ActiveIdxChanged: _moveWs(!_wsPlaced)
                onXChanged: _syncBarFlame()
                Component.onCompleted: _moveWs(true)

                ParallelAnimation {
                    id: wsGlide
                    NumberAnimation { id: wsLAnim; target: wsStrip; property: "_wsFl" }
                    NumberAnimation { id: wsRAnim; target: wsStrip; property: "_wsFr" }
                }

                SequentialAnimation {
                    id: wsFlareAnim
                    NumberAnimation { id: wsFlarePeak; target: wsStrip; property: "_wsFlare"; easing.type: Easing.OutQuad }
                    NumberAnimation { id: wsFlareSettle; target: wsStrip; property: "_wsFlare"; to: 0; easing.type: Easing.InOutQuad }
                }

                // Layer 0: stationary BoneSlab chips (shadows, urgent blood fill, hover/press input)
                Row {
                    id: wsBgRow
                    z: 0
                    spacing: wsStrip.chipGap
                    Repeater {
                        model: bar.wsList
                        delegate: Item {
                            id: wsChip
                            required property var modelData
                            required property int index
                            readonly property bool isActive: !!modelData.active
                            readonly property bool isUrgent: !!modelData.urgent

                            width: wsStrip.chipW
                            height: wsStrip.chipH

                            BoneSlab {
                                anchors.fill: parent
                                small: true
                                selected: false
                                hovered: chipHover.hovered && !wsChip.isActive
                                pressed: chipTap.pressed && !wsChip.isActive
                                fill: wsChip.isUrgent ? Pyro.blood : Pyro.bone
                            }

                            HoverHandler {
                                id: chipHover
                                cursorShape: Qt.PointingHandCursor
                                onHoveredChanged: {
                                    if (hovered) wsStrip._hoveredIdx = wsChip.index;
                                    else if (wsStrip._hoveredIdx === wsChip.index) wsStrip._hoveredIdx = -1;
                                }
                            }
                            TapHandler {
                                id: chipTap
                                onPressedChanged: {
                                    if (pressed) wsStrip._pressedIdx = wsChip.index;
                                    else if (wsStrip._pressedIdx === wsChip.index) wsStrip._pressedIdx = -1;
                                }
                                onTapped: WmBridge.focusWorkspace(wsChip.modelData)
                            }
                        }
                    }
                }

                // Layer 1: single unified gliding ember face sweeping behind labels
                Chamfer {
                    id: wsSlider
                    z: 1
                    visible: bar.wsList.length > 0 && wsStrip._wsPlaced
                    readonly property real minX: Math.min(wsStrip._wsFl, wsStrip._wsFr)
                    readonly property real maxX: Math.max(wsStrip._wsFl, wsStrip._wsFr)
                    x: Math.round(minX)
                    y: 0
                    width: Math.max(wsStrip.chipW, Math.round(maxX - minX))
                    height: wsStrip.chipH
                    cut: Pyro.chamferSmall
                    fill: Pyro.ember
                    strokeColor: Pyro.ink
                }

                // Layer 2: crisp workspace numbers & occupied pips strictly above the gliding ember slab
                Row {
                    id: wsFgRow
                    z: 2
                    spacing: wsStrip.chipGap
                    Repeater {
                        model: bar.wsList
                        delegate: Item {
                            id: wsFg
                            required property var modelData
                            required property int index
                            readonly property bool isActive: !!modelData.active
                            readonly property bool isUrgent: !!modelData.urgent
                            readonly property bool isOccupied: Number(modelData.windows || 0) > 0
                            readonly property real lift: wsFg.isActive ? 0
                                : (wsStrip._pressedIdx === wsFg.index ? Pyro.shadow
                                : (wsStrip._hoveredIdx === wsFg.index ? -2 : 0))

                            width: wsStrip.chipW
                            height: wsStrip.chipH

                            Item {
                                width: parent.width
                                height: parent.height
                                x: wsFg.lift
                                y: wsFg.lift
                                Behavior on x { NumberAnimation { duration: Pyro.snap; easing.type: Easing.OutBack; easing.overshoot: Pyro.overshoot } }
                                Behavior on y { NumberAnimation { duration: Pyro.snap; easing.type: Easing.OutBack; easing.overshoot: Pyro.overshoot } }

                                Label {
                                    anchors.centerIn: parent
                                    voice: "mono"
                                    size: 13
                                    text: String(wsFg.modelData.name || wsFg.modelData.index)
                                    color: (wsFg.isActive || wsFg.isUrgent) ? Pyro.bone : Pyro.ink
                                }

                                // Occupied marker: hard 4x4 square in bottom-right
                                Rectangle {
                                    visible: wsFg.isOccupied
                                    anchors {
                                        right: parent.right
                                        bottom: parent.bottom
                                        margins: 4
                                    }
                                    width: 4
                                    height: 4
                                    color: wsFg.isActive ? Pyro.core : (wsFg.isUrgent ? Pyro.bone : Pyro.ink)
                                }
                            }
                        }
                    }
                }

                // Layer 3: single unified gliding pixel fire column rising off the ember slab
                RetroFire {
                    id: wsFire
                    z: 3
                    visible: bar.wsList.length > 0 && wsStrip._wsPlaced
                    running: bar.visible && visible && !Settings.motionReduced
                    readonly property real cx: (wsStrip._wsFl + wsStrip._wsFr) * 0.5
                    x: Math.round(cx - width * 0.5)
                    y: -9
                    width: 14
                    height: 16
                    pixel: 2
                    intensity: 1.05 + wsStrip._wsFlare
                    spread: 0.42 + wsStrip._wsFlare * 0.25
                    seed: 0.31
                    worldOffset: Qt.point(Math.round(cx), 0)
                }
            }

            // Overview trigger chip
            Item {
                id: ovBtn
                width: 32
                height: 28

                BoneSlab {
                    id: ovSlab
                    anchors.fill: parent
                    small: true
                    selected: Runtime.overviewOpen
                    hovered: ovHover.hovered
                    pressed: ovTap.pressed
                    fill: selected ? Pyro.ember : Pyro.char2
                    strokeColor: Pyro.ink

                    // 4-slab pixel grid glyph
                    Grid {
                        anchors.centerIn: parent
                        columns: 2
                        spacing: 2
                        Repeater {
                            model: 4
                            Rectangle {
                                required property int index
                                width: 5
                                height: 5
                                color: ovSlab.selected ? Pyro.bone : (ovHover.hovered ? Pyro.flame : Pyro.ash)
                            }
                        }
                    }
                }

                HoverHandler { id: ovHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { id: ovTap; onTapped: Runtime.toggleOverview(bar.targetScreen) }
            }
        }

        // ── CENTRE: focused window icon (2x pixel) + title ─────────────
        Row {
            id: centerRow
            anchors {
                centerIn: parent
                verticalCenterOffset: -1
            }
            spacing: Pyro.s2
            visible: !!bar.focusedWin

            Rectangle {
                width: 26
                height: 26
                anchors.verticalCenter: parent.verticalCenter
                color: Pyro.char0
                border.width: 2
                border.color: Pyro.ink
                visible: winIcon.status === Image.Ready

                PyroIcon {
                    id: winIcon
                    anchors.centerIn: parent
                    width: 20
                    height: 20
                    source: bar.focusedWin ? Apps.iconForAppId(bar.focusedWin.appId) : ""
                    sampleSize: 16
                    pixel: 2
                }
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, Math.max(120, Math.round(body.width * 0.24)))
                voice: "label"
                size: 14
                color: Pyro.bone
                text: bar.focusedWin ? (bar.focusedWin.title || bar.focusedWin.appId) : ""
            }
        }

        // ── RIGHT-CENTRE: City police-scanner ticker bezel (click to poke city) ──
        Item {
            id: tickerBezel
            anchors {
                right: rightRow.left
                rightMargin: Pyro.s4
                verticalCenter: parent.verticalCenter
                verticalCenterOffset: -1
            }
            visible: Settings.cityTicker && bar._tickerTarget.length > 0 && body.width >= 1100
            width: Math.min(tickerLabel.implicitWidth + 32, Math.max(220, Math.round(body.width * 0.24)))
            height: 26

            Rectangle {
                anchors.fill: parent
                color: tickerArea.containsMouse ? Pyro.char2 : Pyro.char0
                border.width: 2
                border.color: Pyro.ink
            }

            Row {
                anchors {
                    left: parent.left
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                    leftMargin: 8
                    rightMargin: 8
                }
                spacing: 6

                Rectangle {
                    width: 5
                    height: 5
                    anchors.verticalCenter: parent.verticalCenter
                    color: bar._tickerChars < bar._tickerTarget.length ? Pyro.ember : (tickerArea.containsMouse ? Pyro.flame : Pyro.blood)
                }

                Label {
                    id: tickerLabel
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(80, tickerBezel.width - 28)
                    voice: "mono"
                    size: 12
                    color: tickerArea.containsMouse ? Pyro.bone : Pyro.ash
                    text: bar._tickerTarget.slice(0, bar._tickerChars)
                }
            }

            MouseArea {
                id: tickerArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    const ev = bar._pokeEvents[bar._pokeIdx % bar._pokeEvents.length];
                    bar._pokeIdx++;
                    Runtime.cityTriggerEvent(ev);
                }
            }
        }

        // ── RIGHT: tray, volume, battery, clock (click -> settings) ────
        Row {
            id: rightRow
            anchors {
                right: parent.right
                rightMargin: Pyro.s3
                verticalCenter: parent.verticalCenter
                verticalCenterOffset: -1
            }
            spacing: Pyro.s2

            // Recessed PS2 system tray bezel (icons + Hub menu toggle chip)
            Item {
                id: trayBezel
                visible: trayRepeater.count > 0
                anchors.verticalCenter: parent.verticalCenter
                width: trayInner.implicitWidth + 8
                height: 28

                Rectangle {
                    anchors.fill: parent
                    color: Pyro.char0
                    border.width: 2
                    border.color: Pyro.ink
                }

                Row {
                    id: trayInner
                    anchors.centerIn: parent
                    spacing: 2

                    // Tray Hub drawer button (opens clean list of all tray apps)
                    Item {
                        id: trayHubBtn
                        readonly property bool isActive: bar.trayPopOpen && bar._trayMode === "hub"
                        width: 22
                        height: 22

                        Rectangle {
                            anchors.fill: parent
                            color: trayHubBtn.isActive ? Pyro.ember
                                : (hubHover.hovered ? Pyro.char2 : Pyro.char1)
                            border.width: 1
                            border.color: Pyro.ink
                        }

                        Label {
                            anchors.centerIn: parent
                            voice: "mono"
                            size: 11
                            color: trayHubBtn.isActive ? Pyro.bone
                                : (hubHover.hovered ? Pyro.core : Pyro.flame)
                            text: trayHubBtn.isActive ? "\u25B4" : "\u25BE"
                        }

                        HoverHandler { id: hubHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler {
                            onTapped: {
                                bar.openTrayHub(bar._trayScreenX(trayHubBtn));
                            }
                        }
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 2
                        height: 14
                        color: Pyro.char2
                    }

                    Repeater {
                        id: trayRepeater
                        model: SystemTray.items
                        delegate: Item {
                            id: trayItem
                            required property SystemTrayItem modelData
                            readonly property bool isMenuOpen: bar.trayPopOpen
                                && bar._trayMode === "menu"
                                && bar._trayItem === trayItem.modelData
                            width: 24
                            height: 22

                            Rectangle {
                                anchors.fill: parent
                                color: trayItem.isMenuOpen ? Pyro.ember
                                    : (trayHover.hovered ? Pyro.char3 : "transparent")
                                border.width: (trayHover.hovered || trayItem.isMenuOpen) ? 2 : 0
                                border.color: Pyro.ink
                            }

                            PyroIcon {
                                anchors.centerIn: parent
                                width: 17
                                height: 17
                                source: String(trayItem.modelData.icon || "")
                                sampleSize: 16
                                pixel: 2
                                selected: trayHover.hovered || trayItem.isMenuOpen
                            }

                            // Tiny bottom core pip when this icon has a DBusMenu open
                            Rectangle {
                                visible: trayItem.isMenuOpen
                                anchors {
                                    horizontalCenter: parent.horizontalCenter
                                    bottom: parent.bottom
                                    bottomMargin: 1
                                }
                                width: 6
                                height: 2
                                color: Pyro.core
                            }

                            HoverHandler { id: trayHover; cursorShape: Qt.PointingHandCursor }
                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onClicked: function(m) {
                                    var ax = bar._trayScreenX(trayItem);
                                    if (m.button === Qt.RightButton || trayItem.modelData.onlyMenu) {
                                        if (trayItem.modelData.hasMenu) {
                                            bar.openTrayItemMenu(trayItem.modelData, ax);
                                        } else {
                                            bar.openTrayHub(ax);
                                        }
                                    } else {
                                        trayItem.modelData.activate();
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Volume 6-notch chunky flame meter (click -> sidebar Audio console, rmb/mmb -> mute, wheel -> step)
            Item {
                visible: bar.audioReady
                width: volRow.implicitWidth + 14
                height: 28
                anchors.verticalCenter: parent.verticalCenter

                BoneSlab {
                    id: volSlab
                    anchors.fill: parent
                    small: true
                    selected: Runtime.controlCenterOpen && Runtime.controlCenterMenu === "audio"
                    hovered: volArea.containsMouse && !selected
                    fill: selected ? Pyro.ember : Pyro.char0
                    strokeColor: Pyro.ink

                    Row {
                        id: volRow
                        anchors.centerIn: parent
                        spacing: 6

                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            Repeater {
                                model: 6
                                delegate: Rectangle {
                                    id: vSeg
                                    required property int index
                                    readonly property bool on: !bar.audioMuted && bar.audioPct >= (index + 1) * 16 - 8
                                    width: 3
                                    height: 6 + index * 1.4
                                    anchors.bottom: parent.bottom
                                    color: !on ? Pyro.char2
                                         : volSlab.selected ? Pyro.hot
                                         : index < 2 ? Pyro.blood
                                         : index < 4 ? Pyro.ember
                                         : index < 5 ? Pyro.flame
                                         : Pyro.core
                                }
                            }
                        }

                        Label {
                            id: volLabel
                            anchors.verticalCenter: parent.verticalCenter
                            voice: "mono"
                            size: 12
                            color: bar.audioMuted ? Pyro.smoke : (volSlab.selected ? Pyro.bone : (bar.audioPct > 100 ? Pyro.flame : Pyro.bone))
                            text: bar.audioMuted ? "MUTE" : (bar.audioPct + "%")
                        }
                    }
                }

                MouseArea {
                    id: volArea
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: function(m) {
                        if (m.button === Qt.LeftButton) Runtime.openControlCenterMenu("audio", bar.targetScreen);
                        else bar._toggleMute();
                    }
                    onWheel: function(w) { bar._adjustVolume(w.angleDelta.y > 0 ? 0.05 : -0.05); }
                }
            }

            // Battery chamfered pixel cell (laptops only)
            Item {
                visible: bar.batPresent
                width: batRow.implicitWidth + 14
                height: 28
                anchors.verticalCenter: parent.verticalCenter

                BoneSlab {
                    anchors.fill: parent
                    small: true
                    interactive: false
                    fill: bar.batLow ? Pyro.coal : Pyro.char0
                    strokeColor: Pyro.ink

                    Row {
                        id: batRow
                        anchors.centerIn: parent
                        spacing: 6

                        // Chunky 5-segment pixel battery shell + terminal nub
                        Item {
                            width: 24; height: 12
                            anchors.verticalCenter: parent.verticalCenter
                            Rectangle {
                                x: 0; y: 0; width: 21; height: 12
                                color: Pyro.ink
                                Row {
                                    x: 2; y: 2; spacing: 1
                                    Repeater {
                                        model: 5
                                        delegate: Rectangle {
                                            required property int index
                                            width: 2.6; height: 8
                                            color: bar.batPct >= (index + 1) * 20 - 10
                                                ? (bar.batLow ? Pyro.ember : (bar.batCharging ? Pyro.core : Pyro.bone))
                                                : Pyro.char2
                                        }
                                    }
                                }
                            }
                            Rectangle { x: 21; y: 3; width: 3; height: 6; color: Pyro.ash }
                        }

                        Label {
                            id: batLabel
                            anchors.verticalCenter: parent.verticalCenter
                            voice: "mono"
                            size: 12
                            color: bar.batLow ? Pyro.ember : (bar.batCharging ? Pyro.core : Pyro.bone)
                            text: bar.batPct + (bar.batCharging ? "%+" : "%")
                        }
                    }
                }
            }

            // Clock + Date slab -> click opens settings lighter
            Item {
                id: clockBtn
                width: clockRow.implicitWidth + 18
                height: 28
                anchors.verticalCenter: parent.verticalCenter

                BoneSlab {
                    id: clockSlab
                    anchors.fill: parent
                    small: true
                    selected: Runtime.settingsOpen
                    hovered: clockHover.hovered
                    pressed: clockTap.pressed
                    fill: selected ? Pyro.ember : Pyro.char0
                    strokeColor: Pyro.ink

                    Row {
                        id: clockRow
                        anchors.centerIn: parent
                        spacing: 8

                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            voice: "mono"
                            size: 15
                            color: clockSlab.selected ? Pyro.hot : Pyro.core
                            text: bar.timeText
                        }

                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            voice: "mono"
                            size: 11
                            color: clockSlab.selected ? Pyro.bone : Pyro.ash
                            text: bar.dateText
                        }
                    }
                }

                HoverHandler { id: clockHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { id: clockTap; onTapped: Runtime.toggleSettings(bar.targetScreen) }
            }

            // Control Center Matchbox toggle widget (far right)
            Item {
                id: ccBtn
                width: 30
                height: 28
                anchors.verticalCenter: parent.verticalCenter

                BoneSlab {
                    id: ccSlab
                    anchors.fill: parent
                    small: true
                    selected: Runtime.controlCenterOpen
                    hovered: ccHover.hovered && !Runtime.controlCenterOpen
                    pressed: ccTap.pressed
                    fill: selected ? Pyro.ember : Pyro.char0
                    strokeColor: Pyro.ink

                    // Crisp pixel matchbox + tiny peeking match head icon
                    Item {
                        anchors.centerIn: parent
                        width: 14
                        height: 16

                        // Matchbox inner tray lip peeking slightly upward
                        Rectangle {
                            x: 3; y: 2
                            width: 8; height: 4
                            color: ccSlab.selected ? Pyro.bone : Pyro.bone2
                            border.width: 1; border.color: Pyro.ink
                        }
                        // Three tiny packed match heads inside the lip (lit when toggles active)
                        Rectangle {
                            x: 4; y: 0
                            width: 2; height: 2
                            color: (ccSlab.selected || bar._ccAnyHot) ? Pyro.hot : Pyro.flame
                        }
                        Rectangle {
                            x: 6; y: 1
                            width: 2; height: 2
                            color: (ccSlab.selected || bar._ccAnyHot) ? Pyro.core : Pyro.ember
                        }
                        Rectangle {
                            x: 8; y: 0
                            width: 2; height: 2
                            color: (ccSlab.selected || bar._ccAnyHot) ? Pyro.flame : Pyro.blood
                        }
                        // Matchbox outer sleeve
                        Rectangle {
                            x: 1; y: 5
                            width: 12; height: 10
                            color: ccSlab.selected ? Pyro.coal : Pyro.blood
                            border.width: 1; border.color: Pyro.ink
                            // Mini bone label placard inside sleeve
                            Rectangle {
                                anchors.centerIn: parent
                                width: 6; height: 5
                                color: Pyro.bone2
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 2; height: 3
                                    color: ccSlab.selected ? Pyro.core : Pyro.ember
                                }
                            }
                        }
                    }
                }

                HoverHandler { id: ccHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { id: ccTap; onTapped: Runtime.toggleControlCenter(bar.targetScreen) }
            }
        }

        // 3 px hard ink bottom edge
        Rectangle {
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            height: Pyro.stroke
            color: Pyro.ink
            z: 4
        }
    }
    }
}
