/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick3D
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../props"
import "../../services"

// Pyromaniac Overview: char-mesh floor, central 3D lighter tilted on the desk
// with live pixel flame, workspace windows scattered on a loose ring around it.
// The lighter yaws & pitches toward the hovered/selected card, which ignites a
// pixel fire frame. Windows drop in (OutBounce), exit via Bayer dither dissolve.
Item {
    id: root

    property bool open: false
    property string outputName: ""
    property bool previewMode: false
    // Optional mock windows/workspaces for offscreen harnesses
    property var mockWorkspaces: null
    property var mockWindows: null
    signal closeRequested()
    signal closed()

    readonly property var workspaces: {
        if (mockWorkspaces) return mockWorkspaces;
        const list = WmBridge.workspacesOn(outputName);
        if (list.length > 0) return list;
        return [{ id: "1", name: "1", index: 1, output: outputName, active: true, windows: 0, urgent: false }];
    }

    property string activeWsId: ""
    readonly property var currentWs: {
        const list = workspaces;
        for (let i = 0; i < list.length; ++i) {
            if (activeWsId.length > 0 && String(list[i].id) === activeWsId) return list[i];
        }
        for (let i = 0; i < list.length; ++i) {
            if (list[i].active) return list[i];
        }
        return list.length > 0 ? list[0] : null;
    }

    property string filter: ""

    readonly property var allWindows: {
        if (mockWindows) return mockWindows;
        if (!currentWs) return [];
        return WmBridge.windowsOn(currentWs.id);
    }

    readonly property var windows: {
        const q = filter.trim().toLowerCase();
        if (q.length === 0) return allWindows;
        return allWindows.filter(function(w) {
            return String(w.title || "").toLowerCase().indexOf(q) >= 0
                || String(w.appId || "").toLowerCase().indexOf(q) >= 0;
        });
    }

    property int selectedIndex: 0
    property bool _closing: false
    property bool _choosing: false
    property real dissolveProg: 0
    property real lighterIn: 0
    property real lid: 0
    property real flame: 0
    property real dropProg: 0
    property real wsDissolve: 1

    onWindowsChanged: {
        if (selectedIndex >= windows.length) selectedIndex = Math.max(0, windows.length - 1);
    }

    // Ring placement around the central lighter (guarantees a wide clear zone in the middle)
    function cardLayout(idx, total) {
        const w = root.width, h = root.height;
        const cx = w * 0.5, cy = h * 0.48;
        const count = Math.max(1, total);
        const cardW = count <= 4 ? Math.round(Math.min(410, w * 0.225))
                    : count <= 6 ? Math.round(Math.min(340, w * 0.185))
                    : Math.round(Math.min(290, w * 0.16));
        const cardH = Math.round(cardW * 0.58);
        const tilts = [-3.0, 2.5, -2.2, 3.0, -2.4, 2.1, -1.8, 2.8];
        const tilt = tilts[idx % tilts.length];

        if (count === 1) {
            return { x: Math.round(cx + w * 0.28 - cardW / 2), y: Math.round(cy - cardH * 0.85), w: cardW, h: cardH, tilt: -2.2 };
        }
        if (count === 2) {
            const side = idx === 0 ? -1 : 1;
            return { x: Math.round(cx + side * w * 0.30 - cardW / 2), y: Math.round(cy + side * 14 - cardH / 2), w: cardW, h: cardH, tilt: side * 2.5 };
        }
        if (count === 5) {
            // Balanced 5-card desk scatter leaving a generous clear well around the central lighter + ashtray
            const slots = [
                { fx: 0.16, fy: 0.25 },
                { fx: 0.50, fy: 0.18 },
                { fx: 0.84, fy: 0.26 },
                { fx: 0.84, fy: 0.75 },
                { fx: 0.15, fy: 0.75 }
            ];
            const sl = slots[idx];
            return {
                x: Math.max(24, Math.min(w - cardW - 24, Math.round(w * sl.fx - cardW / 2))),
                y: Math.max(72, Math.min(h - cardH - 104, Math.round(h * sl.fy - cardH / 2))),
                w: cardW,
                h: cardH,
                tilt: tilt
            };
        }
        // Loose ring keeping the center lighter completely clear
        const startAng = -Math.PI * 0.82;
        const ang = startAng + (idx / count) * Math.PI * 2;
        const rx = Math.min(w * 0.37, w * 0.5 - cardW * 0.55 - 24);
        const ry = Math.min(h * 0.32, h * 0.44 - cardH * 0.55 - 28);
        const jx = ((idx * 37) % 15) - 7;
        const jy = ((idx * 53) % 13) - 6;
        const x = Math.round(cx + Math.cos(ang) * rx - cardW / 2 + jx);
        const y = Math.round(cy + Math.sin(ang) * ry - cardH / 2 + jy);
        return {
            x: Math.max(24, Math.min(w - cardW - 24, x)),
            y: Math.max(72, Math.min(h - cardH - 104, y)),
            w: cardW,
            h: cardH,
            tilt: tilt
        };
    }

    // Target aim vector from center toward selected window card
    readonly property point aimPoint: {
        if (windows.length === 0 || selectedIndex < 0 || selectedIndex >= windows.length)
            return Qt.point(root.width * 0.5, root.height * 0.47);
        const c = cardLayout(selectedIndex, windows.length);
        return Qt.point(c.x + c.w * 0.5, c.y + c.h * 0.5);
    }
    readonly property real aimDx: (aimPoint.x - root.width * 0.5) / Math.max(1, root.width * 0.5)
    readonly property real aimDy: (aimPoint.y - root.height * 0.47) / Math.max(1, root.height * 0.5)

    // ── keyboard navigation + type-to-filter ───────────────────────────
    focus: !previewMode
    Keys.onPressed: function(ev) {
        if (ev.key === Qt.Key_Escape) {
            if (root.filter.length > 0) root.filter = "";
            else root.closeRequested();
            ev.accepted = true;
        } else if (ev.key === Qt.Key_Backspace) {
            if (root.filter.length > 0) root.filter = root.filter.slice(0, -1);
            ev.accepted = true;
        } else if (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter) {
            if (root.windows.length > 0) root.activateWindow(root.selectedIndex);
            else root.closeRequested();
            ev.accepted = true;
        } else if (ev.key === Qt.Key_Right || ev.key === Qt.Key_Tab || ev.key === Qt.Key_Down) {
            if (root.windows.length > 0) root.selectedIndex = (root.selectedIndex + 1) % root.windows.length;
            ev.accepted = true;
        } else if (ev.key === Qt.Key_Left || ev.key === Qt.Key_Backtab || ev.key === Qt.Key_Up) {
            if (root.windows.length > 0) root.selectedIndex = (root.selectedIndex - 1 + root.windows.length) % root.windows.length;
            ev.accepted = true;
        } else if (root.filter.length === 0 && ev.key >= Qt.Key_1 && ev.key <= Qt.Key_9 && !(ev.modifiers & Qt.ControlModifier)) {
            const targetIdx = ev.key - Qt.Key_1;
            if (targetIdx < root.workspaces.length) root.switchWorkspace(root.workspaces[targetIdx]);
            ev.accepted = true;
        } else if (ev.text && ev.text.length === 1 && ev.text.charCodeAt(0) >= 32 && !(ev.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
            root.filter += ev.text;
            root.selectedIndex = 0;
            ev.accepted = true;
        }
    }

    function activateWindow(idx) {
        if (_choosing || idx < 0 || idx >= windows.length) return;
        selectedIndex = idx;
        _choosing = true;
        chooseTimer.winId = windows[idx].id;
        chooseTimer.start();
    }

    function closeCardWindow(idx) {
        if (idx < 0 || idx >= windows.length) return;
        if (!previewMode) WmBridge.closeWindow(windows[idx].id);
    }

    function switchWorkspace(ws) {
        if (!ws) return;
        activeWsId = String(ws.id);
        selectedIndex = 0;
        if (!previewMode) WmBridge.focusWorkspace(ws);
        if (!Settings.motionReduced) wsSwapAnim.restart();
    }

    Timer {
        id: chooseTimer
        property string winId: ""
        interval: Pyro.snap
        onTriggered: {
            if (!root.previewMode && winId.length > 0) WmBridge.focusWindow(winId);
            root.closeRequested();
        }
    }

    // ── open / close choreography ──────────────────────────────────────
    onOpenChanged: open ? openSeq() : closeSeq()
    Component.onCompleted: if (open) openSeq()

    function openSeq() {
        _closing = false;
        _choosing = false;
        activeWsId = "";
        filter = "";
        selectedIndex = 0;
        closeAnim.stop();
        if (!previewMode) root.forceActiveFocus();
        if (Settings.motionReduced) {
            dissolveProg = 1; lighterIn = 1; lid = 1; flame = 1; dropProg = 1;
        } else {
            openAnim.restart();
        }
    }

    function closeSeq() {
        if (_closing) return;
        _closing = true;
        openAnim.stop();
        closeAnim.restart();
    }

    SequentialAnimation {
        id: openAnim
        ScriptAction { script: { root.dissolveProg = 0; root.lighterIn = 0; root.lid = 0; root.flame = 0; root.dropProg = 0; } }
        ParallelAnimation {
            NumberAnimation { target: root; property: "dissolveProg"; to: 1; duration: Pyro.dissolve; easing.type: Easing.OutQuad }
            NumberAnimation { target: root; property: "lighterIn"; to: 1; duration: 360; easing.type: Easing.OutBack; easing.overshoot: 1.3 }
            SequentialAnimation {
                PauseAnimation { duration: 110 }
                NumberAnimation { target: root; property: "dropProg"; to: 1; duration: Pyro.drop; easing.type: Easing.OutBounce }
            }
            SequentialAnimation {
                PauseAnimation { duration: 180 }
                NumberAnimation { target: root; property: "lid"; to: 1; duration: 160; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
                NumberAnimation { target: root; property: "flame"; to: 1; duration: 120; easing.type: Easing.OutQuad }
            }
        }
    }

    SequentialAnimation {
        id: closeAnim
        ParallelAnimation {
            NumberAnimation { target: root; property: "lid"; to: 0; duration: Settings.motionReduced ? 1 : 120; easing.type: Easing.InQuad }
            NumberAnimation { target: root; property: "flame"; to: 0; duration: 1 }
            NumberAnimation { target: root; property: "dissolveProg"; to: 0; duration: Settings.motionReduced ? 1 : Pyro.dissolve; easing.type: Easing.InQuad }
        }
        ScriptAction { script: root.closed() }
    }

    SequentialAnimation {
        id: wsSwapAnim
        NumberAnimation { target: root; property: "wsDissolve"; to: 0.15; duration: 90 }
        NumberAnimation { target: root; property: "wsDissolve"; to: 1.0; duration: 160 }
    }

    // ── main scene wrapped in Bayer dither Dissolve ────────────────────
    Item {
        id: stageContent
        anchors.fill: parent

        // Char mesh floor lit from the central flame (tilts slightly toward aim)
        CharMesh {
            anchors.fill: parent
            cellSize: 52
            seed: 11.4
            lightAt: Qt.point(root.width * 0.5 + root.aimDx * 90, root.height * 0.47 + root.aimDy * 65)
            lightReach: Math.max(width, height) * 0.62
            heat: 0.78 * root.flame
        }

        // Click empty floor to close, scroll wheel to switch workspace
        MouseArea {
            anchors.fill: parent
            enabled: !root.previewMode
            onClicked: root.closeRequested()
            onWheel: function(w) {
                const list = root.workspaces;
                if (list.length <= 1) return;
                let cur = 0;
                for (let i = 0; i < list.length; ++i) {
                    if (root.currentWs && list[i].id === root.currentWs.id) { cur = i; break; }
                }
                const next = (cur + (w.angleDelta.y < 0 ? 1 : -1) + list.length) % list.length;
                root.switchWorkspace(list[next]);
            }
        }

        // Header label (top-left)
        Row {
            anchors { left: parent.left; top: parent.top; leftMargin: Pyro.s6; topMargin: Pyro.s5 }
            spacing: Pyro.s4

            Label {
                id: deskHeading
                voice: "display"
                size: 36
                color: Pyro.bone
                text: "Desk " + (root.currentWs ? (root.currentWs.name || root.currentWs.index) : "1")
            }

            Label {
                visible: root.filter.length > 0
                anchors.baseline: deskHeading.baseline
                voice: "display"
                size: 28
                color: Pyro.ember
                text: "/ " + root.filter
            }

            Label {
                anchors.baseline: deskHeading.baseline
                voice: "mono"
                size: 14
                color: Pyro.ash
                text: root.windows.length + (root.windows.length === 1 ? " window" : " windows")
                      + "   type filter   \u2190\u2192 pick   \u21B5 focus   mmb close   esc"
            }
        }

        // ── central 3D desk vignette: swiveling Zippo + low-poly ashtray & resting cigarette ──
        Ps2Stage {
            id: ps2
            anchors.fill: parent
            pixel: Settings.stagePixel
            camera.position: Qt.vector3d(0, 18, 390)
            camera.fieldOfView: 28

            // Chunky PS2 ceramic ashtray + smoldering resting cigarette tucked neatly beside the lighter
            Node {
                id: ashtrayRig
                position: Qt.vector3d(-34, -40 - (1 - root.lighterIn) * 140, 10)
                eulerRotation: Qt.vector3d(28, 22, -4)
                scale: Qt.vector3d(0.68, 0.68, 0.68)

                Ashtray {
                    ink: ps2.ink
                    lightPos: lighter.wick.scenePosition
                    lightPower: 1.05 * root.flame
                }

                Cigarette {
                    id: deskCig
                    position: Qt.vector3d(-26, 17, 16)
                    eulerRotation: Qt.vector3d(0, -32, -5)
                    scale: Qt.vector3d(0.66, 0.66, 0.66)
                    ink: ps2.ink
                    burn: 0.85
                    heat: 0.65
                    lightPos: lighter.wick.scenePosition
                    lightPower: 1.05 * root.flame
                }
            }

            Node {
                id: lighterRig
                position: Qt.vector3d(22, -8 - (1 - root.lighterIn) * 160, 0)
                scale: Qt.vector3d(1.16, 1.16, 1.16)

                property real targetPitch: 24 + root.aimDy * 16
                property real targetYaw: -18 + root.aimDx * 42
                property real targetRoll: -root.aimDx * 14

                Behavior on targetPitch {
                    enabled: !Settings.motionReduced
                    NumberAnimation { duration: Pyro.slam; easing.type: Easing.OutBack; easing.overshoot: Pyro.overshoot }
                }
                Behavior on targetYaw {
                    enabled: !Settings.motionReduced
                    NumberAnimation { duration: Pyro.slam; easing.type: Easing.OutBack; easing.overshoot: Pyro.overshoot }
                }
                Behavior on targetRoll {
                    enabled: !Settings.motionReduced
                    NumberAnimation { duration: Pyro.slam; easing.type: Easing.OutBack; easing.overshoot: Pyro.overshoot }
                }

                eulerRotation: Qt.vector3d(targetPitch, targetYaw, targetRoll)

                Lighter {
                    id: lighter
                    ink: ps2.ink
                    position: Qt.vector3d(0, -28, 0)
                    lid: root.lid
                    wheel: root.lid * 360
                    flame: root.flame
                }
            }
        }

        // Projected wick & ashtray-cigarette tip positions
        property point wickPx: ps2.project(lighter.wick.scenePosition)
        property point cigTipPx: ps2.project(deskCig.tip.scenePosition)
        FrameAnimation {
            running: root.visible && (root.lighterIn < 1 || root.flame > 0) && !Settings.motionReduced
            onTriggered: {
                stageContent.wickPx = ps2.project(lighter.wick.scenePosition);
                stageContent.cigTipPx = ps2.project(deskCig.tip.scenePosition);
            }
        }
        Timer {
            interval: 60
            running: root.visible && root.flame > 0 && Settings.motionReduced
            repeat: false
            onTriggered: {
                stageContent.wickPx = ps2.project(lighter.wick.scenePosition);
                stageContent.cigTipPx = ps2.project(deskCig.tip.scenePosition);
            }
        }

        // Visible outlined pixel smoke curl rising from the cigarette resting on the ashtray
        PixelParticles {
            anchors.fill: parent
            kind: "smoke"
            emitting: root.visible && root.lighterIn >= 0.95 && !root._closing
            emitAt: stageContent.cigTipPx
            rate: 9
            block: 6
            drift: -10
        }

        RetroFire {
            visible: root.flame > 0.02
            running: root.visible && root.flame > 0.02 && !Settings.motionReduced
            width: 58 * root.height / 1080
            height: 128 * root.height / 1080
            x: stageContent.wickPx.x - width / 2
            y: stageContent.wickPx.y - height + 4
            transformOrigin: Item.Bottom
            rotation: root.aimDx * 14
            Behavior on rotation {
                enabled: !Settings.motionReduced
                NumberAnimation { duration: Pyro.slam; easing.type: Easing.OutBack; easing.overshoot: 1.4 }
            }
            intensity: 0.4 + root.flame * 0.85
            spread: 0.38
            seed: 0.43
        }

        // Empty workspace hint
        Label {
            visible: root.windows.length === 0
            anchors {
                horizontalCenter: parent.horizontalCenter
                top: parent.top
                topMargin: Math.round(parent.height * 0.22)
            }
            voice: "mono"
            size: 16
            color: Pyro.ash
            text: "NOTHING BURNING ON THIS DESK"
        }

        // ── ring of window bone slabs ──────────────────────────────────
        Item {
            id: ringLayer
            anchors.fill: parent

            Repeater {
                model: root.windows
                delegate: Item {
                    id: cardWrap
                    required property var modelData
                    required property int index

                    readonly property var box: root.cardLayout(index, root.windows.length)
                    readonly property bool isSelected: index === root.selectedIndex
                    // Staggered OutBounce drop from above
                    readonly property real stagger: Math.min(1, Math.max(0, (root.dropProg - index * 0.045) / Math.max(0.25, 1 - index * 0.045)))

                    x: box.x
                    y: box.y - (1 - stagger) * 140
                    width: box.w
                    height: box.h
                    rotation: box.tilt
                    z: isSelected ? 4 : 1

                    RetroFire {
                        visible: cardWrap.isSelected
                        running: root.visible && cardWrap.isSelected && !Settings.motionReduced
                        z: -1
                        x: -edge
                        y: -edge
                        width: cardWrap.width + edge * 2
                        height: cardWrap.height + edge * 2
                        mode: "frame"
                        edge: 30
                        pixel: 3
                        intensity: root._choosing && cardWrap.isSelected ? 1.55 : 1.05
                        seed: 0.13 + cardWrap.index * 0.29
                    }

                    BoneSlab {
                        id: cardSlab
                        anchors.fill: parent
                        cut: 12
                        selected: cardWrap.isSelected
                        hovered: cardHover.hovered && !cardWrap.isSelected
                        pressed: cardTap.pressed

                        // Title bar strip
                        Item {
                            id: titleBar
                            anchors {
                                left: parent.left
                                right: parent.right
                                top: parent.top
                                leftMargin: 10
                                rightMargin: 10
                                topMargin: 8
                            }
                            height: 24

                            Rectangle {
                                id: appIconWell
                                anchors.verticalCenter: parent.verticalCenter
                                width: 22
                                height: 22
                                color: cardSlab.selected ? Pyro.bone : Pyro.char0
                                border.width: 2
                                border.color: Pyro.ink

                                PyroIcon {
                                    anchors.centerIn: parent
                                    width: 16
                                    height: 16
                                    source: Apps.iconForAppId(cardWrap.modelData.appId)
                                    sampleSize: 16
                                    pixel: 2
                                    selected: cardSlab.selected
                                }
                            }

                            Label {
                                anchors {
                                    left: appIconWell.right
                                    leftMargin: 8
                                    right: closeChip.left
                                    rightMargin: 6
                                    verticalCenter: parent.verticalCenter
                                }
                                voice: "label"
                                size: 13
                                color: cardSlab.textColor
                                text: cardWrap.modelData.title || cardWrap.modelData.appId || "window"
                            }

                            // Clickable close chip
                            Rectangle {
                                id: closeChip
                                anchors {
                                    right: parent.right
                                    verticalCenter: parent.verticalCenter
                                }
                                width: 20
                                height: 20
                                color: closeChipArea.containsMouse ? Pyro.blood : (cardSlab.selected ? Pyro.coal : Pyro.char0)
                                border.width: 2
                                border.color: Pyro.ink

                                Label {
                                    anchors.centerIn: parent
                                    voice: "mono"
                                    size: 11
                                    color: closeChipArea.containsMouse ? Pyro.hot : (cardSlab.selected ? Pyro.core : Pyro.ash)
                                    text: "\u00D7"
                                }

                                MouseArea {
                                    id: closeChipArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.closeCardWindow(cardWrap.index)
                                }
                            }
                        }

                        // Window preview well (live ScreencopyView or chunky 15-colour pixel icon fallback)
                        Rectangle {
                            id: previewWell
                            anchors {
                                left: parent.left
                                right: parent.right
                                top: titleBar.bottom
                                bottom: parent.bottom
                                leftMargin: 10
                                rightMargin: 10
                                topMargin: 6
                                bottomMargin: 10
                            }
                            color: Pyro.char0
                            border.width: 2
                            border.color: Pyro.ink
                            clip: true

                            ScreencopyView {
                                id: scView
                                anchors.fill: parent
                                anchors.margins: 2
                                captureSource: (Settings.screencopy && !root.previewMode && cardWrap.modelData.toplevel)
                                    ? cardWrap.modelData.toplevel : null
                                live: root.visible && !root._closing && captureSource !== null
                                paintCursor: false
                                visible: hasContent
                            }

                            // Fallback when screencopy is disabled or unavailable
                            Column {
                                anchors.centerIn: parent
                                spacing: 8
                                visible: !scView.hasContent

                                PyroIcon {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: 56
                                    height: 56
                                    source: Apps.iconForAppId(cardWrap.modelData.appId)
                                    sampleSize: 28
                                    pixel: 2
                                    selected: cardSlab.selected
                                }

                                Label {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: Math.min(implicitWidth, previewWell.width - 20)
                                    voice: "mono"
                                    size: 12
                                    color: Pyro.ash
                                    text: String(cardWrap.modelData.appId || "window")
                                }
                            }

                            // Subtle bottom-right geometry / floating tag
                            Rectangle {
                                visible: !!(cardWrap.modelData.floating || (cardWrap.modelData.width > 0 && cardWrap.modelData.height > 0))
                                anchors { right: parent.right; bottom: parent.bottom; margins: 6 }
                                width: metaLbl.implicitWidth + 10
                                height: 18
                                color: Pyro.ink
                                border.width: 1
                                border.color: Pyro.char3

                                Label {
                                    id: metaLbl
                                    anchors.centerIn: parent
                                    voice: "mono"
                                    size: 10
                                    color: cardWrap.modelData.floating ? Pyro.flame : Pyro.ash
                                    text: cardWrap.modelData.floating
                                        ? "FLOAT"
                                        : (cardWrap.modelData.width + "\u00D7" + cardWrap.modelData.height)
                                }
                            }
                        }
                    }

                    HoverHandler {
                        id: cardHover
                        cursorShape: Qt.PointingHandCursor
                        onHoveredChanged: if (hovered) root.selectedIndex = cardWrap.index
                    }
                    TapHandler {
                        id: cardTap
                        acceptedButtons: Qt.LeftButton
                        onTapped: root.activateWindow(cardWrap.index)
                    }
                    TapHandler {
                        acceptedButtons: Qt.MiddleButton
                        onTapped: root.closeCardWindow(cardWrap.index)
                    }
                }
            }
        }

        Dissolve {
            anchors.fill: parent
            source: ringLayer
            progress: root.wsDissolve
            pixel: 4
            visible: root.wsDissolve < 1
        }

        // ── bottom workspace bone-chip strip ───────────────────────────
        Row {
            anchors {
                horizontalCenter: parent.horizontalCenter
                bottom: parent.bottom
                bottomMargin: Pyro.s5
            }
            spacing: Pyro.s2
            z: 6

            Repeater {
                model: root.workspaces
                delegate: Item {
                    id: wsBtn
                    required property var modelData
                    required property int index
                    readonly property bool isCur: root.currentWs && String(modelData.id) === String(root.currentWs.id)
                    readonly property bool isOcc: Number(modelData.windows || 0) > 0

                    width: 48
                    height: 36

                    RetroFire {
                        visible: wsBtn.isCur
                        running: root.visible && wsBtn.isCur && !Settings.motionReduced
                        z: 2
                        x: Math.round((parent.width - width) / 2)
                        y: -14
                        width: 16
                        height: 16
                        pixel: 2
                        intensity: 1.0
                        spread: 0.4
                        seed: 0.31 + wsBtn.index * 0.13
                    }

                    BoneSlab {
                        anchors.fill: parent
                        small: true
                        selected: wsBtn.isCur
                        hovered: wsHover.hovered && !wsBtn.isCur
                        pressed: wsTap.pressed
                        fill: wsBtn.isCur ? Pyro.ember : (wsBtn.modelData.urgent ? Pyro.blood : Pyro.bone)

                        Label {
                            anchors.centerIn: parent
                            voice: "mono"
                            size: 14
                            text: String(wsBtn.modelData.name || wsBtn.modelData.index)
                            color: (wsBtn.isCur || wsBtn.modelData.urgent) ? Pyro.bone : Pyro.ink
                        }

                        Rectangle {
                            visible: wsBtn.isOcc
                            anchors { right: parent.right; bottom: parent.bottom; margins: 5 }
                            width: 4
                            height: 4
                            color: wsBtn.isCur ? Pyro.core : Pyro.ink
                        }
                    }

                    HoverHandler { id: wsHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { id: wsTap; onTapped: root.switchWorkspace(wsBtn.modelData) }
                }
            }
        }
    }

    Dissolve {
        anchors.fill: parent
        source: stageContent
        progress: root.dissolveProg
        pixel: 4
        visible: root.dissolveProg < 1
    }
}
