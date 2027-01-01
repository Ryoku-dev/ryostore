/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick3D
import "../../theme"
import "../../primitives"
import "../../props"
import "../../services"

// The lighter launcher. A cigarette slides in, a lighter pops up under it,
// flips its lid, strikes, the tip catches and the fire burns a hole through
// the dark to the cloud of apps. Closing sucks the fire back into the ember.
Item {
    id: root

    property bool open: false
    property string intro: Settings.launcherIntro       // full | quick | off
    property int animSpeed: Settings.launcherSpeed      // 50 | 100 | 150 | 200 (%)
    property int stagePixel: Settings.stagePixel
    property bool previewMode: false                    // no launching, no focus
    signal closeRequested()
    signal closed()

    readonly property real _speed: Math.max(0.25, animSpeed / 100.0)
    function _dur(ms) { return Math.max(1, Math.round(ms / _speed)); }
    function _pause(ms) { return Math.max(0, Math.round(ms / _speed)); }

    // ── layout ────────────────────────────────────────────────────────
    readonly property real upp: 220 / Math.max(1, height)          // 3D units per px
    readonly property point tipPx: Qt.point(Math.round(width * 0.29), Math.round(height * 0.465))
    readonly property rect cloudRect: Qt.rect(Math.round(width * 0.37), Math.round(height * 0.11),
                                              Math.round(width * 0.575), Math.round(height * 0.77))
    function px2u(x, y) { return Qt.vector3d((x - width / 2) * upp, -(y - height / 2) * upp, 0); }

    // ── animated state ────────────────────────────────────────────────
    property real door: 0                  // backdrop dither coverage
    property real cigIn: 0                 // 0 off-screen left, 1 in place
    property real cigFlick: 0              // 0 resting, 1 flicked away
    property real lighterUp: 0             // 0 below the screen, 1 under the tip
    property real lid: 0
    property real wheel: 0
    property real flame: 0
    property real burn: 0
    property real puff: 0
    property real reveal: 0
    property real bob: 0
    property bool _closing: false

    property string query: ""
    readonly property var results: Apps.search(query)
    property int current: 0
    onResultsChanged: {
        current = 0;
        _moveFocusFire(true);
    }
    onCurrentChanged: _moveFocusFire(!_firePlaced)
    onQueryChanged: {
        if (burn > 0.5 && !Pyro.reducedMotion) {
            puffAnim.restart();
            sparks.burstArc(root.tipPx.x + 2, root.tipPx.y - 2, 4, -0.8, 1.3);
        }
    }

    // ── unified gliding focus flame (grid content coords) ─────────────
    function _targetRect() {
        var cols = Math.max(1, grid.columns);
        var col = root.current % cols;
        var row = Math.floor(root.current / cols);
        var l = grid.originX + col * grid.cellWidth + 24;
        var t = grid.originY + row * grid.cellHeight + 26;
        return {
            l: l,
            t: t,
            r: l + Math.max(40, grid.cellWidth - 46),
            b: t + Math.max(40, grid.cellHeight - 44)
        };
    }

    property real _fl: 24
    property real _ft: 26
    property real _fr: 200
    property real _fb: 150
    property real _fireFlare: 0
    property bool _firePlaced: false

    function _moveFocusFire(snap) {
        if (grid.width <= 0 || grid.height <= 0 || results.length === 0) return;
        var tr = _targetRect();
        if (snap || !_firePlaced || Pyro.reducedMotion || !root.visible) {
            fireGlide.stop();
            flareAnim.stop();
            _fl = tr.l;
            _ft = tr.t;
            _fr = tr.r;
            _fb = tr.b;
            _fireFlare = 0;
            _firePlaced = true;
            return;
        }
        var dx = ((tr.l + tr.r) - (_fl + _fr)) * 0.5;
        var dy = ((tr.t + tr.b) - (_ft + _fb)) * 0.5;
        var dist = Math.sqrt(dx * dx + dy * dy);
        if (dist < 2) {
            fireGlide.stop();
            _fl = tr.l; _ft = tr.t; _fr = tr.r; _fb = tr.b;
            return;
        }

        // Leading edge leaps fast, trailing edge whips behind so the same
        // flame stretches and rearranges itself around the newly focused tile
        var leadMs = Math.round(Math.min(185, 118 + dist * 0.14));
        var trailMs = Math.round(Math.min(310, 210 + dist * 0.22));
        var movingRight = tr.r >= _fr;
        var movingDown = tr.b >= _fb;

        fireGlide.stop();
        flAnim.from = _fl;
        flAnim.to = tr.l;
        flAnim.duration = movingRight ? trailMs : leadMs;
        flAnim.easing.type = movingRight ? Easing.InOutQuad : Easing.OutBack;
        flAnim.easing.overshoot = 1.08;

        frAnim.from = _fr;
        frAnim.to = tr.r;
        frAnim.duration = movingRight ? leadMs : trailMs;
        frAnim.easing.type = movingRight ? Easing.OutBack : Easing.InOutQuad;
        frAnim.easing.overshoot = 1.08;

        ftAnim.from = _ft;
        ftAnim.to = tr.t;
        ftAnim.duration = movingDown ? trailMs : leadMs;
        ftAnim.easing.type = movingDown ? Easing.InOutQuad : Easing.OutBack;
        ftAnim.easing.overshoot = 1.08;

        fbAnim.from = _fb;
        fbAnim.to = tr.b;
        fbAnim.duration = movingDown ? leadMs : trailMs;
        fbAnim.easing.type = movingDown ? Easing.OutBack : Easing.InOutQuad;
        fbAnim.easing.overshoot = 1.08;

        fireGlide.restart();

        // Flare hotter while leaping between tiles, settle cleanly on arrival
        flarePeak.from = _fireFlare;
        flarePeak.to = Math.min(0.42, 0.16 + dist * 0.0008);
        flarePeak.duration = Math.max(55, Math.round(leadMs * 0.55));
        flareSettle.duration = Math.max(120, Math.round(trailMs * 0.85));
        flareAnim.restart();
    }

    ParallelAnimation {
        id: fireGlide
        NumberAnimation { id: flAnim; target: root; property: "_fl" }
        NumberAnimation { id: frAnim; target: root; property: "_fr" }
        NumberAnimation { id: ftAnim; target: root; property: "_ft" }
        NumberAnimation { id: fbAnim; target: root; property: "_fb" }
    }

    SequentialAnimation {
        id: flareAnim
        NumberAnimation { id: flarePeak; target: root; property: "_fireFlare"; easing.type: Easing.OutQuad }
        NumberAnimation { id: flareSettle; target: root; property: "_fireFlare"; to: 0; easing.type: Easing.InOutQuad }
    }

    SequentialAnimation {
        id: puffAnim
        NumberAnimation { target: root; property: "puff"; to: 1.0; duration: root._dur(50); easing.type: Easing.OutQuad }
        NumberAnimation { target: root; property: "puff"; to: 0.0; duration: root._dur(180); easing.type: Easing.InQuad }
    }

    // ── input ─────────────────────────────────────────────────────────
    TextInput {
        id: input
        visible: false
        focus: !root.previewMode
        text: root.query
        onTextChanged: root.query = text
        Keys.onPressed: function(ev) {
            var cols = grid.columns;
            if (ev.key === Qt.Key_Escape) { root.closeRequested(); ev.accepted = true; }
            else if (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter) { root.launch(root.current); ev.accepted = true; }
            else if (ev.key === Qt.Key_Right || (ev.key === Qt.Key_Tab && !(ev.modifiers & Qt.ShiftModifier))) { root.move(1); ev.accepted = true; }
            else if (ev.key === Qt.Key_Left || ev.key === Qt.Key_Backtab) { root.move(-1); ev.accepted = true; }
            else if (ev.key === Qt.Key_Down) { root.move(cols); ev.accepted = true; }
            else if (ev.key === Qt.Key_Up) { root.move(-cols); ev.accepted = true; }
            else if (ev.key === Qt.Key_PageDown) { root.move(cols * 3); ev.accepted = true; }
            else if (ev.key === Qt.Key_PageUp) { root.move(-cols * 3); ev.accepted = true; }
        }
    }

    function move(d) {
        if (results.length === 0) return;
        current = Math.max(0, Math.min(results.length - 1, current + d));
        grid.positionViewAtIndex(current, GridView.Contain);
    }

    property bool _launching: false
    function launch(i) {
        if (_launching || i < 0 || i >= results.length) return;
        current = i;
        _launching = true;
        launchTimer.entry = results[i];
        launchTimer.start();
        sparks.burst(root.tipPx.x, root.tipPx.y, 14);
    }
    Timer {
        id: launchTimer
        property var entry: null
        interval: Pyro.reducedMotion ? 80 : root._dur(140)
        onTriggered: {
            if (!root.previewMode) Apps.launch(entry);
            root.closeRequested();
        }
    }

    // ── choreography ──────────────────────────────────────────────────
    onOpenChanged: open ? openSeq() : closeSeq()
    Component.onCompleted: if (open) openSeq()

    function openSeq() {
        _closing = false;
        _launching = false;
        closeAnim.stop();
        query = "";
        input.text = "";
        _moveFocusFire(true);
        if (!previewMode) input.forceActiveFocus();
        var i = Pyro.reducedMotion ? "off" : intro;
        (i === "full" ? introFull : i === "quick" ? introQuick : introOff).restart();
    }

    function closeSeq() {
        if (_closing) return;
        _closing = true;
        introFull.stop(); introQuick.stop(); introOff.stop();
        closeAnim.restart();
    }

    SequentialAnimation {
        id: introFull
        ScriptAction { script: { root.cigIn = 0; root.cigFlick = 0; root.lighterUp = 0; root.lid = 0; root.wheel = 0;
                                 root.flame = 0; root.burn = 0; root.reveal = 0; } }
        ParallelAnimation {
            NumberAnimation { target: root; property: "door"; to: 0.72; duration: root._dur(110) }
            NumberAnimation { target: root; property: "cigIn"; to: 1; duration: root._dur(250); easing.type: Easing.OutBack; easing.overshoot: 1.2 }
            SequentialAnimation {
                PauseAnimation { duration: root._pause(120) }
                NumberAnimation { target: root; property: "lighterUp"; to: 1; duration: root._dur(190); easing.type: Easing.OutCubic }
            }
        }
        NumberAnimation { target: root; property: "lid"; to: 1; duration: root._dur(85); easing.type: Easing.OutBack; easing.overshoot: 1.1 }
        ParallelAnimation {
            NumberAnimation { target: root; property: "wheel"; to: 540; duration: root._dur(85); easing.type: Easing.OutQuad }
            ScriptAction { script: sparks.burstArc(root.wickPx.x + 18, root.wickPx.y + 4, 24, -0.65, 1.35) }
            SequentialAnimation {
                PauseAnimation { duration: root._pause(40) }
                ScriptAction { script: sparks.burstArc(root.wickPx.x + 14, root.wickPx.y - 2, 16, -1.15, 1.5) }
            }
        }
        NumberAnimation { target: root; property: "flame"; to: 1; duration: root._dur(70); easing.type: Easing.OutQuad }
        PauseAnimation { duration: root._pause(40) }
        ParallelAnimation {
            NumberAnimation { target: root; property: "burn"; to: 1; duration: root._dur(280); easing.type: Easing.OutQuad }
            SequentialAnimation {
                PauseAnimation { duration: root._pause(60) }
                NumberAnimation { target: root; property: "reveal"; to: 1; duration: root._dur(310); easing.type: Easing.InOutQuad }
            }
            SequentialAnimation {
                PauseAnimation { duration: root._pause(160) }
                ParallelAnimation {
                    NumberAnimation { target: root; property: "lid"; to: 0; duration: root._dur(85); easing.type: Easing.InQuad }
                    SequentialAnimation {
                        PauseAnimation { duration: root._pause(40) }
                        NumberAnimation { target: root; property: "flame"; to: 0; duration: 1 }
                    }
                }
                NumberAnimation { target: root; property: "lighterUp"; to: 0; duration: root._dur(160); easing.type: Easing.InCubic }
            }
        }
    }

    SequentialAnimation {
        id: introQuick
        ScriptAction { script: { root.cigFlick = 0; root.lighterUp = 0; root.lid = 0; root.flame = 0; root.reveal = 0;
                                 root.cigIn = 1; root.burn = 0.6; } }
        ParallelAnimation {
            NumberAnimation { target: root; property: "door"; to: 0.72; duration: root._dur(80) }
            NumberAnimation { target: root; property: "burn"; to: 1; duration: root._dur(180) }
            NumberAnimation { target: root; property: "reveal"; to: 1; duration: root._dur(210); easing.type: Easing.OutQuad }
        }
    }

    SequentialAnimation {
        id: introOff
        ScriptAction { script: { root.cigFlick = 0; root.lighterUp = 0; root.lid = 0; root.flame = 0;
                                 root.cigIn = 1; root.burn = 1; root.door = 0.72; root.reveal = 1; } }
    }

    SequentialAnimation {
        id: closeAnim
        ParallelAnimation {
            NumberAnimation { target: root; property: "reveal"; to: 0; duration: Pyro.reducedMotion ? 1 : root._dur(180); easing.type: Easing.InQuad }
            SequentialAnimation {
                PauseAnimation { duration: Pyro.reducedMotion ? 0 : root._pause(60) }
                NumberAnimation { target: root; property: "cigFlick"; to: 1; duration: Pyro.reducedMotion ? 1 : root._dur(200); easing.type: Easing.InQuad }
            }
            NumberAnimation { target: root; property: "lighterUp"; to: 0; duration: root._dur(100) }
            NumberAnimation { target: root; property: "flame"; to: 0; duration: 1 }
            SequentialAnimation {
                PauseAnimation { duration: Pyro.reducedMotion ? 0 : root._pause(140) }
                NumberAnimation { target: root; property: "door"; to: 0; duration: root._dur(100) }
            }
        }
        ScriptAction { script: root.closed() }
    }

    // idle bob of the cigarette, display-rate 3D
    SequentialAnimation on bob {
        running: root.visible && root.reveal >= 1 && !root._closing && !Pyro.reducedMotion
        loops: Animation.Infinite
        NumberAnimation { to: 1; duration: 1800; easing.type: Easing.InOutSine }
        NumberAnimation { to: -1; duration: 1800; easing.type: Easing.InOutSine }
    }

    // ── layers ────────────────────────────────────────────────────────
    MouseArea {
        anchors.fill: parent
        enabled: !root.previewMode
        onClicked: function(m) {
            var r = root.cloudRect;
            if (m.x < r.x - 40 || m.x > r.x + r.width + 40 || m.y < r.y - 40 || m.y > r.y + r.height + 40)
                root.closeRequested();
        }
        onWheel: function(w) { root.move(w.angleDelta.y < 0 ? grid.columns : -grid.columns); }
    }

    ScreenDoor {
        anchors.fill: parent
        coverage: root.door
        visible: root.door > 0
        pixel: 3
    }

    // ── the cloud of apps (behind the 3D props so BurnReveal never scorches the cigarette) ──
    Item {
        id: panelLayer
        anchors.fill: parent

        CloudPanel {
            id: cloudPanel
            x: root.cloudRect.x
            y: root.cloudRect.y + Math.round(root.bob * 3)
            width: root.cloudRect.width
            height: root.cloudRect.height
            seed: 4
            lobes: 7
            depth: Math.round(root.height * 0.032)
            lightAt: Qt.point(root.tipPx.x - x, root.tipPx.y - y)
            heat: 0.55
            breathing: root.reveal >= 1

            Label {
                id: title
                x: 44; y: 30
                width: parent.width - 88
                voice: "display"
                size: Math.round(root.height * 0.075)
                text: root.query.length ? root.query : "Apps"
                color: Pyro.bone
                elide: Text.ElideLeft

                Rectangle {
                    x: Math.min(title.contentWidth + 10, title.width - 4)
                    y: title.height * 0.18
                    width: Math.round(title.size * 0.42)
                    height: title.height * 0.66
                    color: Pyro.ember
                    visible: blink.on && root.reveal >= 1
                }
            }

            Label {
                id: countLabel
                anchors { left: title.left; top: title.bottom; topMargin: 2 }
                voice: "mono"
                size: 15
                color: Pyro.ash
                text: root.results.length === 0
                    ? "nothing by that name"
                    : (root.query.length
                        ? root.results.length + " of " + Apps.all.length
                        : Apps.all.length + " apps")
                      + "   \u2190\u2191\u2192\u2193 move   \u21B5 light it   esc"
            }

            GridView {
                id: grid
                anchors { left: parent.left; right: parent.right; top: countLabel.bottom; bottom: parent.bottom
                          leftMargin: 22; rightMargin: 36; topMargin: 8; bottomMargin: 34 }
                readonly property int columns: Math.max(1, Math.floor(width / Math.max(1, cellWidth)))
                readonly property int visibleRows: Math.max(2, Math.floor(height / 154))
                cellWidth: Math.max(182, Math.floor(width / Math.max(1, Math.floor(width / 210))))
                cellHeight: Math.max(144, Math.floor(height / visibleRows))
                clip: true
                interactive: true
                boundsBehavior: Flickable.StopAtBounds
                model: root.results
                currentIndex: root.current
                highlightFollowsCurrentItem: false
                cacheBuffer: 0
                onWidthChanged: root._moveFocusFire(true)
                onColumnsChanged: root._moveFocusFire(true)
                onCellWidthChanged: root._moveFocusFire(true)
                onCellHeightChanged: root._moveFocusFire(true)

                // Single unified gliding flame frame behind all tiles
                RetroFire {
                    id: focusFire
                    z: -1
                    readonly property real minX: Math.min(root._fl, root._fr)
                    readonly property real minY: Math.min(root._ft, root._fb)
                    readonly property real maxX: Math.max(root._fl, root._fr)
                    readonly property real maxY: Math.max(root._ft, root._fb)
                    visible: root.results.length > 0 && root._firePlaced
                    running: visible && root.visible && root.reveal > 0.02
                    x: Math.round(minX - edge - (grid.contentX - grid.originX))
                    y: Math.round(minY - edge - (grid.contentY - grid.originY))
                    width: Math.max(edge * 2 + 40, Math.round(maxX - minX + edge * 2))
                    height: Math.max(edge * 2 + 40, Math.round(maxY - minY + edge * 2))
                    mode: "frame"
                    edge: 24
                    pixel: 3
                    intensity: (root._launching ? 1.5 : 1.0) + root._fireFlare
                    seed: 0.41
                    worldOffset: Qt.point(minX, minY)
                }

                delegate: Item {
                    id: tileCell
                    required property var modelData
                    required property int index
                    width: grid.cellWidth
                    height: grid.cellHeight
                    AppTile {
                        x: 24; y: 26
                        width: parent.width - 46
                        height: parent.height - 44
                        entry: tileCell.modelData
                        iconSource: Apps.icon(tileCell.modelData)
                        selected: tileCell.index === root.current
                        lit: root._launching && tileCell.index === root.current
                        onPointed: root.current = tileCell.index
                        onActivated: root.launch(tileCell.index)
                    }
                }
            }

            // Chunky notched bone-and-ink scrollbar track
            Item {
                id: scrollTrack
                visible: grid.contentHeight > grid.height + 4
                anchors {
                    right: parent.right
                    rightMargin: 20
                    top: grid.top
                    bottom: grid.bottom
                    topMargin: 20
                    bottomMargin: 18
                }
                width: 12

                Rectangle {
                    anchors.fill: parent
                    color: Pyro.char0
                    border.width: 2
                    border.color: Pyro.ink
                }

                Rectangle {
                    x: 2
                    width: parent.width - 4
                    y: 2 + Math.round(grid.visibleArea.yPosition * Math.max(0, parent.height - 4))
                    height: Math.max(24, Math.round(grid.visibleArea.heightRatio * Math.max(0, parent.height - 4)))
                    color: Pyro.ember
                    border.width: 2
                    border.color: Pyro.ink

                    Rectangle {
                        anchors.centerIn: parent
                        width: 4
                        height: 2
                        color: Pyro.core
                    }
                }
            }

            // Empty search state: snuffed pixel matchstick
            Column {
                visible: root.results.length === 0
                anchors.centerIn: grid
                spacing: 12

                Item {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 64; height: 24
                    Rectangle { x: 4; y: 11; width: 42; height: 5; color: Pyro.bone2; border.width: 2; border.color: Pyro.ink }
                    Rectangle { x: 44; y: 9; width: 12; height: 9; color: Pyro.char2; border.width: 2; border.color: Pyro.ink }
                    Rectangle { x: 50; y: 3; width: 4; height: 4; color: Pyro.smoke }
                    Rectangle { x: 54; y: -3; width: 4; height: 4; color: Pyro.char3 }
                }

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    voice: "mono"
                    size: 16
                    color: Pyro.ash
                    text: "no match for \"" + root.query + "\""
                }
            }
        }
    }

    BurnReveal {
        anchors.fill: parent
        source: panelLayer
        progress: root.reveal
        origin: root.tipPx
        band: Math.round(root.height * 0.04)
        visible: root.reveal > 0
    }

    PixelParticles {
        id: smoke
        anchors.fill: parent
        kind: "smoke"
        emitting: root.burn > 0.5 && root.cigFlick === 0 && root.visible
        emitAt: root.tipPx
        rate: 12
        block: 7
        drift: 16
    }

    Ps2Stage {
        id: stage
        anchors.fill: parent
        pixel: root.stagePixel
        camera.position: Qt.vector3d(0, 0, 441)
        camera.fieldOfView: 28

        Node {
            id: cigRig
            readonly property vector3d home: root.px2u(root.tipPx.x, root.tipPx.y)
            position: Qt.vector3d(
                home.x - (1 - root.cigIn) * (root.width * 0.5 * root.upp + 140) + root.cigFlick * 260,
                home.y + root.bob * 1.2 - root.cigFlick * root.cigFlick * 220,
                home.z + root.cigFlick * 40)
            eulerRotation: Qt.vector3d(-12 + root.bob * 2, 14 + (1 - root.cigIn) * 30, 4 + root.bob * 1.5 - root.cigFlick * 320)
            scale: Qt.vector3d(1.35, 1.35, 1.35)
            Cigarette {
                id: cig
                x: -length
                ink: stage.ink
                burn: root.burn
                puff: root.puff
                heat: fireFlicker.v
                lightPos: lighter.wick.scenePosition
                lightPower: root.flame * 1.1 + root.burn * 0.25 + root.puff * 0.35
            }
        }

        Node {
            id: lighterRig
            readonly property vector3d home: root.px2u(root.tipPx.x + 6, root.tipPx.y + root.height * 0.098)
            position: Qt.vector3d(home.x, home.y - (1 - root.lighterUp) * (root.height * 0.5 * root.upp + 120), home.z + 6)
            eulerRotation: Qt.vector3d(10, -22 + (1 - root.lighterUp) * 40, (1 - root.lighterUp) * -18)
            scale: Qt.vector3d(1.55, 1.55, 1.55)
            Lighter {
                id: lighter
                ink: stage.ink
                position: Qt.vector3d(4.6, -(bh + 17.5), 0)
                lid: root.lid
                wheel: root.wheel
                flame: root.flame
            }
        }
    }

    // the projected wick and the lighter flame on it (keep synced whenever lighter is on screen)
    property point wickPx: stage.project(lighter.wick.scenePosition)
    FrameAnimation {
        running: root.visible && (root.lighterUp > 0 || root.cigIn < 1 || root.flame > 0)
        onTriggered: root.wickPx = stage.project(lighter.wick.scenePosition)
    }

    QtObject {
        id: fireFlicker
        property real v: 0.5
    }
    Timer {
        interval: Pyro.pixelFrameMs
        repeat: true
        running: root.visible && root.burn > 0 && !Pyro.reducedMotion
        onTriggered: fireFlicker.v = 0.35 + Math.random() * 0.65
    }

    RetroFire {
        visible: root.flame > 0.02
        width: 64 * root.height / 1080
        height: 150 * root.height / 1080
        x: root.wickPx.x - width / 2
        y: root.wickPx.y - height - 2
        intensity: 0.35 + root.flame * 0.85
        spread: 0.36
        seed: 0.71
    }

    PixelParticles {
        id: sparks
        anchors.fill: parent
        kind: "sparks"
    }

    QtObject {
        id: blink
        property bool on: true
    }
    Timer {
        interval: 530
        repeat: true
        running: root.visible && root.reveal >= 1 && !Pyro.reducedMotion
        onTriggered: blink.on = !blink.on
    }
}
