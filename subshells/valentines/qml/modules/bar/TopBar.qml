/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import "../../theme"
import "../../primitives"
import "../../services"

PanelWindow {
    id: barWin

    property var targetScreen: null
    screen: targetScreen

    visible: Settings.barVisible
    color: "transparent"

    readonly property bool isBottom: Settings.barEdge === "bottom"
    readonly property bool isUnified: Settings.barLayout === "unified"

    anchors {
        left: true
        right: true
        top: !isBottom
        bottom: isBottom
    }
    implicitHeight: Dimens.barHeight + Dimens.chromeInset + 10
    exclusiveZone: visible ? (Dimens.barHeight + Dimens.chromeInset) : 0
    WlrLayershell.namespace: "valentines:bar"
    WlrLayershell.layer: WlrLayer.Top

    readonly property string outputName: screen ? screen.name : ""
    readonly property var outputWorkspaces: WmBridge.workspacesForOutput(outputName)
    readonly property int activeWsIndex: {
        for (var i = 0; i < outputWorkspaces.length; ++i) {
            if (outputWorkspaces[i].active) return i;
        }
        return 0;
    }

    readonly property real barScreenY: isBottom
        ? Math.max(0, barBackdrop.screenH - Dimens.barHeight - Dimens.chromeInset)
        : Dimens.chromeInset

    ValenBackdrop {
        id: barBackdrop
        targetScreen: barWin.screen
        needed: barWin.visible && Settings.glassBlur && !Motion.reducedMotion
    }

    property string clockTime: ""
    property string clockDate: ""
    function _updateClock() {
        var now = new Date();
        var hh = now.getHours();
        var mm = now.getMinutes();
        var ss = now.getSeconds();
        var base = (hh < 10 ? "0" + hh : hh) + ":" + (mm < 10 ? "0" + mm : mm);
        clockTime = Settings.barShowSeconds ? (base + ":" + (ss < 10 ? "0" + ss : ss)) : base;
        var days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
        var months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
        clockDate = days[now.getDay()] + " " + now.getDate() + " " + months[now.getMonth()];
    }

    Timer {
        interval: Settings.barShowSeconds ? 1000 : 15000
        running: barWin.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: barWin._updateClock()
    }

    property real _barEnter: 1.0
    Component.onCompleted: {
        if (!Motion.reducedMotion) {
            _barEnter = 0.0;
            enterAnim.restart();
        }
    }
    NumberAnimation {
        id: enterAnim
        target: barWin
        property: "_barEnter"
        from: 0.0
        to: 1.0
        duration: 420
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveEnter
    }

    property real _winSlide: 1.0
    Connections {
        target: Motion
        function onReducedMotionChanged() {
            if (Motion.reducedMotion) {
                enterAnim.stop();
                barWin._barEnter = 1.0;
                winSlideAnim.stop();
                barWin._winSlide = 1.0;
            }
        }
    }
    Connections {
        target: WmBridge
        function onActiveWindowTitleChanged() {
            if (!Motion.reducedMotion) winSlideAnim.restart();
        }
    }
    NumberAnimation {
        id: winSlideAnim
        target: barWin
        property: "_winSlide"
        from: 0.0
        to: 1.0
        duration: 240
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveEnter
    }

    property real _badgePulse: 1.0
    Connections {
        target: NotificationService
        function onUnreadCountChanged() {
            if (NotificationService.unreadCount > 0 && !Motion.reducedMotion) badgeAnim.restart();
        }
    }
    SequentialAnimation {
        id: badgeAnim
        NumberAnimation { target: barWin; property: "_badgePulse"; to: 1.55; duration: 150; easing.type: Easing.OutBack; easing.overshoot: 2.4 }
        NumberAnimation { target: barWin; property: "_badgePulse"; to: 1.0; duration: 240; easing.type: Easing.OutCubic }
    }

    property real _muteShake: 0.0
    Connections {
        target: AudioService
        function onMutedChanged() {
            if (AudioService.muted && !Motion.reducedMotion) muteShakeAnim.restart();
        }
    }
    SequentialAnimation {
        id: muteShakeAnim
        NumberAnimation { target: barWin; property: "_muteShake"; to: -4; duration: 55; easing.type: Easing.OutQuad }
        NumberAnimation { target: barWin; property: "_muteShake"; to: 4; duration: 70; easing.type: Easing.InOutQuad }
        NumberAnimation { target: barWin; property: "_muteShake"; to: -2.5; duration: 60; easing.type: Easing.InOutQuad }
        NumberAnimation { target: barWin; property: "_muteShake"; to: 0; duration: 75; easing.type: Easing.OutQuad }
    }

    Item {
        id: barContainer
        anchors {
            left: parent.left
            right: parent.right
            top: barWin.isBottom ? undefined : parent.top
            bottom: barWin.isBottom ? parent.bottom : undefined
            leftMargin: Dimens.chromeInset
            rightMargin: Dimens.chromeInset
            topMargin: barWin.isBottom ? 0 : Dimens.chromeInset
            bottomMargin: barWin.isBottom ? Dimens.chromeInset : 0
        }
        height: Dimens.barHeight
        opacity: barWin._barEnter
        y: (barWin.isBottom ? 1 : -1) * (1.0 - barWin._barEnter) * 14

        GlassSurface {
            visible: barWin.isUnified
            anchors.fill: parent
            radius: Dimens.radiusPill
            backdrop: barBackdrop
            screenX: Dimens.chromeInset
            screenY: barWin.barScreenY
            mediaTinted: Settings.barMediaBloom && MediaService.hasPlayer
            sweepKey: MediaService.trackKey
            orbitActive: Settings.barMediaBloom && MediaService.playing
            blurRadius: Math.max(10, Settings.glassBlurRadius * 1.15)
            tintStrength: Math.min(0.62, Settings.glassTint + 0.16)
            rimStrength: Math.min(0.86, Settings.glassRim)
            magnifyMul: 0.28
            liquidStrength: Math.min(1.35, Settings.glassLiquid)
            shadowAmt: 0.72
        }

        GlassSurface {
            id: leftIsland
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            height: Dimens.barHeight
            width: Math.min(leftRow.implicitWidth + 20, Math.max(180, (barContainer.width - centerIsland.width) * 0.5 - 12))
            radius: Dimens.radiusPill
            passthrough: barWin.isUnified
            blurEnabled: !barWin.isUnified && Settings.glassBlur
            backdrop: barWin.isUnified ? null : barBackdrop
            screenX: Dimens.chromeInset + leftIsland.x
            screenY: barWin.barScreenY
            magnifyMul: 0.50
            shadowAmt: barWin.isUnified ? 0.0 : 0.75
            interactiveGlint: !barWin.isUnified

            Behavior on width {
                NumberAnimation {
                    duration: Motion.standardMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Motion.curveStandard
                }
            }

            Row {
                id: leftRow
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                ValenTap {
                    id: tagBtn
                    width: 34
                    height: 34
                    radius: Dimens.radiusPill
                    baseColor: Runtime.ipodOpen ? ValenPalette.container : "transparent"
                    onClicked: {
                        vTag.replay();
                        Runtime.toggleIpod(barWin.screen);
                    }
                    onRightClicked: Runtime.openSettings(barWin.screen)

                    ValenTag {
                        id: vTag
                        anchors.centerIn: parent
                        width: 24
                        height: 26
                        initialOnly: true
                        clickable: false
                        ink: Runtime.ipodOpen ? ValenPalette.textOnContainer : ValenPalette.primary
                    }
                }

                Rectangle {
                    width: 1
                    height: 18
                    anchors.verticalCenter: parent.verticalCenter
                    color: ValenPalette.hairline
                }

                Item {
                    id: wsContainer
                    height: 32
                    width: Math.max(32, wsRow.implicitWidth)
                    anchors.verticalCenter: parent.verticalCenter

                    LiquidDroplet {
                        id: wsDroplet
                        anchors.fill: parent
                        visible: barWin.outputWorkspaces.length > 0
                        vertical: false
                        targetX: {
                            var item = wsRepeater.itemAt(barWin.activeWsIndex);
                            return item ? item.x : 0;
                        }
                        targetY: 2
                        targetWidth: {
                            var item = wsRepeater.itemAt(barWin.activeWsIndex);
                            return item ? item.width : 30;
                        }
                        targetHeight: 28
                    }

                    Row {
                        id: wsRow
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 3

                        Repeater {
                            id: wsRepeater
                            model: barWin.outputWorkspaces

                            ValenTap {
                                id: wsBtn
                                required property var modelData
                                required property int index

                                width: Math.max(30, wsLbl.implicitWidth + 16)
                                height: 28
                                radius: Dimens.radiusPill
                                acceptWheel: true
                                showHighlight: !modelData.active
                                onClicked: WmBridge.focusWorkspace(modelData.id, modelData.index)
                                onWheelDelta: (dy) => {
                                    if (dy === 0) return;
                                    var nextIdx = barWin.activeWsIndex + (dy < 0 ? 1 : -1);
                                    if (nextIdx >= 0 && nextIdx < barWin.outputWorkspaces.length) {
                                        var targetWs = barWin.outputWorkspaces[nextIdx];
                                        WmBridge.focusWorkspace(targetWs.id, targetWs.index);
                                    }
                                }

                                Text {
                                    id: wsLbl
                                    anchors.centerIn: parent
                                    text: wsBtn.modelData.name
                                    color: wsBtn.modelData.active
                                        ? ValenPalette.textOnContainer
                                        : (wsBtn.modelData.occupied ? ValenPalette.text : ValenPalette.text3)
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: Type.labelMediumSize
                                    font.features: Type.tabularFeatures
                                    scale: wsBtn.modelData.active ? 1.06 : 1.0
                                    Behavior on scale { NumberAnimation { duration: Motion.standardMs; easing.type: Easing.OutBack; easing.overshoot: 1.8 } }
                                    Behavior on color { ColorAnimation { duration: Motion.tintMs } }
                                }

                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.bottom
                                    anchors.bottomMargin: 2
                                    width: 4
                                    height: 4
                                    radius: 2
                                    color: ValenPalette.primary
                                    scale: (wsBtn.modelData.occupied && !wsBtn.modelData.active) ? 1.0 : 0.0
                                    opacity: scale
                                    Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutBack; easing.overshoot: 2.2 } }
                                }
                            }
                        }
                    }
                }

                ValenTap {
                    visible: WmBridge.activeWindowTitle.length > 0
                    width: winRow.implicitWidth + 14
                    height: 30
                    radius: Dimens.radiusPill
                    onClicked: Runtime.toggleOverview(barWin.screen)

                    Row {
                        id: winRow
                        anchors.centerIn: parent
                        spacing: 6
                        opacity: barWin._winSlide

                        transform: Translate {
                            y: (1.0 - barWin._winSlide) * 6
                        }

                        Rectangle {
                            width: 1
                            height: 15
                            anchors.verticalCenter: parent.verticalCenter
                            color: ValenPalette.hairline
                        }

                        Text {
                            visible: WmBridge.activeWindowAppId.length > 0
                            text: WmBridge.activeWindowAppId
                            color: ValenPalette.text
                            font.family: Type.uiFamily
                            font.weight: Font.DemiBold
                            font.pixelSize: Type.titleSmallSize
                            font.letterSpacing: Type.tracking(Type.titleSmallSize, -0.02)
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            maximumLineCount: 1
                            width: Math.min(implicitWidth, 110)
                        }

                        Text {
                            text: WmBridge.activeWindowTitle
                            color: ValenPalette.text2
                            font.family: Type.uiMediumFamily
                            font.weight: Font.Medium
                            font.pixelSize: Type.bodySmallSize
                            font.letterSpacing: Type.tracking(Type.bodySmallSize, -0.012)
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            maximumLineCount: 1
                            width: Math.min(implicitWidth, 168)
                        }
                    }
                }
            }
        }

        GlassSurface {
            id: centerIsland
            x: Math.round((barContainer.width - width) * 0.5)
            y: 0
            height: Dimens.barHeight
            width: Math.min(centerRow.implicitWidth + 28, barContainer.width * 0.44)
            onWidthChanged: Runtime.barCenterWidth = width
            Component.onCompleted: Runtime.barCenterWidth = width
            radius: Dimens.radiusPill
            passthrough: barWin.isUnified
            blurEnabled: !barWin.isUnified && Settings.glassBlur
            backdrop: barWin.isUnified ? null : barBackdrop
            screenX: Dimens.chromeInset + centerIsland.x
            screenY: barWin.barScreenY
            mediaTinted: Settings.barMediaBloom && MediaService.hasPlayer
            sweepKey: MediaService.trackKey
            orbitActive: Settings.barMediaBloom && MediaService.playing
            magnifyMul: 0.52
            shadowAmt: barWin.isUnified ? 0.0 : 0.80
            interactiveGlint: !barWin.isUnified

            readonly property bool mediaHovered: centerHover.hovered && Settings.barMediaBloom && MediaService.hasPlayer

            Rectangle {
                visible: barWin.isUnified && centerHover.hovered
                anchors.fill: parent
                anchors.margins: 4
                radius: (height) * 0.5
                color: ValenPalette.fill
            }

            Behavior on width {
                NumberAnimation {
                    duration: Motion.enterMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Motion.curveEnter
                }
            }

            HoverHandler { id: centerHover }

            Item {
                visible: Settings.barMediaBloom && MediaService.hasPlayer && MediaService.length > 0
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 22
                anchors.rightMargin: 22
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 2
                height: 4

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 2
                    radius: 1
                    color: Qt.rgba(1, 1, 1, 0.10)
                }

                Rectangle {
                    id: barProgFill
                    anchors.verticalCenter: parent.verticalCenter
                    height: 2.5
                    radius: 1.25
                    width: Math.max(0, parent.width * MediaService.progress)
                    color: ValenPalette.primary
                    opacity: MediaService.playing ? 0.96 : 0.45
                    Behavior on width { NumberAnimation { duration: 420; easing.type: Easing.OutQuad } }
                    Behavior on opacity { NumberAnimation { duration: Motion.standardMs } }
                }

                Rectangle {
                    visible: MediaService.playing && barProgFill.width > 4
                    anchors.verticalCenter: parent.verticalCenter
                    x: Math.max(0, barProgFill.width - 2.5)
                    width: 5
                    height: 5
                    radius: 2.5
                    color: ValenPalette.textOnContainer
                }
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                cursorShape: Qt.PointingHandCursor
                onClicked: (ev) => {
                    if (ev.button === Qt.RightButton) Runtime.openSettings(barWin.screen);
                    else if (ev.button === Qt.MiddleButton) MediaService.togglePlaying();
                    else Runtime.toggleStage(barWin.screen);
                }
                onWheel: (ev) => {
                    if (ev.angleDelta.y === 0) {
                        ev.accepted = false;
                        return;
                    }
                    if (MediaService.hasPlayer) {
                        if (ev.angleDelta.y > 0) MediaService.previous();
                        else MediaService.next();
                    }
                }
            }

            Row {
                id: centerRow
                anchors.centerIn: parent
                spacing: 10

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 7

                    Text {
                        text: barWin.clockTime
                        color: ValenPalette.text
                        font.family: Type.displayFamily
                        font.weight: Font.DemiBold
                        font.pixelSize: 16
                        font.letterSpacing: Type.tracking(16, -0.025)
                        font.features: Type.tabularFeatures
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: barWin.clockDate
                        color: ValenPalette.text2
                        font.family: Type.uiMediumFamily
                        font.weight: Font.Medium
                        font.pixelSize: Type.bodySmallSize
                        font.letterSpacing: Type.tracking(Type.bodySmallSize, -0.012)
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Rectangle {
                    visible: Settings.barMediaBloom && MediaService.hasPlayer
                    width: 1
                    height: 18
                    anchors.verticalCenter: parent.verticalCenter
                    color: ValenPalette.hairline
                }

                Row {
                    visible: Settings.barMediaBloom && MediaService.hasPlayer
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Squircle {
                        width: 28
                        height: 28
                        reach: Dimens.radiusCover
                        fillColor: ValenPalette.surface2
                        anchors.verticalCenter: parent.verticalCenter
                        scale: centerIsland.mediaHovered ? 1.10 : 1.0
                        rotation: centerIsland.mediaHovered ? -5.0 : 0.0
                        Behavior on scale { NumberAnimation { duration: Motion.standardMs; easing.type: Easing.OutBack; easing.overshoot: 2.0 } }
                        Behavior on rotation { NumberAnimation { duration: Motion.standardMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard } }

                        Image {
                            anchors.fill: parent
                            source: MediaService.artUrl
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            smooth: true
                            mipmap: true
                            visible: status === Image.Ready
                        }
                        MaterialIcon {
                            anchors.centerIn: parent
                            visible: String(MediaService.artUrl) === ""
                            icon: "music_note"
                            size: 15
                            color: ValenPalette.primary
                        }
                    }

                    PlayingBars {
                        playing: MediaService.playing
                        barMaxHeight: 14
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 5

                        Text {
                            text: MediaService.title.length > 0 ? MediaService.title : MediaService.playerName
                            color: ValenPalette.text
                            font.family: Type.uiFamily
                            font.weight: Font.DemiBold
                            font.pixelSize: Type.titleSmallSize
                            font.letterSpacing: Type.tracking(Type.titleSmallSize, -0.02)
                            elide: Text.ElideRight
                            width: Math.min(implicitWidth, 155)
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            visible: MediaService.artist.length > 0
                            text: "· " + MediaService.artist
                            color: ValenPalette.text2
                            font.family: Type.uiMediumFamily
                            font.weight: Font.Medium
                            font.pixelSize: Type.bodySmallSize
                            elide: Text.ElideRight
                            width: Math.min(implicitWidth, 105)
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Item {
                        anchors.verticalCenter: parent.verticalCenter
                        width: centerIsland.mediaHovered ? 76 : 0
                        height: 26
                        clip: true
                        opacity: centerIsland.mediaHovered ? 1.0 : 0.0
                        Behavior on width { NumberAnimation { duration: 240; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveEnter } }
                        Behavior on opacity { NumberAnimation { duration: 180 } }

                        Row {
                            anchors.centerIn: parent
                            spacing: 2

                            ValenTap {
                                width: 24; height: 24; radius: 12
                                onClicked: MediaService.previous()
                                MaterialIcon { anchors.centerIn: parent; icon: "skip_previous"; size: 16; color: ValenPalette.text }
                            }
                            ValenTap {
                                width: 24; height: 24; radius: 12
                                baseColor: ValenPalette.container
                                onClicked: MediaService.togglePlaying()
                                MaterialIcon {
                                    anchors.centerIn: parent
                                    icon: MediaService.playing ? "pause" : "play_arrow"
                                    size: 15
                                    color: ValenPalette.textOnContainer
                                }
                            }
                            ValenTap {
                                width: 24; height: 24; radius: 12
                                onClicked: MediaService.next()
                                MaterialIcon { anchors.centerIn: parent; icon: "skip_next"; size: 16; color: ValenPalette.text }
                            }
                        }
                    }
                }
            }
        }

        GlassSurface {
            id: rightIsland
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            height: Dimens.barHeight
            width: rightRow.implicitWidth + 20
            radius: Dimens.radiusPill
            passthrough: barWin.isUnified
            blurEnabled: !barWin.isUnified && Settings.glassBlur
            backdrop: barWin.isUnified ? null : barBackdrop
            screenX: Dimens.chromeInset + rightIsland.x
            screenY: barWin.barScreenY
            magnifyMul: 0.50
            shadowAmt: barWin.isUnified ? 0.0 : 0.75
            interactiveGlint: !barWin.isUnified
            onXChanged: Runtime.barRightX = Dimens.chromeInset + x
            onWidthChanged: {
                Runtime.barRightWidth = width;
                Runtime.barRightX = Dimens.chromeInset + x;
            }
            Component.onCompleted: {
                Runtime.barRightWidth = width;
                Runtime.barRightX = Dimens.chromeInset + x;
            }

            Behavior on width {
                NumberAnimation {
                    duration: Motion.standardMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Motion.curveStandard
                }
            }

            Row {
                id: rightRow
                anchors.centerIn: parent
                spacing: 6

                Row {
                    visible: SystemTray.items.values.length > 0
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Repeater {
                        model: SystemTray.items

                        ValenTap {
                            id: trayBtn
                            required property var modelData
                            width: 28
                            height: 28
                            radius: Dimens.radiusPill
                            onClicked: {
                                if (modelData.onlyMenu && modelData.hasMenu) {
                                    var cx = trayBtn.mapToItem(null, trayBtn.width * 0.5, 0).x;
                                    Runtime.toggleTrayMenu(modelData, barWin.screen, cx);
                                } else {
                                    modelData.activate();
                                }
                            }
                            onRightClicked: {
                                if (modelData.hasMenu) {
                                    var cx = trayBtn.mapToItem(null, trayBtn.width * 0.5, 0).x;
                                    Runtime.toggleTrayMenu(modelData, barWin.screen, cx);
                                }
                            }

                            IconImage {
                                anchors.centerIn: parent
                                width: 16
                                height: 16
                                source: trayBtn.modelData.icon
                                scale: trayBtn.hovered ? 1.12 : 1.0
                                Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
                            }
                        }
                    }

                    Rectangle {
                        width: 1
                        height: 16
                        anchors.verticalCenter: parent.verticalCenter
                        color: ValenPalette.hairline
                    }
                }

                ValenTap {
                    visible: RecorderService.active
                    width: recRow.implicitWidth + 14
                    height: 28
                    radius: Dimens.radiusPill
                    baseColor: ValenPalette.withAlpha(ValenPalette.danger, 0.24)
                    onClicked: RecorderService.stop()

                    Row {
                        id: recRow
                        anchors.centerIn: parent
                        spacing: 5
                        Rectangle {
                            id: recDot
                            width: 7; height: 7; radius: 3.5
                            color: ValenPalette.danger
                            anchors.verticalCenter: parent.verticalCenter
                            SequentialAnimation on opacity {
                                running: RecorderService.active && barWin.visible && !Motion.reducedMotion
                                loops: Animation.Infinite
                                NumberAnimation { from: 1.0; to: 0.28; duration: 680; easing.type: Easing.InOutSine }
                                NumberAnimation { from: 0.28; to: 1.0; duration: 680; easing.type: Easing.InOutSine }
                            }
                        }
                        Text {
                            text: RecorderService.formattedElapsed()
                            color: ValenPalette.danger
                            font.family: Type.uiFamily
                            font.weight: Font.DemiBold
                            font.pixelSize: Type.labelSmallSize
                            font.features: Type.tabularFeatures
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                ValenTap {
                    id: volBtn
                    width: volRow.implicitWidth + 16
                    height: 32
                    radius: Dimens.radiusPill
                    acceptWheel: true
                    onClicked: Runtime.toggleControlCenter(barWin.screen)
                    onMiddleClicked: AudioService.toggleMute()
                    onWheelDelta: (dy) => { if (dy !== 0) AudioService.stepVolume(dy > 0 ? 0.05 : -0.05); }

                    Row {
                        id: volRow
                        anchors.centerIn: parent
                        spacing: 5
                        transform: Translate { x: barWin._muteShake }

                        MaterialIcon {
                            icon: AudioService.volumeIcon
                            size: 17
                            color: AudioService.muted ? ValenPalette.text3 : ValenPalette.primary
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: AudioService.muted ? "Mute" : (Math.round(AudioService.volume * 100) + "%")
                            color: AudioService.muted ? ValenPalette.text3 : ValenPalette.text
                            font.family: Type.uiFamily
                            font.weight: Font.DemiBold
                            font.pixelSize: Type.labelMediumSize
                            font.features: Type.tabularFeatures
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 2
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        height: 2
                        radius: 1
                        width: AudioService.muted ? 0 : Math.max(0, (parent.width - 20) * Math.min(1, AudioService.volume))
                        color: ValenPalette.primary
                        opacity: volBtn.hovered ? 0.95 : 0.45
                        Behavior on width { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                        Behavior on opacity { NumberAnimation { duration: 180 } }
                    }
                }

                ValenTap {
                    width: statusCluster.implicitWidth + 18
                    height: 32
                    radius: Dimens.radiusPill
                    baseColor: Runtime.controlCenterOpen ? ValenPalette.container : "transparent"
                    onClicked: Runtime.toggleControlCenter(barWin.screen)

                    Row {
                        id: statusCluster
                        anchors.centerIn: parent
                        spacing: 8

                        MaterialIcon {
                            icon: NetworkService.icon
                            size: 17
                            color: Runtime.controlCenterOpen
                                ? ValenPalette.textOnContainer
                                : (NetworkService.connected ? ValenPalette.text : ValenPalette.text3)
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        MaterialIcon {
                            visible: BluetoothService.powered
                            icon: BluetoothService.icon
                            size: 16
                            color: Runtime.controlCenterOpen
                                ? ValenPalette.textOnContainer
                                : (BluetoothService.connectedDevice.length > 0 ? ValenPalette.primary : ValenPalette.text2)
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Row {
                            visible: PowerService.hasBattery
                            spacing: 3
                            anchors.verticalCenter: parent.verticalCenter
                            MaterialIcon {
                                icon: PowerService.batteryIcon
                                size: 17
                                color: PowerService.percentage <= 15 && !PowerService.charging
                                    ? ValenPalette.danger
                                    : (PowerService.charging ? ValenPalette.success : (Runtime.controlCenterOpen ? ValenPalette.textOnContainer : ValenPalette.text))
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: PowerService.percentage + "%"
                                color: Runtime.controlCenterOpen ? ValenPalette.textOnContainer : ValenPalette.text2
                                font.family: Type.uiFamily
                                font.weight: Font.DemiBold
                                font.pixelSize: Type.labelMediumSize
                                font.features: Type.tabularFeatures
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        Item {
                            width: 18
                            height: 18
                            anchors.verticalCenter: parent.verticalCenter
                            MaterialIcon {
                                anchors.centerIn: parent
                                icon: NotificationService.dnd ? "notifications_off" : "notifications"
                                size: 17
                                color: Runtime.controlCenterOpen
                                    ? ValenPalette.textOnContainer
                                    : (NotificationService.unreadCount > 0 ? ValenPalette.text : ValenPalette.text2)
                            }
                            Rectangle {
                                visible: NotificationService.unreadCount > 0 && !NotificationService.dnd
                                width: 7
                                height: 7
                                radius: 3.5
                                color: ValenPalette.primary
                                scale: barWin._badgePulse
                                anchors.top: parent.top
                                anchors.right: parent.right
                            }
                        }
                    }
                }
            }
        }
    }
}
