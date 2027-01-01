/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick3D
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import "../../theme"
import "../../primitives"
import "../../props"
import "../../services"

// right-edge Matchbox control center. picking a menu pulls a match out, strikes it,
// drops the box to the bottom edge, and rearranges the console around the stick.
PanelWindow {
    id: cc

    property var targetScreen: null
    property bool open: false
    signal closeRequested()
    signal exitFinished()

    screen: targetScreen
    visible: true
    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "pyromaniac-control-center"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0

    readonly property int panelW: 416
    readonly property real upp: 220 / Math.max(1, panel.height)
    function px2u(x, y) {
        return Qt.vector3d((x - panel.width * 0.5) * upp, -(y - panel.height * 0.5) * upp, 0);
    }

    property real slideProg: 0        // 0 = off-screen right, 1 = docked
    property real dimCov: 0           // subtle Bayer screen-door backdrop
    property real drawerOpen: 0       // 0 = shut, 1 = inner tray slid open
    property real boxDrop: 0          // 0 = centre hero, 1 = tucked at bottom edge
    property real matchOut: 0         // 0 = inside box, 1 = floated out into menu spine
    property real matchStrike: 0      // 0..1 strike sweep across right striker wall
    property real matchLit: 0         // 0 = unlit, 1 = ignited burning match head
    property real menuReveal: 0       // 0 = hidden, 1 = menu content visible beside match
    property real menuSlideX: 0       // directional menu swap slide
    property real boxHoverTilt: 0     // gentle yaw toward hovered match slot
    property int hoveredSlot: -1
    property int pulledSlot: -1
    property string activeMenu: ""    // "" | "audio" | "network" | "bluetooth" | "focus" | "power" | "session"
    property bool _closing: false
    property real flameFlick: 0.6
    property point _rawTip: Qt.point(46, 180)
    readonly property point matchTipPx: _rawTip

    // floor at 86 so frame-0 instantiation before anchors settle doesn't bake y=18. SDFGLKJASDPWQE
    readonly property real _topContentY: Math.max(86, topRule.y + topRule.height + 16)
    property bool _snapLayout: false
    readonly property bool _layAnimOn: cc.open && !cc._snapLayout && panel.height > 100 && !Settings.motionReduced
    function _layoutFor(id) {
        var W = Math.max(360, panel.width);
        var H = Math.max(540, panel.height);
        var topY = cc._topContentY;
        if (id === "audio") {
            // Left vertical flame tower beside the analog VU console
            return {
                matchX: 46, matchY: H - 102, matchRotZ: 0,
                matchLenPx: Math.min(340, Math.max(190, H - topY - 190)),
                matchScale: 1.0,
                boxX: 54, boxYaw: -12,
                menuX: 88, menuY: topY, menuW: W - 106, menuH: H - topY - 100
            };
        }
        if (id === "network") {
            // Right vertical radio spire mast lighting the scanner bay
            return {
                matchX: W - 46, matchY: H - 102, matchRotZ: 4,
                matchLenPx: Math.min(340, Math.max(190, H - topY - 190)),
                matchScale: 1.0,
                boxX: W - 56, boxYaw: 16,
                menuX: 18, menuY: topY, menuW: W - 106, menuH: H - topY - 100
            };
        }
        if (id === "bluetooth") {
            // Top horizontal torch pointing LEFT over the diamond radar dish
            return {
                matchX: W - 62, matchY: topY + 52, matchRotZ: 88,
                matchLenPx: Math.min(265, W - 140),
                matchScale: 0.92,
                boxX: W * 0.5, boxYaw: -4,
                menuX: 18, menuY: topY + 96, menuW: W - 36, menuH: H - topY - 196
            };
        }
        if (id === "focus") {
            // Bottom horizontal footlight torch pointing RIGHT beneath the breakers
            return {
                matchX: 54, matchY: H - 134, matchRotZ: -88,
                matchLenPx: Math.min(268, W - 132),
                matchScale: 0.94,
                boxX: 66, boxYaw: -18,
                menuX: 18, menuY: topY, menuW: W - 36, menuH: H - topY - 188
            };
        }
        if (id === "power") {
            // Right diagonal charging wand leaning gently toward the fuel tank
            return {
                matchX: W - 36, matchY: H - 118, matchRotZ: 11,
                matchLenPx: Math.min(310, Math.max(180, H - topY - 210)),
                matchScale: 1.05,
                boxX: W - 78, boxYaw: 12,
                menuX: 18, menuY: topY + 18, menuW: W - 112, menuH: H - topY - 116
            };
        }
        if (id === "session") {
            // Short upright desk candle at bottom-center giving tall room for
            // the Session rail + full live Notification Center above it.
            return {
                matchX: W * 0.5, matchY: H - 96, matchRotZ: 0,
                matchLenPx: Math.min(92, Math.max(66, H * 0.085)),
                matchScale: 1.06,
                boxX: W * 0.5, boxYaw: 0,
                menuX: 18, menuY: topY, menuW: W - 36, menuH: H - topY - 196
            };
        }
        return {
            matchX: W * 0.5, matchY: H * 0.25, matchRotZ: 0,
            matchLenPx: 200, matchScale: 1.0,
            boxX: W * 0.5, boxYaw: -18,
            menuX: 18, menuY: topY, menuW: W - 36, menuH: H - topY - 108
        };
    }

    readonly property var _curLayout: _layoutFor(activeMenu)
    readonly property int _activeSlot: _slotForMenu(activeMenu)

    // Animated layout state with unified velocity-preserving spring/cubic motion
    property real layMatchX: _curLayout.matchX
    property real layMatchY: _curLayout.matchY
    property real layMatchRotZ: _curLayout.matchRotZ
    property real layMatchLenPx: _curLayout.matchLenPx
    property real layMatchScale: _curLayout.matchScale
    property real layBoxX: _curLayout.boxX
    property real layBoxYaw: _curLayout.boxYaw
    property real layMenuX: _curLayout.menuX
    property real layMenuY: _curLayout.menuY
    property real layMenuW: _curLayout.menuW
    property real layMenuH: _curLayout.menuH
    property real menuSlideY: 0
    property real _swIdx: 0
    property real detentShakeX: 0
    property real detentShakeY: 0

    function shakeDetent() {
        if (Settings.motionReduced) return;
        detentShakeAnim.restart();
    }

    SequentialAnimation {
        id: detentShakeAnim
        ParallelAnimation {
            NumberAnimation { target: cc; property: "detentShakeX"; to: 7; duration: 28 }
            NumberAnimation { target: cc; property: "detentShakeY"; to: -3; duration: 28 }
        }
        ParallelAnimation {
            NumberAnimation { target: cc; property: "detentShakeX"; to: -6; duration: 32 }
            NumberAnimation { target: cc; property: "detentShakeY"; to: 2; duration: 32 }
        }
        ParallelAnimation {
            NumberAnimation { target: cc; property: "detentShakeX"; to: 4; duration: 34 }
            NumberAnimation { target: cc; property: "detentShakeY"; to: -2; duration: 34 }
        }
        ParallelAnimation {
            NumberAnimation { target: cc; property: "detentShakeX"; to: -2; duration: 34 }
            NumberAnimation { target: cc; property: "detentShakeY"; to: 1; duration: 34 }
        }
        ParallelAnimation {
            NumberAnimation { target: cc; property: "detentShakeX"; to: 0; duration: 40 }
            NumberAnimation { target: cc; property: "detentShakeY"; to: 0; duration: 40 }
        }
    }

    onActiveMenuChanged: Runtime.controlCenterMenu = activeMenu
    Connections {
        target: Runtime
        function onControlCenterJump(menuId) {
            if (cc.open && menuId && menuId.length > 0) cc.openMenu(menuId);
        }
    }

    Behavior on layMatchX { enabled: cc._layAnimOn; NumberAnimation { duration: 360; easing.type: Easing.OutBack; easing.overshoot: 1.08 } }
    Behavior on layMatchY { enabled: cc._layAnimOn; NumberAnimation { duration: 360; easing.type: Easing.OutBack; easing.overshoot: 1.05 } }
    Behavior on layMatchRotZ { enabled: cc._layAnimOn; NumberAnimation { duration: 380; easing.type: Easing.OutBack; easing.overshoot: 1.12 } }
    Behavior on layMatchLenPx { enabled: cc._layAnimOn; NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
    Behavior on layMatchScale { enabled: cc._layAnimOn; NumberAnimation { duration: 300; easing.type: Easing.OutBack; easing.overshoot: 1.08 } }
    Behavior on layBoxX { enabled: cc._layAnimOn; NumberAnimation { duration: 360; easing.type: Easing.OutBack; easing.overshoot: 1.06 } }
    Behavior on layBoxYaw { enabled: cc._layAnimOn; NumberAnimation { duration: 340; easing.type: Easing.OutCubic } }
    Behavior on layMenuX { enabled: cc._layAnimOn; NumberAnimation { duration: 290; easing.type: Easing.OutCubic } }
    Behavior on layMenuY { enabled: cc._layAnimOn; NumberAnimation { duration: 290; easing.type: Easing.OutCubic } }
    Behavior on layMenuW { enabled: cc._layAnimOn; NumberAnimation { duration: 290; easing.type: Easing.OutCubic } }
    Behavior on layMenuH { enabled: cc._layAnimOn; NumberAnimation { duration: 290; easing.type: Easing.OutCubic } }
    Behavior on _swIdx { enabled: cc._layAnimOn; NumberAnimation { duration: 220; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
    Behavior on boxHoverTilt { enabled: cc.open && !Settings.motionReduced; NumberAnimation { duration: 190; easing.type: Easing.OutCubic } }

    Timer {
        id: snapReleaseTimer
        interval: 40
        repeat: false
        onTriggered: {
            cc._snapLayout = false;
            cc.updateMatchTip();
        }
    }

    function updateMatchTip() {
        if (!cc.visible || stage.width <= 0 || stage.height <= 0) return;
        _rawTip = stage.project(matchStick3d.tip.scenePosition);
    }

    readonly property var sections: [
        { id: "audio",     slot: 0, label: "AUDIO",     icon: "VOL" },
        { id: "network",   slot: 1, label: "NETWORK",   icon: "NET" },
        { id: "bluetooth", slot: 2, label: "BLUETOOTH", icon: "BT"  },
        { id: "focus",     slot: 3, label: "FOCUS",     icon: "NLT" },
        { id: "power",     slot: 4, label: "POWER",     icon: "PWR" },
        { id: "session",   slot: 5, label: "SESSION",   icon: "SYS" }
    ]

    function _slotForMenu(id) {
        for (var i = 0; i < sections.length; i++) if (sections[i].id === id) return sections[i].slot;
        return -1;
    }

    function _labelForMenu(id) {
        for (var i = 0; i < sections.length; i++) if (sections[i].id === id) return sections[i].label;
        return "MATCHBOX";
    }

    // ── dual-mode host service helpers ─────────────────────────────────
    PwObjectTracker {
        objects: !Runtime.isRyoku && Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
    }
    readonly property var sink: Runtime.hostAudio ? Runtime.hostAudio.sink : Pipewire.defaultAudioSink
    readonly property bool audioReady: !!(sink && sink.audio)
    readonly property bool audioMuted: audioReady ? !!sink.audio.muted : false
    readonly property real _rawAudioVol: audioReady ? Number(sink.audio.volume || 0) : 0
    property bool _volDragging: false
    property real _pendingVol: -1
    property real _dragDisplayVol: 0
    readonly property real audioVol: _volDragging ? _dragDisplayVol : (_pendingVol >= 0 ? _pendingVol : _rawAudioVol)
    readonly property int audioPct: Math.round(audioVol * 100)
    readonly property var audioOutputs: {
        if (!Runtime.hostAudio || !Runtime.hostAudio.outputs) return [];
        var list = Runtime.hostAudio.outputs;
        var alive = typeof Runtime.hostAudio.alive === "function" ? Runtime.hostAudio.alive : function(x) { return !!x; };
        var out = [];
        for (var i = 0; i < list.length; i++) if (alive(list[i])) out.push(list[i]);
        return out;
    }
    function _flushVolume() {
        if (!audioReady || _pendingVol < 0) return;
        var v = _pendingVol;
        if (Runtime.hostAudio && typeof Runtime.hostAudio.setNodeVolume === "function")
            Runtime.hostAudio.setNodeVolume(sink, v);
        else
            sink.audio.volume = v;
        if (!_volDragging) volClearTimer.restart();
    }
    function beginVolumeDrag() {
        _volDragging = true;
        _dragDisplayVol = audioVol;
        volClearTimer.stop();
    }
    function endVolumeDrag() {
        _volDragging = false;
        volFlushTimer.stop();
        _flushVolume();
    }
    function setVolume(v, immediate) {
        if (!audioReady) return;
        var clamped = Math.max(0, Math.min(1.5, v));
        if (Math.abs(clamped - _pendingVol) < 0.001 && Math.abs(clamped - _dragDisplayVol) < 0.001 && !immediate)
            return;
        _dragDisplayVol = clamped;
        _pendingVol = clamped;
        volClearTimer.stop();
        if (immediate) {
            volFlushTimer.stop();
            _flushVolume();
        } else if (!volFlushTimer.running) {
            volFlushTimer.start();
        }
    }
    Timer {
        id: volFlushTimer
        interval: 48
        repeat: false
        onTriggered: cc._flushVolume()
    }
    Timer {
        id: volClearTimer
        interval: 160
        repeat: false
        onTriggered: if (!cc._volDragging && !volFlushTimer.running) cc._pendingVol = -1
    }
    function toggleMute() {
        if (!audioReady) return;
        sink.audio.muted = !sink.audio.muted;
    }

    // Network
    readonly property bool hasNet: !!Runtime.hostNetwork
    readonly property bool wifiOn: Runtime.hostToggles ? !!Runtime.hostToggles.wifiOn
        : (hasNet ? !!Runtime.hostNetwork.wifiRadio : false)
    readonly property string activeSsid: hasNet ? String(Runtime.hostNetwork.activeSsid || "") : ""
    readonly property var wifiAps: {
        if (!hasNet || !Runtime.hostNetwork.accessPoints) return [];
        var raw = Runtime.hostNetwork.accessPoints;
        var out = [];
        var seen = {};
        for (var i = 0; i < raw.length && out.length < 7; i++) {
            var ap = raw[i];
            var ssid = ap && ap.ssid ? String(ap.ssid) : "";
            if (!ssid || seen[ssid]) continue;
            seen[ssid] = true;
            out.push(ap);
        }
        return out;
    }
    readonly property bool vpnActive: hasNet ? !!Runtime.hostNetwork.vpnActive : false
    function toggleWifi() {
        if (Runtime.hostToggles && typeof Runtime.hostToggles.toggleWifi === "function") Runtime.hostToggles.toggleWifi();
        else if (hasNet && typeof Runtime.hostNetwork.setWifiEnabled === "function") Runtime.hostNetwork.setWifiEnabled(!wifiOn);
    }

    // Bluetooth
    readonly property bool hasBt: !!Runtime.hostBluetooth
    readonly property bool btOn: Runtime.hostToggles ? !!Runtime.hostToggles.btOn
        : (hasBt ? !!Runtime.hostBluetooth.enabled : false)
    readonly property var btDevices: {
        if (!hasBt || !Runtime.hostBluetooth.devices) return [];
        var raw = Runtime.hostBluetooth.devices;
        var out = [];
        for (var i = 0; i < raw.length && out.length < 8; i++) if (raw[i]) out.push(raw[i]);
        return out;
    }
    readonly property int btConnectedCount: {
        var n = 0;
        for (var i = 0; i < btDevices.length; i++) if (btDevices[i].connected) n++;
        return n;
    }
    function toggleBt() {
        if (Runtime.hostToggles && typeof Runtime.hostToggles.toggleBt === "function") Runtime.hostToggles.toggleBt();
        else if (hasBt && typeof Runtime.hostBluetooth.toggle === "function") Runtime.hostBluetooth.toggle();
    }

    // Focus / Nightlight / Toggles
    readonly property bool nightOn: Runtime.hostNightlight ? !!Runtime.hostNightlight.on
        : (Runtime.hostToggles ? !!Runtime.hostToggles.nightOn : false)
    readonly property int nightTemp: Runtime.hostNightlight ? Number(Runtime.hostNightlight.temperature || 4000) : 4000
    readonly property bool dndOn: Runtime.hostToggles ? !!Runtime.hostToggles.dnd
        : (Runtime.hostNotifs ? !!Runtime.hostNotifs.dnd : false)
    readonly property bool awakeOn: Runtime.hostToggles ? !!Runtime.hostToggles.keepAwake : false
    readonly property bool gameOn: Runtime.hostToggles ? !!Runtime.hostToggles.gameMode : false

    // Battery / Power Profiles
    readonly property bool batPresent: Runtime.hostBattery ? !!Runtime.hostBattery.present
        : !!(UPower.displayDevice && UPower.displayDevice.isLaptopBattery)
    readonly property int batPct: Runtime.hostBattery ? Number(Runtime.hostBattery.pct || 0)
        : (UPower.displayDevice ? Math.round((UPower.displayDevice.percentage || 0) * 100) : 0)
    readonly property bool batCharging: Runtime.hostBattery ? !!Runtime.hostBattery.charging
        : (UPower.displayDevice ? UPower.displayDevice.state === UPowerDeviceState.Charging : false)
    readonly property real batRateW: Runtime.hostBattery ? Number(Runtime.hostBattery.rateW || 0) : 0
    readonly property var powerProfiles: (Runtime.hostPowerProfiles && Runtime.hostPowerProfiles.profiles)
        ? Runtime.hostPowerProfiles.profiles : []
    readonly property string activeProfile: Runtime.hostPowerProfiles
        ? String(Runtime.hostPowerProfiles.profile || "balanced") : "balanced"

    function _sectionStatus(id) {
        if (id === "audio") return audioMuted ? "MUTE" : (audioPct + "%");
        if (id === "network") return !wifiOn ? "OFF" : (activeSsid.length > 0 ? activeSsid : "ON");
        if (id === "bluetooth") return !btOn ? "OFF" : (btConnectedCount > 0 ? (btConnectedCount + " LINK") : "ON");
        if (id === "focus") {
            var tags = [];
            if (nightOn) tags.push("NLT");
            if (dndOn) tags.push("DND");
            if (awakeOn) tags.push("AWK");
            return tags.length > 0 ? tags.join("·") : "NORM";
        }
        if (id === "power") return batPresent ? (batPct + (batCharging ? "%+" : "%")) : activeProfile.toUpperCase().slice(0, 6);
        var nCnt = (Runtime.hostNotifs && Runtime.hostNotifs.inbox) ? Runtime.hostNotifs.inbox.length : 0;
        if (dndOn) return nCnt > 0 ? ("DND \u00B7 " + nCnt) : "DND";
        return nCnt > 0 ? (nCnt + (nCnt === 1 ? " ALERT" : " ALERTS")) : "QUIET";
    }

    function _sectionHot(id) {
        if (id === "audio") return audioMuted;
        if (id === "network") return wifiOn;
        if (id === "bluetooth") return btOn;
        if (id === "focus") return nightOn || dndOn || awakeOn || gameOn;
        if (id === "power") return batPresent && batPct <= 20 && !batCharging;
        if (id === "session") return !!(Runtime.hostNotifs && Runtime.hostNotifs.hasUnread);
        return false;
    }

    property bool _opened: false
    onOpenChanged: open ? openSeq() : closeSeq()
    Component.onCompleted: if (open && !_opened) openSeq()

    function openSeq() {
        if (_opened && !_closing) return;
        _opened = true;
        _closing = false;
        closeAnim.stop();
        returnAnim.stop();
        pullAnim.stop();
        restrikeAnim.stop();
        var initMenu = Runtime.controlCenterInitialMenu;
        Runtime.controlCenterInitialMenu = "";
        hoveredSlot = -1;
        matchStrike = 0;
        contentLayer.forceActiveFocus();

        if (initMenu && initMenu.length > 0 && _slotForMenu(initMenu) >= 0) {
            // keep lay* as declarative bindings — assigning them imperatively broke resize settle once already
            var slot = _slotForMenu(initMenu);
            _snapLayout = true;
            activeMenu = initMenu;
            pulledSlot = slot;
            _swIdx = slot;
            drawerOpen = 1;
            boxDrop = 1;
            matchOut = 1;
            matchLit = 1;
            menuReveal = 1;
            menuSlideX = 0;
            menuSlideY = 0;
            snapReleaseTimer.restart();
            if (Settings.motionReduced) {
                slideProg = 1; dimCov = 0.42;
            } else {
                slideAnimOnly.restart();
            }
            return;
        }

        activeMenu = "";
        pulledSlot = -1;
        matchOut = 0;
        matchLit = 0;
        boxDrop = 0;
        menuReveal = 0;
        drawerOpen = 0;
        if (Settings.motionReduced) {
            slideProg = 1; dimCov = 0.42; drawerOpen = 1;
        } else {
            openAnim.restart();
        }
    }

    function closeSeq() {
        if (_closing) return;
        _closing = true;
        _opened = false;
        openAnim.stop();
        slideAnimOnly.stop();
        pullAnim.stop();
        returnAnim.stop();
        restrikeAnim.stop();
        closeAnim.restart();
    }

    function openMenu(id) {
        var slot = _slotForMenu(id);
        if (slot < 0) return;
        if (activeMenu === id) return;
        var prevSlot = _activeSlot;
        var alreadyOut = activeMenu.length > 0;

        activeMenu = id;
        pulledSlot = slot;
        hoveredSlot = -1;
        _swIdx = slot;

        if (Settings.motionReduced) {
            drawerOpen = 1; boxDrop = 1; matchOut = 1; matchStrike = 0; matchLit = 1; menuReveal = 1; menuSlideX = 0; menuSlideY = 0;
            return;
        }

        if (alreadyOut) {
            // Directional menu glide + live flame-flick sparks as the match travels!
            menuSlideX = (slot > prevSlot) ? 20 : -20;
            menuSlideY = (slot % 2 === 0) ? -10 : 10;
            restrikeAnim.restart();
            menuSlideAnim.restart();
        } else {
            // First pull: snap layout targets without lag before pulling out from box!
            returnAnim.stop();
            menuReveal = 0;
            menuSlideX = 0;
            menuSlideY = 14;
            matchLit = 0;
            pullAnim.restart();
        }
    }

    function backHome() {
        if (activeMenu === "") {
            cc.closeRequested();
            return;
        }
        pullAnim.stop();
        restrikeAnim.stop();
        if (Settings.motionReduced) {
            activeMenu = ""; pulledSlot = -1; matchLit = 0; matchOut = 0; boxDrop = 0; menuReveal = 0;
            return;
        }
        returnAnim.restart();
    }

    SequentialAnimation {
        id: openAnim
        ParallelAnimation {
            NumberAnimation { target: cc; property: "dimCov"; to: 0.42; duration: 180; easing.type: Easing.OutQuad }
            NumberAnimation { target: cc; property: "slideProg"; to: 1; duration: 230; easing.type: Easing.OutCubic }
            SequentialAnimation {
                PauseAnimation { duration: 100 }
                NumberAnimation { target: cc; property: "drawerOpen"; to: 1; duration: 260; easing.type: Easing.OutBack; easing.overshoot: 1.15 }
            }
        }
    }

    ParallelAnimation {
        id: slideAnimOnly
        NumberAnimation { target: cc; property: "dimCov"; to: 0.42; duration: 160; easing.type: Easing.OutQuad }
        NumberAnimation { target: cc; property: "slideProg"; to: 1; duration: 200; easing.type: Easing.OutCubic }
    }

    SequentialAnimation {
        id: closeAnim
        ParallelAnimation {
            NumberAnimation { target: cc; property: "matchLit"; to: 0; duration: 60 }
            NumberAnimation { target: cc; property: "menuReveal"; to: 0; duration: 100 }
            NumberAnimation { target: cc; property: "slideProg"; to: 0; duration: 180; easing.type: Easing.InCubic }
            NumberAnimation { target: cc; property: "dimCov"; to: 0; duration: 160 }
        }
        ScriptAction { script: cc.exitFinished() }
    }

    SequentialAnimation {
        id: pullAnim
        // 1. Lift match out & slide box partway toward bottom
        ParallelAnimation {
            NumberAnimation { target: cc; property: "matchOut"; to: 0.55; duration: 170; easing.type: Easing.OutCubic }
            NumberAnimation { target: cc; property: "boxDrop"; to: 0.45; duration: 220; easing.type: Easing.InOutQuad }
        }
        // 2. Quick flick across the striker strip + directional spark burst!
        NumberAnimation { target: cc; property: "matchStrike"; to: 1.0; duration: 95; easing.type: Easing.OutQuad }
        ScriptAction {
            script: {
                cc.matchLit = 1;
                cc.updateMatchTip();
                sparks.burstArc(cc.matchTipPx.x, cc.matchTipPx.y, 24, -1.1, 1.5);
            }
        }
        // 3. Snap match into the left menu spine, tuck matchbox at bottom & reveal menu!
        ParallelAnimation {
            NumberAnimation { target: cc; property: "matchStrike"; to: 0; duration: 140; easing.type: Easing.OutBack; easing.overshoot: 1.1 }
            NumberAnimation { target: cc; property: "matchOut"; to: 1.0; duration: 240; easing.type: Easing.OutBack; easing.overshoot: 1.06 }
            NumberAnimation { target: cc; property: "boxDrop"; to: 1.0; duration: 280; easing.type: Easing.OutCubic }
            SequentialAnimation {
                PauseAnimation { duration: 90 }
                NumberAnimation { target: cc; property: "menuReveal"; to: 1.0; duration: 180; easing.type: Easing.OutQuad }
            }
        }
    }

    SequentialAnimation {
        id: restrikeAnim
        ScriptAction {
            script: {
                cc.updateMatchTip();
                sparks.burstArc(cc.matchTipPx.x + 4, cc.matchTipPx.y, 16, -0.9, 1.4);
            }
        }
        NumberAnimation { target: cc; property: "matchStrike"; to: 0.42; duration: 65; easing.type: Easing.OutQuad }
        NumberAnimation { target: cc; property: "matchStrike"; to: 0; duration: 130; easing.type: Easing.OutBack; easing.overshoot: 1.1 }
    }

    ParallelAnimation {
        id: menuSlideAnim
        NumberAnimation { target: cc; property: "menuSlideX"; to: 0; duration: 220; easing.type: Easing.OutBack; easing.overshoot: 1.08 }
        NumberAnimation { target: cc; property: "menuSlideY"; to: 0; duration: 200; easing.type: Easing.OutCubic }
    }

    SequentialAnimation {
        id: returnAnim
        ScriptAction {
            script: {
                cc.updateMatchTip();
                smokePuffs.burst(cc.matchTipPx.x, cc.matchTipPx.y, 8);
            }
        }
        ParallelAnimation {
            NumberAnimation { target: cc; property: "menuReveal"; to: 0; duration: 120; easing.type: Easing.InQuad }
            NumberAnimation { target: cc; property: "matchLit"; to: 0; duration: 80 }
            NumberAnimation { target: cc; property: "matchOut"; to: 0; duration: 240; easing.type: Easing.InCubic }
            NumberAnimation { target: cc; property: "boxDrop"; to: 0; duration: 280; easing.type: Easing.OutCubic }
        }
        ScriptAction {
            script: {
                cc.activeMenu = "";
                cc.pulledSlot = -1;
            }
        }
    }

    ScreenDoor {
        anchors.fill: parent
        coverage: cc.dimCov
        visible: cc.dimCov > 0
        pixel: 3
    }

    Item {
        id: contentLayer
        anchors.fill: parent
        focus: true
        Keys.onPressed: function(ev) {
            if (ev.key === Qt.Key_Escape) {
                if (cc.activeMenu.length > 0) cc.backHome();
                else cc.closeRequested();
                ev.accepted = true;
            } else if (ev.key === Qt.Key_Left || ev.key === Qt.Key_Backspace) {
                if (cc.activeMenu.length > 0) { cc.backHome(); ev.accepted = true; }
            } else if (ev.key >= Qt.Key_1 && ev.key <= Qt.Key_6) {
                var idx = ev.key - Qt.Key_1;
                if (idx >= 0 && idx < cc.sections.length) {
                    cc.openMenu(cc.sections[idx].id);
                    ev.accepted = true;
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: function(m) {
                if (m.x < panel.x) cc.closeRequested();
            }
        }

        Item {
            id: panel
            width: cc.panelW
            height: parent.height
            x: parent.width - Math.round(cc.slideProg * width)
            y: 0

            Rectangle {
                x: -8; y: 0
                width: 8; height: parent.height
                color: Pyro.ink
            }

            CharMesh {
                anchors.fill: parent
                cellSize: 44
                seed: 17.3
                lightAt: cc.matchLit > 0.2
                    ? Qt.point(cc.matchTipPx.x, cc.matchTipPx.y)
                    : Qt.point(width * 0.5, 220)
                lightReach: cc.matchLit > 0.2 ? 420 : 320
                heat: cc.matchLit > 0.2 ? (0.72 + cc.flameFlick * 0.22) : 0.26
            }

            Rectangle {
                x: 0; y: 0
                width: Pyro.stroke; height: parent.height
                color: Pyro.ink
                z: 20
            }

            Item {
                id: topHeader
                anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: 18; rightMargin: 16; topMargin: 16 }
                height: 44
                z: 10

                // Home title
                Column {
                    visible: cc.activeMenu === ""
                    anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                    spacing: 1
                    Label {
                        voice: "display"
                        size: 24
                        color: Pyro.bone
                        text: "Matchbox"
                    }
                    Label {
                        voice: "mono"
                        size: 10
                        color: Pyro.ash
                        text: "6 matches ready  \u00B7  pick one"
                    }
                }

                // Menu quick-switch match strip (visible when a match is pulled out)
                Row {
                    visible: cc.activeMenu !== ""
                    anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                    spacing: 5

                    Item {
                        width: 48; height: 28
                        BoneSlab {
                            anchors.fill: parent
                            small: true
                            hovered: backHover.hovered
                            pressed: backTap.pressed
                            fill: backHover.hovered ? Pyro.ember : Pyro.char2
                            Label {
                                anchors.centerIn: parent
                                voice: "mono"
                                size: 11
                                color: backHover.hovered ? Pyro.bone : Pyro.core
                                text: "\u2190 BOX"
                            }
                        }
                        HoverHandler { id: backHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler { id: backTap; onTapped: cc.backHome() }
                    }

                    Rectangle { width: 2; height: 18; anchors.verticalCenter: parent.verticalCenter; color: Pyro.ink }

                    // Unified gliding switcher strip (single continuous ember slab travels behind active icon)
                    Item {
                        id: swStrip
                        width: 6 * 42 + 5 * 5
                        height: 28

                        // Gliding ember active slab
                        BoneSlab {
                            x: Math.round(cc._swIdx * 47)
                            y: 0
                            width: 42; height: 28
                            small: true
                            selected: true
                            fill: Pyro.ember
                            z: 0
                        }

                        Row {
                            spacing: 5
                            z: 1
                            Repeater {
                                model: cc.sections
                                delegate: Item {
                                    id: swChip
                                    required property var modelData
                                    required property int index
                                    readonly property bool cur: cc.activeMenu === modelData.id
                                    readonly property color headCol: index === 0 ? Pyro.ember
                                        : (index === 1 ? Pyro.flame
                                        : (index === 2 ? Pyro.blood
                                        : (index === 3 ? Pyro.core
                                        : (index === 4 ? Pyro.ember : Pyro.blood))))
                                    width: 42; height: 28

                                    Chamfer {
                                        visible: !swChip.cur
                                        anchors.fill: parent
                                        cut: 4
                                        fill: swHover.hovered ? Pyro.char3 : Pyro.char2
                                        strokeColor: Pyro.ink; strokeW: 2
                                    }
                                    Rectangle {
                                        anchors { top: parent.top; horizontalCenter: parent.horizontalCenter; topMargin: 3 }
                                        width: 10; height: 3
                                        color: swChip.cur ? Pyro.hot : swChip.headCol
                                    }
                                    Label {
                                        anchors { centerIn: parent; verticalCenterOffset: 2 }
                                        voice: "mono"
                                        size: 9
                                        color: swChip.cur ? Pyro.bone : (swHover.hovered ? Pyro.bone2 : Pyro.ash)
                                        text: swChip.modelData.icon
                                    }
                                    HoverHandler { id: swHover; cursorShape: Qt.PointingHandCursor }
                                    TapHandler { id: swTap; onTapped: cc.openMenu(swChip.modelData.id) }
                                }
                            }
                        }
                    }
                }

                Item {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    width: 28; height: 28
                    BoneSlab {
                        anchors.fill: parent
                        small: true
                        hovered: xHover.hovered
                        pressed: xTap.pressed
                        fill: xHover.hovered ? Pyro.ember : Pyro.char2
                        Label {
                            anchors.centerIn: parent
                            voice: "mono"
                            size: 12
                            color: xHover.hovered ? Pyro.bone : Pyro.ash
                            text: "\u00D7"
                        }
                    }
                    HoverHandler { id: xHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { id: xTap; onTapped: cc.closeRequested() }
                }
            }

            Rectangle {
                id: topRule
                anchors { left: parent.left; right: parent.right; top: topHeader.bottom; leftMargin: 18; rightMargin: 16; topMargin: 8 }
                height: 2
                color: Pyro.ink
                z: 10
            }

            Ps2Stage {
                id: stage
                anchors.fill: parent
                pixel: Settings.stagePixel
                camera.position: Qt.vector3d(0, 0, 440)
                camera.fieldOfView: 28
                z: 4

                Node {
                    id: boxRig
                    // Compute exact unit-scaled hero size so the open matchbox sits cleanly
                    // between topRule and homeLayer at any monitor height, then drops to the
                    // bottom edge with only its head peeking above the screen bottom during menus.
                    readonly property real topEdgeY: topRule.y + topRule.height
                    readonly property real availHeroPx: Math.max(180, homeLayer.y - topEdgeY - 28)
                    readonly property real heroScale: Math.max(0.42, Math.min(0.95, (Math.min(availHeroPx * 0.80, 400) * cc.upp) / 112))
                    readonly property real tuckScale: Math.max(0.56, Math.min(0.76, (92 * cc.upp) / 34))
                    readonly property real curScale: heroScale + (tuckScale - heroScale) * cc.boxDrop
                    readonly property real heroY: (topEdgeY + homeLayer.y) * 0.5 + (14 * heroScale) / Math.max(0.01, cc.upp)
                    readonly property real tuckedY: panel.height - 74 + (66 * tuckScale) / Math.max(0.01, cc.upp)
                    readonly property real curBoxX: panel.width * 0.5 + (cc.layBoxX - panel.width * 0.5) * cc.boxDrop
                    readonly property point homePt: Qt.point(curBoxX, heroY + (tuckedY - heroY) * cc.boxDrop)
                    position: cc.px2u(homePt.x, homePt.y)
                    eulerRotation: Qt.vector3d(
                        14 + cc.boxDrop * 4,
                        -18 + cc.boxHoverTilt * (1 - cc.boxDrop) + (cc.layBoxYaw + 18) * cc.boxDrop,
                        -4 + cc.boxDrop * 3
                    )
                    scale: Qt.vector3d(curScale, curScale, curScale)

                    Matchbox {
                        id: matchbox3d
                        ink: stage.ink
                        drawerOpen: cc.drawerOpen
                        flame: cc.matchLit
                        highlightSlot: cc.hoveredSlot
                        pulledSlot: cc.pulledSlot
                        lightPos: matchRig.scenePosition
                    }
                }

                Node {
                    id: matchRig
                    visible: cc.pulledSlot >= 0 || cc.matchOut > 0.01
                    // Start inside open matchbox, strike right across striker wall, then glide
                    // continuously to each menu's bespoke resting position & angle!
                    readonly property real startX: panel.width * 0.5
                    readonly property real startY: boxRig.heroY - (26 * boxRig.heroScale) / Math.max(0.01, cc.upp)
                    readonly property real curX: startX + (cc.layMatchX - startX) * cc.matchOut + cc.matchStrike * 38
                    readonly property real curY: startY + (cc.layMatchY - startY) * cc.matchOut - Math.sin(cc.matchOut * Math.PI) * 32 - cc.matchStrike * 14
                    readonly property real curScale: 0.62 + (cc.layMatchScale - 0.62) * cc.matchOut
                    readonly property real stickLenUnits: Math.max(36, (cc.layMatchLenPx * cc.upp) / Math.max(0.3, curScale))
                    position: cc.px2u(curX, curY)
                    eulerRotation: Qt.vector3d(
                        6,
                        16 - cc.matchStrike * 26,
                        (1 - cc.matchOut) * 18 + cc.layMatchRotZ * cc.matchOut - cc.matchStrike * 22
                    )
                    scale: Qt.vector3d(curScale, curScale, curScale)

                    MatchStick {
                        id: matchStick3d
                        ink: stage.ink
                        lit: cc.matchLit
                        heat: cc.flameFlick
                        length: matchRig.stickLenUnits
                        lightPos: Qt.vector3d(0, 120, 40)
                        lightPower: 0.4 + cc.matchLit * 1.1
                    }
                }
            }

            FrameAnimation {
                running: cc.visible && cc.open && (cc.matchOut > 0.01 || cc.matchLit > 0.01 || cc.boxDrop > 0.01) && !Settings.motionReduced
                onTriggered: cc.updateMatchTip()
            }
            Timer {
                interval: Pyro.pixelFrameMs
                repeat: true
                running: cc.visible && cc.open && cc.matchLit > 0.1 && !Settings.motionReduced
                onTriggered: cc.flameFlick = 0.4 + Math.random() * 0.6
            }

            // Live stepped RetroFire perched right on top of the pulled-out 3D match head!
            RetroFire {
                visible: cc.matchLit > 0.05
                running: cc.visible && visible && !Settings.motionReduced
                z: 8
                width: 48
                height: 92
                x: Math.round(cc.matchTipPx.x - width * 0.5)
                y: Math.round(cc.matchTipPx.y - height + 10)
                pixel: 3
                intensity: 0.55 + cc.matchLit * 0.85
                spread: 0.36
                seed: 0.83
            }

            PixelParticles {
                id: sparks
                anchors.fill: parent
                kind: "sparks"
                z: 12
            }

            PixelParticles {
                id: smokePuffs
                anchors.fill: parent
                kind: "smoke"
                z: 11
            }

            // ── HOME VIEW: 6 Matchbox Component Cards + Quick Vol Bar ──
            Item {
                id: homeLayer
                visible: cc.activeMenu === "" && cc.boxDrop < 0.75
                anchors {
                    left: parent.left; right: parent.right; bottom: parent.bottom
                    leftMargin: 18; rightMargin: 16; bottomMargin: 22 + Math.round(-cc.boxDrop * 40)
                }
                height: homeCol.implicitHeight
                z: 9

                Column {
                    id: homeCol
                    width: parent.width
                    spacing: 10

                    // 2x3 chamfered match-card grid with single unified gliding focus frame
                    Item {
                        id: homeGridWrap
                        width: parent.width
                        height: 68 * 3 + 10 * 2
                        readonly property real cellW: Math.floor((width - 10) / 2)
                        property real hovX: 0
                        property real hovY: 0
                        onVisibleChanged: if (!visible) cc.hoveredSlot = -1
                        Connections {
                            target: cc
                            function onHoveredSlotChanged() {
                                if (cc.hoveredSlot >= 0) {
                                    homeGridWrap.hovX = (cc.hoveredSlot % 2) * (homeGridWrap.cellW + 10);
                                    homeGridWrap.hovY = Math.floor(cc.hoveredSlot / 2) * (68 + 10);
                                }
                            }
                        }
                        Behavior on hovX { enabled: cc.open && !Settings.motionReduced; NumberAnimation { duration: 155; easing.type: Easing.OutBack; easing.overshoot: 1.12 } }
                        Behavior on hovY { enabled: cc.open && !Settings.motionReduced; NumberAnimation { duration: 155; easing.type: Easing.OutBack; easing.overshoot: 1.12 } }

                        Chamfer {
                            visible: cc.hoveredSlot >= 0
                            x: Math.round(homeGridWrap.hovX) - 2
                            y: Math.round(homeGridWrap.hovY) - 2
                            width: homeGridWrap.cellW + 4
                            height: 72
                            cut: 6; fill: "transparent"; strokeColor: Pyro.core; strokeW: 2
                            z: 3
                        }

                        Grid {
                            width: parent.width
                            columns: 2
                            rowSpacing: 10
                            columnSpacing: 10

                            Repeater {
                                model: cc.sections
                                delegate: Item {
                                    id: card
                                    required property var modelData
                                    required property int index
                                    readonly property bool isHot: cc._sectionHot(modelData.id)
                                    readonly property bool isHov: cardHover.hovered

                                    width: homeGridWrap.cellW
                                    height: 68

                                    BoneSlab {
                                        id: cardSlab
                                        anchors.fill: parent
                                        small: true
                                        hovered: card.isHov
                                        pressed: cardTap.pressed
                                        selected: card.isHot && card.modelData.id !== "audio" && card.modelData.id !== "power"
                                        fill: selected ? Pyro.ember : (card.isHov ? Pyro.char2 : Pyro.char1)
                                        strokeColor: Pyro.ink

                                        Column {
                                            anchors {
                                                left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter
                                                leftMargin: 12; rightMargin: 10
                                            }
                                            spacing: 4

                                            Row {
                                                width: parent.width
                                                spacing: 6

                                                Rectangle {
                                                    width: 8; height: 8
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    color: cardSlab.selected ? Pyro.core : (card.isHot ? Pyro.ember : Pyro.smoke)
                                                    border.color: Pyro.ink; border.width: 1
                                                }

                                                Label {
                                                    width: parent.width - 30
                                                    voice: "label"
                                                    size: 12
                                                    color: Pyro.bone
                                                    text: card.modelData.label
                                                }

                                                Label {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    voice: "mono"
                                                    size: 11
                                                    color: cardSlab.selected ? Pyro.core : Pyro.flame
                                                    text: "\u25B8"
                                                }
                                            }

                                            Label {
                                                width: parent.width
                                                voice: "mono"
                                                size: 11
                                                color: cardSlab.selected ? Pyro.hot : (card.isHot ? Pyro.flame : Pyro.ash)
                                                text: cc._sectionStatus(card.modelData.id)
                                            }
                                        }
                                    }

                                    HoverHandler {
                                        id: cardHover
                                        cursorShape: Qt.PointingHandCursor
                                        onHoveredChanged: {
                                            if (hovered) {
                                                cc.hoveredSlot = card.modelData.slot;
                                                cc.boxHoverTilt = (card.modelData.slot - 2.5) * 4.5;
                                            } else if (cc.hoveredSlot === card.modelData.slot) {
                                                cc.hoveredSlot = -1;
                                                cc.boxHoverTilt = 0;
                                            }
                                        }
                                    }
                                    TapHandler {
                                        id: cardTap
                                        onTapped: cc.openMenu(card.modelData.id)
                                    }
                                }
                            }
                        }
                    }

                    // Compact quick master volume strip on home view
                    Item {
                        id: homeVolStrip
                        width: parent.width
                        height: 36
                        transform: Translate { x: Math.round(cc.detentShakeX * 0.7); y: Math.round(cc.detentShakeY * 0.5) }

                        Chamfer {
                            x: 3; y: 3; width: parent.width - 3; height: parent.height - 3
                            cut: 5; fill: Pyro.ink; strokeW: 0
                        }
                        Chamfer {
                            width: parent.width - 3; height: parent.height - 3
                            cut: 5; fill: Pyro.char0; strokeColor: Pyro.ink; strokeW: 2
                        }

                        Row {
                            anchors { fill: parent; leftMargin: 10; rightMargin: 10; bottomMargin: 3 }
                            spacing: 8

                            Label {
                                anchors.verticalCenter: parent.verticalCenter
                                voice: "mono"; size: 11
                                color: cc.audioMuted ? Pyro.smoke : Pyro.core
                                text: cc.audioMuted ? "MUTE" : (cc.audioPct + "%")
                                width: 38
                            }

                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 3
                                Repeater {
                                    model: 12
                                    delegate: Rectangle {
                                        required property int index
                                        readonly property real thr: (index + 1) * (1.5 / 12) - 0.04
                                        readonly property bool on: !cc.audioMuted && cc.audioVol >= thr
                                        width: Math.floor((homeCol.width - 98) / 12) - 2
                                        height: index === 7 ? 18 : 14
                                        anchors.verticalCenter: parent.verticalCenter
                                        border.width: 1; border.color: index === 7 ? Pyro.flame : Pyro.ink
                                        color: !on ? Pyro.char2
                                            : (index < 3 ? Pyro.blood
                                            : (index < 6 ? Pyro.ember
                                            : (index < 8 ? Pyro.flame
                                            : (index < 10 ? Pyro.core : Pyro.hot))))
                                    }
                                }
                            }
                        }

                        MouseArea {
                            id: homeVolMouse
                            anchors { fill: parent; leftMargin: 50; rightMargin: 10 }
                            cursorShape: Qt.PointingHandCursor
                            property bool boostUnlocked: false
                            property bool detentBumped: false
                            property bool wheelBoostUnlocked: false
                            Timer {
                                id: homeWheelUnlock
                                interval: 320
                                onTriggered: if (cc.audioVol >= 0.995) homeVolMouse.wheelBoostUnlocked = true
                            }
                            function setFromX(mx) {
                                var raw = Math.round(Math.max(0, Math.min(1, mx / Math.max(1, width))) * 30) * 0.05;
                                if (!boostUnlocked && raw > 1.0) {
                                    raw = 1.0;
                                    if (!detentBumped) {
                                        detentBumped = true;
                                        cc.shakeDetent();
                                    }
                                } else if (raw < 0.95) {
                                    detentBumped = false;
                                }
                                cc.setVolume(raw, false);
                            }
                            onPressed: function(m) {
                                boostUnlocked = (cc.audioVol >= 0.995);
                                detentBumped = false;
                                cc.beginVolumeDrag();
                                setFromX(m.x);
                            }
                            onPositionChanged: function(m) { if (pressed) setFromX(m.x); }
                            onReleased: { detentBumped = false; cc.endVolumeDrag(); }
                            onCanceled: { detentBumped = false; cc.endVolumeDrag(); }
                            onWheel: function(w) {
                                var delta = w.angleDelta.y > 0 ? 0.05 : -0.05;
                                if (delta > 0) {
                                    if (cc.audioVol < 0.995) {
                                        wheelBoostUnlocked = false;
                                        cc.setVolume(Math.min(1.0, cc.audioVol + delta), false);
                                    } else if (wheelBoostUnlocked) {
                                        cc.setVolume(cc.audioVol + delta, false);
                                    } else {
                                        cc.shakeDetent();
                                        homeWheelUnlock.restart();
                                    }
                                } else {
                                    if (cc.audioVol <= 1.005) wheelBoostUnlocked = false;
                                    cc.setVolume(cc.audioVol + delta, false);
                                }
                            }
                        }
                    }

                    // Bottom session quick actions strip
                    Row {
                        width: parent.width
                        spacing: 8
                        Repeater {
                            model: [
                                { id: "lock", label: "LOCK" },
                                { id: "suspend", label: "SLEEP" },
                                { id: "settings", label: "SETTINGS" }
                            ]
                            delegate: Item {
                                id: qAct
                                required property var modelData
                                width: Math.floor((homeCol.width - 16) / 3)
                                height: 32
                                BoneSlab {
                                    anchors.fill: parent
                                    small: true
                                    hovered: qHover.hovered
                                    pressed: qTap.pressed
                                    fill: qHover.hovered ? Pyro.ember : Pyro.char2
                                    Label {
                                        anchors.centerIn: parent
                                        voice: "mono"; size: 10
                                        color: qHover.hovered ? Pyro.bone : Pyro.bone2
                                        text: qAct.modelData.label
                                    }
                                }
                                HoverHandler { id: qHover; cursorShape: Qt.PointingHandCursor }
                                TapHandler {
                                    id: qTap
                                    onTapped: {
                                        if (qAct.modelData.id === "settings") {
                                            cc.closeRequested();
                                            Runtime.toggleSettings(cc.targetScreen);
                                        } else if (Runtime.hostSessionActions && typeof Runtime.hostSessionActions.run === "function") {
                                            cc.closeRequested();
                                            Runtime.hostSessionActions.run(qAct.modelData.id);
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ── MENU VIEW: Bespoke morphing console bay choreographed around the match ──
            Item {
                id: menuPane
                visible: cc.activeMenu !== "" && cc.menuReveal > 0.05
                x: Math.round(cc.layMenuX + cc.menuSlideX + (1 - cc.menuReveal) * 20 + cc.detentShakeX)
                y: Math.round(cc.layMenuY + cc.menuSlideY + cc.detentShakeY)
                width: Math.max(120, Math.round(cc.layMenuW))
                height: Math.max(120, Math.round(cc.layMenuH))
                z: 9

                Flickable {
                    id: menuFlick
                    anchors.fill: parent
                    clip: true
                    contentWidth: width
                    interactive: cc.activeMenu !== "session"
                    contentHeight: cc.activeMenu === "session" ? menuFlick.height : Math.max(
                        audioView.visible ? audioView.implicitHeight : 0,
                        netView.visible ? netView.implicitHeight : 0,
                        btView.visible ? btView.implicitHeight : 0,
                        focusView.visible ? focusView.implicitHeight : 0,
                        powerView.visible ? powerView.implicitHeight : 0,
                        0
                    ) + 12
                    boundsBehavior: Flickable.StopAtBounds

                    CcAudio {
                        id: audioView
                        visible: cc.activeMenu === "audio"
                        width: menuFlick.width
                        panelHost: cc
                    }
                    CcNetwork {
                        id: netView
                        visible: cc.activeMenu === "network"
                        width: menuFlick.width
                        panelHost: cc
                    }
                    CcBluetooth {
                        id: btView
                        visible: cc.activeMenu === "bluetooth"
                        width: menuFlick.width
                        panelHost: cc
                    }
                    CcFocus {
                        id: focusView
                        visible: cc.activeMenu === "focus"
                        width: menuFlick.width
                        panelHost: cc
                    }
                    CcPower {
                        id: powerView
                        visible: cc.activeMenu === "power"
                        width: menuFlick.width
                        panelHost: cc
                    }
                    CcSession {
                        id: sessionView
                        visible: cc.activeMenu === "session"
                        width: menuFlick.width
                        height: menuFlick.height
                        panelHost: cc
                    }
                }
            }
        }
    }
}
