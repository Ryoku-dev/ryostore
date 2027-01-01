/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import "../../theme"
import "../../primitives"
import "../../services"

// Pyromaniac PS2 System Tray Popout & DBusMenu:
// Replaces stock OS tray menus with a riveted chamfered low-poly CharMesh
// hardware panel matching the top bar, dock, and audio mixer. Supports:
//  - "hub" mode: clean list of every active tray app with status & launch/menu.
//  - "menu" mode: live DBusMenu via QsMenuOpener with nested submenu stack,
//    styled checkboxes, radio diamonds, separators, and full keyboard control.
PanelWindow {
    id: pop

    property var targetScreen: null
    property bool open: false
    property string mode: "hub"              // "hub" | "menu"
    property var trayItem: null              // SystemTrayItem when mode === "menu"
    property real anchorX: 1600              // x center in screen coordinates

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
    WlrLayershell.namespace: "pyromaniac-tray"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0

    // Submenu navigation stack: each entry is { handle: QsMenuHandle, title: string }
    property var menuStack: []
    property int activeIdx: -1

    readonly property var _rootHandle: (pop.mode === "menu" && pop.trayItem && pop.trayItem.menu)
        ? pop.trayItem.menu : null
    readonly property var _currentMenuObj: menuStack.length > 0
        ? menuStack[menuStack.length - 1] : null
    readonly property var _currentHandle: _currentMenuObj
        ? _currentMenuObj.handle : _rootHandle
    readonly property string _itemTitle: {
        if (!pop.trayItem) return "System Tray";
        var t = String(pop.trayItem.title || pop.trayItem.tooltipTitle || pop.trayItem.id || "Tray App");
        return t.replace(/[_-]+/g, " ");
    }
    readonly property string _itemSub: {
        if (!pop.trayItem) return "";
        if (pop.menuStack.length > 0) return String(pop.menuStack[pop.menuStack.length - 1].title || "");
        var d = String(pop.trayItem.tooltipDescription || "");
        if (d.length > 0) return d;
        return pop.trayItem.hasMenu ? "menu actions" : "tray item";
    }

    function openHub(x) {
        anchorX = x;
        trayItem = null;
        menuStack = [];
        activeIdx = -1;
        mode = "hub";
        contentLayer.forceActiveFocus();
    }

    function openItemMenu(item, x) {
        if (!item) return;
        anchorX = x;
        trayItem = item;
        menuStack = [];
        activeIdx = -1;
        mode = "menu";
        contentLayer.forceActiveFocus();
    }

    function _goBack() {
        if (menuStack.length > 0) {
            var next = menuStack.slice(0, menuStack.length - 1);
            menuStack = next;
            activeIdx = -1;
            _menuSelPlaced = false;
            _playSlide(-1);
        } else if (pop.mode === "menu" && pop._cameFromHub) {
            pop._cameFromHub = false;
            pop.trayItem = null;
            pop.mode = "hub";
            activeIdx = -1;
            _hubSelPlaced = false;
            _playSlide(-1);
        } else {
            pop.closeRequested();
        }
    }

    property bool _cameFromHub: false
    property bool _posPlaced: false

    // ── unified gliding highlight slab (Hub + DBusMenu) ────────────────
    property real _hubSelT: 0
    property real _hubSelB: 44
    property bool _hubSelPlaced: false

    property real _menuSelT: 0
    property real _menuSelB: 34
    property bool _menuSelPlaced: false

    property real _slideX: 0

    function _playSlide(dir) {
        if (Settings.motionReduced || !pop.open) { _slideX = 0; return; }
        slideAnim.stop();
        slideMove.from = dir * 18;
        slideMove.to = 0;
        slideAnim.restart();
    }

    function _hubRowRect(idx) {
        var t = idx * (44 + 7);
        return { t: t, b: t + 44 };
    }

    function _menuRowRect(idx) {
        var y = 0;
        var list = pop._rawEntries;
        for (var i = 0; i < list.length && i < idx; i++) {
            var sep = !!(list[i] && list[i].isSeparator);
            y += (sep ? 12 : 34) + 4;
        }
        var curSep = (idx >= 0 && idx < list.length && list[idx] && list[idx].isSeparator);
        return { t: y, b: y + (curSep ? 12 : 34) };
    }

    function _moveSelection(idx, snap) {
        if (idx < 0) {
            if (pop.mode === "hub") { hubGlide.stop(); _hubSelPlaced = false; }
            else { menuGlide.stop(); _menuSelPlaced = false; }
            return;
        }
        var isHub = pop.mode === "hub";
        var listLen = isHub ? pop._hubItems.length : pop._rawEntries.length;
        if (idx >= listLen) return;

        var r = isHub ? _hubRowRect(idx) : _menuRowRect(idx);
        var curT = isHub ? _hubSelT : _menuSelT;
        var curB = isHub ? _hubSelB : _menuSelB;
        var placed = isHub ? _hubSelPlaced : _menuSelPlaced;

        if (snap || !placed || Settings.motionReduced || !pop.visible) {
            if (isHub) {
                hubGlide.stop();
                _hubSelT = r.t; _hubSelB = r.b; _hubSelPlaced = true;
            } else {
                menuGlide.stop();
                _menuSelT = r.t; _menuSelB = r.b; _menuSelPlaced = true;
            }
            return;
        }

        var movingDown = r.b >= curB;
        var dist = Math.abs(((r.t + r.b) - (curT + curB)) * 0.5);
        var leadMs = Math.round(Math.min(145, 95 + dist * 0.18));
        var trailMs = Math.round(Math.min(240, 175 + dist * 0.25));

        if (isHub) {
            hubGlide.stop();
            hgT.from = _hubSelT; hgT.to = r.t;
            hgT.duration = movingDown ? trailMs : leadMs;
            hgT.easing.type = movingDown ? Easing.InOutQuad : Easing.OutBack;
            hgT.easing.overshoot = 1.08;
            hgB.from = _hubSelB; hgB.to = r.b;
            hgB.duration = movingDown ? leadMs : trailMs;
            hgB.easing.type = movingDown ? Easing.OutBack : Easing.InOutQuad;
            hgB.easing.overshoot = 1.08;
            hubGlide.restart();
        } else {
            menuGlide.stop();
            mgT.from = _menuSelT; mgT.to = r.t;
            mgT.duration = movingDown ? trailMs : leadMs;
            mgT.easing.type = movingDown ? Easing.InOutQuad : Easing.OutBack;
            mgT.easing.overshoot = 1.08;
            mgB.from = _menuSelB; mgB.to = r.b;
            mgB.duration = movingDown ? leadMs : trailMs;
            mgB.easing.type = movingDown ? Easing.OutBack : Easing.InOutQuad;
            mgB.easing.overshoot = 1.08;
            menuGlide.restart();
        }
    }

    onActiveIdxChanged: _moveSelection(activeIdx, false)
    onModeChanged: {
        _hubSelPlaced = false;
        _menuSelPlaced = false;
    }

    ParallelAnimation {
        id: hubGlide
        NumberAnimation { id: hgT; target: pop; property: "_hubSelT" }
        NumberAnimation { id: hgB; target: pop; property: "_hubSelB" }
    }
    ParallelAnimation {
        id: menuGlide
        NumberAnimation { id: mgT; target: pop; property: "_menuSelT" }
        NumberAnimation { id: mgB; target: pop; property: "_menuSelB" }
    }
    SequentialAnimation {
        id: slideAnim
        NumberAnimation { id: slideMove; target: pop; property: "_slideX"; duration: 150; easing.type: Easing.OutCubic }
    }

    onTrayItemChanged: {
        menuStack = [];
        activeIdx = -1;
        _menuSelPlaced = false;
    }

    onOpenChanged: {
        if (open) {
            menuStack = [];
            activeIdx = -1;
            _cameFromHub = false;
            _hubSelPlaced = false;
            _menuSelPlaced = false;
            _posPlaced = false;
            _slideX = 0;
            openAnim.restart();
            contentLayer.forceActiveFocus();
            Qt.callLater(function() { if (pop.open) pop._posPlaced = true; });
        } else {
            _posPlaced = false;
            closeAnim.restart();
        }
    }
    Component.onCompleted: if (open) {
        openAnim.restart();
        contentLayer.forceActiveFocus();
        Qt.callLater(function() { if (pop.open) pop._posPlaced = true; });
    }

    QsMenuOpener {
        id: menuOpener
        menu: pop.open && pop.mode === "menu" ? pop._currentHandle : null
    }

    readonly property var _rawEntries: {
        var c = menuOpener.children;
        if (!c || c.values === undefined) return [];
        var vals = c.values;
        var out = [];
        for (var i = 0; i < vals.length; i++) {
            if (vals[i]) out.push(vals[i]);
        }
        return out;
    }

    readonly property var _hubItems: {
        var c = SystemTray.items;
        if (!c || c.values === undefined) return [];
        var vals = c.values;
        var out = [];
        for (var i = 0; i < vals.length; i++) {
            if (vals[i]) out.push(vals[i]);
        }
        return out;
    }

    function _stepSelection(delta) {
        var count = pop.mode === "hub" ? pop._hubItems.length : pop._rawEntries.length;
        if (count === 0) return;
        var cur = pop.activeIdx;
        for (var tries = 0; tries < count; tries++) {
            cur = (cur + delta + count) % count;
            if (pop.mode === "hub") {
                pop.activeIdx = cur;
                return;
            }
            var e = pop._rawEntries[cur];
            if (e && !e.isSeparator && e.enabled) {
                pop.activeIdx = cur;
                return;
            }
        }
    }

    function _activateCurrent() {
        var idx = pop.activeIdx;
        if (idx < 0) return;
        if (pop.mode === "hub") {
            if (idx < pop._hubItems.length) {
                var ti = pop._hubItems[idx];
                if (ti.onlyMenu && ti.hasMenu) {
                    pop._cameFromHub = true;
                    pop.openItemMenu(ti, pop.anchorX);
                } else {
                    ti.activate();
                    pop.closeRequested();
                }
            }
            return;
        }
        if (idx < pop._rawEntries.length) {
            pop._triggerMenuEntry(pop._rawEntries[idx]);
        }
    }

    function _triggerMenuEntry(entry) {
        if (!entry || entry.isSeparator || !entry.enabled) return;
        if (entry.hasChildren) {
            var next = pop.menuStack.slice();
            next.push({
                handle: entry,
                title: String(entry.text || "Submenu").replace(/&/g, "")
            });
            pop.menuStack = next;
            pop.activeIdx = -1;
            pop._menuSelPlaced = false;
            pop._playSlide(1);
            return;
        }
        entry.triggered();
        pop.closeRequested();
    }

    property real prog: 0
    NumberAnimation {
        id: openAnim
        target: pop
        property: "prog"
        to: 1
        duration: Settings.motionReduced ? 1 : Pyro.dissolve
        easing.type: Easing.OutQuad
    }
    SequentialAnimation {
        id: closeAnim
        NumberAnimation {
            target: pop
            property: "prog"
            to: 0
            duration: Settings.motionReduced ? 1 : 150
            easing.type: Easing.InQuad
        }
        ScriptAction { script: pop.exitFinished() }
    }

    Item {
        id: contentLayer
        anchors.fill: parent
        focus: true
        Keys.onPressed: function(ev) {
            if (ev.key === Qt.Key_Escape || ev.key === Qt.Key_Left || ev.key === Qt.Key_Backspace) {
                pop._goBack();
                ev.accepted = true;
            } else if (ev.key === Qt.Key_Down || ev.key === Qt.Key_J) {
                pop._stepSelection(1);
                ev.accepted = true;
            } else if (ev.key === Qt.Key_Up || ev.key === Qt.Key_K) {
                pop._stepSelection(-1);
                ev.accepted = true;
            } else if (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter || ev.key === Qt.Key_Space || ev.key === Qt.Key_Right) {
                pop._activateCurrent();
                ev.accepted = true;
            }
        }

        // Click outside dismisses menu
        MouseArea {
            anchors.fill: parent
            onClicked: function(m) {
                if (m.x < panel.x || m.x > panel.x + panel.width || m.y < panel.y || m.y > panel.y + panel.height)
                    pop.closeRequested();
            }
        }

        // Upward notch pointer aimed straight at the clicked tray icon / bezel
        Rectangle {
            visible: pop.open
            x: Math.max(panel.x + 18, Math.min(panel.x + panel.width - 26, Math.round(pop.anchorX - 6)))
            y: panel.y - 5
            width: 12
            height: 12
            rotation: 45
            color: Pyro.ember
            border.color: Pyro.ink
            border.width: 2
            z: 0

            Behavior on x {
                enabled: pop._posPlaced && !Settings.motionReduced
                NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
            }
        }

        Item {
            id: panel
            readonly property int maxBodyH: Math.max(160, parent.height - Pyro.barHeight - 140)
            readonly property int bodyContentH: pop.mode === "hub"
                ? hubCol.implicitHeight
                : menuCol.implicitHeight

            width: pop.mode === "hub" ? 316 : 292
            height: Math.min(maxBodyH + 92, headerBox.height + 2 + Math.max(44, bodyContentH) + 34)
            x: Math.max(12, Math.min(parent.width - width - 12, Math.round(pop.anchorX - width * 0.5)))
            y: Pyro.barHeight + 12

            Behavior on x {
                enabled: pop._posPlaced && !Settings.motionReduced
                NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
            }
            Behavior on width {
                enabled: pop._posPlaced && !Settings.motionReduced
                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
            }
            Behavior on height {
                enabled: pop._posPlaced && !Settings.motionReduced
                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
            }

            // Hard 8 px ink offset shadow (no blur!)
            Chamfer {
                x: 8; y: 8
                width: parent.width; height: parent.height
                cut: 11
                fill: Pyro.ink
                strokeW: 0
            }

            // Solid chamfered charcoal chassis (zero fillItem FBO risk!)
            Chamfer {
                anchors.fill: parent
                cut: 11
                fill: Pyro.char1
                strokeColor: Pyro.ink
                strokeW: Pyro.stroke
            }

            // Real flat-shaded low-poly horizontal facet strips across the panel
            Item {
                id: facetBg
                anchors.fill: parent
                anchors.margins: 4
                clip: true

                readonly property int rows: Math.max(3, Math.ceil(height / 44))
                readonly property real rowH: height / rows

                Repeater {
                    model: facetBg.rows
                    delegate: Item {
                        id: facRow
                        required property int index
                        readonly property bool alt: (index & 1) === 0
                        y: Math.round(index * facetBg.rowH)
                        width: facetBg.width
                        height: Math.ceil(facetBg.rowH) + 1

                        Shape {
                            anchors.fill: parent
                            preferredRendererType: Shape.GeometryRenderer
                            antialiasing: false
                            ShapePath {
                                fillColor: facRow.index === 0 ? Pyro.char2
                                    : (facRow.alt ? Pyro.char1 : Pyro.char0)
                                strokeColor: Pyro.ink
                                strokeWidth: 1
                                startX: 0; startY: 0
                                PathLine { x: facRow.width; y: 0 }
                                PathLine { x: facRow.alt ? facRow.width : 0; y: facRow.height }
                                PathLine { x: 0; y: 0 }
                            }
                            ShapePath {
                                fillColor: facRow.index === 0 ? Pyro.char3
                                    : (facRow.alt ? Pyro.char0 : Pyro.char1)
                                strokeColor: Pyro.ink
                                strokeWidth: 1
                                startX: facRow.alt ? 0 : facRow.width; startY: 0
                                PathLine { x: facRow.width; y: facRow.height }
                                PathLine { x: 0; y: facRow.height }
                                PathLine { x: facRow.alt ? 0 : facRow.width; y: 0 }
                            }
                        }
                    }
                }
            }

            // Crisp outer 11 px chamfered ink border re-stroked over facets
            Chamfer {
                anchors.fill: parent
                cut: 11
                fill: "transparent"
                strokeColor: Pyro.ink
                strokeW: Pyro.stroke
                z: 2
            }

            // 4 corner screw rivets
            Rectangle { x: 9; y: 8; width: 3; height: 3; color: Pyro.ash; border.color: Pyro.ink; border.width: 1; z: 3 }
            Rectangle { x: parent.width - 12; y: 8; width: 3; height: 3; color: Pyro.ash; border.color: Pyro.ink; border.width: 1; z: 3 }
            Rectangle { x: 9; y: parent.height - 11; width: 3; height: 3; color: Pyro.smoke; border.color: Pyro.ink; border.width: 1; z: 3 }
            Rectangle { x: parent.width - 12; y: parent.height - 11; width: 3; height: 3; color: Pyro.smoke; border.color: Pyro.ink; border.width: 1; z: 3 }

            // ── HEADER ─────────────────────────────────────────────────
            Item {
                id: headerBox
                anchors {
                    left: parent.left; right: parent.right; top: parent.top
                    leftMargin: 14; rightMargin: 14; topMargin: 12
                }
                height: 44
                z: 4

                // Back chip (submenu or hub return) vs icon well
                Item {
                    id: headLead
                    anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                    width: (pop.menuStack.length > 0 || (pop.mode === "menu" && pop._cameFromHub)) ? 32 : 34
                    height: 34

                    // Back button when nested
                    Item {
                        visible: pop.menuStack.length > 0 || (pop.mode === "menu" && pop._cameFromHub)
                        anchors.fill: parent
                        BoneSlab {
                            id: backSlab
                            anchors.fill: parent
                            small: true
                            hovered: backHover.hovered
                            pressed: backTap.pressed
                            fill: backHover.hovered ? Pyro.ember : Pyro.char2
                            Label {
                                anchors.centerIn: parent
                                voice: "mono"
                                size: 13
                                color: backHover.hovered ? Pyro.bone : Pyro.core
                                text: "\u2190"
                            }
                        }
                        HoverHandler { id: backHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler { id: backTap; onTapped: pop._goBack() }
                    }

                    // Icon well at root level
                    Rectangle {
                        visible: pop.menuStack.length === 0 && !(pop.mode === "menu" && pop._cameFromHub)
                        anchors.fill: parent
                        color: Pyro.char0
                        border.color: Pyro.ink
                        border.width: 2

                        PyroIcon {
                            visible: pop.mode === "menu" && !!pop.trayItem
                            anchors.centerIn: parent
                            width: 22; height: 22
                            source: pop.trayItem ? String(pop.trayItem.icon || "") : ""
                            sampleSize: 20
                            pixel: 2
                        }

                        // Tray grid emblem in hub mode
                        Grid {
                            visible: pop.mode === "hub"
                            anchors.centerIn: parent
                            columns: 2
                            spacing: 3
                            Repeater {
                                model: 4
                                Rectangle {
                                    required property int index
                                    width: 6; height: 6
                                    color: index === 0 ? Pyro.ember : (index === 1 ? Pyro.flame : Pyro.ash)
                                    border.color: Pyro.ink
                                    border.width: 1
                                }
                            }
                        }
                    }
                }

                Column {
                    anchors {
                        left: headLead.right; leftMargin: 10
                        right: closeBtn.left; rightMargin: 8
                        verticalCenter: parent.verticalCenter
                    }
                    spacing: 1

                    Label {
                        width: parent.width
                        voice: "label"
                        size: 14
                        color: Pyro.bone
                        text: pop.mode === "hub"
                            ? ("System Tray (" + pop._hubItems.length + ")")
                            : pop._itemTitle
                    }

                    Label {
                        width: parent.width
                        voice: "mono"
                        size: 10
                        color: pop.menuStack.length > 0 ? Pyro.flame : Pyro.ash
                        text: pop.mode === "hub"
                            ? "click app  \u00B7  \u25B8 menu"
                            : (pop._itemSub.length > 0 ? pop._itemSub : "actions")
                    }
                }

                // Close chip
                Item {
                    id: closeBtn
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    width: 28; height: 28
                    BoneSlab {
                        anchors.fill: parent
                        small: true
                        hovered: closeHover.hovered
                        pressed: closeTap.pressed
                        fill: closeHover.hovered ? Pyro.ember : Pyro.char2
                        Label {
                            anchors.centerIn: parent
                            voice: "mono"
                            size: 12
                            color: closeHover.hovered ? Pyro.bone : Pyro.ash
                            text: "\u00D7"
                        }
                    }
                    HoverHandler { id: closeHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { id: closeTap; onTapped: pop.closeRequested() }
                }
            }

            // Clean full-width hard ink divider
            Rectangle {
                id: headerRule
                anchors {
                    left: parent.left; right: parent.right; top: headerBox.bottom
                    leftMargin: 14; rightMargin: 14; topMargin: 6
                }
                height: 2
                color: Pyro.ink
                z: 4
            }

            // ── SCROLLABLE BODY (hub list or DBusMenu entries) ─────────
            Flickable {
                id: bodyFlick
                anchors {
                    left: parent.left; right: parent.right
                    top: headerRule.bottom; bottom: parent.bottom
                    leftMargin: 12; rightMargin: 12; topMargin: 10; bottomMargin: 12
                }
                clip: true
                contentWidth: width
                contentHeight: pop.mode === "hub" ? hubCol.implicitHeight : menuCol.implicitHeight
                boundsBehavior: Flickable.StopAtBounds
                z: 4

                // ── MODE A: System Tray Hub (single gliding ember slab) ─
                Item {
                    id: hubWrap
                    visible: pop.mode === "hub"
                    x: pop._slideX
                    width: bodyFlick.width
                    height: hubCol.implicitHeight

                    // Single continuous gliding selection slab behind rows
                    Item {
                        visible: pop._hubSelPlaced && pop.activeIdx >= 0
                        readonly property real minY: Math.min(pop._hubSelT, pop._hubSelB)
                        readonly property real maxY: Math.max(pop._hubSelT, pop._hubSelB)
                        x: 0
                        y: Math.round(minY)
                        width: hubWrap.width
                        height: Math.max(44, Math.round(maxY - minY))
                        z: 1

                        Chamfer {
                            x: 3; y: 3
                            width: parent.width - 3; height: parent.height - 3
                            cut: 5
                            fill: Pyro.ink
                            strokeW: 0
                        }
                        Chamfer {
                            width: parent.width - 3; height: parent.height - 3
                            cut: 5
                            fill: Pyro.ember
                            strokeColor: Pyro.ink
                            strokeW: 2
                        }
                    }

                    Column {
                        id: hubCol
                        width: hubWrap.width
                        spacing: 7
                        z: 2

                        Repeater {
                            model: pop._hubItems
                            delegate: Item {
                                id: hubRow
                                required property var modelData
                                required property int index
                                readonly property bool isSel: pop.activeIdx === index
                                readonly property string titleTxt: String(
                                    (modelData && (modelData.title || modelData.tooltipTitle || modelData.id)) || "App"
                                ).replace(/[_-]+/g, " ")
                                readonly property string subTxt: modelData && modelData.tooltipDescription
                                    ? String(modelData.tooltipDescription)
                                    : (modelData && modelData.hasMenu ? "click or open menu" : "click to open")

                                width: hubCol.width
                                height: 44

                                Chamfer {
                                    x: 3; y: 3
                                    width: parent.width - 3; height: parent.height - 3
                                    cut: 5
                                    fill: Pyro.ink
                                    strokeW: 0
                                    visible: !hubRow.isSel && !rowTap.pressed
                                }

                                Chamfer {
                                    x: rowTap.pressed ? 3 : 0
                                    y: rowTap.pressed ? 3 : 0
                                    width: parent.width - 3; height: parent.height - 3
                                    cut: 5
                                    fill: Pyro.char2
                                    strokeColor: Pyro.ink
                                    strokeW: 2
                                    visible: !hubRow.isSel
                                }

                                Rectangle {
                                    id: hubIconWell
                                    x: (rowTap.pressed ? 3 : 0) + 8
                                    y: (rowTap.pressed ? 3 : 0) + 6
                                    width: 28; height: 28
                                    color: hubRow.isSel ? Pyro.bone : Pyro.char0
                                    border.color: Pyro.ink
                                    border.width: 2

                                    PyroIcon {
                                        anchors.centerIn: parent
                                        width: 20; height: 20
                                        source: hubRow.modelData ? String(hubRow.modelData.icon || "") : ""
                                        sampleSize: 20
                                        pixel: 2
                                        selected: hubRow.isSel
                                    }
                                }

                                Column {
                                    anchors {
                                        left: hubIconWell.right; leftMargin: 10
                                        right: hubMenuBtn.visible ? hubMenuBtn.left : parent.right
                                        rightMargin: 8
                                        verticalCenter: hubIconWell.verticalCenter
                                    }
                                    spacing: 0

                                    Label {
                                        width: parent.width
                                        voice: "label"
                                        size: 12
                                        color: Pyro.bone
                                        text: hubRow.titleTxt
                                    }
                                    Label {
                                        width: parent.width
                                        voice: "mono"
                                        size: 10
                                        color: hubRow.isSel ? Pyro.core : Pyro.ash
                                        text: hubRow.subTxt
                                    }
                                }

                                HoverHandler {
                                    id: rowHover
                                    cursorShape: Qt.PointingHandCursor
                                    onHoveredChanged: if (hovered) pop.activeIdx = hubRow.index
                                }
                                TapHandler {
                                    id: rowTap
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    onTapped: function(_pt, btn) {
                                        var ti = hubRow.modelData;
                                        if (!ti) return;
                                        if (btn === Qt.RightButton || (ti.onlyMenu && ti.hasMenu)) {
                                            pop._cameFromHub = true;
                                            pop.openItemMenu(ti, pop.anchorX);
                                            pop._playSlide(1);
                                        } else {
                                            ti.activate();
                                            pop.closeRequested();
                                        }
                                    }
                                }

                                // Dedicated menu button chip when app exposes a DBusMenu
                                Item {
                                    id: hubMenuBtn
                                    visible: !!(hubRow.modelData && hubRow.modelData.hasMenu)
                                    anchors {
                                        right: parent.right; rightMargin: 9
                                        verticalCenter: hubIconWell.verticalCenter
                                    }
                                    width: 26; height: 24

                                    Rectangle {
                                        anchors.fill: parent
                                        color: hmHover.hovered ? Pyro.bone : Pyro.char0
                                        border.color: Pyro.ink
                                        border.width: 2
                                        Label {
                                            anchors.centerIn: parent
                                            voice: "mono"
                                            size: 12
                                            color: hmHover.hovered ? Pyro.ink : Pyro.core
                                            text: "\u25B8"
                                        }
                                    }
                                    HoverHandler { id: hmHover; cursorShape: Qt.PointingHandCursor }
                                    TapHandler {
                                        onTapped: {
                                            pop._cameFromHub = true;
                                            pop.openItemMenu(hubRow.modelData, pop.anchorX);
                                            pop._playSlide(1);
                                        }
                                    }
                                }
                            }
                        }

                        // Empty state
                        Label {
                            visible: pop._hubItems.length === 0
                            width: hubCol.width
                            horizontalAlignment: Text.AlignHCenter
                            topPadding: 12
                            bottomPadding: 12
                            voice: "mono"
                            size: 11
                            color: Pyro.smoke
                            text: "no tray icons active"
                        }
                    }
                }

                // ── MODE B: Live DBusMenu (single gliding ember slab) ──
                Item {
                    id: menuWrap
                    visible: pop.mode === "menu"
                    x: pop._slideX
                    width: bodyFlick.width
                    height: menuCol.implicitHeight

                    // Single continuous gliding selection slab behind entries
                    Item {
                        visible: pop._menuSelPlaced && pop.activeIdx >= 0
                        readonly property real minY: Math.min(pop._menuSelT, pop._menuSelB)
                        readonly property real maxY: Math.max(pop._menuSelT, pop._menuSelB)
                        x: 0
                        y: Math.round(minY)
                        width: menuWrap.width
                        height: Math.max(24, Math.round(maxY - minY))
                        z: 1

                        Chamfer {
                            x: 2; y: 2
                            width: parent.width - 2; height: parent.height - 2
                            cut: 4
                            fill: Pyro.ink
                            strokeW: 0
                        }
                        Chamfer {
                            width: parent.width - 2; height: parent.height - 2
                            cut: 4
                            fill: Pyro.ember
                            strokeColor: Pyro.ink
                            strokeW: 2
                        }
                    }

                    Column {
                        id: menuCol
                        width: menuWrap.width
                        spacing: 4
                        z: 2

                        Repeater {
                            model: pop._rawEntries
                            delegate: Item {
                                id: entryWrap
                                required property var modelData
                                required property int index
                                readonly property bool isSep: !!(modelData && modelData.isSeparator)
                                readonly property bool isEnabled: !!(modelData && modelData.enabled)
                                readonly property bool isSub: !!(modelData && modelData.hasChildren)
                                readonly property bool isSel: !isSep && isEnabled && pop.activeIdx === index
                                readonly property int btnType: modelData ? Number(modelData.buttonType || 0) : 0
                                readonly property bool isChecked: modelData ? (Number(modelData.checkState || 0) === Qt.Checked) : false
                                readonly property bool isPartial: modelData ? (Number(modelData.checkState || 0) === Qt.PartiallyChecked) : false
                                readonly property string cleanText: modelData
                                    ? String(modelData.text || "").replace(/&&/g, "\x00").replace(/&/g, "").replace(/\x00/g, "&")
                                    : ""

                                width: menuCol.width
                                height: isSep ? 12 : 34

                                // Styled PS2 separator with centered diamond notch
                                Item {
                                    visible: entryWrap.isSep
                                    anchors.fill: parent
                                    Rectangle {
                                        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 4; rightMargin: 4 }
                                        height: 2
                                        color: Pyro.ink
                                    }
                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: 6; height: 6
                                        rotation: 45
                                        color: Pyro.char3
                                        border.color: Pyro.ink
                                        border.width: 1
                                    }
                                }

                                // Interactive menu entry (background owned by single gliding slab)
                                Item {
                                    visible: !entryWrap.isSep
                                    anchors.fill: parent

                                    Row {
                                        anchors {
                                            left: parent.left; leftMargin: 8
                                            right: parent.right; rightMargin: 10
                                            verticalCenter: parent.verticalCenter
                                        }
                                        spacing: 8

                                        // Checkbox (buttonType === 1)
                                        Rectangle {
                                            visible: entryWrap.btnType === QsMenuButtonType.CheckBox
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 14; height: 14
                                            color: entryWrap.isSel ? Pyro.bone : Pyro.char0
                                            border.color: Pyro.ink
                                            border.width: 2

                                            Rectangle {
                                                visible: entryWrap.isChecked
                                                anchors.centerIn: parent
                                                width: 6; height: 6
                                                color: entryWrap.isSel ? Pyro.ember : Pyro.flame
                                            }
                                            Rectangle {
                                                visible: entryWrap.isPartial
                                                anchors.centerIn: parent
                                                width: 6; height: 2
                                                color: Pyro.ash
                                            }
                                        }

                                        // Radio diamond (buttonType === 2)
                                        Rectangle {
                                            visible: entryWrap.btnType === QsMenuButtonType.RadioButton
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 12; height: 12
                                            rotation: 45
                                            color: entryWrap.isSel ? Pyro.bone : Pyro.char0
                                            border.color: Pyro.ink
                                            border.width: 2

                                            Rectangle {
                                                visible: entryWrap.isChecked
                                                anchors.centerIn: parent
                                                width: 5; height: 5
                                                color: entryWrap.isSel ? Pyro.ember : Pyro.core
                                            }
                                        }

                                        // Entry icon when provided
                                        PyroIcon {
                                            visible: entryWrap.modelData && String(entryWrap.modelData.icon || "").length > 0
                                                && entryWrap.btnType === QsMenuButtonType.None
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 16; height: 16
                                            source: entryWrap.modelData ? String(entryWrap.modelData.icon || "") : ""
                                            sampleSize: 16
                                            pixel: 2
                                            selected: entryWrap.isSel
                                        }

                                        Label {
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: Math.max(40, parent.width - (entryWrap.isSub ? 20 : 4)
                                                - ((entryWrap.btnType !== QsMenuButtonType.None
                                                    || (entryWrap.modelData && String(entryWrap.modelData.icon || "").length > 0)) ? 24 : 0))
                                            voice: "label"
                                            size: 12
                                            color: !entryWrap.isEnabled ? Pyro.smoke
                                                : (entryWrap.isSel ? Pyro.bone : Pyro.bone2)
                                            text: entryWrap.cleanText
                                        }

                                        Label {
                                            visible: entryWrap.isSub
                                            anchors.verticalCenter: parent.verticalCenter
                                            voice: "mono"
                                            size: 12
                                            color: entryWrap.isSel ? Pyro.core : Pyro.flame
                                            text: "\u25B8"
                                        }
                                    }

                                    HoverHandler {
                                        id: entryHover
                                        cursorShape: entryWrap.isEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                        onHoveredChanged: if (hovered && entryWrap.isEnabled) pop.activeIdx = entryWrap.index
                                    }
                                    TapHandler {
                                        id: entryTap
                                        enabled: entryWrap.isEnabled
                                        onTapped: pop._triggerMenuEntry(entryWrap.modelData)
                                    }
                                }
                            }
                        }

                        // Loading / empty state while DBusMenu fetches entries
                        Label {
                            visible: pop._rawEntries.length === 0
                            width: menuCol.width
                            horizontalAlignment: Text.AlignHCenter
                            topPadding: 14
                            bottomPadding: 14
                            voice: "mono"
                            size: 11
                            color: Pyro.ash
                            text: pop._currentHandle ? "loading menu..." : "no actions available"
                        }
                    }
                }
            }
        }
    }

    Dissolve {
        anchors.fill: parent
        source: contentLayer
        progress: pop.prog
        pixel: 3
        visible: pop.prog < 1
    }
}
