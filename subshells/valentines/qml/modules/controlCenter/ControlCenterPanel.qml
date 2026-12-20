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
    id: ccWin

    property var targetScreen: Runtime.targetScreen
    property bool openRequested: Runtime.controlCenterOpen
    signal closeRequested()
    signal exitFinished()

    screen: targetScreen

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "valentines:control-center"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: (openRequested && !_closing)
        ? (bubbleMenu._pwdSsid.length > 0 ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand)
        : WlrKeyboardFocus.None

    mask: Region {
        item: ccWin._closing ? emptyMask : fullMask
    }
    Item { id: fullMask; anchors.fill: parent }
    Item { id: emptyMask; width: 0; height: 0 }

    property int _tvChannel: 0
    property bool _closing: false
    property bool _exitEmitted: false
    property real _exitFade: 1.0
    property real _across: 1.0
    property real _down: 1.0
    property real _settle: 0.0

    function _finishExit() {
        if (_exitEmitted) return;
        _exitEmitted = true;
        reducedExit.stop();
        retractSafety.stop();
        exitFinished();
    }

    function beginClose() {
        if (_closing) return;
        _closing = true;
        if (bubbleMenu.open) bubbleMenu.closeMenu();
        closeRequested();
        if (Motion.reducedMotion) {
            downStagger.stop();
            settleDelay.stop();
            reducedExit.restart();
            return;
        }
        downStagger.stop();
        settleDelay.stop();
        settleSpring.snapTo(0.0);
        acrossSpring.stiffness = Motion.springMenuRetract.stiffness;
        acrossSpring.dampingRatio = Motion.springMenuRetract.dampingRatio;
        downSpring.stiffness = Motion.springMenuRetract.stiffness;
        downSpring.dampingRatio = Motion.springMenuRetract.dampingRatio;
        acrossSpring.target = 0.0;
        downSpring.target = 0.0;
    }

    SequentialAnimation {
        id: reducedExit
        NumberAnimation {
            target: ccWin; property: "_exitFade"
            to: 0.0; duration: Motion.reducedMs; easing.type: Easing.Linear
        }
        ScriptAction { script: ccWin._finishExit() }
    }

    onOpenRequestedChanged: {
        if (!openRequested) beginClose();
        else if (_closing) {
            _closing = false;
            _exitEmitted = false;
            _exitFade = 1.0;
            reducedExit.stop();
            acrossSpring.stiffness = Motion.springMenuPourAcross.stiffness;
            acrossSpring.dampingRatio = Motion.springMenuPourAcross.dampingRatio;
            downSpring.stiffness = Motion.springMenuPourDown.stiffness;
            downSpring.dampingRatio = Motion.springMenuPourDown.dampingRatio;
            acrossSpring.target = 1.0;
            downStagger.restart();
            settleDelay.restart();
        }
    }

    ValenSpring {
        id: acrossSpring
        stiffness: Motion.springMenuPourAcross.stiffness
        dampingRatio: Motion.springMenuPourAcross.dampingRatio
        value: 1.0
        target: 1.0
        onValueChanged: {
            ccWin._across = value;
            if (ccWin._closing && value <= 0.03 && ccWin._down <= 0.03) ccWin._finishExit();
        }
    }

    ValenSpring {
        id: downSpring
        stiffness: Motion.springMenuPourDown.stiffness
        dampingRatio: Motion.springMenuPourDown.dampingRatio
        value: 1.0
        target: 0.0
        onValueChanged: {
            ccWin._down = value;
            if (ccWin._closing && value <= 0.03 && ccWin._across <= 0.03) ccWin._finishExit();
        }
    }

    ValenSpring {
        id: settleSpring
        stiffness: Motion.springJelly.stiffness
        dampingRatio: Motion.springJelly.dampingRatio
        value: 0.0
        target: 0.0
        onValueChanged: ccWin._settle = value
    }

    Timer {
        id: downStagger
        interval: Motion.menuPourStaggerMs
        onTriggered: if (!ccWin._closing) downSpring.target = 1.0
    }

    Timer {
        id: settleDelay
        interval: 120
        onTriggered: {
            if (!ccWin._closing && !Motion.reducedMotion) {
                settleSpring.impulse(1.0, 0.0, 0.0);
            }
        }
    }

    Timer {
        id: retractSafety
        interval: 420
        running: ccWin._closing
        onTriggered: if (ccWin._closing) ccWin._finishExit()
    }

    Component.onCompleted: {
        _exitEmitted = false;
        _exitFade = 1.0;
        NetworkService.refresh();
        BluetoothService.refresh();
        BrightnessService.refresh();
        if (!Motion.reducedMotion) {
            downSpring.snapTo(0.0);
            downSpring.target = 0.0;
            _across = 0.0;
            _down = 0.0;
            acrossSpring.impulse(0.0, 1.0, 0.0);
            downStagger.restart();
            settleDelay.restart();
        } else {
            acrossSpring.snapTo(1.0);
            downSpring.snapTo(1.0);
            acrossSpring.target = 1.0;
            downSpring.target = 1.0;
            _across = 1.0;
            _down = 1.0;
        }
    }

    ValenBackdrop {
        id: ccBackdrop
        targetScreen: ccWin.screen
        needed: ccWin.visible && Settings.glassBlur && !Motion.reducedMotion
    }

    MouseArea {
        anchors.fill: parent
        enabled: !ccWin._closing
        onClicked: ccWin.beginClose()
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: {
            if (bubbleMenu.open) bubbleMenu.closeMenu();
            else ccWin.beginClose();
        }
    }

    readonly property int panelWidth: 428
    readonly property bool isBottom: Settings.barEdge === "bottom"
    readonly property real hostY: isBottom
        ? Math.max(12, ccWin.height - Dimens.barHeight - Dimens.chromeInset * 2 - ccHost.height)
        : (Dimens.barHeight + Dimens.chromeInset * 2)

    readonly property real pourMin: Math.min(_across, _down)
    readonly property real pourDiff: Math.max(-0.45, Math.min(0.45, _across - _down))
    readonly property bool isPouring: _across < 0.995 || _down < 0.995
    readonly property real pourScaleX: isPouring || Math.abs(_settle) > 0.002
        ? (1.0 + pourDiff * Motion.menuLiquidStretchX + _settle * 0.018) : 1.0
    readonly property real pourScaleY: isPouring || Math.abs(_settle) > 0.002
        ? (1.0 - pourDiff * Motion.menuLiquidSquashY - _settle * 0.022) : 1.0
    readonly property real pourTransY: isPouring
        ? ((isBottom ? 1.0 : -1.0) * (1.0 - Math.max(0.0, Math.min(1.08, _down))) * 12.0) : 0.0
    readonly property real contentReveal: Math.max(0.0, Math.min(1.0, (pourMin - 0.16) / 0.84))

    component UnifiedControlCell: Item {
        id: uCell
        property string icon: ""
        property string title: ""
        property string subtitle: ""
        property bool active: false
        property bool hasMenu: false
        property bool menuOpen: false
        property bool compact: false
        signal clicked()
        signal rightClicked(real gx, real gy)

        Layout.fillWidth: true
        Layout.preferredHeight: compact ? 54 : 60

        property real pressScale: cellMa.pressed ? Motion.pressedScale : 1.0
        Behavior on pressScale {
            NumberAnimation { duration: 180; easing.type: Easing.OutBack; easing.overshoot: 1.8 }
        }
        scale: pressScale

        Rectangle {
            anchors.fill: parent
            radius: 17
            color: {
                if (cellMa.pressed) return ValenPalette.press;
                if (uCell.menuOpen) return ValenPalette.withAlpha(ValenPalette.container, 0.48);
                if (uCell.active) return cellMa.containsMouse
                    ? ValenPalette.withAlpha(ValenPalette.container, 0.44)
                    : ValenPalette.withAlpha(ValenPalette.container, 0.30);
                return cellMa.containsMouse ? ValenPalette.hover : ValenPalette.withAlpha("#FFFFFF", 0.06);
            }
            border.width: 1
            border.color: (uCell.active || uCell.menuOpen)
                ? ValenPalette.withAlpha(ValenPalette.primary, (cellMa.containsMouse || uCell.menuOpen) ? 0.50 : 0.26)
                : ValenPalette.withAlpha("#FFFFFF", cellMa.containsMouse ? 0.14 : 0.07)
            Behavior on color { ColorAnimation { duration: Motion.tintMs } }
            Behavior on border.color { ColorAnimation { duration: Motion.tintMs } }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: uCell.compact ? 8 : 10
                anchors.rightMargin: uCell.compact ? 8 : 10
                spacing: uCell.compact ? 7 : 10

                Rectangle {
                    Layout.preferredWidth: uCell.compact ? 30 : 36
                    Layout.preferredHeight: uCell.compact ? 30 : 36
                    radius: uCell.compact ? 15 : 18
                    color: uCell.active ? ValenPalette.primary : ValenPalette.fillStrong
                    Behavior on color { ColorAnimation { duration: Motion.tintMs } }

                    MaterialIcon {
                        anchors.centerIn: parent
                        icon: uCell.icon
                        size: uCell.compact ? 15 : 18
                        filled: uCell.active
                        color: uCell.active ? ValenPalette.textOnPrimary : ValenPalette.text2
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1
                    Text {
                        Layout.fillWidth: true
                        text: uCell.title
                        color: ValenPalette.text
                        font.family: Type.uiFamily
                        font.weight: Font.DemiBold
                        font.pixelSize: uCell.compact ? 12 : 13
                        elide: Text.ElideRight
                    }
                    Text {
                        Layout.fillWidth: true
                        text: uCell.subtitle
                        color: uCell.active ? ValenPalette.primary : ValenPalette.text2
                        font.family: Type.uiMediumFamily
                        font.weight: Font.Medium
                        font.pixelSize: uCell.compact ? 10 : 11
                        elide: Text.ElideRight
                    }
                }

                MaterialIcon {
                    visible: uCell.hasMenu
                    icon: "chevron_left"
                    size: 14
                    color: (uCell.menuOpen || cellMa.containsMouse) ? ValenPalette.primary : ValenPalette.text3
                    opacity: (uCell.menuOpen || cellMa.containsMouse) ? 0.95 : 0.55
                }
            }
        }

        MouseArea {
            id: cellMa
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: function(ev) {
                if (ev.button === Qt.RightButton) {
                    var pt = uCell.mapToItem(ccWin.contentItem, uCell.width * 0.35, uCell.height * 0.5);
                    uCell.rightClicked(pt.x, pt.y);
                } else {
                    uCell.clicked();
                }
            }
        }
    }

    Item {
        id: ccHost
        anchors.right: parent.right
        anchors.rightMargin: Dimens.chromeInset
        y: ccWin.hostY + ccWin.pourTransY
        width: ccWin.panelWidth
        height: Math.min(ccWin.height - Dimens.barHeight - Dimens.chromeInset * 3, ccCol.implicitHeight + 8)
        opacity: Math.max(0.0, Math.min(1.0, ccWin.pourMin * 1.45)) * ccWin._exitFade

        transform: Scale {
            origin.x: ccHost.width - 36
            origin.y: ccWin.isBottom ? ccHost.height - 20 : 20
            xScale: ccWin.pourScaleX
            yScale: ccWin.pourScaleY
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        Item {
            id: pourEnvelope
            readonly property real dropD: 44.0
            readonly property real a: Math.max(0.0, Math.min(1.0, ccWin._across))
            readonly property real d: Math.max(0.0, Math.min(1.0, ccWin._down))
            readonly property real startL: Math.max(0, ccHost.width - 68)
            readonly property real startT: ccWin.isBottom ? Math.max(0, ccHost.height - dropD) : 0
            readonly property real startB: Math.min(ccHost.height, startT + dropD)

            x: ccWin.isPouring ? (startL * (1.0 - a)) : 0
            y: ccWin.isPouring ? (startT * (1.0 - d)) : 0
            width: ccWin.isPouring ? Math.max(dropD, (startL + dropD) + (ccHost.width - (startL + dropD)) * a - x) : ccHost.width
            height: ccWin.isPouring ? Math.max(dropD, startB + (ccHost.height - startB) * d - y) : ccHost.height
            clip: ccWin.isPouring

            Flickable {
                id: ccFlick
                x: -pourEnvelope.x
                y: -pourEnvelope.y
                width: ccHost.width
                height: ccHost.height
                contentHeight: ccCol.implicitHeight + 6
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: ccCol
                    width: ccFlick.width
                    spacing: 12
                    opacity: ccWin.contentReveal
                    scale: 0.95 + 0.05 * ccWin.contentReveal
                    transformOrigin: ccWin.isBottom ? Item.BottomRight : Item.TopRight

                    GlassSurface {
                        id: headerGlass
                        Layout.fillWidth: true
                        Layout.preferredHeight: 118
                        radius: 28
                        backdrop: ccBackdrop
                        screenX: ccHost.x
                        screenY: ccHost.y + y - ccFlick.contentY
                        magnifyMul: 0.22
                        blurRadius: Math.max(10, Settings.glassBlurRadius)
                        tintStrength: Math.min(0.42, Settings.glassTint + 0.06)
                        rimStrength: Math.max(0.84, Settings.glassRim)
                        sweepKey: Settings.colorMode

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 16
                            spacing: 12

                            CrtTv {
                                id: heroTv
                                Layout.preferredWidth: 88
                                Layout.preferredHeight: 92
                                Layout.alignment: Qt.AlignVCenter
                                screenSource: {
                                    if (ccWin._tvChannel === 0) {
                                        if (MediaService.hasPlayer && String(MediaService.artUrl).length > 0) return MediaService.artUrl;
                                        if (Settings.userAvatar.length > 0) return "file://" + Settings.userAvatar;
                                        return "";
                                    }
                                    if (ccWin._tvChannel === 1 && WallpaperService.resolvedWallpaper.length > 0) {
                                        return "file://" + WallpaperService.resolvedWallpaper;
                                    }
                                    return Settings.userAvatar.length > 0 ? ("file://" + Settings.userAvatar) : "";
                                }
                                fallbackText: Settings.userName.length > 0 ? Settings.userName.charAt(0).toUpperCase() : "V"
                                channelBadge: ""
                                sway: true
                                interactive: true
                                tubeFlashOnMount: true
                                onClicked: ccWin._tvChannel = (ccWin._tvChannel + 1) % 3
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter
                                spacing: 4

                                KineticText {
                                    Layout.fillWidth: true
                                    text: Runtime.greetingFor(Settings.userName)
                                    pixelSize: 21
                                    singleLine: true
                                    underline: true
                                    maxUnderlineWidth: 230
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: WmBridge.provider + " · " + (
                                        Settings.colorMode === "matugen" ? "Matugen wall"
                                        : (Settings.colorMode === "cover" ? "Cover tint" : "Black & Pink")
                                    )
                                    color: ValenPalette.text2
                                    font.family: Type.uiMediumFamily
                                    font.weight: Font.Medium
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }

                                Row {
                                    spacing: 7
                                    Layout.topMargin: 2

                                    ValenTap {
                                        width: 32; height: 32; radius: 16
                                        baseColor: ValenPalette.fillStrong
                                        onClicked: { ccWin.beginClose(); Runtime.openSettings(ccWin.screen); }
                                        MaterialIcon { anchors.centerIn: parent; icon: "tune"; size: 16; color: ValenPalette.text }
                                    }
                                    ValenTap {
                                        width: 32; height: 32; radius: 16
                                        baseColor: ValenPalette.fillStrong
                                        onClicked: { ccWin.beginClose(); Runtime.toggleCheatsheet(ccWin.screen); }
                                        MaterialIcon { anchors.centerIn: parent; icon: "keyboard"; size: 16; color: ValenPalette.text2 }
                                    }
                                    ValenTap {
                                        width: 32; height: 32; radius: 16
                                        baseColor: ValenPalette.fillStrong
                                        onClicked: { ccWin.beginClose(); Runtime.toggleWallpapers(ccWin.screen); }
                                        MaterialIcon { anchors.centerIn: parent; icon: "wallpaper"; size: 16; color: ValenPalette.text2 }
                                    }
                                    ValenTap {
                                        width: 32; height: 32; radius: 16
                                        baseColor: ValenPalette.withAlpha(ValenPalette.danger, 0.22)
                                        onClicked: { ccWin.beginClose(); Runtime.togglePower(ccWin.screen); }
                                        MaterialIcon { anchors.centerIn: parent; icon: "power_settings_new"; size: 16; color: ValenPalette.danger }
                                    }
                                }
                            }
                        }
                    }

                    GlassSurface {
                        id: unifiedControlsGlass
                        Layout.fillWidth: true
                        Layout.preferredHeight: unifiedCol.implicitHeight + 28
                        radius: 28
                        backdrop: ccBackdrop
                        screenX: ccHost.x
                        screenY: ccHost.y + y - ccFlick.contentY
                        magnifyMul: 0.24
                        blurRadius: Math.max(10, Settings.glassBlurRadius)
                        tintStrength: Math.min(0.42, Settings.glassTint + 0.06)
                        rimStrength: Math.max(0.86, Settings.glassRim)

                        ColumnLayout {
                            id: unifiedCol
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 14
                            spacing: 12

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                UnifiedControlCell {
                                    icon: NetworkService.icon
                                    title: NetworkService.connectionType === "ethernet" ? "Ethernet" : "Wi-Fi"
                                    subtitle: NetworkService.subtitle
                                    active: NetworkService.wifiEnabled || NetworkService.connected
                                    hasMenu: true
                                    menuOpen: bubbleMenu.open && bubbleMenu.kind === "wifi"
                                    onClicked: NetworkService.toggleWifi()
                                    onRightClicked: function(gx, gy) { bubbleMenu.openKind("wifi", gx, gy); }
                                }

                                UnifiedControlCell {
                                    icon: BluetoothService.icon
                                    title: "Bluetooth"
                                    subtitle: BluetoothService.subtitle
                                    active: BluetoothService.powered
                                    hasMenu: true
                                    menuOpen: bubbleMenu.open && bubbleMenu.kind === "bluetooth"
                                    onClicked: BluetoothService.toggle()
                                    onRightClicked: function(gx, gy) { bubbleMenu.openKind("bluetooth", gx, gy); }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                UnifiedControlCell {
                                    compact: true
                                    icon: NotificationService.dnd ? "notifications_off" : "notifications_active"
                                    title: "Quiet"
                                    subtitle: NotificationService.dnd ? "On" : "Alerts"
                                    active: NotificationService.dnd
                                    onClicked: NotificationService.toggleDnd()
                                }

                                UnifiedControlCell {
                                    compact: true
                                    icon: "bedtime"
                                    title: "Night"
                                    subtitle: PowerService.nightLight ? "Warm" : "Off"
                                    active: PowerService.nightLight
                                    onClicked: PowerService.toggleNightLight()
                                }

                                UnifiedControlCell {
                                    compact: true
                                    icon: PowerService.profile === "performance" ? "speed"
                                        : (PowerService.profile === "power-saver" ? "eco" : "balance")
                                    title: "Power"
                                    subtitle: PowerService.profile === "performance" ? "Perf"
                                        : (PowerService.profile === "power-saver" ? "Saver" : "Bal.")
                                    active: PowerService.profile !== "balanced"
                                    onClicked: PowerService.cycleProfile()
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 1
                                color: ValenPalette.hairline
                            }

                            Item {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 40
                                z: volRail.bubbleOpen ? 20 : 1

                                RowLayout {
                                    anchors.fill: parent
                                    spacing: 10

                                    ValenTap {
                                        width: 32; height: 32; radius: 16
                                        onClicked: AudioService.toggleMute()
                                        MaterialIcon {
                                            anchors.centerIn: parent
                                            icon: AudioService.volumeIcon
                                            size: 19
                                            color: AudioService.muted ? ValenPalette.text3 : ValenPalette.primary
                                        }
                                    }

                                    PaintRail {
                                        id: volRail
                                        Layout.fillWidth: true
                                        value: AudioService.muted ? 0 : Math.min(1, AudioService.volume)
                                        badgeText: Math.round(displayValue * 100) + "%"
                                        onMoved: (v) => AudioService.setVolume(v, false)
                                        onCommitted: (v) => AudioService.setVolume(v, false)
                                    }

                                    Text {
                                        Layout.preferredWidth: 38
                                        horizontalAlignment: Text.AlignRight
                                        text: AudioService.muted ? "Off" : (Math.round(AudioService.volume * 100) + "%")
                                        color: ValenPalette.text
                                        font.family: Type.uiFamily
                                        font.weight: Font.DemiBold
                                        font.pixelSize: 12
                                        font.features: Type.tabularFeatures
                                    }
                                }
                            }

                            Item {
                                visible: BrightnessService.available
                                Layout.fillWidth: true
                                Layout.preferredHeight: 40
                                z: brightRail.bubbleOpen ? 20 : 1

                                RowLayout {
                                    anchors.fill: parent
                                    spacing: 10

                                    Item {
                                        width: 32; height: 32
                                        MaterialIcon {
                                            anchors.centerIn: parent
                                            icon: "light_mode"
                                            size: 19
                                            color: ValenPalette.primary
                                        }
                                    }

                                    PaintRail {
                                        id: brightRail
                                        Layout.fillWidth: true
                                        value: BrightnessService.level
                                        badgeText: Math.round(displayValue * 100) + "%"
                                        onMoved: (v) => BrightnessService.setBrightness(v, false)
                                        onCommitted: (v) => BrightnessService.setBrightness(v, false)
                                    }

                                    Text {
                                        Layout.preferredWidth: 38
                                        horizontalAlignment: Text.AlignRight
                                        text: Math.round(BrightnessService.level * 100) + "%"
                                        color: ValenPalette.text
                                        font.family: Type.uiFamily
                                        font.weight: Font.DemiBold
                                        font.pixelSize: 12
                                        font.features: Type.tabularFeatures
                                    }
                                }
                            }
                        }
                    }

                    GlassSurface {
                        id: mediaGlass
                        visible: MediaService.hasPlayer
                        Layout.fillWidth: true
                        Layout.preferredHeight: 92
                        radius: 26
                        backdrop: ccBackdrop
                        screenX: ccHost.x
                        screenY: ccHost.y + y - ccFlick.contentY
                        magnifyMul: 0.24
                        blurRadius: Math.max(10, Settings.glassBlurRadius)
                        tintStrength: Math.min(0.46, Settings.glassTint + 0.08)
                        rimStrength: Math.max(0.84, Settings.glassRim)
                        mediaTinted: true
                        sweepKey: MediaService.trackKey
                        orbitActive: MediaService.playing

                        CoverBleedBackdrop {
                            anchors.fill: parent
                            source: MediaService.artUrl
                            direction: "right"
                            radius: mediaGlass.radius
                            fadeStart: 0.16
                            fadeEnd: 0.72
                            strength: 0.78
                            insetPx: 2.0
                            lit: MediaService.playing
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { ccWin.beginClose(); Runtime.toggleStage(ccWin.screen); }
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            spacing: 12

                            PastedPoster {
                                Layout.preferredWidth: 60
                                Layout.preferredHeight: 60
                                source: MediaService.artUrl
                                seedKey: MediaService.trackKey
                                reach: 13
                                taped: true
                                interactive: false
                                paused: !MediaService.playing
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Row {
                                    spacing: 6
                                    PlayingBars {
                                        visible: MediaService.playing
                                        playing: MediaService.playing
                                        barMaxHeight: 10
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Text {
                                        text: MediaService.playerName
                                        color: ValenPalette.primary
                                        font.family: Type.uiFamily
                                        font.weight: Font.DemiBold
                                        font.pixelSize: 11
                                    }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: MediaService.title.length > 0 ? MediaService.title : "Untitled"
                                    color: ValenPalette.text
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 14
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: MediaService.artist
                                    color: ValenPalette.text2
                                    font.family: Type.uiMediumFamily
                                    font.weight: Font.Medium
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }
                            }

                            Row {
                                spacing: 4
                                SkipTap {
                                    forward: false
                                    iconSize: 20
                                    implicitWidth: 32
                                    implicitHeight: 32
                                    onClicked: MediaService.previous()
                                }
                                PlayToggle {
                                    playing: MediaService.playing
                                    filledCircle: true
                                    iconSize: 20
                                    implicitWidth: 38
                                    implicitHeight: 38
                                    onClicked: MediaService.togglePlaying()
                                }
                                SkipTap {
                                    forward: true
                                    iconSize: 20
                                    implicitWidth: 32
                                    implicitHeight: 32
                                    onClicked: MediaService.next()
                                }
                            }
                        }
                    }

                    GlassSurface {
                        id: notifGlass
                        Layout.fillWidth: true
                        Layout.preferredHeight: notifCardCol.implicitHeight + 28
                        radius: 26
                        backdrop: ccBackdrop
                        screenX: ccHost.x
                        screenY: ccHost.y + y - ccFlick.contentY
                        magnifyMul: 0.16
                        blurRadius: Math.max(10, Settings.glassBlurRadius)
                        tintStrength: Math.min(0.44, Settings.glassTint + 0.08)
                        rimStrength: Math.max(0.84, Settings.glassRim)

                        ColumnLayout {
                            id: notifCardCol
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 16
                            spacing: 10

                            RowLayout {
                                Layout.fillWidth: true

                                Text {
                                    text: "Notifications"
                                    color: ValenPalette.text
                                    font.family: Type.displayFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 17
                                }

                                Rectangle {
                                    visible: NotificationService.history.length > 0
                                    width: cntLbl.implicitWidth + 12
                                    height: 20
                                    radius: 10
                                    color: ValenPalette.primary
                                    Text {
                                        id: cntLbl
                                        anchors.centerIn: parent
                                        text: String(NotificationService.history.length)
                                        color: ValenPalette.textOnPrimary
                                        font.family: Type.uiFamily
                                        font.weight: Font.DemiBold
                                        font.pixelSize: 11
                                        font.features: Type.tabularFeatures
                                    }
                                }

                                Item { Layout.fillWidth: true }

                                ValenTap {
                                    visible: NotificationService.history.length > 0
                                    width: clrLbl.implicitWidth + 18
                                    height: 26
                                    radius: 13
                                    baseColor: ValenPalette.fillStrong
                                    onClicked: NotificationService.clearAll()

                                    Text {
                                        id: clrLbl
                                        anchors.centerIn: parent
                                        text: "Clear all"
                                        color: ValenPalette.text2
                                        font.family: Type.uiFamily
                                        font.weight: Font.DemiBold
                                        font.pixelSize: 11
                                    }
                                }
                            }

                            Column {
                                visible: NotificationService.history.length === 0
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: "All quiet"
                                    color: ValenPalette.text
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 13
                                }
                                Text {
                                    text: "No notifications waiting right now."
                                    color: ValenPalette.text2
                                    font.family: Type.uiMediumFamily
                                    font.pixelSize: 12
                                }
                            }

                            Column {
                                visible: NotificationService.history.length > 0
                                Layout.fillWidth: true
                                spacing: 0

                                Repeater {
                                    model: NotificationService.history.slice(0, 5)

                                    Item {
                                        id: histRow
                                        required property var modelData
                                        required property int index
                                        width: parent.width
                                        height: histBody.implicitHeight + 18

                                        Rectangle {
                                            visible: histRow.index > 0
                                            anchors.top: parent.top
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            height: 1
                                            color: ValenPalette.hairline
                                        }

                                        RowLayout {
                                            id: histBody
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.verticalCenter: parent.verticalCenter
                                            spacing: 10

                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 2

                                                MouseArea {
                                                    Layout.fillWidth: true
                                                    implicitHeight: histTextCol.implicitHeight
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: {
                                                        NotificationService.activate(histRow.modelData.id);
                                                        ccWin.beginClose();
                                                    }

                                                    ColumnLayout {
                                                        id: histTextCol
                                                        anchors.left: parent.left
                                                        anchors.right: parent.right
                                                        spacing: 2

                                                        RowLayout {
                                                            Layout.fillWidth: true
                                                            Text {
                                                                text: histRow.modelData.appName || "System"
                                                                color: ValenPalette.primary
                                                                font.family: Type.uiFamily
                                                                font.weight: Font.DemiBold
                                                                font.pixelSize: 11
                                                            }
                                                            Item { Layout.fillWidth: true }
                                                            Text {
                                                                text: histRow.modelData.time || ""
                                                                color: ValenPalette.text3
                                                                font.family: Type.uiMediumFamily
                                                                font.pixelSize: 11
                                                                font.features: Type.tabularFeatures
                                                            }
                                                        }

                                                        Text {
                                                            Layout.fillWidth: true
                                                            text: histRow.modelData.summary || ""
                                                            color: ValenPalette.text
                                                            font.family: Type.uiFamily
                                                            font.weight: Font.DemiBold
                                                            font.pixelSize: 13
                                                            elide: Text.ElideRight
                                                        }

                                                        Text {
                                                            visible: String(histRow.modelData.body || "").length > 0
                                                            Layout.fillWidth: true
                                                            text: histRow.modelData.body || ""
                                                            color: ValenPalette.text2
                                                            font.family: Type.uiMediumFamily
                                                            font.pixelSize: 12
                                                            wrapMode: Text.WordWrap
                                                            maximumLineCount: 2
                                                            elide: Text.ElideRight
                                                        }
                                                    }
                                                }

                                                Flow {
                                                    visible: histRow.modelData.actions && histRow.modelData.actions.length > 0
                                                    Layout.fillWidth: true
                                                    Layout.topMargin: 4
                                                    spacing: 6

                                                    Repeater {
                                                        model: histRow.modelData.actions || []
                                                        ValenTap {
                                                            required property var modelData
                                                            width: actLbl.implicitWidth + 16
                                                            height: 24
                                                            radius: 12
                                                            baseColor: ValenPalette.fillStrong
                                                            onClicked: {
                                                                var focused = NotificationService.invokeAction(histRow.modelData.id, modelData);
                                                                if (focused || NotificationService._shouldFocusForAction(modelData)) {
                                                                    ccWin.beginClose();
                                                                }
                                                            }
                                                            Text {
                                                                id: actLbl
                                                                anchors.centerIn: parent
                                                                text: modelData.text || ""
                                                                color: ValenPalette.text
                                                                font.family: Type.uiFamily
                                                                font.weight: Font.DemiBold
                                                                font.pixelSize: 11
                                                            }
                                                        }
                                                    }
                                                }
                                            }

                                            ValenTap {
                                                width: 28; height: 28; radius: 14
                                                onClicked: NotificationService.dismissHistory(histRow.modelData.id)
                                                MaterialIcon { anchors.centerIn: parent; icon: "close"; size: 15; color: ValenPalette.text2 }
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

    ConnectivityBubbleMenu {
        id: bubbleMenu
        anchors.fill: parent
        z: 50
        backdrop: ccBackdrop
        targetRightX: ccHost.x - 14
        targetTopY: ccHost.y + unifiedControlsGlass.y - ccFlick.contentY
        maxAvailableHeight: Math.max(260, ccWin.height - Dimens.barHeight - Dimens.chromeInset * 4)
    }
}
