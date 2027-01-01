/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

// Pyromaniac PS2 Cartridge-Console Dock ("a pyromaniac's match-rack at 2 a.m."):
// - Real flat-shaded low-poly triangle chassis (zero fillItem/FBO white-box bugs)
//   lit dynamically from the gliding focused app's flame.
// - Recessed dark burn-bay channel housing chunky bone cartridge tiles with
//   36x36 Bayer-dithered PyroIcons, top grip notches, pin diamonds, and LED pips.
// - Left angled matchbook strike-bay launcher trigger with ember hazard stripes.
// - Right recessed WS/window readout bezel + Overview 4-slab grid trigger.
// - Single unified gliding ember slab + rising RetroFire column for active app.
// - Exact zero-bleed Wayland input mask (100% click-through outside deck/menu).
PanelWindow {
    id: dock

    property var targetScreen: null
    property bool surfaceVisible: true
    property bool stageEditing: false
    property bool autohide: false
    property bool showLabels: true
    property bool offsetForCity: true

    // Optional host dock adapter (Ryoku shell.services.Dock)
    property var hostDock: null
    property int _rev: 0

    screen: targetScreen
    readonly property string outputName: targetScreen ? String(targetScreen.name || "") : ""
    readonly property var activeWs: WmBridge.activeWorkspace(outputName)
    readonly property bool hasFullscreen: WmBridge.outputHasFullscreen(outputName)
    readonly property bool active: !!targetScreen && surfaceVisible && !Runtime.locked && (!hasFullscreen || stageEditing)

    visible: active
    color: "transparent"

    anchors {
        left: true
        right: true
        bottom: true
    }

    // Compact PS2 cartridge-console metrics
    readonly property int slotSize: 46
    readonly property int slotGap: 8
    readonly property int leftWingW: 46
    readonly property int rightWingW: 76
    readonly property int deckPadX: 10
    readonly property int deckPadY: 9
    readonly property int deckH: slotSize + deckPadY * 2 + Pyro.stroke
    readonly property int bottomFloat: 8
    readonly property int shadowPad: 6
    readonly property int leftOffset: (offsetForCity && Settings.cityEnabled && !Settings.cityAutohide && !hasFullscreen) ? Settings.cityWidth : 0
    readonly property int _trackStartX: deckPadX + leftWingW + 14
    readonly property int _rightWingStartX: _trackStartX + appsTrackW + 14
    readonly property int deckW: _rightWingStartX + rightWingW + deckPadX

    implicitHeight: deckH + bottomFloat + shadowPad + 148
    exclusiveZone: (!autohide && active && !stageEditing) ? (deckH + bottomFloat + 2) : 0

    // STRICT Wayland click-through input mask:
    // Every inactive Region uses a 0x0 item so zero invisible pixels steal clicks!
    mask: Region {
        item: activeMaskItem
        Region { item: menuMaskItem }
    }

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "pyromaniac-dock"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.exclusionMode: ExclusionMode.Normal

    // ── resolved apps list (handles BOTH string[] and object[] resolve()) ──
    readonly property var _fallbackPins: ["kitty", "firefox", "chromium", "org.gnome.Nautilus", "code"]
    property var _standalonePins: []

    function _loadStandalonePins() {
        var out = [];
        for (var i = 0; i < _fallbackPins.length; i++) {
            var id = _fallbackPins[i];
            var found = DesktopEntries.heuristicLookup ? DesktopEntries.heuristicLookup(id) : null;
            if (found) out.push(id);
        }
        _standalonePins = out;
    }

    Component.onCompleted: {
        if (!hostDock) _loadStandalonePins();
        _revealed = !autohide || stageEditing;
    }

    function _resolveEntryName(className) {
        var id = String(className || "");
        if (hostDock && typeof hostDock.entryFor === "function") {
            var he = hostDock.entryFor(id);
            if (he && he.name) return String(he.name);
        }
        if (DesktopEntries.heuristicLookup) {
            var de = DesktopEntries.heuristicLookup(id);
            if (de && de.name) return String(de.name);
        }
        var parts = id.split(".");
        var tail = parts[parts.length - 1].replace(/[-_]+/g, " ");
        return tail.length > 0 ? tail.charAt(0).toUpperCase() + tail.slice(1) : id;
    }

    function _resolveIcon(className) {
        var id = String(className || "");
        if (hostDock && typeof hostDock.iconFor === "function") {
            var u = hostDock.iconFor(id);
            if (u && String(u).length > 0) return String(u);
        }
        return Apps.iconForAppId(id);
    }

    function _sameId(a, b) {
        if (hostDock && typeof hostDock.sameApp === "function") {
            return !!hostDock.sameApp(a, b);
        }
        return String(a || "").toLowerCase() === String(b || "").toLowerCase();
    }

    readonly property var entries: {
        void dock._rev;
        if (hostDock && typeof hostDock.resolve === "function") {
            void hostDock.configRevision;
            void hostDock.iconRev;
            var pins = typeof hostDock.pinnedOrStarter === "function" ? hostDock.pinnedOrStarter() : [];
            var raw = hostDock.resolve(pins, hostDock.clients || []);
            var activeCls = String(hostDock.activeClass || "");
            var list = [];
            var pinLookup = {};
            for (var p = 0; p < pins.length; p++) {
                var pcid = (typeof hostDock.canonicalId === "function")
                    ? String(hostDock.canonicalId(pins[p]) || "")
                    : String(pins[p] || "");
                if (pcid) pinLookup[pcid] = true;
            }
            for (var i = 0; i < raw.length; i++) {
                var r = raw[i];
                // Ryoku's DockList.resolve returns string[], NOT { className }!
                var cid = (typeof r === "string") ? r : String((r && (r.className || r.id)) || "");
                if (!cid) continue;
                var cnt = typeof hostDock.countFor === "function" ? Number(hostDock.countFor(cid) || 0) : 0;
                var isPin = (typeof r === "string")
                    ? !!pinLookup[cid]
                    : (r.pinIndex !== undefined ? (Number(r.pinIndex) >= 0) : !!r.pinned);
                list.push({
                    className: cid,
                    name: dock._resolveEntryName(cid),
                    icon: dock._resolveIcon(cid),
                    pinned: isPin,
                    count: cnt,
                    running: cnt > 0,
                    active: activeCls.length > 0 && dock._sameId(activeCls, cid)
                });
            }
            return list;
        }

        // Standalone fallback using WmBridge.windows + installed starter pins
        var wins = WmBridge.windows || [];
        var counts = {};
        var order = [];
        var focusedApp = WmBridge.focusedWindow ? String(WmBridge.focusedWindow.appId || "") : "";
        for (var wi = 0; wi < wins.length; wi++) {
            var app = String(wins[wi].appId || "");
            if (!app) continue;
            if (!counts[app]) { counts[app] = 0; order.push(app); }
            counts[app]++;
        }
        var seen = {};
        var out = [];
        for (var pi = 0; pi < _standalonePins.length; pi++) {
            var pid = _standalonePins[pi];
            seen[pid.toLowerCase()] = true;
            var pc = 0;
            for (var ck in counts) {
                if (ck.toLowerCase() === pid.toLowerCase()) pc += counts[ck];
            }
            out.push({
                className: pid,
                name: dock._resolveEntryName(pid),
                icon: dock._resolveIcon(pid),
                pinned: true,
                count: pc,
                running: pc > 0,
                active: focusedApp.length > 0 && focusedApp.toLowerCase() === pid.toLowerCase()
            });
        }
        for (var oi = 0; oi < order.length; oi++) {
            var rid = order[oi];
            if (seen[rid.toLowerCase()]) continue;
            out.push({
                className: rid,
                name: dock._resolveEntryName(rid),
                icon: dock._resolveIcon(rid),
                pinned: false,
                count: counts[rid] || 0,
                running: true,
                active: focusedApp.length > 0 && focusedApp === rid
            });
        }
        return out;
    }

    readonly property int totalRunningWins: {
        var sum = 0;
        for (var i = 0; i < entries.length; i++) sum += Number(entries[i].count || 0);
        return sum;
    }

    readonly property int splitAfterPinCount: {
        var pins = 0, unpins = 0;
        for (var i = 0; i < entries.length; i++) {
            if (entries[i].pinned) pins++;
            else unpins++;
        }
        return (pins > 0 && unpins > 0) ? pins : -1;
    }

    readonly property int activeIndex: {
        for (var i = 0; i < entries.length; i++) {
            if (entries[i].active) return i;
        }
        return -1;
    }

    function _slotX(idx) {
        var extra = (splitAfterPinCount > 0 && idx >= splitAfterPinCount) ? 14 : 0;
        return idx * (slotSize + slotGap) + extra;
    }

    readonly property int appsTrackW: {
        var n = entries.length;
        if (n === 0) return slotSize;
        var extra = splitAfterPinCount > 0 ? 14 : 0;
        return n * slotSize + Math.max(0, n - 1) * slotGap + extra;
    }

    // ── interactions ───────────────────────────────────────────────────
    function _activateApp(entry) {
        if (!entry) return;
        if (hostDock && typeof hostDock.activate === "function") {
            hostDock.activate(entry.className);
            return;
        }
        var wins = WmBridge.windows || [];
        var matches = wins.filter(function(w) { return String(w.appId || "").toLowerCase() === entry.className.toLowerCase(); });
        if (matches.length === 0) {
            var de = DesktopEntries.heuristicLookup ? DesktopEntries.heuristicLookup(entry.className) : null;
            if (de) Apps.launch(de);
            return;
        }
        var focused = WmBridge.focusedWindow ? String(WmBridge.focusedWindow.id) : "";
        var cur = matches.findIndex(function(m) { return String(m.id) === focused; });
        WmBridge.focusWindow(matches[(cur + 1) % matches.length].id);
    }

    function _launchNew(entry) {
        if (!entry) return;
        if (hostDock && typeof hostDock.launch === "function") {
            hostDock.launch(entry.className);
            return;
        }
        var de = DesktopEntries.heuristicLookup ? DesktopEntries.heuristicLookup(entry.className) : null;
        if (de) Apps.launch(de);
    }

    function _togglePin(entry) {
        if (!entry) return;
        if (hostDock && typeof hostDock.togglePin === "function") {
            hostDock.togglePin(entry.className);
            dock._rev++;
            return;
        }
        var idx = _standalonePins.indexOf(entry.className);
        var next = _standalonePins.slice();
        if (idx >= 0) next.splice(idx, 1);
        else next.push(entry.className);
        _standalonePins = next;
    }

    function _closeAll(entry) {
        if (!entry) return;
        if (hostDock && typeof hostDock.closeAll === "function") {
            hostDock.closeAll(entry.className);
            return;
        }
        var wins = WmBridge.windows || [];
        for (var i = 0; i < wins.length; i++) {
            if (String(wins[i].appId || "").toLowerCase() === entry.className.toLowerCase()) {
                WmBridge.closeWindow(wins[i].id);
            }
        }
    }

    // ── autohide & reveal state ────────────────────────────────────────
    property bool _peekHovered: false
    property bool _deckHovered: false
    property bool _revealed: true
    property int _hoveredIdx: -1
    property int _pressedIdx: -1
    property var _menuEntry: null
    property real _menuAnchorX: 0

    // Smart autohide ("dodge windows"): reveal automatically when the active
    // workspace has no window close to (or overlapping) the dock's resting zone.
    readonly property bool _noWindowNear: {
        var ws = dock.activeWs;
        if (!ws) return true;
        var wins = WmBridge.windowsOn(ws.id) || [];
        if (wins.length === 0) return true;

        var outObj = WmBridge.outputNamed(dock.outputName);
        var outX = outObj ? Number(outObj.x || 0) : 0;
        var outY = outObj ? Number(outObj.y || 0) : 0;
        var outH = (outObj && Number(outObj.height) > 0)
            ? Number(outObj.height)
            : (dock.targetScreen ? Number(dock.targetScreen.height || 1080) : 1080);

        var pad = 14;
        var zoneL = outX + dock._deckX - pad;
        var zoneR = outX + dock._deckX + dock.deckW + pad;
        var zoneT = outY + (outH - dock.deckH - dock.bottomFloat - dock.shadowPad) - pad;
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
        // If the compositor didn't report window geometry, treat an unfocused
        // workspace as clear and hide when a window holds focus.
        if (!sawGeom) {
            return WmBridge.focusedWindow === null;
        }
        return true;
    }

    // Show when autohide is off, no window is near the dock, hovered, or menu open
    readonly property bool _shouldShow: !autohide || stageEditing || _noWindowNear
        || _peekHovered || _deckHovered || _menuEntry !== null

    onAutohideChanged: {
        hideDelay.stop();
        if (!autohide || stageEditing) {
            _revealed = true;
        } else if (!_shouldShow) {
            _revealed = false;
        }
    }

    on_ShouldShowChanged: {
        if (_shouldShow) {
            hideDelay.stop();
            _revealed = true;
        } else {
            hideDelay.restart();
        }
    }

    on_RevealedChanged: {
        if (!_revealed) {
            _hoveredIdx = -1;
            _pressedIdx = -1;
            _menuEntry = null;
        }
    }

    Timer {
        id: hideDelay
        interval: 260
        repeat: false
        onTriggered: if (!dock._shouldShow) dock._revealed = false
    }

    // ── unified gliding focus flame across the cartridge bay ───────────
    property real _fl: 0
    property real _fr: 46
    property real _flare: 0
    property bool _firePlaced: false
    property real _deckLightX: deckW * 0.5
    property string _lastActiveId: ""

    // ── unified gliding hover flame-lip across hovered cartridges ──────
    property real _hovFl: 0
    property real _hovFr: 46
    property bool _hovPlaced: false

    // ── unified gliding tooltip tracking state ─────────────────────────
    property bool _tipPlaced: false

    function _moveActiveFire(snap) {
        var idx = dock.activeIndex;
        if (idx < 0 || entries.length === 0) {
            _firePlaced = false;
            _lastActiveId = "";
            return;
        }
        var curId = String(entries[idx].className || "");
        var tl = _slotX(idx);
        var tr = tl + slotSize;
        if (snap || !_firePlaced || Settings.motionReduced || !dock.visible) {
            dockFireGlide.stop();
            dockFlareAnim.stop();
            _fl = tl;
            _fr = tr;
            _flare = 0;
            _firePlaced = true;
            _lastActiveId = curId;
            _deckLightX = _trackStartX + (tl + tr) * 0.5;
            return;
        }
        _lastActiveId = curId;
        var dist = Math.abs(((tl + tr) - (_fl + _fr)) * 0.5);
        if (dist < 1) return;

        var leadMs = Math.round(Math.min(170, 112 + dist * 0.16));
        var trailMs = Math.round(Math.min(280, 200 + dist * 0.24));
        var movingRight = tr >= _fr;

        dockFireGlide.stop();
        dfL.from = _fl;
        dfL.to = tl;
        dfL.duration = movingRight ? trailMs : leadMs;
        dfL.easing.type = movingRight ? Easing.InOutQuad : Easing.OutBack;
        dfL.easing.overshoot = 1.1;

        dfR.from = _fr;
        dfR.to = tr;
        dfR.duration = movingRight ? leadMs : trailMs;
        dfR.easing.type = movingRight ? Easing.OutBack : Easing.InOutQuad;
        dfR.easing.overshoot = 1.1;

        dockFireGlide.restart();

        dfFlarePeak.from = _flare;
        dfFlarePeak.to = Math.min(0.48, 0.20 + dist * 0.001);
        dfFlarePeak.duration = Math.max(55, Math.round(leadMs * 0.55));
        dfFlareSettle.duration = Math.max(110, Math.round(trailMs * 0.85));
        dockFlareAnim.restart();
    }

    function _moveHoverLip(idx) {
        if (idx < 0 || idx >= entries.length) {
            hovGlide.stop();
            _hovPlaced = false;
            _tipPlaced = false;
            return;
        }
        var tl = _slotX(idx);
        var tr = tl + slotSize;
        if (!_hovPlaced || Settings.motionReduced || !dock.visible) {
            hovGlide.stop();
            _hovFl = tl;
            _hovFr = tr;
            _hovPlaced = true;
            _tipPlaced = false;
            Qt.callLater(function() { if (dock._hoveredIdx >= 0) dock._tipPlaced = true; });
            return;
        }
        _tipPlaced = true;
        var movingRight = tr >= _hovFr;
        var leadMs = 110;
        var trailMs = 190;
        hovGlide.stop();
        hvL.from = _hovFl;
        hvL.to = tl;
        hvL.duration = movingRight ? trailMs : leadMs;
        hvL.easing.type = movingRight ? Easing.InOutQuad : Easing.OutBack;
        hvL.easing.overshoot = 1.08;

        hvR.from = _hovFr;
        hvR.to = tr;
        hvR.duration = movingRight ? leadMs : trailMs;
        hvR.easing.type = movingRight ? Easing.OutBack : Easing.InOutQuad;
        hvR.easing.overshoot = 1.08;

        hovGlide.restart();
    }

    on_FlChanged: _deckLightX = _trackStartX + (_fl + _fr) * 0.5
    on_FrChanged: _deckLightX = _trackStartX + (_fl + _fr) * 0.5
    onActiveIndexChanged: _moveActiveFire(!_firePlaced)
    onEntriesChanged: {
        // Glide instead of snapping whenever the active app simply shifted slots
        var idx = dock.activeIndex;
        var stillSame = _firePlaced && idx >= 0 && entries[idx] && String(entries[idx].className || "") === _lastActiveId;
        _moveActiveFire(!stillSame);
        if (_hoveredIdx >= entries.length) _hoveredIdx = -1;
    }
    on_HoveredIdxChanged: _moveHoverLip(_hoveredIdx)

    ParallelAnimation {
        id: dockFireGlide
        NumberAnimation { id: dfL; target: dock; property: "_fl" }
        NumberAnimation { id: dfR; target: dock; property: "_fr" }
    }

    ParallelAnimation {
        id: hovGlide
        NumberAnimation { id: hvL; target: dock; property: "_hovFl" }
        NumberAnimation { id: hvR; target: dock; property: "_hovFr" }
    }

    SequentialAnimation {
        id: dockFlareAnim
        NumberAnimation { id: dfFlarePeak; target: dock; property: "_flare"; easing.type: Easing.OutQuad }
        NumberAnimation { id: dfFlareSettle; target: dock; property: "_flare"; to: 0; easing.type: Easing.InOutQuad }
    }

    Connections {
        target: dock.hostDock
        ignoreUnknownSignals: true
        function onClientsChanged() { dock._rev++; }
        function onActiveClassChanged() { dock._rev++; }
        function onConfigRevisionChanged() { dock._rev++; }
        function onIconRevChanged() { dock._rev++; }
    }

    // ── static Wayland hit-test mask (zero animation thrashing/flicker) ─
    readonly property int _peekW: Math.max(160, Math.round(deckW * 0.58))
    readonly property int _peekX: leftOffset + Math.round((width - leftOffset - _peekW) * 0.5)
    readonly property bool _showDeckMask: dock._revealed || dock.stageEditing
    readonly property real _restY: dock.height - dock.deckH - dock.bottomFloat - dock.shadowPad
    readonly property real _deckX: dock.leftOffset + Math.round((dock.width - dock.leftOffset - dock.deckW) * 0.5)
    readonly property bool _tuckedAway: deckContainer.y >= dock.height + 2

    Item {
        id: activeMaskItem
        // Fixed resting bounding box (all the way to dock.height) when revealed,
        // or a slim 6 px bottom-edge trigger strip when tucked away.
        x: dock._showDeckMask ? (dock._deckX - 6) : dock._peekX
        y: dock._showDeckMask ? (dock._restY - 10) : (dock.height - 6)
        width: dock._showDeckMask ? (dock.deckW + 12) : dock._peekW
        height: dock._showDeckMask ? (dock.height - (dock._restY - 10)) : 6

        // Always-enabled hover tracker spanning the resting dock + bottom edge
        // so entering the peek rail and sliding the deck up never drops hover.
        HoverHandler {
            onHoveredChanged: {
                if (dock._showDeckMask) {
                    dock._deckHovered = hovered;
                    if (!hovered) {
                        dock._peekHovered = false;
                        dock._hoveredIdx = -1;
                    }
                } else {
                    dock._peekHovered = hovered;
                    if (!hovered) dock._deckHovered = false;
                }
            }
        }
    }

    Item {
        id: menuMaskItem
        x: 0
        y: 0
        width: dock._menuEntry !== null ? dock.width : 0
        height: dock._menuEntry !== null ? dock.height : 0
        MouseArea {
            anchors.fill: parent
            enabled: dock._menuEntry !== null
            onClicked: dock._menuEntry = null
        }
    }

    // Minimal bottom-edge ember peek rail — slides in cleanly only once tucked away
    Item {
        id: peekRail
        visible: dock.autohide && !dock.stageEditing && y < dock.height
        x: dock._peekX
        y: (!dock._revealed && dock._tuckedAway) ? (dock.height - 4) : (dock.height + 2)
        width: dock._peekW
        height: 4

        Behavior on y {
            enabled: !Settings.motionReduced
            NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
        }

        Rectangle {
            anchors.fill: parent
            color: Pyro.char0
            border.color: Pyro.ink
            border.width: 1
        }
        Rectangle {
            anchors.centerIn: parent
            width: Math.min(72, parent.width * 0.38)
            height: 2
            color: Pyro.ember
        }
    }

    // ── main floating PS2 cartridge-console deck ───────────────────────
    Item {
        id: deckContainer
        readonly property real restY: dock._restY
        readonly property real hideY: dock.height + 22
        readonly property real targetLightX: dock._hoveredIdx >= 0
            ? (dock._trackStartX + (dock._hovFl + dock._hovFr) * 0.5)
            : dock._deckLightX
        property real focusLightX: targetLightX
        Behavior on focusLightX {
            enabled: !Settings.motionReduced
            NumberAnimation { duration: 130; easing.type: Easing.OutCubic }
        }

        x: dock._deckX
        y: (dock._revealed || dock.stageEditing) ? restY : hideY
        width: dock.deckW
        height: dock.deckH

        Behavior on y {
            enabled: !Settings.motionReduced
            NumberAnimation {
                duration: dock._revealed ? 180 : 140
                easing.type: dock._revealed ? Easing.OutCubic : Easing.InCubic
            }
        }

        // Solid hard 6 px ink offset plinth shadow (zero blur!)
        Chamfer {
            x: 6; y: 6
            width: parent.width; height: parent.height
            cut: 10
            fill: Pyro.ink
            strokeW: 0
        }

        // Solid chamfered charcoal outer chassis (never white!)
        Chamfer {
            id: chassisFill
            anchors.fill: parent
            cut: 10
            fill: Pyro.char1
            strokeColor: Pyro.ink
            strokeW: Pyro.stroke
        }

        // Real flat-shaded low-poly facets across the chassis interior
        // Lit directly by the active/hovered app's flame!
        Item {
            id: facetLayer
            anchors.fill: parent
            anchors.margins: 4

            readonly property int cols: Math.max(8, Math.round(width / 30))
            readonly property real cellW: width / cols
            readonly property real halfH: height * 0.5

            Repeater {
                model: facetLayer.cols
                delegate: Item {
                    id: colFac
                    required property int index
                    readonly property real cx: (index + 0.5) * facetLayer.cellW
                    readonly property real dist: Math.abs(cx - (deckContainer.focusLightX - 4))
                    readonly property real heat: Math.max(0, 1 - dist / 190)
                    readonly property bool alt: (index & 1) === 0
                    readonly property color colTop: heat > 0.72 ? Pyro.char3
                        : (heat > 0.38 ? Pyro.char2 : (alt ? Pyro.char1 : Pyro.char0))
                    readonly property color colBot: heat > 0.62 ? Pyro.char2
                        : (alt ? Pyro.char0 : Pyro.char1)

                    x: Math.round(index * facetLayer.cellW)
                    width: Math.ceil(facetLayer.cellW) + 1
                    height: facetLayer.height

                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.GeometryRenderer
                        antialiasing: false
                        ShapePath {
                            fillColor: colFac.colTop
                            strokeColor: Pyro.ink
                            strokeWidth: 1
                            startX: 0; startY: 0
                            PathLine { x: colFac.width; y: 0 }
                            PathLine { x: colFac.alt ? colFac.width : 0; y: colFac.height }
                            PathLine { x: 0; y: 0 }
                        }
                        ShapePath {
                            fillColor: colFac.colBot
                            strokeColor: Pyro.ink
                            strokeWidth: 1
                            startX: colFac.alt ? 0 : colFac.width; startY: 0
                            PathLine { x: colFac.width; y: colFac.height }
                            PathLine { x: 0; y: colFac.height }
                            PathLine { x: colFac.alt ? 0 : colFac.width; y: 0 }
                        }
                    }
                }
            }
        }

        // Re-stroke the outer 10 px chamfered ink border cleanly over facet corners
        Chamfer {
            anchors.fill: parent
            cut: 10
            fill: "transparent"
            strokeColor: Pyro.ink
            strokeW: Pyro.stroke
            z: 2
        }

        // Four corner armor rivets (left/right brass-ash screw heads)
        Rectangle { x: 9; y: 6; width: 3; height: 3; color: Pyro.ash; border.color: Pyro.ink; border.width: 1; z: 3 }
        Rectangle { x: 9; y: parent.height - 9; width: 3; height: 3; color: Pyro.smoke; border.color: Pyro.ink; border.width: 1; z: 3 }
        Rectangle { x: parent.width - 12; y: 6; width: 3; height: 3; color: Pyro.ash; border.color: Pyro.ink; border.width: 1; z: 3 }
        Rectangle { x: parent.width - 12; y: parent.height - 9; width: 3; height: 3; color: Pyro.smoke; border.color: Pyro.ink; border.width: 1; z: 3 }

        // Machined top highlight lip + bottom ember accent bar
        Rectangle {
            anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: 16; rightMargin: 16; topMargin: 3 }
            height: 2
            color: Pyro.char3
            z: 3
        }
        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 16; rightMargin: 16; bottomMargin: 3 }
            height: 2
            color: dock._firePlaced ? Pyro.coal : Pyro.char0
            z: 3
        }

        // ── LEFT WING: Matchbook strike-bay launcher trigger ───────────
        Item {
            id: matchBtn
            x: dock.deckPadX
            y: Math.round((parent.height - height) * 0.5) - 1
            width: dock.leftWingW
            height: dock.slotSize
            z: 4

            BoneSlab {
                id: matchSlab
                anchors.fill: parent
                small: true
                selected: Runtime.launcherOpen
                hovered: matchHover.hovered
                pressed: matchTap.pressed
                fill: selected ? Pyro.ember : Pyro.char2

                // Matchbook striker strip along the bottom edge (hazard notches)
                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 5; rightMargin: 5; bottomMargin: 4 }
                    height: 5
                    color: Pyro.coal
                    border.color: Pyro.ink
                    border.width: 1
                    Row {
                        anchors.centerIn: parent
                        spacing: 3
                        Repeater {
                            model: 5
                            Rectangle {
                                width: 3; height: 2
                                color: (matchHover.hovered || matchSlab.selected) ? Pyro.flame : Pyro.blood
                            }
                        }
                    }
                }

                // Chunky pixel matchstick + ignition spark
                Item {
                    anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 7 }
                    width: 20; height: 22
                    Rectangle { x: 3; y: 13; width: 10; height: 3; color: matchSlab.selected ? Pyro.bone : Pyro.bone2; rotation: -42; border.color: Pyro.ink; border.width: 1 }
                    Rectangle { x: 10; y: 4; width: 7; height: 7; color: matchSlab.selected ? Pyro.hot : (matchHover.hovered ? Pyro.ember : Pyro.blood); border.color: Pyro.ink; border.width: 1 }
                    Rectangle { x: 12; y: 6; width: 3; height: 3; color: matchSlab.selected || matchHover.hovered ? Pyro.core : Pyro.ember }
                    Rectangle { visible: matchHover.hovered || matchSlab.selected; x: 13; y: 0; width: 2; height: 3; color: Pyro.flame }
                }
            }

            HoverHandler { id: matchHover; cursorShape: Qt.PointingHandCursor }
            TapHandler { id: matchTap; onTapped: Runtime.toggleLauncher(dock.targetScreen) }
        }

        // ── CENTER: Recessed burn-bay well + cartridge app rack ────────
        Rectangle {
            id: trackWell
            x: dock._trackStartX - 6
            y: Math.round((parent.height - height) * 0.5) - 1
            width: dock.appsTrackW + 12
            height: dock.slotSize + 8
            color: Pyro.char0
            border.color: Pyro.ink
            border.width: 2
            z: 3

            // Subtle inner bevel highlight along bottom well lip
            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 2 }
                height: 2
                color: Pyro.char2
            }
        }

        Item {
            id: appsTrack
            x: dock._trackStartX
            y: Math.round((parent.height - height) * 0.5) - 1
            width: dock.appsTrackW
            height: dock.slotSize
            z: 5

            // Layer 0: stationary BoneSlab cartridges (hover pops up -6 px!)
            Repeater {
                model: dock.entries
                delegate: Item {
                    id: slotBg
                    required property var modelData
                    required property int index
                    readonly property bool isHov: dock._hoveredIdx === slotBg.index
                    readonly property bool isPrs: dock._pressedIdx === slotBg.index
                    readonly property real lift: slotBg.modelData.active ? 0
                        : (isPrs ? 3 : (isHov ? -6 : 0))

                    x: dock._slotX(slotBg.index)
                    y: 0
                    width: dock.slotSize
                    height: dock.slotSize

                    // Hard ink shadow stretches deeper as tile lifts
                    Chamfer {
                        x: slotBg.modelData.active ? 3 : (slotBg.isPrs ? 0 : (slotBg.isHov ? 5 : 3))
                        y: slotBg.modelData.active ? 3 : (slotBg.isPrs ? 0 : (slotBg.isHov ? 6 : 3))
                        width: dock.slotSize
                        height: dock.slotSize
                        cut: 5
                        fill: Pyro.ink
                        strokeW: 0
                        visible: !slotBg.isPrs || slotBg.modelData.active
                    }

                    // Cartridge body
                    Item {
                        width: dock.slotSize
                        height: dock.slotSize
                        y: slotBg.lift
                        Behavior on y {
                            enabled: !Settings.motionReduced
                            NumberAnimation { duration: Pyro.snap; easing.type: Easing.OutBack; easing.overshoot: Pyro.overshoot }
                        }

                        Chamfer {
                            anchors.fill: parent
                            cut: 5
                            fill: slotBg.modelData.running ? Pyro.bone : Pyro.bone2
                            strokeColor: Pyro.ink
                            strokeW: Pyro.stroke
                        }
                    }

                    HoverHandler {
                        cursorShape: Qt.PointingHandCursor
                        onHoveredChanged: {
                            if (hovered) dock._hoveredIdx = slotBg.index;
                            else if (dock._hoveredIdx === slotBg.index) dock._hoveredIdx = -1;
                        }
                    }

                    TapHandler {
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                        onPressedChanged: {
                            if (pressed) dock._pressedIdx = slotBg.index;
                            else if (dock._pressedIdx === slotBg.index) dock._pressedIdx = -1;
                        }
                        onTapped: function(_pt, button) {
                            if (button === Qt.RightButton) {
                                dock._menuAnchorX = appsTrack.x + slotBg.x + slotBg.width * 0.5;
                                dock._menuEntry = slotBg.modelData;
                            } else if (button === Qt.MiddleButton) {
                                dock._menuEntry = null;
                                dock._launchNew(slotBg.modelData);
                            } else {
                                dock._menuEntry = null;
                                dock._activateApp(slotBg.modelData);
                            }
                        }
                    }
                }
            }

            // Divider separating pinned cartridges from unpinned running apps
            Rectangle {
                visible: dock.splitAfterPinCount > 0
                x: dock.splitAfterPinCount * (dock.slotSize + dock.slotGap) - dock.slotGap * 0.5 + 6
                y: 6
                width: 2
                height: dock.slotSize - 12
                color: Pyro.smoke
                z: 1
            }

            // Layer 1: Unified gliding hover flame-lip bar across hovered cartridges
            Rectangle {
                id: hoverLipSlider
                z: 4
                visible: dock._hovPlaced && dock._hoveredIdx >= 0
                    && dock._hoveredIdx !== dock.activeIndex
                    && dock._pressedIdx !== dock._hoveredIdx
                readonly property real minX: Math.min(dock._hovFl, dock._hovFr)
                readonly property real maxX: Math.max(dock._hovFl, dock._hovFr)
                x: Math.round(minX) + 6
                y: -3
                width: Math.max(12, Math.round(maxX - minX) - 12)
                height: 3
                color: Pyro.flame
                border.color: Pyro.ink
                border.width: 1
            }

            // Layer 1: Unified gliding ember slab (z:2) + rising pixel flame column (z:4)
            Chamfer {
                id: activeSlider
                z: 2
                visible: dock._firePlaced && dock.activeIndex >= 0
                readonly property real minX: Math.min(dock._fl, dock._fr)
                readonly property real maxX: Math.max(dock._fl, dock._fr)
                readonly property real lift: Math.round(dock._flare * 4)
                x: Math.round(minX)
                y: -lift
                width: Math.max(dock.slotSize, Math.round(maxX - minX))
                height: dock.slotSize + lift
                cut: 5
                fill: Pyro.ember
                strokeColor: Pyro.ink
                strokeW: Pyro.stroke

                // Top bright core ignition bar
                Rectangle {
                    anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: 6; rightMargin: 6; topMargin: 3 }
                    height: 2
                    color: Pyro.core
                }
            }

            RetroFire {
                id: activeFire
                z: 4
                visible: dock._firePlaced && dock.activeIndex >= 0
                running: dock.visible && visible && dock._revealed && !Settings.motionReduced
                readonly property real cx: (dock._fl + dock._fr) * 0.5
                x: Math.round(cx - width * 0.5)
                y: -16
                width: 24
                height: 18
                pixel: 2
                intensity: 1.1 + dock._flare
                spread: 0.44 + dock._flare * 0.22
                seed: 0.57
                worldOffset: Qt.point(Math.round(cx), 0)
            }

            // Layer 2: Crisp 24x24 PyroIcons, pin corner diamonds, and LED running pips
            Repeater {
                model: dock.entries
                delegate: Item {
                    id: slotFg
                    required property var modelData
                    required property int index
                    readonly property bool isHov: dock._hoveredIdx === slotFg.index
                    readonly property bool isPrs: dock._pressedIdx === slotFg.index
                    readonly property real lift: slotFg.modelData.active ? 0
                        : (isPrs ? 3 : (isHov ? -6 : 0))

                    x: dock._slotX(slotFg.index)
                    y: slotFg.lift
                    width: dock.slotSize
                    height: dock.slotSize
                    z: 3
                    Behavior on y {
                        enabled: !Settings.motionReduced
                        NumberAnimation { duration: Pyro.snap; easing.type: Easing.OutBack; easing.overshoot: Pyro.overshoot }
                    }

                    // Recessed icon screen well
                    Rectangle {
                        anchors {
                            horizontalCenter: parent.horizontalCenter
                            top: parent.top
                            topMargin: 5
                        }
                        width: 30
                        height: 28
                        color: slotFg.modelData.active ? Pyro.bone : Pyro.char0
                        border.color: Pyro.ink
                        border.width: 2

                        PyroIcon {
                            anchors.centerIn: parent
                            width: 24
                            height: 24
                            source: slotFg.modelData.icon
                            sampleSize: 24
                            pixel: 2
                            selected: slotFg.modelData.active
                        }
                    }

                    // Small pin diamond indicator (top-right corner) for pinned apps
                    Rectangle {
                        visible: slotFg.modelData.pinned && !slotFg.modelData.active
                        x: parent.width - 8
                        y: 4
                        width: 4
                        height: 4
                        rotation: 45
                        color: Pyro.ash
                        border.color: Pyro.ink
                        border.width: 1
                    }

                    // Active running LED strip / window-count tally pips
                    Row {
                        visible: slotFg.modelData.running
                        anchors {
                            horizontalCenter: parent.horizontalCenter
                            bottom: parent.bottom
                            bottomMargin: 3
                        }
                        spacing: 2
                        Repeater {
                            model: Math.min(4, Math.max(1, slotFg.modelData.count))
                            delegate: Rectangle {
                                width: slotFg.modelData.count === 1 ? 12 : 4
                                height: 3
                                color: slotFg.modelData.active ? Pyro.core : Pyro.ember
                                border.color: Pyro.ink
                                border.width: 1
                            }
                        }
                    }
                }
            }
        }

        // ── RIGHT WING: Recessed WS/window telemetry + Overview button ─
        Item {
            id: rightWing
            x: dock._rightWingStartX
            y: Math.round((parent.height - height) * 0.5) - 1
            width: dock.rightWingW
            height: dock.slotSize
            z: 4

            // Recessed mono readout bezel (active workspace + window count)
            Rectangle {
                id: wsBadge
                x: 0
                y: 0
                width: 34
                height: parent.height
                color: Pyro.char0
                border.color: Pyro.ink
                border.width: 2

                Column {
                    anchors.centerIn: parent
                    spacing: 2
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        voice: "mono"
                        size: 11
                        color: Pyro.flame
                        text: "W" + (dock.activeWs ? dock.activeWs.index : 1)
                    }
                    Rectangle { width: 18; height: 2; color: Pyro.char3; anchors.horizontalCenter: parent.horizontalCenter }
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        voice: "mono"
                        size: 9
                        color: Pyro.bone2
                        text: (dock.totalRunningWins < 10 ? "0" : "") + dock.totalRunningWins
                    }
                }
            }

            // Overview 4-slab grid trigger
            Item {
                id: ovBtn
                x: 40
                y: 0
                width: 36
                height: parent.height

                BoneSlab {
                    id: ovSlab
                    anchors.fill: parent
                    small: true
                    selected: Runtime.overviewOpen
                    hovered: ovHover.hovered
                    pressed: ovTap.pressed
                    fill: selected ? Pyro.ember : Pyro.char2

                    Grid {
                        anchors.centerIn: parent
                        columns: 2
                        spacing: 2
                        Repeater {
                            model: 4
                            Rectangle {
                                required property int index
                                width: 6
                                height: 6
                                color: ovSlab.selected ? Pyro.bone : (ovHover.hovered ? Pyro.flame : Pyro.ash)
                                border.color: Pyro.ink
                                border.width: 1
                            }
                        }
                    }
                }

                HoverHandler { id: ovHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { id: ovTap; onTapped: Runtime.toggleOverview(dock.targetScreen) }
            }
        }

        // ── unified gliding floating hover nameplate tag ───────────────
        Item {
            id: tooltip
            readonly property var hoveredItem: (dock._hoveredIdx >= 0 && dock._hoveredIdx < dock.entries.length)
                ? dock.entries[dock._hoveredIdx] : null
            visible: dock.showLabels && hoveredItem !== null && dock._menuEntry === null && (dock._revealed || dock.stageEditing)
            x: hoveredItem ? Math.max(4, Math.min(deckContainer.width - width - 4,
                Math.round(appsTrack.x + (dock._hovFl + dock._hovFr) * 0.5 - width * 0.5))) : 0
            y: visible ? (-height - 20) : (-height - 10)
            width: Math.max(66, tipLabel.implicitWidth + 20)
            height: 24
            z: 8

            Behavior on x {
                enabled: dock._tipPlaced && !Settings.motionReduced
                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
            }
            Behavior on width {
                enabled: dock._tipPlaced && !Settings.motionReduced
                NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
            }
            Behavior on y {
                enabled: !Settings.motionReduced
                NumberAnimation { duration: 130; easing.type: Easing.OutCubic }
            }

            Chamfer {
                x: 4; y: 4
                width: parent.width; height: parent.height
                cut: 4
                fill: Pyro.ink
                strokeW: 0
            }
            Chamfer {
                anchors.fill: parent
                cut: 4
                fill: (tooltip.hoveredItem && tooltip.hoveredItem.active) ? Pyro.ember : Pyro.bone
                strokeColor: Pyro.ink
                strokeW: Pyro.stroke
            }
            Label {
                id: tipLabel
                anchors.centerIn: parent
                voice: "mono"
                size: 11
                color: (tooltip.hoveredItem && tooltip.hoveredItem.active) ? Pyro.bone : Pyro.ink
                text: tooltip.hoveredItem
                    ? (tooltip.hoveredItem.name + (tooltip.hoveredItem.count > 1 ? " · " + tooltip.hoveredItem.count : ""))
                    : ""
            }
        }

        // ── tactile PS2 right-click context menu (glides on re-target) ─
        Item {
            id: ctxMenu
            visible: dock._menuEntry !== null
            x: Math.max(0, Math.min(deckContainer.width - width, Math.round(dock._menuAnchorX - width * 0.5)))
            y: visible ? (-height - 14) : (-height - 4)
            width: 172
            height: menuCol.implicitHeight + 16
            z: 12

            Behavior on x {
                enabled: ctxMenu.visible && !Settings.motionReduced
                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
            }
            Behavior on y {
                enabled: !Settings.motionReduced
                NumberAnimation { duration: 130; easing.type: Easing.OutCubic }
            }

            Chamfer {
                x: 6; y: 6
                width: parent.width; height: parent.height
                cut: 7
                fill: Pyro.ink
                strokeW: 0
            }
            Chamfer {
                anchors.fill: parent
                cut: 7
                fill: Pyro.char1
                strokeColor: Pyro.ink
                strokeW: Pyro.stroke
            }

            Column {
                id: menuCol
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 9 }
                spacing: 6

                Label {
                    width: parent.width
                    leftPadding: 4
                    voice: "mono"
                    size: 11
                    color: Pyro.flame
                    text: dock._menuEntry ? dock._menuEntry.name : ""
                    elide: Text.ElideRight
                }

                Rectangle { width: parent.width; height: 2; color: Pyro.ink }

                Repeater {
                    model: dock._menuEntry ? [
                        { id: "open",  label: dock._menuEntry.running ? "New window" : "Launch", danger: false },
                        { id: "pin",   label: dock._menuEntry.pinned ? "Unpin" : "Pin to dock", danger: false },
                        dock._menuEntry.running ? { id: "close", label: "Close all", danger: true } : null
                    ].filter(function(x) { return x !== null; }) : []

                    delegate: Item {
                        required property var modelData
                        width: menuCol.width
                        height: 28

                        BoneSlab {
                            anchors.fill: parent
                            small: true
                            hovered: mHover.hovered
                            pressed: mTap.pressed
                            fill: modelData.danger ? (mHover.hovered ? Pyro.ember : Pyro.blood)
                                : (mHover.hovered ? Pyro.ember : Pyro.bone)

                            Label {
                                anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                                voice: "mono"
                                size: 11
                                color: (modelData.danger || mHover.hovered) ? Pyro.bone : Pyro.ink
                                text: modelData.label
                            }
                        }

                        HoverHandler { id: mHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler {
                            id: mTap
                            onTapped: {
                                var entry = dock._menuEntry;
                                dock._menuEntry = null;
                                if (modelData.id === "open") dock._launchNew(entry);
                                else if (modelData.id === "pin") dock._togglePin(entry);
                                else if (modelData.id === "close") dock._closeAll(entry);
                            }
                        }
                    }
                }
            }
        }
    }
}
