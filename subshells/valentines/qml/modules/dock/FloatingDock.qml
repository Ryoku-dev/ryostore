/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "../../theme"
import "../../primitives"
import "../../services"

PanelWindow {
    id: dockWin

    property var targetScreen: null
    property bool forceReveal: Runtime.dockForceReveal
    screen: targetScreen

    visible: Settings.dockEnabled
    color: "transparent"

    anchors {
        bottom: true
        left: true
        right: true
    }
    implicitHeight: Dimens.dockHeight + Dimens.chromeInset * 2 + 190
    exclusiveZone: (!Settings.dockAutohide && visible) ? (Dimens.dockHeight + Dimens.chromeInset) : 0
    WlrLayershell.namespace: "valentines:dock"
    WlrLayershell.layer: WlrLayer.Top

    mask: Region {
        item: maskItem
    }

    Item {
        id: maskItem
        readonly property real openW: Math.max(dockGlass.width, previewHost.visible ? previewHost.width : 0) + 48
        readonly property real maskW: dockWin._revealed
            ? Math.min(dockWin.width, Math.ceil(openW / 64) * 64)
            : Math.min(dockWin.width, Math.max(420, Math.ceil((dockGlass.width + 64) / 64) * 64))
        x: (dockWin.width - maskW) * 0.5
        width: maskW
        y: !dockWin._revealed
            ? (dockWin.height - 6)
            : (previewHost.visible ? Math.max(0, previewHost.y - 8) : Math.max(0, dockGlass.y - 34))
        height: Math.max(6, dockWin.height - y)
    }

    ValenBackdrop {
        id: dockBackdrop
        targetScreen: dockWin.screen
        needed: dockWin.visible && (dockWin._revealed || slideSpring.value < 80) && Settings.glassBlur && !Motion.reducedMotion
    }

    property bool _edgeHovered: false
    property bool _dockHovered: false
    property bool _previewHovered: false
    property bool _menuOpen: Runtime.dockMenuOpen && !!Runtime.targetScreen
        && !!dockWin.targetScreen && Runtime.targetScreen.name === dockWin.targetScreen.name
    property bool _revealed: !Settings.dockAutohide || forceReveal || _edgeHovered || _dockHovered || _previewHovered || _menuOpen

    property real _pointerX: -1000
    property bool _pointerOnStrip: false
    property var _previewItem: null
    property real _previewCenterX: 0

    property var _menuAnchorItem: null
    property bool _menuAnchorFixed: false
    property real _menuAnchorFixedX: 0

    // Live menu anchor: follows the clicked item as the dock magnifies and
    // settles back after the overlay takes pointer focus. The extra deps keep
    // the mapping reactive when an item or its parent slot changes width.
    readonly property real _menuLiveAnchorX: {
        if (!_menuOpen) return Runtime.dockMenuAnchorX;
        var it = _menuAnchorItem;
        if (it) {
            try {
                if (it.width > 0 && it.parent) {
                    var deps = it.x + it.width + it.parent.x + it.parent.width
                        + dockGlass.x + dockGlass.width;
                    var pt = it.mapToItem(dockWin.contentItem, it.width * 0.5, 0);
                    return pt.x + deps * 0.0;
                }
            } catch (e) {
                return dockGlass.x + dockGlass.width * 0.5;
            }
        }
        if (_menuAnchorFixed) return _menuAnchorFixedX;
        return dockGlass.x + dockGlass.width * 0.5;
    }

    // Keep the popout neck glued to the real dock rect instead of the
    // snapshot taken on open, so dock magnification settling never leaves
    // glass shoulders wider than the dock.
    Binding {
        target: Runtime
        property: "dockMenuAnchorX"
        when: dockWin._menuOpen
        value: dockWin._menuLiveAnchorX
    }

    Binding {
        target: Runtime
        property: "dockMenuDockX"
        when: dockWin._menuOpen
        value: dockGlass.x
    }

    Binding {
        target: Runtime
        property: "dockMenuDockW"
        when: dockWin._menuOpen
        value: dockGlass.width
    }

    on_EdgeHoveredChanged: _syncReveal()
    on_DockHoveredChanged: _syncReveal()
    on_PreviewHoveredChanged: _syncReveal()
    onForceRevealChanged: _syncReveal()
    on_MenuOpenChanged: {
        if (_menuOpen) {
            _previewItem = null;
            previewHideTimer.stop();
        } else {
            _menuAnchorItem = null;
        }
        _syncReveal();
    }

    Connections {
        target: Settings
        function onDockAutohideChanged() { dockWin._syncReveal(); }
    }

    function openDockMenuFor(item, anchorItem, anchorOverride) {
        var ax = anchorOverride !== undefined ? anchorOverride : 0;
        dockWin._menuAnchorItem = anchorItem || null;
        dockWin._menuAnchorFixed = !anchorItem && anchorOverride !== undefined;
        dockWin._menuAnchorFixedX = ax;
        if (anchorItem) {
            var pt = anchorItem.mapToItem(dockWin.contentItem, anchorItem.width * 0.5, 0);
            ax = pt.x;
        } else if (anchorOverride === undefined) {
            ax = dockGlass.x + dockGlass.width * 0.5;
        }
        dockWin._previewItem = null;
        previewHideTimer.stop();
        Runtime.toggleDockMenu(item || null, dockWin.targetScreen || dockWin.screen,
            ax, dockGlass.x, dockGlass.width);
    }

    function _syncReveal() {
        if (!Settings.dockAutohide || forceReveal || _edgeHovered || _dockHovered || _previewHovered || _menuOpen) {
            hideDelay.stop();
            _revealed = true;
        } else {
            hideDelay.restart();
        }
    }

    Timer {
        id: hideDelay
        interval: 480
        onTriggered: {
            if (!dockWin._edgeHovered && !dockWin._dockHovered && !dockWin._previewHovered
                    && !dockWin._menuOpen && !dockWin.forceReveal && Settings.dockAutohide) {
                dockWin._revealed = false;
                dockWin._previewItem = null;
            }
        }
    }

    Timer {
        id: previewHideTimer
        interval: 220
        onTriggered: {
            if (!dockWin._previewHovered && !dockWin._pointerOnStrip) {
                dockWin._previewItem = null;
            }
        }
    }

    ValenSpring {
        id: slideSpring
        stiffness: Motion.springLiquid.stiffness
        dampingRatio: Motion.springLiquid.dampingRatio
        target: dockWin._revealed ? 0.0 : (Dimens.dockHeight + Dimens.chromeInset * 2 + 28)
        Component.onCompleted: snapTo(dockWin._revealed ? 0.0 : (Dimens.dockHeight + Dimens.chromeInset * 2 + 28))
    }

    readonly property var dockItems: {
        var pins = DockService.pins || [];
        var wins = WmBridge.windows || [];
        var out = [];
        var seen = {};

        function matchWindows(key) {
            var res = [];
            for (var w = 0; w < wins.length; ++w) {
                var aid = String(wins[w].appId || "").toLowerCase();
                if (aid.length === 0) continue;
                if (aid === key || aid.indexOf(key) >= 0 || (key.indexOf(aid) >= 0 && aid.length > 2)) {
                    res.push(wins[w]);
                }
            }
            return res;
        }

        for (var i = 0; i < pins.length; ++i) {
            var pid = String(pins[i]);
            var key = pid.toLowerCase();
            if (key.length === 0) continue;
            seen[key] = true;
            var entry = AppService.findById(pid);
            var mw = matchWindows(key);
            if (!entry && mw.length === 0) continue;
            var focusedWin = null;
            for (var f = 0; f < mw.length; ++f) { if (mw[f].focused) { focusedWin = mw[f]; break; } }
            var primaryWin = focusedWin || (mw.length > 0 ? mw[0] : null);
            out.push({
                id: pid,
                name: entry ? entry.name : pid,
                icon: entry ? entry.icon : "",
                entry: entry,
                running: mw.length > 0,
                focused: focusedWin !== null,
                windowCount: mw.length,
                windows: mw,
                windowId: primaryWin ? primaryWin.id : null
            });
        }

        for (var j = 0; j < wins.length; ++j) {
            var win = wins[j];
            var wid = String(win.appId || "");
            if (wid.length === 0) continue;
            var wKey = wid.toLowerCase();
            var already = false;
            for (var k in seen) {
                if (wKey === k || wKey.indexOf(k) >= 0 || (k.indexOf(wKey) >= 0 && wKey.length > 2)) {
                    already = true;
                    break;
                }
            }
            if (already) continue;
            seen[wKey] = true;
            var wEntry = AppService.findById(wid);
            var wMatches = matchWindows(wKey);
            var wFoc = false;
            for (var wf = 0; wf < wMatches.length; ++wf) if (wMatches[wf].focused) wFoc = true;
            out.push({
                id: wid,
                name: wEntry ? wEntry.name : wid,
                icon: wEntry ? wEntry.icon : "",
                entry: wEntry,
                running: true,
                focused: wFoc,
                windowCount: wMatches.length,
                windows: wMatches,
                windowId: win.id
            });
        }

        return out;
    }

    Item {
        id: edgeTrigger
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: maskItem.width
        height: dockWin._revealed ? (Dimens.chromeInset + 4) : 6
        z: 50

        Rectangle {
            visible: Settings.dockAutohide && !dockWin._revealed
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 2
            width: 56
            height: 3
            radius: 1.5
            color: ValenPalette.withAlpha(ValenPalette.primary, 0.55)
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
            onEntered: dockWin._edgeHovered = true
            onExited: dockWin._edgeHovered = false
        }
    }

    Item {
        id: previewHost
        visible: dockWin._previewItem !== null && dockWin._previewItem.running && dockWin._revealed && !dockWin._menuOpen
        anchors.bottom: dockGlass.top
        anchors.bottomMargin: 12
        x: Math.max(16, Math.min(dockWin.width - width - 16, dockWin._previewCenterX - width * 0.5))
        width: previewRow.implicitWidth + 24
        height: 146
        opacity: visible ? 1.0 : 0.0
        scale: visible ? 1.0 : 0.92

        Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 160 } }
        Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutBack; easing.overshoot: 1.4 } }

        HoverHandler {
            onHoveredChanged: {
                dockWin._previewHovered = hovered;
                if (!hovered) previewHideTimer.restart();
            }
        }

        GlassSurface {
            anchors.fill: parent
            radius: 22
            backdrop: dockBackdrop
            screenX: previewHost.x
            screenY: Math.max(0, dockBackdrop.screenH - dockWin.height + previewHost.y)
            magnifyMul: 0.0
            blurRadius: 12
            tintStrength: 0.44
            rimStrength: 0.80

            Row {
                id: previewRow
                anchors.centerIn: parent
                spacing: 10

                Repeater {
                    model: (dockWin._previewItem && dockWin._previewItem.windows)
                        ? dockWin._previewItem.windows.slice(0, 3) : []

                    delegate: ValenTap {
                        id: pvTile
                        required property var modelData
                        width: 174
                        height: 124
                        radius: 14
                        baseColor: modelData.focused
                            ? ValenPalette.withAlpha(ValenPalette.container, 0.55)
                            : ValenPalette.withAlpha(ValenPalette.surface, 0.65)
                        onClicked: {
                            WmBridge.focusWindow(modelData.id);
                            dockWin._previewItem = null;
                        }
                        onMiddleClicked: WmBridge.closeWindow(modelData.id)

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 7
                            spacing: 5

                            ClippingRectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: 9
                                color: ValenPalette.background

                                ValenSafeCapture {
                                    anchors.fill: parent
                                    want: previewHost.visible ? WmBridge.toplevelFor(pvTile.modelData.id) : null
                                    wantLive: previewHost.visible
                                    visible: hasContent
                                }

                                Rectangle {
                                    anchors.top: parent.top
                                    anchors.left: parent.left
                                    anchors.margins: 5
                                    width: wsBadge.implicitWidth + 10
                                    height: 17
                                    radius: 8.5
                                    color: "#B80A090D"
                                    Text {
                                        id: wsBadge
                                        anchors.centerIn: parent
                                        text: "WS " + String(pvTile.modelData.workspaceId || "1")
                                        color: ValenPalette.primary
                                        font.family: Type.uiFamily
                                        font.weight: Font.DemiBold
                                        font.pixelSize: 10
                                        font.features: Type.tabularFeatures
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Text {
                                    Layout.fillWidth: true
                                    text: pvTile.modelData.title || pvTile.modelData.appId
                                    color: ValenPalette.text
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                }
                                ValenTap {
                                    width: 18; height: 18; radius: 9
                                    onClicked: WmBridge.closeWindow(pvTile.modelData.id)
                                    MaterialIcon { anchors.centerIn: parent; icon: "close"; size: 12; color: ValenPalette.text3 }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    GlassSurface {
        id: dockGlass
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Dimens.chromeInset
        width: Math.min(dockRow.implicitWidth + 28, dockWin.width - 32)
        height: Dimens.dockHeight
        radius: 26
        dockStyle: true
        backdrop: dockBackdrop
        screenX: dockGlass.x
        screenY: Math.max(0, dockBackdrop.screenH - Dimens.dockHeight - Dimens.chromeInset + slideSpring.value)
        magnifyMul: 0.72
        blurRadius: Math.max(8, Settings.glassBlurRadius)
        tintStrength: Math.min(0.36, Settings.glassTint + 0.04)
        rimStrength: Math.max(0.75, Settings.glassRim)
        sweepKey: MediaService.trackKey
        visible: slideSpring.value < (Dimens.dockHeight + Dimens.chromeInset * 2 + 20)

        transform: Translate { y: slideSpring.value }

        Behavior on width {
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }

        HoverHandler {
            onHoveredChanged: {
                dockWin._dockHovered = hovered;
                if (!hovered) {
                    dockWin._pointerOnStrip = false;
                    previewHideTimer.restart();
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.RightButton
            onClicked: (ev) => {
                var pt = mapToItem(dockWin.contentItem, ev.x, ev.y);
                dockWin.openDockMenuFor(null, null, pt.x);
            }
        }

        Row {
            id: dockRow
            anchors.centerIn: parent
            spacing: 8

            ValenTap {
                id: ipodDockBtn
                width: 48
                height: 48
                radius: 15
                anchors.verticalCenter: parent.verticalCenter
                baseColor: Runtime.launcherOpen ? ValenPalette.container : ValenPalette.fill
                onClicked: Runtime.toggleLauncher(dockWin.screen)
                onRightClicked: dockWin.openDockMenuFor(null, ipodDockBtn)

                ValenTag {
                    anchors.centerIn: parent
                    width: 24
                    height: 26
                    initialOnly: true
                    clickable: false
                    animate: false
                    ink: Runtime.launcherOpen ? ValenPalette.textOnContainer : ValenPalette.primary
                }
            }

            Rectangle {
                width: 1
                height: 30
                anchors.verticalCenter: parent.verticalCenter
                color: ValenPalette.hairline
            }

            Item {
                id: iconStrip
                width: appRow.implicitWidth
                height: Dimens.dockHeight
                anchors.verticalCenter: parent.verticalCenter

                HoverHandler {
                    onHoveredChanged: {
                        dockWin._pointerOnStrip = hovered;
                        if (!hovered) previewHideTimer.restart();
                    }
                    onPointChanged: {
                        if (hovered) dockWin._pointerX = point.position.x;
                    }
                }

                Row {
                    id: appRow
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    Repeater {
                        model: dockWin.dockItems

                        delegate: Item {
                            id: appSlot
                            required property var modelData
                            required property int index

                            readonly property real baseSize: 48
                            readonly property real baseSlotW: Math.round(baseSize * 0.94 + 6)
                            readonly property real slotCenterX: x + baseSlotW * 0.5
                            readonly property real dist: dockWin._pointerOnStrip
                                ? Math.abs(dockWin._pointerX - slotCenterX) : 999
                            readonly property real bell: dist < 118
                                ? 0.5 * (1.0 + Math.cos(Math.PI * dist / 118.0)) : 0.0
                            readonly property real targetMag: Motion.reducedMotion ? 1.0 : (1.0 + 0.38 * bell)

                            property real mag: targetMag
                            Behavior on mag {
                                NumberAnimation { duration: 110; easing.type: Easing.OutQuad }
                            }

                            width: Math.round(baseSize * (0.94 + 0.22 * (mag - 1.0) / 0.38) + 6)
                            height: Dimens.dockHeight

                            property real bounceY: 0
                            SequentialAnimation {
                                id: launchBounce
                                NumberAnimation { target: appSlot; property: "bounceY"; to: -18; duration: 150; easing.type: Easing.OutQuad }
                                NumberAnimation { target: appSlot; property: "bounceY"; to: 0; duration: 160; easing.type: Easing.InQuad }
                                NumberAnimation { target: appSlot; property: "bounceY"; to: -9; duration: 110; easing.type: Easing.OutQuad }
                                NumberAnimation { target: appSlot; property: "bounceY"; to: 0; duration: 120; easing.type: Easing.InQuad }
                            }

                            Rectangle {
                                visible: appTap.hovered && !appSlot.modelData.running
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: -height - 16 - (appSlot.mag - 1.0) * 24
                                width: tipLbl.implicitWidth + 16
                                height: 24
                                radius: 12
                                color: "#E60E0D12"
                                border.width: 1
                                border.color: ValenPalette.hairline

                                Text {
                                    id: tipLbl
                                    anchors.centerIn: parent
                                    text: appSlot.modelData.name
                                    color: ValenPalette.text
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 11
                                }
                            }

                            ValenTap {
                                id: appTap
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: (parent.height - height) * 0.5 - (appSlot.mag - 1.0) * 24 + appSlot.bounceY
                                width: appSlot.baseSize * appSlot.mag
                                height: width
                                radius: Math.round(width * 0.30)
                                baseColor: appSlot.modelData.focused
                                    ? ValenPalette.withAlpha(ValenPalette.container, 0.65)
                                    : ValenPalette.withAlpha(ValenPalette.surface2, 0.45)

                                onHoveredChanged: {
                                    if (hovered && appSlot.modelData.running) {
                                        previewHideTimer.stop();
                                        dockWin._previewItem = appSlot.modelData;
                                        var mapped = appSlot.mapToItem(dockWin.contentItem, appSlot.width * 0.5, 0);
                                        dockWin._previewCenterX = mapped.x;
                                    }
                                }

                                onClicked: {
                                    if (appSlot.modelData.running && appSlot.modelData.windowId !== null) {
                                        WmBridge.focusWindow(appSlot.modelData.windowId);
                                    } else if (appSlot.modelData.entry) {
                                        if (!Motion.reducedMotion) launchBounce.restart();
                                        AppService.launch(appSlot.modelData.entry);
                                    } else {
                                        if (!Motion.reducedMotion) launchBounce.restart();
                                        Quickshell.execDetached([appSlot.modelData.id]);
                                    }
                                }
                                onMiddleClicked: {
                                    if (appSlot.modelData.entry) {
                                        if (!Motion.reducedMotion) launchBounce.restart();
                                        AppService.launch(appSlot.modelData.entry);
                                    }
                                }
                                onRightClicked: dockWin.openDockMenuFor(appSlot.modelData, appTap)

                                IconImage {
                                    id: dockIco
                                    anchors.centerIn: parent
                                    width: Math.round(parent.width * 0.68)
                                    height: width
                                    visible: status === Image.Ready
                                    source: appSlot.modelData.icon ? Quickshell.iconPath(appSlot.modelData.icon, true) : ""
                                }

                                Item {
                                    anchors.fill: parent
                                    visible: dockIco.status !== Image.Ready

                                    Text {
                                        anchors.centerIn: parent
                                        text: String(appSlot.modelData.name || appSlot.modelData.id || "?").slice(0, 2).toUpperCase()
                                        color: appSlot.modelData.focused ? ValenPalette.primary : ValenPalette.text
                                        font.family: Type.displayFamily
                                        font.weight: Font.DemiBold
                                        font.pixelSize: Math.round(parent.width * 0.36)
                                    }
                                }
                            }

                            Row {
                                visible: appSlot.modelData.running
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 4
                                spacing: 3

                                Repeater {
                                    model: Math.min(3, Math.max(1, appSlot.modelData.windowCount))
                                    Rectangle {
                                        width: appSlot.modelData.focused ? 14 : 6
                                        height: 3
                                        radius: 1.5
                                        color: appSlot.modelData.focused ? ValenPalette.primary : ValenPalette.text2
                                        Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                visible: Settings.dockMediaStrip && MediaService.hasPlayer
                width: 1
                height: 30
                anchors.verticalCenter: parent.verticalCenter
                color: ValenPalette.hairline
            }

            Row {
                visible: Settings.dockMediaStrip && MediaService.hasPlayer
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                ValenTap {
                    id: dockArtTap
                    width: 44; height: 44; radius: 13
                    onClicked: Runtime.toggleStage(dockWin.screen)
                    Squircle {
                        anchors.fill: parent
                        reach: 13
                        fillColor: ValenPalette.surface2
                        rotation: dockArtTap.hovered ? -5 : 0
                        scale: dockArtTap.hovered ? 1.08 : 1.0
                        Behavior on rotation { NumberAnimation { duration: 200 } }
                        Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }
                        Image {
                            anchors.fill: parent
                            source: MediaService.artUrl
                            fillMode: Image.PreserveAspectCrop
                            smooth: true
                        }
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    width: 112

                    Row {
                        spacing: 5
                        PlayingBars {
                            visible: MediaService.playing
                            playing: MediaService.playing
                            barMaxHeight: 9
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: MediaService.title || MediaService.playerName
                            color: ValenPalette.text
                            font.family: Type.uiFamily
                            font.weight: Font.DemiBold
                            font.pixelSize: 12
                            elide: Text.ElideRight
                            width: MediaService.playing ? 92 : 110
                        }
                    }
                    Text {
                        text: MediaService.artist || MediaService.playerName
                        color: ValenPalette.text2
                        font.family: Type.uiMediumFamily
                        font.pixelSize: 10
                        elide: Text.ElideRight
                        width: 110
                    }
                }

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    PlayToggle {
                        playing: MediaService.playing
                        filledCircle: true
                        iconSize: 17
                        implicitWidth: 32
                        implicitHeight: 32
                        onClicked: MediaService.togglePlaying()
                    }
                    SkipTap {
                        forward: true
                        iconSize: 18
                        implicitWidth: 28
                        implicitHeight: 28
                        onClicked: MediaService.next()
                    }
                }
            }
        }
    }
}
