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
    id: ovWin

    property var targetScreen: Runtime.targetScreen
    screen: targetScreen
    signal closeRequested()

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "valentines:overview"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    property real monX: screen ? Number(screen.x || 0) : 0
    property real monY: screen ? Number(screen.y || 0) : 0
    property real monW: screen && screen.width > 0 ? Number(screen.width) : 1920
    property real monH: screen && screen.height > 0 ? Number(screen.height) : 1080
    readonly property real monAspect: monH / Math.max(1, monW)

    readonly property var outputWs: WmBridge.workspacesForOutput(screen ? screen.name : "")

    property int focusedIdx: 0
    property string studioLayout: Settings.overviewLayout
    onStudioLayoutChanged: {
        if (Settings.overviewLayout !== studioLayout) Settings.overviewLayout = studioLayout;
        if (Runtime.overviewLayout !== studioLayout) Runtime.overviewLayout = studioLayout;
    }
    Connections {
        target: Settings
        function onOverviewLayoutChanged() { ovWin.studioLayout = Settings.overviewLayout; }
    }
    Connections {
        target: Runtime
        function onOverviewLayoutChanged() { ovWin.studioLayout = Runtime.overviewLayout; }
    }

    property var dragWinId: null
    property var dragSourceWsId: null
    property var dragHoverWsId: null
    property real dragX: 0
    property real dragY: 0
    property string dragTitle: ""

    function _syncInitialFocus() {
        for (var i = 0; i < outputWs.length; ++i) {
            if (outputWs[i].active) {
                focusedIdx = i;
                return;
            }
        }
        focusedIdx = 0;
    }

    function stepChannel(delta) {
        var n = outputWs.length;
        if (n <= 0) return;
        focusedIdx = (focusedIdx + delta + n) % n;
    }

    function jumpToIndex(idx) {
        if (idx >= 0 && idx < outputWs.length) {
            var ws = outputWs[idx];
            WmBridge.focusWorkspace(ws.id, ws.index);
            close();
        }
    }

    function close() {
        Runtime.overviewOpen = false;
        closeRequested();
    }

    function layoutWindowsForWorkspace(wsId) {
        var wins = WmBridge.windowsForWorkspace(wsId) || [];
        if (wins.length === 0) return [];

        var vx0 = monX, vy0 = monY, vx1 = monX + monW, vy1 = monY + monH;
        var cx0 = vx0, cy0 = vy0, cx1 = vx1, cy1 = vy1;
        var valid = [];

        var allOverlap = wins.length > 1;
        if (allOverlap) {
            var x0 = wins[0].x;
            for (var k = 1; k < wins.length; ++k) {
                if (Math.abs((wins[k].x || 0) - (x0 || 0)) > 16) {
                    allOverlap = false;
                    break;
                }
            }
        }

        var cursorX = vx0 + 28;
        for (var i = 0; i < wins.length; ++i) {
            var w = wins[i];
            if (!w) continue;
            var aw = w.width > 0 ? w.width : Math.round(monW * 0.48);
            var ah = w.height > 0 ? w.height : Math.round(monH * 0.78);
            var ax, ay;
            if (allOverlap) {
                ax = cursorX;
                ay = vy0 + 64;
                cursorX += aw + 32;
            } else {
                ax = w.width > 0 ? w.x : (vx0 + 36 + i * (aw + 24));
                ay = w.height > 0 ? w.y : (vy0 + 64);
            }
            valid.push({ win: w, ax: ax, ay: ay, aw: aw, ah: ah });
            cx0 = Math.min(cx0, ax);
            cy0 = Math.min(cy0, ay);
            cx1 = Math.max(cx1, ax + aw);
            cy1 = Math.max(cy1, ay + ah);
        }

        var cw = Math.max(1, cx1 - cx0);
        var ch = Math.max(1, cy1 - cy0);
        var m = Math.min(1.0 / cw, monAspect / ch);
        var ox = (1.0 - cw * m) * 0.5;
        var oy = (monAspect - ch * m) / (2.0 * monAspect);

        var out = [];
        for (var j = 0; j < valid.length; ++j) {
            var r = valid[j];
            out.push({
                id: r.win.id,
                title: r.win.title || r.win.appId || "Window",
                appId: r.win.appId || "",
                focused: !!r.win.focused,
                fx: ox + (r.ax - cx0) * m,
                fy: oy + (r.ay - cy0) * m / monAspect,
                fw: r.aw * m,
                fh: r.ah * m / monAspect
            });
        }
        return out;
    }

    property real _backdropReveal: 1.0
    property real _enter: 1.0
    Component.onCompleted: {
        _syncInitialFocus();
        if (!Motion.reducedMotion) {
            _backdropReveal = 0.65;
            _enter = 0.0;
            blurEnterAnim.restart();
            enterAnim.restart();
        }
    }
    NumberAnimation {
        id: blurEnterAnim
        target: ovWin
        property: "_backdropReveal"
        from: 0.65
        to: 1.0
        duration: 130
        easing.type: Easing.OutCubic
    }
    NumberAnimation {
        id: enterAnim
        target: ovWin
        property: "_enter"
        from: 0.0
        to: 1.0
        duration: 360
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveEnter
    }

    ValenBackdrop {
        id: ovBackdrop
        targetScreen: ovWin.screen
        needed: ovWin.visible && Settings.glassBlur && !Motion.reducedMotion
    }

    ValenRoomBackdrop {
        anchors.fill: parent
        reveal: ovWin._backdropReveal
        refWidth: ovWin.monW
        refHeight: ovWin.monH
        drift: ovWin.visible
        pourOrigin: Qt.point(0.50, 0.56)
        MouseArea {
            anchors.fill: parent
            onClicked: ovWin.close()
            onWheel: (ev) => ovWin.stepChannel(ev.angleDelta.y < 0 ? 1 : -1)
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: parent.height * 0.34
        opacity: 0.45 * ovWin._enter
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#00000000" }
            GradientStop { position: 0.35; color: ValenPalette.withAlpha(ValenPalette.washFloor, 0.55) }
            GradientStop { position: 1.0; color: "#99000000" }
        }
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: ovWin.close()
        Keys.onLeftPressed: ovWin.stepChannel(-1)
        Keys.onRightPressed: ovWin.stepChannel(1)
        Keys.onReturnPressed: ovWin.jumpToIndex(ovWin.focusedIdx)
        Keys.onEnterPressed: ovWin.jumpToIndex(ovWin.focusedIdx)
        Keys.onTabPressed: ovWin.studioLayout = (ovWin.studioLayout === "arc") ? "wall" : "arc"
        Keys.onPressed: (ev) => {
            if (ev.key >= Qt.Key_1 && ev.key <= Qt.Key_9) {
                var idx = ev.key - Qt.Key_1;
                if (idx < ovWin.outputWs.length) {
                    ovWin.jumpToIndex(idx);
                    ev.accepted = true;
                }
            }
        }
    }

    RowLayout {
        id: topHeader
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 36
        anchors.leftMargin: 44
        anchors.rightMargin: 44
        spacing: 16
        opacity: ovWin._enter

        KineticText {
            text: "Workspaces"
            pixelSize: Type.displaySmallSize
            underline: true
            maxUnderlineWidth: 250
        }

        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            width: metaLbl.implicitWidth + 24
            height: 32
            radius: 16
            color: ValenPalette.fill
            border.width: 1
            border.color: ValenPalette.hairline

            Text {
                id: metaLbl
                anchors.centerIn: parent
                text: ovWin.outputWs.length + " channels · " + (WmBridge.windows ? WmBridge.windows.length : 0) + " windows · drag across TVs"
                color: ValenPalette.text2
                font.family: Type.uiMediumFamily
                font.weight: Font.Medium
                font.pixelSize: 12
                font.features: Type.tabularFeatures
            }
        }

        Item { Layout.fillWidth: true }

        ValenButton {
            text: "Close"
            icon: "close"
            role: "quiet"
            onClicked: ovWin.close()
        }
    }

    Item {
        id: tvStage
        anchors.top: topHeader.bottom
        anchors.bottom: channelDesk.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 8
        anchors.bottomMargin: 8
        opacity: ovWin._enter
        scale: 0.90 + 0.10 * ovWin._enter

        readonly property real heroBaseSize: Math.min(560, Math.min(height * 0.94, width * 0.36))

        Repeater {
            id: tvRepeater
            model: ovWin.outputWs

            delegate: Item {
                id: tvSlot
                required property var modelData
                required property int index

                readonly property int total: ovWin.outputWs.length
                readonly property int rel: index - ovWin.focusedIdx
                readonly property int absRel: Math.abs(rel)
                readonly property bool isArc: ovWin.studioLayout === "arc"

                readonly property real arcScale: absRel === 0 ? 1.0 : (absRel === 1 ? 0.76 : Math.max(0.52, 0.64 - (absRel - 2) * 0.10))
                readonly property real arcX: {
                    var cx = tvStage.width * 0.5;
                    if (rel === 0) return cx;
                    var sign = rel > 0 ? 1 : -1;
                    var step1 = tvStage.heroBaseSize * 0.78;
                    var step2 = tvStage.heroBaseSize * 0.48;
                    return cx + sign * (step1 + Math.max(0, absRel - 1) * step2);
                }

                readonly property real arcY: tvStage.height * 0.50 - absRel * 10

                readonly property real arcYaw: rel === 0 ? 0 : (rel < 0 ? Math.min(35, 22 + (absRel - 1) * 10) : -Math.min(35, 22 + (absRel - 1) * 10))

                readonly property int wallCols: total <= 3 ? total : Math.ceil(total / 2)
                readonly property int wallRows: Math.max(1, Math.ceil(total / Math.max(1, wallCols)))
                readonly property int wCol: index % Math.max(1, wallCols)
                readonly property int wRow: Math.floor(index / Math.max(1, wallCols))
                readonly property int rowCount: Math.max(1, Math.min(wallCols, total - wRow * wallCols))
                readonly property real wallScale: wallRows === 1 ? 0.80 : 0.62
                readonly property real wallSpacingX: tvStage.heroBaseSize * wallScale * 0.96
                readonly property real wallSpacingY: tvStage.heroBaseSize * wallScale * 0.90
                readonly property real wallX: tvStage.width * 0.5 + (wCol - (rowCount - 1) * 0.5) * wallSpacingX
                readonly property real wallY: tvStage.height * 0.5 + (wRow - (wallRows - 1) * 0.5) * wallSpacingY
                readonly property real wallYaw: {
                    var centerCol = (rowCount - 1) * 0.5;
                    var dc = wCol - centerCol;
                    return Math.max(-30, Math.min(30, -dc * 18));
                }

                property real targetScale: isArc ? arcScale : wallScale
                property real targetCenterX: isArc ? arcX : wallX
                property real targetCenterY: isArc ? arcY : wallY
                property real targetYaw: isArc ? arcYaw : wallYaw

                width: tvStage.heroBaseSize
                height: Math.round(width * (665.0 / 640.0))
                x: targetCenterX - width * 0.5
                y: targetCenterY - height * 0.5
                scale: targetScale
                z: isArc ? (100 - absRel * 10) : (index === ovWin.focusedIdx ? 50 : (20 - wRow * 5))
                opacity: isArc ? (absRel > 3 ? 0.0 : (absRel === 0 ? 1.0 : Math.max(0.55, 0.94 - absRel * 0.16))) : 1.0
                visible: opacity > 0.02

                Behavior on x { NumberAnimation { duration: 420; easing.type: Easing.OutBack; easing.overshoot: 0.95 } }
                Behavior on y { NumberAnimation { duration: 420; easing.type: Easing.OutBack; easing.overshoot: 0.95 } }
                Behavior on scale { NumberAnimation { duration: 380; easing.type: Easing.OutBack; easing.overshoot: 1.0 } }
                Behavior on opacity { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

                readonly property bool isDropTarget: ovWin.dragWinId !== null
                    && String(ovWin.dragHoverWsId) === String(modelData.id)
                    && String(ovWin.dragSourceWsId) !== String(modelData.id)

                Connections {
                    target: ovWin
                    function onDragXChanged() { tvSlot._checkDrop(); }
                    function onDragYChanged() { tvSlot._checkDrop(); }
                }
                function _checkDrop() {
                    if (ovWin.dragWinId === null) return;
                    var pt = tvSlot.mapFromItem(ovWin.contentItem, ovWin.dragX, ovWin.dragY);
                    if (pt.x >= 0 && pt.x <= tvSlot.width && pt.y >= 0 && pt.y <= tvSlot.height) {
                        ovWin.dragHoverWsId = tvSlot.modelData.id;
                    } else if (String(ovWin.dragHoverWsId) === String(tvSlot.modelData.id)) {
                        ovWin.dragHoverWsId = null;
                    }
                }

                CrtWorkspaceTv {
                    anchors.fill: parent
                    workspaceData: tvSlot.modelData
                    windowCards: ovWin.layoutWindowsForWorkspace(tvSlot.modelData.id)
                    baseYaw: tvSlot.targetYaw
                    isHero: tvSlot.index === ovWin.focusedIdx
                    interactive: tvSlot.isArc ? (tvSlot.index === ovWin.focusedIdx) : true
                    isDropTarget: tvSlot.isDropTarget
                    dragWinId: ovWin.dragWinId
                    powerDelayMs: tvSlot.index * 55

                    onSelectTv: ovWin.focusedIdx = tvSlot.index
                    onJumpWorkspace: ovWin.jumpToIndex(tvSlot.index)
                    onFocusWindowRequested: (wid) => {
                        WmBridge.focusWindow(wid);
                        ovWin.close();
                    }
                    onCloseWindowRequested: (wid) => WmBridge.closeWindow(wid)
                    onDragStarted: (wid, wsId, title) => {
                        ovWin.dragWinId = wid;
                        ovWin.dragSourceWsId = wsId;
                        ovWin.dragTitle = title;
                    }
                    onDragMoved: (gx, gy) => {
                        var pt = ovWin.contentItem.mapFromGlobal(gx, gy);
                        ovWin.dragX = pt.x;
                        ovWin.dragY = pt.y;
                    }
                    onDragEnded: (wid, srcWsId) => {
                        if (ovWin.dragHoverWsId !== null && String(ovWin.dragHoverWsId) !== String(srcWsId)) {
                            WmBridge.moveWindowToWorkspace(wid, ovWin.dragHoverWsId);
                        }
                        ovWin.dragWinId = null;
                        ovWin.dragSourceWsId = null;
                        ovWin.dragHoverWsId = null;
                    }
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.bottom
                    anchors.topMargin: -14
                    spacing: 6
                    opacity: (tvSlot.isArc && tvSlot.absRel > 1) ? 0.55 : 0.95

                    Rectangle {
                        width: plaqueLbl.implicitWidth + 18
                        height: 26
                        radius: 13
                        color: (tvSlot.index === ovWin.focusedIdx || tvSlot.modelData.active)
                            ? ValenPalette.container : "#C8121016"
                        border.width: 1
                        border.color: tvSlot.modelData.active ? ValenPalette.primary : ValenPalette.hairline

                        Text {
                            id: plaqueLbl
                            anchors.centerIn: parent
                            text: "Workspace " + tvSlot.modelData.name + (tvSlot.modelData.windowCount > 0
                                ? (" · " + tvSlot.modelData.windowCount)
                                : "")
                            color: (tvSlot.index === ovWin.focusedIdx || tvSlot.modelData.active)
                                ? ValenPalette.textOnContainer : ValenPalette.text2
                            font.family: Type.uiFamily
                            font.weight: Font.DemiBold
                            font.pixelSize: 12
                            font.features: Type.tabularFeatures
                        }
                    }
                }
            }
        }
    }

    GlassSurface {
        id: channelDesk
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        width: Math.min(deskRow.implicitWidth + 32, ovWin.width - 48)
        height: 52
        radius: 26
        backdrop: ovBackdrop
        screenX: channelDesk.x
        screenY: channelDesk.y
        magnifyMul: 0.5
        blurRadius: 10
        tintStrength: 0.36
        opacity: ovWin._enter

        Row {
            id: deskRow
            anchors.centerIn: parent
            spacing: 12

            ValenTap {
                width: 32; height: 32; radius: 16
                onClicked: ovWin.stepChannel(-1)
                MaterialIcon { anchors.centerIn: parent; icon: "chevron_left"; size: 19; color: ValenPalette.text }
            }

            Item {
                id: chStrip
                width: chRow.implicitWidth
                height: 34
                anchors.verticalCenter: parent.verticalCenter

                LiquidDroplet {
                    anchors.fill: parent
                    visible: ovWin.outputWs.length > 0
                    vertical: false
                    targetX: {
                        var it = chRep.itemAt(ovWin.focusedIdx);
                        return it ? it.x : 0;
                    }
                    targetY: 2
                    targetWidth: {
                        var it = chRep.itemAt(ovWin.focusedIdx);
                        return it ? it.width : 54;
                    }
                    targetHeight: 30
                }

                Row {
                    id: chRow
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    Repeater {
                        id: chRep
                        model: ovWin.outputWs

                        delegate: ValenTap {
                            id: chBtn
                            required property var modelData
                            required property int index
                            readonly property bool sel: index === ovWin.focusedIdx

                            width: chLbl.implicitWidth + 22
                            height: 30
                            radius: 15
                            showHighlight: !sel
                            onClicked: {
                                if (sel) ovWin.jumpToIndex(index);
                                else ovWin.focusedIdx = index;
                            }

                            Row {
                                id: chLbl
                                anchors.centerIn: parent
                                spacing: 5
                                Text {
                                    text: String(chBtn.modelData.name)
                                    color: chBtn.sel ? ValenPalette.textOnContainer : ValenPalette.text2
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 12
                                    font.features: Type.tabularFeatures
                                }
                                Rectangle {
                                    visible: chBtn.modelData.occupied
                                    width: 5; height: 5; radius: 2.5
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: ValenPalette.primary
                                }
                            }
                        }
                    }
                }
            }

            ValenTap {
                width: 32; height: 32; radius: 16
                onClicked: ovWin.stepChannel(1)
                MaterialIcon { anchors.centerIn: parent; icon: "chevron_right"; size: 19; color: ValenPalette.text }
            }

            Rectangle {
                width: 1; height: 18
                anchors.verticalCenter: parent.verticalCenter
                color: ValenPalette.hairline
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "←/→ Switch · Enter Open · Tab Layout"
                color: ValenPalette.text3
                font.family: Type.uiMediumFamily
                font.pixelSize: 11
            }
        }
    }

    Rectangle {
        visible: ovWin.dragWinId !== null
        x: ovWin.dragX - width * 0.5
        y: ovWin.dragY - height * 0.5
        z: 999
        width: Math.min(260, dragGhostLbl.implicitWidth + 32)
        height: 36
        radius: 18
        color: ValenPalette.container
        border.width: 1.5
        border.color: ValenPalette.primary

        Row {
            id: dragGhostLbl
            anchors.centerIn: parent
            spacing: 7
            MaterialIcon { icon: "tv"; size: 16; color: ValenPalette.primary }
            Text {
                text: ovWin.dragTitle
                color: ValenPalette.textOnContainer
                font.family: Type.uiFamily
                font.weight: Font.DemiBold
                font.pixelSize: 12
                elide: Text.ElideRight
                width: Math.min(implicitWidth, 200)
            }
        }
    }
}
