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
    id: trayWin

    property var targetScreen: Runtime.targetScreen
    property bool openRequested: true
    property var trayItem: Runtime.trayMenuItem
    property real anchorX: Runtime.trayMenuAnchorX
    screen: targetScreen

    signal closeRequested()
    signal exitFinished()

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "valentines:traymenu"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: (openRequested && !_closing) ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    property bool _closing: false
    property bool _exitEmitted: false
    property real _exitFade: 1.0
    property real _across: 1.0
    property real _down: 1.0
    property real _paint: 0.0
    property real _paintSeed: 3.17
    property real _pageSlide: 1.0
    property bool _goingBack: false
    property bool _loadTimedOut: false

    property var menuStack: []
    property var titleStack: []

    readonly property var activeMenu: menuStack.length > 0 ? menuStack[menuStack.length - 1] : (trayItem ? trayItem.menu : null)
    readonly property bool inSubmenu: menuStack.length > 1
    readonly property string rootAppTitle: {
        if (!trayItem) return "Tray";
        var t = String(trayItem.title || trayItem.tooltipTitle || trayItem.id || "Tray").trim();
        return t.length > 0 ? t : "Tray";
    }
    readonly property string currentTitle: titleStack.length > 0 ? titleStack[titleStack.length - 1] : rootAppTitle

    readonly property bool isBottom: Settings.barEdge === "bottom"
    readonly property bool isUnified: Settings.barLayout === "unified"
    readonly property real pillH: Dimens.barHeight
    readonly property real barEdgeY: isBottom
        ? (height - Dimens.chromeInset - pillH)
        : (Dimens.chromeInset + pillH)

    readonly property real barLeftX: isUnified
        ? Dimens.chromeInset
        : Math.max(Dimens.chromeInset, Runtime.barRightX)
    readonly property real barSpanW: isUnified
        ? Math.max(220, width - Dimens.chromeInset * 2)
        : Math.max(220, Runtime.barRightWidth)
    readonly property real barRightEdgeX: barLeftX + barSpanW

    readonly property real barOverlap: 4
    readonly property real filletPad: 56
    readonly property real overshootPad: 22
    readonly property real wantW: 288
    readonly property real neckW: Math.min(120, wantW * 0.52)

    readonly property real headerH: 48
    readonly property real listPadV: 8
    readonly property real maxListH: 420
    readonly property real rawListH: menuListCol.implicitHeight > 0 ? menuListCol.implicitHeight : 56
    readonly property real wantBodyH: Math.max(108, headerH + Math.min(maxListH, rawListH) + listPadV * 2)

    property real liveW: wantW
    property real liveBodyH: wantBodyH
    Behavior on liveW {
        NumberAnimation { duration: Motion.enterMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveEnter }
    }
    Behavior on liveBodyH {
        NumberAnimation { duration: Motion.standardMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard }
    }

    property real smoothAnchorX: anchorX > 0 ? anchorX : (width - liveW * 0.5 - Dimens.chromeInset - 28)
    onAnchorXChanged: if (anchorX > 0) smoothAnchorX = anchorX
    Behavior on smoothAnchorX {
        enabled: !Motion.reducedMotion
        NumberAnimation { duration: Motion.standardMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard }
    }

    readonly property real edgeMargin: 24
    readonly property real minCardLeft: Math.max(Dimens.chromeInset + 16, barLeftX + edgeMargin)
    readonly property real maxCardLeft: Math.min(width - Dimens.chromeInset - liveW - 16, barRightEdgeX - liveW - edgeMargin)
    readonly property real targetCardX: {
        var ideal = Math.round(smoothAnchorX - liveW * 0.5);
        if (maxCardLeft < minCardLeft) return Math.round(width - Dimens.chromeInset - liveW - 16);
        return Math.max(minCardLeft, Math.min(maxCardLeft, ideal));
    }

    readonly property real a: Math.max(0.0, Math.min(1.06, _across))
    readonly property real d: Math.max(0.0, Math.min(1.06, _down))
    readonly property real pourMin: Math.min(Math.max(0.0, _across), Math.max(0.0, _down))
    readonly property real cardW: neckW + (liveW - neckW) * a
    readonly property real bodyH: Math.max(2.0, liveBodyH * d)
    readonly property real cardX: Math.round(targetCardX + (liveW - cardW) * 0.5)
    readonly property real bodyAbsY: isBottom ? (barEdgeY - bodyH) : barEdgeY
    readonly property real cardR: Math.min(bodyH * 0.5, 14 + 18 * Math.min(1.0, d))
    readonly property real liveFillet: 22.0 * Math.min(1.0, Math.max(0.0, d * 2.2))
    readonly property real contentReveal: Math.max(0.0, Math.min(1.0, (pourMin - 0.18) / 0.58))

    readonly property real glassBoxW: liveW + filletPad * 2
    readonly property real glassBoxH: liveBodyH + barOverlap + overshootPad
    readonly property real glassBoxX: targetCardX - filletPad
    readonly property real glassBoxY: isBottom
        ? (barEdgeY + barOverlap - glassBoxH)
        : (barEdgeY - barOverlap)
    readonly property real barLocalY: isBottom ? (glassBoxH - barOverlap) : barOverlap

    readonly property real dripMax: 84
    readonly property bool _paintActive: !Motion.reducedMotion && _paint > 0.001 && _paint < 0.999

    function cleanLabel(raw) {
        return String(raw || "").replace(/&&/g, "\u0001").replace(/&/g, "").replace(/\u0001/g, "&").trim();
    }

    function resetStack() {
        _loadTimedOut = false;
        loadTimeout.restart();
        if (trayItem && trayItem.menu) {
            menuStack = [trayItem.menu];
            titleStack = [rootAppTitle];
        } else {
            menuStack = [];
            titleStack = [];
        }
    }

    function pushSubmenu(entry) {
        if (!entry || !entry.hasChildren) return;
        _goingBack = false;
        var nextMenus = menuStack.slice();
        var nextTitles = titleStack.slice();
        nextMenus.push(entry);
        nextTitles.push(cleanLabel(entry.text) || "Submenu");
        menuStack = nextMenus;
        titleStack = nextTitles;
        if (!Motion.reducedMotion) pageSlideAnim.restart();
    }

    function popSubmenu() {
        if (menuStack.length <= 1) return;
        _goingBack = true;
        menuStack = menuStack.slice(0, menuStack.length - 1);
        titleStack = titleStack.slice(0, titleStack.length - 1);
        if (!Motion.reducedMotion) pageSlideAnim.restart();
    }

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

    onTrayItemChanged: {
        resetStack();
        if (!Motion.reducedMotion && openRequested && !_closing) {
            _paintSeed += 1.91;
            pageSlideAnim.restart();
        }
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
            target: trayWin; property: "_exitFade"
            to: 0.0; duration: Motion.reducedMs; easing.type: Easing.Linear
        }
        ScriptAction { script: trayWin._finish() }
    }

    ValenSpring {
        id: acrossSpring
        stiffness: Motion.springMenuPourAcross.stiffness
        dampingRatio: Motion.springMenuPourAcross.dampingRatio
        value: 1.0
        target: 1.0
        onValueChanged: {
            trayWin._across = value;
            if (trayWin._closing && value <= 0.05 && trayWin._down <= 0.05) trayWin._finish();
        }
    }

    ValenSpring {
        id: downSpring
        stiffness: Motion.springMenuPourDown.stiffness
        dampingRatio: Motion.springMenuPourDown.dampingRatio
        value: 1.0
        target: 0.0
        onValueChanged: {
            trayWin._down = value;
            if (trayWin._closing && value <= 0.05 && trayWin._across <= 0.05) trayWin._finish();
        }
    }

    Timer {
        id: downStagger
        interval: Motion.menuPourStaggerMs
        onTriggered: if (!trayWin._closing) downSpring.target = 1.0
    }

    Timer {
        id: retractSafety
        interval: 260
        onTriggered: if (trayWin._closing) trayWin._finish()
    }

    Timer {
        id: loadTimeout
        interval: 1200
        onTriggered: trayWin._loadTimedOut = true
    }

    NumberAnimation {
        id: pourAnim
        target: trayWin
        property: "_paint"
        from: 0.0
        to: 1.0
        duration: 680
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveStandard
    }

    NumberAnimation {
        id: pageSlideAnim
        target: trayWin
        property: "_pageSlide"
        from: 0.0
        to: 1.0
        duration: 240
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveEnter
    }

    QsMenuOpener {
        id: menuOpener
        menu: trayWin.activeMenu
    }

    Component.onCompleted: {
        _paintSeed = 1.0 + Math.random() * 12.0;
        _exitEmitted = false;
        _exitFade = 1.0;
        resetStack();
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
        id: trayBackdrop
        targetScreen: trayWin.screen
        needed: trayWin.visible && Settings.glassBlur && !Motion.reducedMotion
    }

    MouseArea {
        anchors.fill: parent
        enabled: !trayWin._closing
        onClicked: trayWin.requestDismiss()
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: {
            if (trayWin.inSubmenu) trayWin.popSubmenu();
            else trayWin.requestDismiss();
        }
        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Backspace && trayWin.inSubmenu) {
                trayWin.popSubmenu();
                event.accepted = true;
            }
        }
    }

    GlassSurface {
        id: glassCard
        x: trayWin.glassBoxX
        y: trayWin.glassBoxY
        width: trayWin.glassBoxW
        height: trayWin.glassBoxH
        radius: trayWin.cardR
        opacity: Math.min(1.0, Math.max(trayWin._across, trayWin._down) * 8.0) * trayWin._exitFade
        backdrop: trayBackdrop
        screenX: x
        screenY: y
        magnifyMul: 0.14
        blurRadius: Math.max(8, Settings.glassBlurRadius)
        tintStrength: Math.min(0.42, Settings.glassTint + 0.06)
        rimStrength: Math.max(0.84, Settings.glassRim)
        sweepKey: trayWin.currentTitle

        necked: true
        filletRadius: trayWin.liveFillet
        neckRadius: Dimens.barHeight * 0.5

        bodyBox: {
            var bx = (width - trayWin.cardW) * 0.5;
            var tuck = 14;
            if (trayWin.isBottom)
                return Qt.vector4d(bx, trayWin.barLocalY - trayWin.bodyH, trayWin.cardW, trayWin.bodyH + tuck);
            return Qt.vector4d(bx, trayWin.barLocalY - tuck, trayWin.cardW, trayWin.bodyH + tuck);
        }

        neckBox: {
            var nx = trayWin.barLeftX - x;
            if (trayWin.isBottom)
                return Qt.vector4d(nx, trayWin.barLocalY, trayWin.barSpanW, trayWin.pillH);
            return Qt.vector4d(nx, trayWin.barLocalY - trayWin.pillH, trayWin.barSpanW, trayWin.pillH);
        }

        MouseArea {
            x: (glassCard.width - trayWin.cardW) * 0.5
            y: trayWin.isBottom ? (trayWin.barLocalY - trayWin.bodyH) : trayWin.barLocalY
            width: trayWin.cardW
            height: trayWin.bodyH
        }

        Item {
            x: (glassCard.width - trayWin.cardW) * 0.5
            y: trayWin.isBottom ? (trayWin.barLocalY - trayWin.bodyH) : trayWin.barLocalY
            width: trayWin.cardW
            height: trayWin.bodyH
            clip: true

            Item {
                id: menuStage
                width: trayWin.liveW
                height: trayWin.liveBodyH
                x: Math.round((parent.width - width) * 0.5)
                y: trayWin.isBottom ? (parent.height - height) : 0
                opacity: trayWin.contentReveal

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: trayWin.headerH

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 12
                            spacing: 8

                            ValenTap {
                                visible: trayWin.inSubmenu
                                Layout.preferredWidth: 28
                                Layout.preferredHeight: 28
                                radius: Dimens.radiusPill
                                onClicked: trayWin.popSubmenu()

                                MaterialIcon {
                                    anchors.centerIn: parent
                                    icon: "arrow_back"
                                    size: 16
                                    color: ValenPalette.text
                                }
                            }

                            IconImage {
                                visible: !trayWin.inSubmenu && !!trayWin.trayItem && String(trayWin.trayItem.icon || "").length > 0
                                Layout.preferredWidth: 18
                                Layout.preferredHeight: 18
                                source: trayWin.trayItem ? trayWin.trayItem.icon : ""
                            }

                            Row {
                                Layout.fillWidth: true
                                spacing: 0
                                clip: true

                                Text {
                                    visible: !trayWin.inSubmenu
                                    text: "Tray · "
                                    font.family: Type.uiFamily
                                    font.weight: Font.Medium
                                    font.pixelSize: 13
                                    color: ValenPalette.primary
                                }

                                Text {
                                    text: trayWin.currentTitle
                                    width: Math.max(40, parent.width - (trayWin.inSubmenu ? 0 : 42))
                                    elide: Text.ElideRight
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 13
                                    color: ValenPalette.text
                                }
                            }

                            ValenTap {
                                Layout.preferredWidth: 26
                                Layout.preferredHeight: 26
                                radius: Dimens.radiusPill
                                onClicked: trayWin.requestDismiss()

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
                        contentHeight: menuListCol.implicitHeight + trayWin.listPadV * 2
                        boundsBehavior: Flickable.StopAtBounds

                        Item {
                            width: menuFlick.width
                            height: menuListCol.implicitHeight + trayWin.listPadV * 2
                            x: (1.0 - trayWin._pageSlide) * (trayWin._goingBack ? -18 : 18)
                            opacity: trayWin._pageSlide

                            Column {
                                id: menuListCol
                                x: 8
                                y: trayWin.listPadV
                                width: parent.width - 16
                                spacing: 2

                                Repeater {
                                    model: menuOpener.children

                                    Item {
                                        id: rowWrap
                                        required property QsMenuEntry modelData
                                        width: menuListCol.width
                                        height: modelData.isSeparator ? 11 : 36

                                        Rectangle {
                                            visible: rowWrap.modelData.isSeparator
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.leftMargin: 10
                                            anchors.rightMargin: 10
                                            height: 1
                                            color: ValenPalette.hairline
                                        }

                                        ValenTap {
                                            id: entryTap
                                            visible: !rowWrap.modelData.isSeparator
                                            anchors.fill: parent
                                            radius: 12
                                            enabled: rowWrap.modelData.enabled
                                            opacity: rowWrap.modelData.enabled ? 1.0 : 0.38
                                            onClicked: {
                                                var entry = rowWrap.modelData;
                                                if (!entry.enabled) return;
                                                if (entry.hasChildren) {
                                                    trayWin.pushSubmenu(entry);
                                                } else {
                                                    entry.triggered();
                                                    trayWin.requestDismiss();
                                                }
                                            }

                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.leftMargin: 10
                                                anchors.rightMargin: 10
                                                spacing: 10

                                                Item {
                                                    readonly property bool hasCheck: rowWrap.modelData.buttonType === QsMenuButtonType.CheckBox
                                                        || rowWrap.modelData.buttonType === QsMenuButtonType.RadioButton
                                                    readonly property bool hasIcon: String(rowWrap.modelData.icon || "").length > 0
                                                    visible: hasCheck || hasIcon
                                                    Layout.preferredWidth: 18
                                                    Layout.preferredHeight: 18

                                                    MaterialIcon {
                                                        anchors.centerIn: parent
                                                        visible: parent.hasCheck
                                                        readonly property bool isChecked: rowWrap.modelData.checkState === Qt.Checked
                                                        icon: rowWrap.modelData.buttonType === QsMenuButtonType.RadioButton
                                                            ? (isChecked ? "radio_button_checked" : "radio_button_unchecked")
                                                            : (isChecked ? "check_box" : "check_box_outline_blank")
                                                        size: 16
                                                        color: isChecked ? ValenPalette.primary : ValenPalette.withAlpha(ValenPalette.primary, 0.72)
                                                    }

                                                    IconImage {
                                                        anchors.centerIn: parent
                                                        visible: !parent.hasCheck && parent.hasIcon
                                                        width: 16
                                                        height: 16
                                                        source: rowWrap.modelData.icon
                                                    }
                                                }

                                                Text {
                                                    Layout.fillWidth: true
                                                    text: trayWin.cleanLabel(rowWrap.modelData.text)
                                                    elide: Text.ElideRight
                                                    font.family: Type.uiFamily
                                                    font.weight: entryTap.hovered ? Font.DemiBold : Font.Medium
                                                    font.pixelSize: 13
                                                    color: ValenPalette.text
                                                }

                                                MaterialIcon {
                                                    visible: rowWrap.modelData.hasChildren
                                                    icon: "chevron_right"
                                                    size: 16
                                                    color: entryTap.hovered ? ValenPalette.primary : ValenPalette.withAlpha(ValenPalette.primary, 0.72)
                                                }
                                            }
                                        }
                                    }
                                }

                                Row {
                                    visible: menuOpener.children.values.length === 0
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    spacing: 10
                                    topPadding: 14
                                    bottomPadding: 14

                                    LiquidWait {
                                        visible: !trayWin._loadTimedOut
                                        width: 18
                                        height: 18
                                        running: trayWin.visible && !trayWin._loadTimedOut
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: trayWin._loadTimedOut ? "No menu actions" : "Loading menu..."
                                        font.family: Type.uiFamily
                                        font.weight: Font.Medium
                                        font.pixelSize: 13
                                        color: ValenPalette.primary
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
        x: trayWin.targetCardX - padPx
        width: trayWin.liveW + padPx * 2
        height: trayWin.liveBodyH + trayWin.dripMax + padPx * 2
        y: trayWin.isBottom
            ? (trayWin.barEdgeY + padPx - height)
            : (trayWin.barEdgeY - padPx)
        z: 10
        visible: trayWin._paintActive

        property vector2d uSize: Qt.vector2d(width, height)
        property vector4d uCardRect: Qt.vector4d(trayWin.cardX - x, trayWin.bodyAbsY - y, trayWin.cardW, trayWin.bodyH)
        property real uRadius: trayWin.cardR
        property real uProgress: trayWin._paint
        property real uSeed: trayWin._paintSeed
        property real uFromBottom: trayWin.isBottom ? 1.0 : 0.0
        property real uFinalW: trayWin.liveW
        property real uDripMax: trayWin.dripMax
        property color uPrimary: ValenPalette.primary

        fragmentShader: Qt.resolvedUrl("../../shaders/stage_pour.frag.qsb")
    }
}
