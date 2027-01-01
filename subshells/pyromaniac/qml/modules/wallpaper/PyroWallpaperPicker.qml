/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

// reads ryogami's cached index.json and fans cards above the hand asset;
// focused card stays unburned, everything around it chars.
PanelWindow {
    id: win

    property var targetScreen: null
    property bool open: false
    signal closeRequested()
    signal exitFinished()

    screen: targetScreen
    visible: open || reveal > 0.01
    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "pyromaniac-wallpaper-picker"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0

    readonly property string homeDir: Quickshell.env("HOME") || ""
    readonly property string cacheDir: Quickshell.env("XDG_CACHE_HOME") || (homeDir + "/.cache")
    readonly property string stateDir: Quickshell.env("XDG_STATE_HOME") || (homeDir + "/.local/state")
    readonly property string outputName: targetScreen ? String(targetScreen.name || "") : ""

    property var allItems: []
    property string currentWallPath: ""
    property string mediaFilter: "all"   // "all" | "static" | "video" | "fav"
    property string sortMode: "recent"   // "recent" | "used" | "name"
    property string query: ""
    property bool moreOpen: false

    property int targetIdx: 0
    property real scrollPos: 0
    property real _prevScrollPos: 0
    property real _scrollBlur: 0
    property real reveal: 0
    property real shaderTime: 0
    property string toastText: ""
    property bool _closing: false
    property real _dragStartX: 0
    property real _dragStartScroll: 0
    property bool _dragging: false
    property bool _scrubbing: false
    property int _scrubHoverIdx: -1

    function expandPath(p) {
        const s = String(p || "");
        if (s.indexOf("~/") === 0) return win.homeDir + s.substring(1);
        return s;
    }

    function fileUrl(p) {
        const abs = expandPath(p);
        if (!abs) return "";
        if (abs.indexOf("file://") === 0) return abs;
        return "file://" + abs;
    }

    readonly property var items: {
        const q = win.query.trim().toLowerCase();
        const f = win.mediaFilter;
        const out = [];
        for (let i = 0; i < win.allItems.length; i++) {
            const it = win.allItems[i];
            if (!it) continue;
            if (f === "static" && it.type !== "static") continue;
            if (f === "video" && it.type === "static") continue;
            if (f === "fav" && !it.favourite) continue;
            if (q.length > 0) {
                const hay = (String(it.name || "") + " " + String(it.tags || "")).toLowerCase();
                if (hay.indexOf(q) < 0) continue;
            }
            out.push(it);
        }
        const mode = win.sortMode;
        out.sort(function(a, b) {
            if (mode === "used") return (b.apply_count || 0) - (a.apply_count || 0);
            if (mode === "name") return String(a.name || "").localeCompare(String(b.name || ""));
            return (b.mtime || 0) - (a.mtime || 0);
        });
        return out;
    }

    readonly property var focusedItem: (items.length > 0 && targetIdx >= 0 && targetIdx < items.length)
        ? items[targetIdx] : null

    onItemsChanged: {
        if (items.length === 0) {
            targetIdx = 0;
            scrollPos = 0;
        } else if (targetIdx >= items.length) {
            targetIdx = items.length - 1;
            scrollPos = targetIdx;
        }
    }

    FileView {
        id: indexFile
        path: win.cacheDir + "/ryogami/wallpaper/index.json"
        printErrors: false
        onLoaded: {
            try {
                const obj = JSON.parse(indexFile.text() || "{}");
                const list = [];
                for (const k in obj) {
                    const e = obj[k];
                    if (!e || !e.path) continue;
                    const absPath = win.expandPath(e.path);
                    const thumbPath = win.expandPath(e.thumb || e.thumb_sm || e.path);
                    list.push({
                        key: String(e.key || k),
                        name: String(e.name || k),
                        type: String(e.type || "static"),
                        path: absPath,
                        thumbUrl: win.fileUrl(thumbPath),
                        favourite: Number(e.favourite || 0) > 0,
                        tags: String(e.tags || ""),
                        width: Number(e.width || 0),
                        height: Number(e.height || 0),
                        mtime: Number(e.mtime || 0),
                        apply_count: Number(e.apply_count || 0)
                    });
                }
                win.allItems = list;
                if (win.currentWallPath.length > 0) {
                    for (let i = 0; i < win.items.length; i++) {
                        if (win.items[i].path === win.currentWallPath) {
                            win.targetIdx = i;
                            win.scrollPos = i;
                            break;
                        }
                    }
                }
            } catch (_err) {
                win.allItems = [];
            }
        }
    }

    FileView {
        id: curWallFile
        path: win.stateDir + "/ryoku-wallpaper"
        printErrors: false
        onLoaded: win.currentWallPath = (curWallFile.text() || "").trim()
    }

    function refreshIndex() {
        curWallFile.reload();
        indexFile.reload();
    }

    onOpenChanged: open ? openSeq() : closeSeq()
    Component.onCompleted: if (open) openSeq()

    function openSeq() {
        _closing = false;
        moreOpen = false;
        exitAnim.stop();
        refreshIndex();
        keyCatcher.forceActiveFocus(Qt.OtherFocusReason);
        if (Settings.motionReduced) reveal = 1;
        else enterAnim.restart();
    }

    function closeSeq() {
        if (_closing) return;
        _closing = true;
        enterAnim.stop();
        if (Settings.motionReduced) {
            reveal = 0;
            exitFinished();
        } else {
            exitAnim.restart();
        }
    }

    NumberAnimation { id: enterAnim; target: win; property: "reveal"; to: 1; duration: 220; easing.type: Easing.OutBack; easing.overshoot: 1.06 }
    SequentialAnimation {
        id: exitAnim
        NumberAnimation { target: win; property: "reveal"; to: 0; duration: 170; easing.type: Easing.InCubic }
        ScriptAction { script: win.exitFinished() }
    }

    Behavior on scrollPos {
        enabled: !win._dragging && !win._scrubbing && !Settings.motionReduced
        NumberAnimation { duration: 190; easing.type: Easing.OutBack; easing.overshoot: 1.08 }
    }

    function jumpTo(idx) {
        if (items.length === 0) return;
        const clamped = Math.max(0, Math.min(items.length - 1, idx));
        if (clamped === targetIdx && Math.abs(scrollPos - clamped) < 0.01) return;
        targetIdx = clamped;
        scrollPos = clamped;
    }

    function step(delta) {
        if (items.length === 0) return;
        const next = Math.max(0, Math.min(items.length - 1, targetIdx + delta));
        if (next === targetIdx) return;
        targetIdx = next;
        scrollPos = next;
        if (!Settings.motionReduced) {
            sparks.burstArc(win.width * 0.5 + (delta > 0 ? 80 : -80), deckArea.y + 210, 9, -1.0, 1.35);
        }
    }

    function flashToast(msg) {
        win.toastText = msg;
        toastTimer.restart();
    }
    Timer { id: toastTimer; interval: 1800; onTriggered: win.toastText = "" }

    function runCmd(argv, msg) {
        Quickshell.execDetached(argv);
        if (msg) flashToast(msg);
    }

    function applyCurrent(mode) {
        const it = win.focusedItem;
        if (!it) return;
        if (mode === "screen" && win.outputName) {
            runCmd(["ryogami", "wallpaper", "set", "--screen", win.outputName, it.path], "set on " + win.outputName);
        } else if (mode === "workspace") {
            runCmd(["ryogami", "wallpaper", "set", "--workspace", it.path], "set on workspace");
        } else if (mode === "lock") {
            runCmd(["qs", "-c", "shell", "ipc", "call", "wallpapers", "applyLockscreen", it.path], "applied to lockscreen");
        } else if (mode === "assign") {
            runCmd(["ryogami", "wallpaper", "assign", it.path], "pinned to workspace");
        } else {
            runCmd(["ryogami", "wallpaper", "set", it.path], "applied: " + it.name);
            win.currentWallPath = it.path;
            if (!Settings.motionReduced) {
                sparks.burstArc(win.width * 0.5, deckArea.y + 150, 26, -1.3, 1.75);
            }
        }
    }

    Timer {
        interval: Pyro.pixelFrameMs
        repeat: true
        running: win.visible && !Settings.motionReduced
        onTriggered: win.shaderTime += Pyro.pixelFrameMs / 1000.0
    }
    FrameAnimation {
        running: win.visible && !Settings.motionReduced
        onTriggered: {
            const vel = Math.abs(win.scrollPos - win._prevScrollPos) * 6.5;
            win._prevScrollPos = win.scrollPos;
            const target = Math.min(1.0, vel);
            win._scrollBlur = target > win._scrollBlur
                ? target
                : win._scrollBlur * 0.78;
            if (win._scrollBlur < 0.015) win._scrollBlur = 0;
        }
    }

    ScreenDoor {
        anchors.fill: parent
        coverage: 0.72 * win.reveal
        pixel: 4
    }

    Item {
        id: keyCatcher
        anchors.fill: parent
        focus: true
        Keys.onPressed: function(ev) {
            if (ev.key === Qt.Key_Escape) {
                if (searchInput.activeFocus && searchInput.text.length > 0) {
                    searchInput.text = "";
                    keyCatcher.forceActiveFocus(Qt.OtherFocusReason);
                } else if (win.moreOpen) {
                    win.moreOpen = false;
                } else {
                    win.closeRequested();
                }
                ev.accepted = true;
            } else if (!searchInput.activeFocus) {
                if (ev.key === Qt.Key_Left || ev.key === Qt.Key_H) { win.step(-1); ev.accepted = true; }
                else if (ev.key === Qt.Key_Right || ev.key === Qt.Key_L) { win.step(1); ev.accepted = true; }
                else if (ev.key === Qt.Key_PageUp) { win.step(-5); ev.accepted = true; }
                else if (ev.key === Qt.Key_PageDown) { win.step(5); ev.accepted = true; }
                else if (ev.key === Qt.Key_Home) { win.jumpTo(0); ev.accepted = true; }
                else if (ev.key === Qt.Key_End && win.items.length > 0) { win.jumpTo(win.items.length - 1); ev.accepted = true; }
                else if (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter) { win.applyCurrent("all"); ev.accepted = true; }
                else if (ev.key === Qt.Key_R) { win.runCmd(["ryogami", "wallpaper", "random"], "random roll"); ev.accepted = true; }
                else if (ev.key === Qt.Key_N) { win.runCmd(["ryogami", "wallpaper", "next"], "next wallpaper"); ev.accepted = true; }
                else if (ev.key === Qt.Key_Slash) { searchInput.forceActiveFocus(Qt.OtherFocusReason); ev.accepted = true; }
            }
        }

        MouseArea {
            anchors.fill: parent
            z: 0
            onWheel: function(w) {
                const dy = w.angleDelta.y !== 0 ? w.angleDelta.y : w.angleDelta.x;
                const mult = (w.modifiers & Qt.ShiftModifier) ? 5 : 1;
                win.step(dy > 0 ? -mult : mult);
            }
            onClicked: win.closeRequested()
        }

        Item {
            anchors { top: parent.top; right: parent.right; topMargin: 28; rightMargin: 28 }
            width: 34; height: 34
            z: 30
            BoneSlab {
                anchors.fill: parent; small: true
                hovered: topXHov.hovered
                pressed: topXTap.pressed
                fill: topXHov.hovered ? Pyro.ember : Pyro.char0
                Label {
                    anchors.centerIn: parent
                    voice: "mono"; size: 14
                    color: topXHov.hovered ? Pyro.hot : Pyro.bone2
                    text: "\u00D7"
                }
            }
            HoverHandler { id: topXHov; cursorShape: Qt.PointingHandCursor }
            TapHandler { id: topXTap; onTapped: win.closeRequested() }
        }

        Item {
            id: handWrap
            anchors {
                horizontalCenter: parent.horizontalCenter
                bottom: parent.bottom
                bottomMargin: Math.round(-28 - (1 - win.reveal) * 220)
            }
            height: Math.min(640, Math.round(win.height * 0.59))
            width: Math.round(height * (608 / 820))
            scale: 0.92 + 0.08 * win.reveal
            transformOrigin: Item.Bottom
            z: 14
            // Subtle living sway following scroll direction
            transform: Rotation {
                origin.x: handWrap.width * 0.5
                origin.y: handWrap.height
                angle: Math.max(-6, Math.min(6, (win.scrollPos - Math.round(win.scrollPos)) * 9))
            }

            Image {
                id: handRaw
                anchors.fill: parent
                source: Qt.resolvedUrl("../../assets/hand.png")
                fillMode: Image.PreserveAspectFit
                asynchronous: false
                smooth: false
                onStatusChanged: if (status === Image.Ready) handTex.scheduleUpdate()
            }

            ShaderEffectSource {
                id: handTex
                sourceItem: handRaw
                hideSource: handRaw.status === Image.Ready
                live: handRaw.status !== Image.Ready
                smooth: false
                mipmap: false
                visible: false
            }

            // Dithered strictly into Pyromaniac's active 15-colour palette!
            ShaderEffect {
                anchors.fill: parent
                visible: handRaw.status === Image.Ready
                property var source: handTex
                property vector2d size: Qt.vector2d(width, height)
                property real pixel: 4.5
                property real accent: 0.0
                property color ink: Pyro.ink
                property color char2: Pyro.char2
                property color smoke: Pyro.smoke
                property color ash: Pyro.ash
                property color bone2: Pyro.bone2
                property color bone: Pyro.bone
                property color blood: Pyro.blood
                property color ember: Pyro.ember
                property color flame: Pyro.flame
                property color core: Pyro.core
                fragmentShader: Qt.resolvedUrl("../../shaders/icon15.frag.qsb")
                blending: true
            }
        }

        Item {
            id: deckArea
            anchors {
                left: parent.left
                right: parent.right
                bottom: handWrap.top
                bottomMargin: -214
            }
            height: 416
            scale: 0.90 + 0.10 * win.reveal
            transformOrigin: Item.Bottom
            z: 8

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton
                onWheel: function(w) {
                    const dy = w.angleDelta.y !== 0 ? w.angleDelta.y : w.angleDelta.x;
                    const mult = (w.modifiers & Qt.ShiftModifier) ? 5 : 1;
                    win.step(dy > 0 ? -mult : mult);
                }
                onPressed: function(m) {
                    win._dragging = true;
                    win._dragStartX = m.x;
                    win._dragStartScroll = win.scrollPos;
                }
                onPositionChanged: function(m) {
                    if (!win._dragging || win.items.length === 0) return;
                    const dx = m.x - win._dragStartX;
                    const next = Math.max(0, Math.min(win.items.length - 1, win._dragStartScroll - dx / 160));
                    win.scrollPos = next;
                    win.targetIdx = Math.round(next);
                }
                onReleased: { win._dragging = false; win.scrollPos = win.targetIdx; }
                onCanceled: { win._dragging = false; win.scrollPos = win.targetIdx; }
            }

            Label {
                visible: win.items.length === 0
                anchors.centerIn: parent
                voice: "mono"; size: 13; color: Pyro.ash
                text: "no wallpapers match filter"
            }

            Repeater {
                model: win.items
                delegate: Item {
                    id: cardSlot
                    required property var modelData
                    required property int index

                    readonly property real dist: cardSlot.index - win.scrollPos
                    readonly property real adist: Math.abs(dist)
                    readonly property bool inRange: adist <= 3.6
                    readonly property bool isFocused: cardSlot.index === win.targetIdx
                    readonly property bool isHov: cardMouse.containsMouse
                    readonly property real cardW: 432
                    readonly property real cardH: 264
                    readonly property real fanX: deckArea.width * 0.5 + dist * 194 - cardW * 0.5
                    readonly property real fanY: 74 + Math.pow(adist, 1.38) * 32 - (isFocused ? 28 : 0) - (isHov ? 14 : 0) + (1 - win.reveal) * 140
                    readonly property real fanRot: dist * 8.2 * (isHov ? 0.6 : 1.0)
                    readonly property real fanScale: Math.max(0.68, 1.0 - adist * 0.09) + (isHov ? (isFocused ? 0.05 : 0.04) : 0)
                    readonly property real burnAmt: adist < 0.14 ? 0.0
                        : Math.min(0.92, (adist - 0.14) * 0.40 + 0.18)

                    visible: inRange
                    x: Math.round(fanX)
                    y: Math.round(fanY)
                    width: cardW
                    height: cardH
                    scale: fanScale
                    rotation: fanRot
                    transformOrigin: Item.Bottom
                    z: isFocused ? 220 : ((isHov ? 140 : 100) - Math.round(adist * 10))

                    Behavior on y { enabled: win.open && !win._dragging && !win._scrubbing && !Settings.motionReduced; NumberAnimation { duration: 155; easing.type: Easing.OutBack; easing.overshoot: 1.15 } }
                    Behavior on scale { enabled: win.open && !win._dragging && !win._scrubbing && !Settings.motionReduced; NumberAnimation { duration: 165; easing.type: Easing.OutBack; easing.overshoot: 1.18 } }
                    Behavior on rotation { enabled: win.open && !win._dragging && !win._scrubbing && !Settings.motionReduced; NumberAnimation { duration: 165; easing.type: Easing.OutCubic } }

                    Chamfer {
                        x: 6; y: 6
                        width: parent.width; height: parent.height
                        cut: 10; fill: Pyro.ink; strokeW: 0
                        visible: cardSlot.burnAmt < 0.72
                    }

                    Item {
                        id: cardFace
                        anchors.fill: parent
                        clip: true
                        Rectangle { anchors.fill: parent; color: Pyro.char0 }
                        Image {
                            id: thumbImg
                            anchors.fill: parent
                            source: cardSlot.inRange ? cardSlot.modelData.thumbUrl : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            smooth: cardSlot.isFocused
                            mipmap: false
                            cache: true
                        }
                    }

                    ShaderEffectSource {
                        id: cardTex
                        sourceItem: cardFace
                        hideSource: cardSlot.burnAmt > 0.01 || win._scrollBlur > 0.02
                        live: thumbImg.status !== Image.Ready
                        visible: false
                        smooth: false
                    }

                    // Burn + scroll motion-blur shader; focused card stays crisp & unburned at rest
                    ShaderEffect {
                        anchors.fill: parent
                        visible: (cardSlot.burnAmt > 0.01 || win._scrollBlur > 0.02) && thumbImg.status === Image.Ready
                        property var src: cardTex
                        property real time: win.shaderTime
                        property real burn: cardSlot.burnAmt
                        property real pixel: 5.0
                        property real seed: (cardSlot.index * 0.273) % 1.0
                        property real blurAmt: win._scrollBlur
                        property vector2d size: Qt.vector2d(width, height)
                        property color ink: Pyro.ink
                        property color char1: Pyro.char1
                        property color smoke: Pyro.smoke
                        property color c0: Pyro.coal
                        property color c1: Pyro.blood
                        property color c2: Pyro.ember
                        property color c3: Pyro.flame
                        property color c4: Pyro.core
                        property color c5: Pyro.hot
                        fragmentShader: Qt.resolvedUrl("../../shaders/card_burn.frag.qsb")
                        blending: true
                    }

                    Chamfer {
                        visible: cardSlot.isFocused || cardSlot.burnAmt < 0.45
                        anchors.fill: parent
                        cut: 10; fill: "transparent"
                        strokeColor: cardSlot.isFocused ? Pyro.core : Pyro.ink
                        strokeW: cardSlot.isFocused ? 4 : 3
                    }

                    Rectangle {
                        visible: cardSlot.isFocused && (cardSlot.modelData.type !== "static" || cardSlot.modelData.path === win.currentWallPath)
                        x: 12; y: 12
                        width: badgeLbl.implicitWidth + 12
                        height: 20
                        color: cardSlot.modelData.path === win.currentWallPath ? Pyro.ember : Pyro.ink
                        border.width: 2; border.color: Pyro.ink
                        Label {
                            id: badgeLbl
                            anchors.centerIn: parent
                            voice: "mono"; size: 9
                            color: Pyro.hot
                            text: cardSlot.modelData.path === win.currentWallPath ? "active" : "live"
                        }
                    }

                    MouseArea {
                        id: cardMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (cardSlot.isFocused) win.applyCurrent("all");
                            else win.jumpTo(cardSlot.index);
                        }
                    }
                }
            }

            // Flanking big tactile step arrows (easy one-click navigation!)
            Item {
                visible: win.items.length > 1
                anchors { left: parent.left; leftMargin: 266; verticalCenter: parent.verticalCenter; verticalCenterOffset: -4 }
                width: 48; height: 68
                z: 200
                BoneSlab {
                    anchors.fill: parent; small: true
                    hovered: lArrHov.hovered
                    pressed: lArrTap.pressed
                    fill: lArrHov.hovered ? Pyro.ember : Pyro.char0
                    Label { anchors.centerIn: parent; voice: "display"; size: 22; color: lArrHov.hovered ? Pyro.hot : Pyro.bone; text: "\u2039" }
                }
                HoverHandler { id: lArrHov; cursorShape: Qt.PointingHandCursor }
                TapHandler { id: lArrTap; onTapped: win.step(-1) }
            }

            Item {
                visible: win.items.length > 1
                anchors { right: parent.right; rightMargin: 286; verticalCenter: parent.verticalCenter; verticalCenterOffset: -4 }
                width: 48; height: 68
                z: 200
                BoneSlab {
                    anchors.fill: parent; small: true
                    hovered: rArrHov.hovered
                    pressed: rArrTap.pressed
                    fill: rArrHov.hovered ? Pyro.ember : Pyro.char0
                    Label { anchors.centerIn: parent; voice: "display"; size: 22; color: rArrHov.hovered ? Pyro.hot : Pyro.bone; text: "\u203A" }
                }
                HoverHandler { id: rArrHov; cursorShape: Qt.PointingHandCursor }
                TapHandler { id: rArrTap; onTapped: win.step(1) }
            }
        }

        Item {
            id: leftCard
            anchors {
                left: parent.left; leftMargin: Math.round(32 - (1 - win.reveal) * 140)
                verticalCenter: parent.verticalCenter
                verticalCenterOffset: 24
            }
            width: 212
            height: leftCol.implicitHeight + 28
            z: 24

            Chamfer { x: 4; y: 4; width: parent.width; height: parent.height; cut: 8; fill: Pyro.ink; strokeW: 0 }
            Chamfer { anchors.fill: parent; cut: 8; fill: Pyro.char0; strokeColor: Pyro.ink; strokeW: Pyro.stroke }

            Column {
                id: leftCol
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
                spacing: 10

                Row {
                    width: parent.width
                    Label { width: parent.width - 56; voice: "display"; size: 15; color: Pyro.bone; text: "DECK" }
                    Label {
                        width: 56; horizontalAlignment: Text.AlignRight
                        anchors.verticalCenter: parent.verticalCenter
                        voice: "mono"; size: 10; color: Pyro.core
                        text: win.items.length > 0 ? ((win.targetIdx + 1) + "/" + win.items.length) : "0/0"
                    }
                }

                // 2x2 filter grid with unified gliding frame
                Item {
                    id: fGrid
                    width: parent.width; height: 64
                    readonly property var defs: [
                        { id: "all",    label: "ALL" },
                        { id: "static", label: "IMG" },
                        { id: "video",  label: "LIVE" },
                        { id: "fav",    label: "FAV" }
                    ]
                    readonly property int curIdx: {
                        for (let i = 0; i < defs.length; i++) if (defs[i].id === win.mediaFilter) return i;
                        return 0;
                    }
                    readonly property real cw: Math.floor((width - 6) / 2)

                    BoneSlab {
                        x: (fGrid.curIdx % 2) * (fGrid.cw + 6)
                        y: Math.floor(fGrid.curIdx / 2) * 34
                        width: fGrid.cw; height: 28
                        small: true; selected: true; fill: Pyro.ember
                        Behavior on x { enabled: !Settings.motionReduced; NumberAnimation { duration: 150; easing.type: Easing.OutBack; easing.overshoot: 1.15 } }
                        Behavior on y { enabled: !Settings.motionReduced; NumberAnimation { duration: 150; easing.type: Easing.OutBack; easing.overshoot: 1.15 } }
                    }

                    Grid {
                        columns: 2; rowSpacing: 6; columnSpacing: 6
                        Repeater {
                            model: fGrid.defs
                            delegate: Item {
                                id: fBtn
                                required property var modelData
                                readonly property bool cur: win.mediaFilter === modelData.id
                                width: fGrid.cw; height: 28
                                Chamfer { visible: !fBtn.cur; anchors.fill: parent; cut: 4; fill: fHov.hovered ? Pyro.char2 : Pyro.char1; strokeColor: Pyro.ink; strokeW: 2 }
                                Label { anchors.centerIn: parent; voice: "mono"; size: 10; color: fBtn.cur ? Pyro.hot : Pyro.bone2; text: fBtn.modelData.label }
                                HoverHandler { id: fHov; cursorShape: Qt.PointingHandCursor }
                                TapHandler { onTapped: win.mediaFilter = fBtn.modelData.id }
                            }
                        }
                    }
                }

                // Compact search box
                Item {
                    width: parent.width; height: 30
                    Rectangle { anchors.fill: parent; color: Pyro.ink; border.width: 2; border.color: searchInput.activeFocus ? Pyro.flame : Pyro.char3 }
                    TextInput {
                        id: searchInput
                        anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                        verticalAlignment: TextInput.AlignVCenter
                        color: Pyro.bone; selectionColor: Pyro.ember; selectedTextColor: Pyro.hot
                        font.family: Pyro.mono; font.pixelSize: 10
                        onTextChanged: { win.query = text; win.targetIdx = 0; win.scrollPos = 0; }
                        Keys.onReturnPressed: keyCatcher.forceActiveFocus(Qt.OtherFocusReason)
                        Keys.onEnterPressed: keyCatcher.forceActiveFocus(Qt.OtherFocusReason)
                    }
                    Label {
                        visible: searchInput.text.length === 0 && !searchInput.activeFocus
                        anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                        voice: "mono"; size: 9; color: Pyro.smoke
                        text: "/ filter..."
                    }
                }

                // Sort cycle button
                Item {
                    width: parent.width; height: 28
                    BoneSlab {
                        anchors.fill: parent; small: true
                        hovered: srtHov.hovered; pressed: srtTap.pressed
                        fill: srtHov.hovered ? Pyro.char3 : Pyro.char1
                        Label {
                            anchors.centerIn: parent; voice: "mono"; size: 9; color: Pyro.bone2
                            text: "sort: " + win.sortMode
                        }
                    }
                    HoverHandler { id: srtHov; cursorShape: Qt.PointingHandCursor }
                    TapHandler {
                        id: srtTap
                        onTapped: {
                            if (win.sortMode === "recent") win.sortMode = "used";
                            else if (win.sortMode === "used") win.sortMode = "name";
                            else win.sortMode = "recent";
                        }
                    }
                }
            }
        }

        // ── 4. RIGHT COMPACT DOSSIER & RYOGAMI ACTION CARD ─────────────
        Item {
            id: rightCard
            anchors {
                right: parent.right; rightMargin: Math.round(32 - (1 - win.reveal) * 140)
                verticalCenter: parent.verticalCenter
                verticalCenterOffset: 24
            }
            width: 232
            height: rightCol.implicitHeight + 28
            z: 24

            Chamfer { x: 4; y: 4; width: parent.width; height: parent.height; cut: 8; fill: Pyro.ink; strokeW: 0 }
            Chamfer { anchors.fill: parent; cut: 8; fill: Pyro.char0; strokeColor: Pyro.ink; strokeW: Pyro.stroke }

            Column {
                id: rightCol
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
                spacing: 9

                // Focused title + metadata
                Column {
                    width: parent.width; spacing: 3
                    Label {
                        width: parent.width; voice: "label"; size: 12
                        color: win.toastText.length > 0 ? Pyro.core : Pyro.bone
                        elide: Text.ElideMiddle
                        text: win.toastText.length > 0 ? win.toastText
                            : (win.focusedItem ? win.focusedItem.name : "none")
                    }
                    Label {
                        width: parent.width; voice: "mono"; size: 9; color: Pyro.ash
                        text: win.focusedItem
                            ? ((win.focusedItem.width > 0 ? (win.focusedItem.width + "x" + win.focusedItem.height) : win.focusedItem.type)
                                + (win.focusedItem.tags ? (" \u00B7 " + win.focusedItem.tags) : "")
                                + (win.focusedItem.apply_count > 0 ? (" \u00B7 " + win.focusedItem.apply_count + "x") : ""))
                            : ""
                    }
                }

                // Bold primary SET trigger
                Item {
                    width: parent.width; height: 38
                    BoneSlab {
                        anchors.fill: parent; small: true; selected: true
                        pressed: setTap.pressed
                        fill: setHov.hovered ? Pyro.flame : Pyro.ember
                        Label {
                            anchors.centerIn: parent; voice: "display"; size: 13
                            color: Pyro.hot; text: "SET WALLPAPER"
                        }
                    }
                    HoverHandler { id: setHov; cursorShape: Qt.PointingHandCursor }
                    TapHandler { id: setTap; onTapped: win.applyCurrent("all") }
                }

                // Compact 3-button essential action row
                Row {
                    width: parent.width; spacing: 6
                    Repeater {
                        model: [
                            { id: "screen", label: "SCREEN" },
                            { id: "lock",   label: "LOCK" },
                            { id: "random", label: "RANDOM" }
                        ]
                        delegate: Item {
                            id: secBtn
                            required property var modelData
                            width: Math.floor((rightCol.width - 12) / 3); height: 28
                            BoneSlab {
                                anchors.fill: parent; small: true
                                hovered: sbHov.hovered; pressed: sbTap.pressed
                                fill: sbHov.hovered ? Pyro.char3 : Pyro.char1
                                Label { anchors.centerIn: parent; voice: "mono"; size: 9; color: sbHov.hovered ? Pyro.core : Pyro.bone2; text: secBtn.modelData.label }
                            }
                            HoverHandler { id: sbHov; cursorShape: Qt.PointingHandCursor }
                            TapHandler {
                                id: sbTap
                                onTapped: {
                                    const id = secBtn.modelData.id;
                                    if (id === "random") win.runCmd(["ryogami", "wallpaper", "random"], "random roll");
                                    else win.applyCurrent(id);
                                }
                            }
                        }
                    }
                }

                // Collapsible MORE drawer for extra Ryogami tools
                Item {
                    width: parent.width; height: 26
                    BoneSlab {
                        anchors.fill: parent; small: true
                        hovered: mrHov.hovered
                        fill: win.moreOpen ? Pyro.char2 : (mrHov.hovered ? Pyro.char2 : Pyro.char0)
                        Label {
                            anchors.centerIn: parent; voice: "mono"; size: 9
                            color: win.moreOpen ? Pyro.core : Pyro.ash
                            text: win.moreOpen ? "more \u25B4" : "more \u25BE"
                        }
                    }
                    HoverHandler { id: mrHov; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: win.moreOpen = !win.moreOpen }
                }

                Item {
                    id: moreDrawer
                    width: parent.width
                    height: win.moreOpen ? moreCol.implicitHeight : 0
                    clip: true
                    Behavior on height {
                        enabled: !Settings.motionReduced
                        NumberAnimation { duration: 190; easing.type: Easing.OutBack; easing.overshoot: 1.08 }
                    }

                    Column {
                        id: moreCol
                        width: parent.width; spacing: 5
                        Repeater {
                            model: [
                                { id: "next",    label: "next wallpaper" },
                                { id: "repaint", label: "repaint colours" },
                                { id: "restore", label: "restore previous" },
                                { id: "builtin", label: "open full ryogami" }
                            ]
                            delegate: Item {
                                id: exBtn
                                required property var modelData
                                width: rightCol.width; height: 26
                                BoneSlab {
                                    anchors.fill: parent; small: true
                                    hovered: exHov.hovered; pressed: exTap.pressed
                                    fill: exHov.hovered ? Pyro.ember : Pyro.char1
                                    Label { anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } voice: "mono"; size: 9; color: exHov.hovered ? Pyro.hot : Pyro.bone2; text: exBtn.modelData.label }
                                }
                                HoverHandler { id: exHov; cursorShape: Qt.PointingHandCursor }
                                TapHandler {
                                    id: exTap
                                    onTapped: {
                                        const id = exBtn.modelData.id;
                                        if (id === "next") win.runCmd(["ryogami", "wallpaper", "next"], "next wallpaper");
                                        else if (id === "repaint") win.runCmd(["ryogami", "wallpaper", "repaint"], "repainted colours");
                                        else if (id === "restore") win.runCmd(["ryogami", "wallpaper", "restore"], "restored wallpaper");
                                        else if (id === "builtin") { win.closeRequested(); win.runCmd(["ryogami", "wallpaper", "ui", "builtin"], ""); }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ── 5. FAST BOTTOM JUMP-SCRUBBER (fly across all 86+ cards!) ───
        Item {
            id: scrubber
            visible: win.items.length > 1
            anchors {
                horizontalCenter: parent.horizontalCenter
                bottom: parent.bottom
                bottomMargin: Math.round(14 - (1 - win.reveal) * 50)
            }
            width: Math.min(parent.width - 120, 520)
            height: 22
            z: 30

            // Track
            Rectangle {
                anchors { verticalCenter: parent.verticalCenter; left: parent.left; right: parent.right }
                height: 6
                color: Pyro.ink
                border.width: 1; border.color: Pyro.char3
            }

            // Active progress bar
            Rectangle {
                anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: 1 }
                height: 4
                width: Math.round((parent.width - 2) * (win.items.length > 1 ? (win.scrollPos / (win.items.length - 1)) : 0))
                color: Pyro.ember
            }

            // Gliding expanding burning thumb
            Rectangle {
                readonly property real frac: win.items.length > 1 ? (win.scrollPos / (win.items.length - 1)) : 0
                readonly property bool hot: win._scrubbing || scrubMouse.containsMouse
                x: Math.round(frac * (scrubber.width - width))
                anchors.verticalCenter: parent.verticalCenter
                width: hot ? 18 : 14
                height: hot ? 18 : 14
                color: hot ? Pyro.hot : Pyro.core
                border.width: 2; border.color: Pyro.ink
                Behavior on width { enabled: !Settings.motionReduced; NumberAnimation { duration: 120; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
                Behavior on height { enabled: !Settings.motionReduced; NumberAnimation { duration: 120; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
            }

            // Hover preview tooltip showing target wallpaper name
            Rectangle {
                visible: win._scrubHoverIdx >= 0 && win._scrubHoverIdx < win.items.length
                readonly property real frac: win.items.length > 1 ? (win._scrubHoverIdx / (win.items.length - 1)) : 0
                x: Math.max(0, Math.min(scrubber.width - width, Math.round(frac * scrubber.width - width * 0.5)))
                y: -26
                width: scTipLbl.implicitWidth + 14
                height: 20
                color: Pyro.ink
                border.width: 1; border.color: Pyro.flame
                Label {
                    id: scTipLbl
                    anchors.centerIn: parent
                    voice: "mono"; size: 9; color: Pyro.core
                    text: (win._scrubHoverIdx >= 0 && win._scrubHoverIdx < win.items.length)
                        ? ((win._scrubHoverIdx + 1) + " · " + String(win.items[win._scrubHoverIdx].name || "").slice(0, 24))
                        : ""
                }
            }

            MouseArea {
                id: scrubMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.SizeHorCursor
                function idxAt(mx) {
                    const f = Math.max(0, Math.min(1, mx / Math.max(1, width)));
                    return Math.round(f * Math.max(0, win.items.length - 1));
                }
                onPressed: function(m) {
                    win._scrubbing = true;
                    const idx = idxAt(m.x);
                    win.targetIdx = idx;
                    win.scrollPos = idx;
                    win._scrubHoverIdx = idx;
                }
                onPositionChanged: function(m) {
                    const idx = idxAt(m.x);
                    win._scrubHoverIdx = idx;
                    if (pressed) {
                        win.targetIdx = idx;
                        win.scrollPos = idx;
                    }
                }
                onReleased: win._scrubbing = false
                onCanceled: win._scrubbing = false
                onExited: if (!pressed) win._scrubHoverIdx = -1
            }
        }

        PixelParticles {
            id: sparks
            anchors.fill: parent
            kind: "sparks"
            z: 28
        }
    }
}
