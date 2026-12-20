/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "../../theme"
import "../../primitives"
import "../../services"

/**
 * Dock dropdown menu — morphs upward out of the bottom FloatingDock in the
 * same Liquid Glass / stage_pour language as TrayMenuPopout and StagePopout.
 *
 * Right-clicking a dock app opens per-app actions (Focus/Open, New window,
 * Pin/Unpin, Close windows). Right-clicking the dock itself or the Valen tag
 * opens dock options (Dock settings, Autohide, Media strip, Hide dock).
 */
PanelWindow {
    id: stageWin

    property var targetScreen: Runtime.targetScreen
    property bool openRequested: true
    property var dockMenuItem: Runtime.dockMenuItem
    property real anchorX: Runtime.dockMenuAnchorX
    property real dockX: Runtime.dockMenuDockX
    property real dockW: Runtime.dockMenuDockW
    screen: targetScreen

    signal closeRequested()
    signal exitFinished()

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "valentines:dockmenu"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: (openRequested && !_closing) ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    property bool _closing: false
    property bool _exitEmitted: false
    property real _exitFade: 1.0
    property real _across: 1.0
    property real _down: 1.0
    property real _paint: 0.0
    property real _paintSeed: 2.41

    readonly property var rows: {
        void DockService.pins;
        var it = stageWin.dockMenuItem;
        var out = [];
        if (it) {
            var running = !!it.running;
            var pinned = DockService.isPinned(it.id);
            out.push({
                key: "activate",
                icon: running ? "select_window_2" : "play_arrow",
                label: running ? "Focus window" : "Open",
                kind: "action",
                checked: false,
                tone: "normal",
                hasChevron: false
            });
            if (running) {
                out.push({
                    key: "newWindow",
                    icon: "open_in_new",
                    label: "New window",
                    kind: "action",
                    checked: false,
                    tone: "normal",
                    hasChevron: false
                });
            }
            out.push({
                key: "togglePin",
                icon: "push_pin",
                label: pinned ? "Unpin from dock" : "Pin to dock",
                kind: "toggle",
                checked: pinned,
                tone: "normal",
                hasChevron: false
            });
            if (running) {
                out.push({
                    key: "closeAll",
                    icon: "close",
                    label: "Close windows",
                    kind: "action",
                    checked: false,
                    tone: "danger",
                    hasChevron: false
                });
            }
        } else {
            out.push({
                key: "dockSettings",
                icon: "sliders",
                label: "Dock settings",
                kind: "action",
                checked: false,
                tone: "normal",
                hasChevron: true
            });
            out.push({
                key: "autohide",
                icon: "dock_to_bottom",
                label: "Autohide dock",
                kind: "toggle",
                checked: !!Settings.dockAutohide,
                tone: "normal",
                hasChevron: false
            });
            out.push({
                key: "mediaStrip",
                icon: "music_note",
                label: "Media strip",
                kind: "toggle",
                checked: !!Settings.dockMediaStrip,
                tone: "normal",
                hasChevron: false
            });
            out.push({
                key: "hideDock",
                icon: "visibility_off",
                label: "Hide dock",
                kind: "action",
                checked: false,
                tone: "danger",
                hasChevron: false
            });
        }
        return out;
    }

    readonly property string titleText: dockMenuItem
        ? String(dockMenuItem.name || dockMenuItem.id || "App")
        : "Options"

    readonly property real edgeY: height - Dimens.chromeInset - Dimens.dockHeight
    readonly property real barOverlap: 4
    readonly property real filletPad: 56
    readonly property real overshootPad: 22
    readonly property real wantW: 296
    readonly property real neckW: Math.min(120, wantW * 0.52)

    readonly property real headerH: 48
    readonly property real listPadV: 8
    readonly property real maxListH: 420
    readonly property real rawListH: rowCol.implicitHeight > 0 ? rowCol.implicitHeight : 52
    readonly property real wantBodyH: Math.max(108, headerH + Math.min(maxListH, rawListH) + listPadV * 2)

    property real liveW: wantW
    property real liveBodyH: wantBodyH
    Behavior on liveW {
        NumberAnimation { duration: Motion.enterMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveEnter }
    }
    Behavior on liveBodyH {
        NumberAnimation { duration: Motion.standardMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard }
    }

    readonly property real fallbackAnchorX: dockW > 0 ? dockX + dockW * 0.5 : width * 0.5
    readonly property real anchorTargetX: anchorX > 0 ? anchorX : fallbackAnchorX
    property real smoothAnchorX: anchorTargetX
    Behavior on smoothAnchorX {
        enabled: !Motion.reducedMotion
        NumberAnimation { duration: Motion.standardMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard }
    }

    readonly property real edgeMargin: 16
    readonly property real targetCardX: {
        var ideal = Math.round(smoothAnchorX - liveW * 0.5);
        var maxX = Math.max(edgeMargin, width - Dimens.chromeInset - liveW - edgeMargin);
        return Math.max(edgeMargin, Math.min(maxX, ideal));
    }

    readonly property real a: Math.max(0.0, Math.min(1.06, _across))
    readonly property real d: Math.max(0.0, Math.min(1.06, _down))
    readonly property real pourMin: Math.min(Math.max(0.0, _across), Math.max(0.0, _down))
    readonly property real cardW: neckW + (liveW - neckW) * a
    readonly property real bodyH: Math.max(2.0, liveBodyH * d)
    readonly property real cardX: Math.round(targetCardX + (liveW - cardW) * 0.5)
    readonly property real bodyAbsY: edgeY - bodyH
    readonly property real cardR: Math.min(bodyH * 0.5, 12 + 16 * Math.min(1.0, d))
    readonly property real liveFillet: 22.0 * Math.min(1.0, Math.max(0.0, d * 2.2))
    readonly property real contentReveal: Math.max(0.0, Math.min(1.0, (pourMin - 0.18) / 0.58))

    readonly property real effectiveDockX: dockW > 0 ? dockX : Math.round((width - liveW) * 0.5)
    readonly property real effectiveDockW: dockW > 0 ? dockW : liveW
    readonly property real shapeLeft: Math.min(targetCardX, effectiveDockX) - filletPad
    readonly property real shapeRight: Math.max(targetCardX + liveW, effectiveDockX + effectiveDockW) + filletPad
    readonly property real glassBoxW: shapeRight - shapeLeft
    readonly property real glassBoxH: liveBodyH + barOverlap + overshootPad
    readonly property real glassBoxX: shapeLeft
    readonly property real glassBoxY: edgeY + barOverlap - glassBoxH
    readonly property real dockLocalY: glassBoxH - barOverlap
    readonly property real cardLocalX: cardX - glassBoxX

    readonly property real dripMax: 84
    readonly property bool _paintActive: !Motion.reducedMotion && _paint > 0.001 && _paint < 0.999

    function requestDismiss() {
        if (_closing) return;
        _closing = true;
        closeRequested();
        if (Motion.reducedMotion) {
            downStagger.stop();
            pourAnim.stop();
            _paint = 0.0;
            reducedExit.restart();
            return;
        }
        downStagger.stop();
        pourAnim.stop();
        _paint = 0.0;
        acrossSpring.stiffness = 980;
        acrossSpring.dampingRatio = 0.92;
        downSpring.stiffness = 980;
        downSpring.dampingRatio = 0.92;
        acrossSpring.target = 0.0;
        downSpring.target = 0.0;
        retractSafety.restart();
    }

    function _finish() {
        if (_exitEmitted) return;
        _exitEmitted = true;
        retractSafety.stop();
        reducedExit.stop();
        exitFinished();
    }

    function runRow(key) {
        var it = stageWin.dockMenuItem;
        if (key === "activate" && it) DockService.activate(it.id);
        else if (key === "newWindow" && it) DockService.launch(it.id);
        else if (key === "togglePin" && it) DockService.togglePin(it.id);
        else if (key === "closeAll" && it) DockService.closeAll(it.id);
        else if (key === "autohide") Settings.dockAutohide = !Settings.dockAutohide;
        else if (key === "mediaStrip") Settings.dockMediaStrip = !Settings.dockMediaStrip;
        else if (key === "hideDock") Settings.dockEnabled = false;
        else if (key === "dockSettings") {
            stageWin.requestDismiss();
            Runtime.settingsPage = 2;
            Runtime.openSettings(stageWin.targetScreen);
            return;
        }
        stageWin.requestDismiss();
    }

    onOpenRequestedChanged: {
        if (!openRequested) {
            requestDismiss();
        } else if (_closing) {
            _closing = false;
            _exitEmitted = false;
            _exitFade = 1.0;
            reducedExit.stop();
            retractSafety.stop();
            acrossSpring.stiffness = Motion.springMenuPourAcross.stiffness;
            acrossSpring.dampingRatio = Motion.springMenuPourAcross.dampingRatio;
            downSpring.stiffness = Motion.springMenuPourDown.stiffness;
            downSpring.dampingRatio = Motion.springMenuPourDown.dampingRatio;
            _paintSeed += 2.17;
            acrossSpring.target = 1.0;
            downStagger.restart();
            pourAnim.restart();
        }
    }

    SequentialAnimation {
        id: reducedExit
        NumberAnimation {
            target: stageWin; property: "_exitFade"
            to: 0.0; duration: Motion.reducedMs; easing.type: Easing.Linear
        }
        ScriptAction { script: stageWin._finish() }
    }

    ValenSpring {
        id: acrossSpring
        stiffness: Motion.springMenuPourAcross.stiffness
        dampingRatio: Motion.springMenuPourAcross.dampingRatio
        value: 1.0
        target: 1.0
        onValueChanged: {
            stageWin._across = value;
            if (stageWin._closing && value <= 0.05 && stageWin._down <= 0.05) stageWin._finish();
        }
    }

    ValenSpring {
        id: downSpring
        stiffness: Motion.springMenuPourDown.stiffness
        dampingRatio: Motion.springMenuPourDown.dampingRatio
        value: 1.0
        target: 0.0
        onValueChanged: {
            stageWin._down = value;
            if (stageWin._closing && value <= 0.05 && stageWin._across <= 0.05) stageWin._finish();
        }
    }

    Timer {
        id: downStagger
        interval: Motion.menuPourStaggerMs
        onTriggered: if (!stageWin._closing) downSpring.target = 1.0
    }

    Timer {
        id: retractSafety
        interval: 260
        onTriggered: if (stageWin._closing) stageWin._finish()
    }

    NumberAnimation {
        id: pourAnim
        target: stageWin
        property: "_paint"
        from: 0.0
        to: 1.0
        duration: 680
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveStandard
    }

    Component.onCompleted: {
        _paintSeed = 1.0 + Math.random() * 12.0;
        _exitEmitted = false;
        _exitFade = 1.0;
        if (Motion.reducedMotion) {
            acrossSpring.snapTo(1.0);
            downSpring.snapTo(1.0);
            acrossSpring.target = 1.0;
            downSpring.target = 1.0;
            _across = 1.0;
            _down = 1.0;
        } else {
            downSpring.snapTo(0.0);
            downSpring.target = 0.0;
            _across = 0.0;
            _down = 0.0;
            acrossSpring.impulse(0.0, 1.0, 0.0);
            downStagger.restart();
            pourAnim.restart();
        }
    }

    ValenBackdrop {
        id: stageBackdrop
        targetScreen: stageWin.screen
        needed: stageWin.visible && Settings.glassBlur && !Motion.reducedMotion
    }

    MouseArea {
        anchors.fill: parent
        enabled: !stageWin._closing
        onClicked: stageWin.requestDismiss()
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: stageWin.requestDismiss()
    }

    GlassSurface {
        id: glassCard
        x: stageWin.glassBoxX
        y: stageWin.glassBoxY
        width: stageWin.glassBoxW
        height: stageWin.glassBoxH
        radius: stageWin.cardR
        opacity: Math.min(1.0, Math.max(stageWin._across, stageWin._down) * 8.0) * stageWin._exitFade
        backdrop: stageBackdrop
        screenX: x
        screenY: y
        magnifyMul: 0.14
        blurRadius: Math.max(8, Settings.glassBlurRadius)
        tintStrength: Math.min(0.42, Settings.glassTint + 0.06)
        rimStrength: Math.max(0.84, Settings.glassRim)
        sweepKey: stageWin.titleText

        necked: true
        filletRadius: stageWin.liveFillet
        neckRadius: 26

        bodyBox: {
            var tuck = 14;
            return Qt.vector4d(stageWin.cardLocalX, stageWin.dockLocalY - stageWin.bodyH, stageWin.cardW, stageWin.bodyH + tuck);
        }

        neckBox: {
            var nx = stageWin.effectiveDockX - stageWin.glassBoxX;
            return Qt.vector4d(nx, stageWin.dockLocalY, Math.max(80, stageWin.effectiveDockW), Dimens.dockHeight);
        }

        MouseArea {
            x: stageWin.cardLocalX
            y: stageWin.dockLocalY - stageWin.bodyH
            width: stageWin.cardW
            height: stageWin.bodyH
        }

        Item {
            x: stageWin.cardLocalX
            y: stageWin.dockLocalY - stageWin.bodyH
            width: stageWin.cardW
            height: stageWin.bodyH
            clip: true

            Item {
                id: menuStage
                width: stageWin.liveW
                height: stageWin.liveBodyH
                x: Math.round((parent.width - width) * 0.5)
                y: parent.height - height
                opacity: stageWin.contentReveal

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: stageWin.headerH

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 12
                            spacing: 8

                            IconImage {
                                visible: !!stageWin.dockMenuItem && String(stageWin.dockMenuItem.icon || "").length > 0
                                Layout.preferredWidth: 20
                                Layout.preferredHeight: 20
                                source: stageWin.dockMenuItem && stageWin.dockMenuItem.icon
                                    ? Quickshell.iconPath(stageWin.dockMenuItem.icon, true) : ""
                            }

                            Row {
                                Layout.fillWidth: true
                                spacing: 0
                                clip: true

                                Text {
                                    text: "Dock · "
                                    font.family: Type.uiFamily
                                    font.weight: Font.Medium
                                    font.pixelSize: 13
                                    color: ValenPalette.primary
                                }

                                Text {
                                    text: stageWin.titleText
                                    width: Math.max(40, parent.width - 42)
                                    elide: Text.ElideRight
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 13
                                    color: ValenPalette.text
                                }
                            }

                            ValenTap {
                                Layout.preferredWidth: 28
                                Layout.preferredHeight: 28
                                radius: Dimens.radiusPill
                                onClicked: stageWin.requestDismiss()

                                MaterialIcon {
                                    anchors.centerIn: parent
                                    icon: "close"
                                    size: 15
                                    color: ValenPalette.primary
                                }
                            }
                        }

                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            height: 1
                            color: ValenPalette.hairline
                        }
                    }

                    Flickable {
                        id: menuFlick
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        contentWidth: width
                        contentHeight: rowCol.implicitHeight + stageWin.listPadV * 2
                        boundsBehavior: Flickable.StopAtBounds

                        Item {
                            width: menuFlick.width
                            height: rowCol.implicitHeight + stageWin.listPadV * 2

                            Column {
                                id: rowCol
                                x: 8
                                y: stageWin.listPadV
                                width: parent.width - 16
                                spacing: 2

                                Repeater {
                                    model: stageWin.rows

                                    delegate: Item {
                                        id: rowWrap
                                        required property var modelData
                                        width: rowCol.width
                                        height: 44

                                        ValenTap {
                                            id: rowTap
                                            anchors.fill: parent
                                            radius: 14
                                            onClicked: stageWin.runRow(rowWrap.modelData.key)

                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.leftMargin: 10
                                                anchors.rightMargin: 10
                                                spacing: 10

                                                MaterialIcon {
                                                    Layout.preferredWidth: 20
                                                    Layout.preferredHeight: 20
                                                    icon: rowWrap.modelData.icon
                                                    size: 18
                                                    color: rowWrap.modelData.tone === "danger"
                                                        ? ValenPalette.danger
                                                        : (rowTap.hovered ? ValenPalette.primary : ValenPalette.text2)
                                                }

                                                Text {
                                                    Layout.fillWidth: true
                                                    text: rowWrap.modelData.label
                                                    elide: Text.ElideRight
                                                    font.family: Type.uiFamily
                                                    font.weight: rowTap.hovered ? Font.DemiBold : Font.Medium
                                                    font.pixelSize: 13
                                                    color: rowWrap.modelData.tone === "danger"
                                                        ? ValenPalette.danger : ValenPalette.text
                                                }

                                                ValenLiquidSwitch {
                                                    visible: rowWrap.modelData.kind === "toggle"
                                                    Layout.preferredWidth: 44
                                                    Layout.preferredHeight: 24
                                                    checked: !!rowWrap.modelData.checked
                                                    interactive: false
                                                }

                                                MaterialIcon {
                                                    visible: rowWrap.modelData.hasChevron === true
                                                    Layout.preferredWidth: 18
                                                    Layout.preferredHeight: 18
                                                    icon: "chevron_right"
                                                    size: 16
                                                    color: rowTap.hovered
                                                        ? ValenPalette.primary
                                                        : ValenPalette.withAlpha(ValenPalette.primary, 0.72)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    ShaderEffect {
        id: paintFx
        readonly property real padPx: 28
        x: stageWin.targetCardX - padPx
        width: stageWin.liveW + padPx * 2
        height: stageWin.liveBodyH + stageWin.dripMax + padPx * 2
        y: stageWin.edgeY + padPx - height
        z: 10
        visible: stageWin._paintActive

        property vector2d uSize: Qt.vector2d(width, height)
        property vector4d uCardRect: Qt.vector4d(stageWin.cardX - x, stageWin.bodyAbsY - y, stageWin.cardW, stageWin.bodyH)
        property real uRadius: stageWin.cardR
        property real uProgress: stageWin._paint
        property real uSeed: stageWin._paintSeed
        property real uFromBottom: 1.0
        property real uFinalW: stageWin.liveW
        property real uDripMax: stageWin.dripMax
        property color uPrimary: ValenPalette.primary

        fragmentShader: Qt.resolvedUrl("../../shaders/stage_pour.frag.qsb")
    }
}
