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
    id: stageWin

    property var targetScreen: Runtime.targetScreen
    property bool openRequested: true

    property real initialSmokeProgress: -1
    screen: targetScreen

    signal closeRequested()
    signal exitFinished()

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "valentines:stage"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: (openRequested && !_closing) ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    property bool showLyrics: false
    property bool skippedBack: false
    property bool _closing: false
    property bool _exitEmitted: false
    property real _exitFade: 1.0
    property real _across: 1.0
    property real _down: 1.0
    property real _paint: 0.0
    property real _paintSeed: 1.73
    property real _trackSlide: 1.0
    readonly property bool isBottom: Settings.barEdge === "bottom"

    readonly property real pillW: Math.max(160, Runtime.barCenterWidth)
    readonly property real pillH: Dimens.barHeight

    readonly property real barEdgeY: isBottom
        ? (height - Dimens.chromeInset - pillH)
        : (Dimens.chromeInset + pillH)
    readonly property real barSpanW: Settings.barLayout === "unified"
        ? Math.max(pillW, width - Dimens.chromeInset * 2)
        : pillW
    readonly property real barOverlap: 4
    readonly property real filletPad: 56
    readonly property real overshootPad: 22
    readonly property real neckW: Math.max(110, Math.min(pillW - 24, 240))

    readonly property real wantW: (showLyrics && MediaService.hasPlayer) ? Math.min(760, width * 0.46) : 488
    readonly property real wantBodyH: MediaService.hasPlayer ? 312 : 192
    property real liveW: Math.max(wantW, neckW)
    property real liveBodyH: wantBodyH
    Behavior on liveW {
        NumberAnimation { duration: Motion.enterMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveEnter }
    }
    Behavior on liveBodyH {
        NumberAnimation { duration: Motion.enterMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveEnter }
    }

    readonly property real a: Math.max(0.0, Math.min(1.06, _across))
    readonly property real d: Math.max(0.0, Math.min(1.06, _down))
    readonly property real pourMin: Math.min(Math.max(0.0, _across), Math.max(0.0, _down))
    readonly property real cardW: neckW + (liveW - neckW) * a
    readonly property real bodyH: Math.max(2.0, liveBodyH * d)
    readonly property real cardX: Math.round((width - cardW) * 0.5)
    readonly property real bodyAbsY: isBottom ? (barEdgeY - bodyH) : barEdgeY
    readonly property real cardR: Math.min(bodyH * 0.5, 16 + 20 * Math.min(1.0, d))
    readonly property real liveFillet: 22.0 * Math.min(1.0, Math.max(0.0, d * 2.2))
    readonly property real contentReveal: Math.max(0.0, Math.min(1.0, (pourMin - 0.18) / 0.58))

    readonly property real glassBoxW: liveW + filletPad * 2
    readonly property real glassBoxH: liveBodyH + barOverlap + overshootPad
    readonly property real glassBoxX: Math.round((width - glassBoxW) * 0.5)
    readonly property real glassBoxY: isBottom
        ? (barEdgeY + barOverlap - glassBoxH)
        : (barEdgeY - barOverlap)
    readonly property real barLocalY: isBottom ? (glassBoxH - barOverlap) : barOverlap

    readonly property real dripMax: 104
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
        duration: 760
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveStandard
    }

    Timer {
        id: markDelay
        interval: Motion.reducedMotion ? 0 : 260
        onTriggered: {
            stageTag.replay();
            if (titleMark.visible) titleMark.draw();
        }
    }

    onShowLyricsChanged: MediaService.lyricsRequested = showLyrics

    Connections {
        target: MediaService
        function onTrackKeyChanged() {
            if (!Motion.reducedMotion) trackSlideAnim.restart();
        }
    }

    NumberAnimation {
        id: trackSlideAnim
        target: stageWin
        property: "_trackSlide"
        from: 0.0
        to: 1.0
        duration: 300
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveEnter
    }

    Component.onCompleted: {
        _paintSeed = 1.0 + Math.random() * 12.0;
        _exitEmitted = false;
        _exitFade = 1.0;
        if (initialSmokeProgress >= 0) {
            acrossSpring.snapTo(initialSmokeProgress);
            downSpring.snapTo(initialSmokeProgress);
            acrossSpring.target = initialSmokeProgress;
            downSpring.target = initialSmokeProgress;
            _across = initialSmokeProgress;
            _down = initialSmokeProgress;
            _paint = initialSmokeProgress;
        } else if (Motion.reducedMotion) {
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
            markDelay.restart();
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
        Keys.onSpacePressed: MediaService.togglePlaying()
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
        sweepKey: MediaService.trackKey
        orbitActive: MediaService.playing

        necked: true
        filletRadius: stageWin.liveFillet
        neckRadius: Dimens.barHeight * 0.5

        bodyBox: {
            var bx = (width - stageWin.cardW) * 0.5;
            var tuck = 14;
            if (stageWin.isBottom)
                return Qt.vector4d(bx, stageWin.barLocalY - stageWin.bodyH, stageWin.cardW, stageWin.bodyH + tuck);
            return Qt.vector4d(bx, stageWin.barLocalY - tuck, stageWin.cardW, stageWin.bodyH + tuck);
        }

        neckBox: {
            var nx = (width - stageWin.barSpanW) * 0.5;
            if (stageWin.isBottom)
                return Qt.vector4d(nx, stageWin.barLocalY, stageWin.barSpanW, stageWin.pillH);
            return Qt.vector4d(nx, stageWin.barLocalY - stageWin.pillH, stageWin.barSpanW, stageWin.pillH);
        }

        MouseArea {
            x: (glassCard.width - stageWin.cardW) * 0.5
            y: stageWin.isBottom ? (stageWin.barLocalY - stageWin.bodyH) : stageWin.barLocalY
            width: stageWin.cardW
            height: stageWin.bodyH
        }

        Item {
            x: (glassCard.width - stageWin.cardW) * 0.5
            y: stageWin.isBottom ? (stageWin.barLocalY - stageWin.bodyH) : stageWin.barLocalY
            width: stageWin.cardW
            height: stageWin.bodyH
            clip: true

            CoverBleedBackdrop {
                anchors.fill: parent
                visible: MediaService.hasPlayer && String(MediaService.artUrl || "").length > 0
                source: MediaService.artUrl
                direction: stageWin.isBottom ? "top" : "bottom"
                radius: stageWin.cardR
                fadeStart: 0.14
                fadeEnd: 0.72
                strength: 0.78
                insetPx: 2.0
                lit: MediaService.playing
                opacity: (hasArt ? 1.0 : 0.0) * stageWin.contentReveal
            }

            Item {
                id: stage
                width: stageWin.liveW
                height: stageWin.liveBodyH
                x: Math.round((parent.width - width) * 0.5)
                y: stageWin.isBottom ? (parent.height - height) : 0

            Item {
                id: body
                width: parent.width
                height: parent.height
                opacity: stageWin.contentReveal
                scale: 0.96 + 0.04 * stageWin.contentReveal
                transformOrigin: stageWin.isBottom ? Item.Bottom : Item.Top

                Item {
                    anchors.fill: parent
                    anchors.leftMargin: Dimens.step5
                    anchors.rightMargin: Dimens.step5
                    anchors.topMargin: stageWin.isBottom ? Dimens.step5 : Dimens.step1
                    anchors.bottomMargin: stageWin.isBottom ? Dimens.step1 : Dimens.step5

                    RowLayout {
                        visible: !MediaService.hasPlayer
                        anchors.fill: parent
                        spacing: Dimens.step5

                        CrtTv {
                            Layout.preferredWidth: 102
                            Layout.preferredHeight: 106
                            Layout.alignment: Qt.AlignVCenter
                            cabinetTint: ValenPalette.primary
                            channelBadge: ""
                            fallbackText: "V"
                            sway: true
                            interactive: true
                            tubeFlashOnMount: true
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            spacing: Dimens.step2

                            KineticText {
                                text: "Nothing playing"
                                pixelSize: Type.headlineMediumSize
                                underline: true
                            }

                            Text {
                                Layout.fillWidth: true
                                text: "Start a track in Valen or any player and it will land here."
                                color: ValenPalette.text2
                                font.family: Type.uiMediumFamily
                                font.weight: Font.Medium
                                font.pixelSize: Type.bodyMediumSize
                                wrapMode: Text.WordWrap
                            }

                            Item { Layout.preferredHeight: 2 }

                            ValenButton {
                                text: "Open Valen"
                                icon: "music_note"
                                role: "primary"
                                onClicked: {
                                    stageWin.requestDismiss();
                                    Quickshell.execDetached(["sh", "-c", "valen || true"]);
                                }
                            }
                        }
                    }

                    RowLayout {
                        visible: MediaService.hasPlayer
                        anchors.fill: parent
                        spacing: Dimens.step6

                        ColumnLayout {
                            Layout.fillHeight: true
                            Layout.preferredWidth: 440
                            Layout.maximumWidth: 440
                            spacing: Dimens.step3

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Dimens.step2

                                ValenTag {
                                    id: stageTag
                                    implicitWidth: 18
                                    implicitHeight: 22
                                    initialOnly: true
                                    animate: false
                                    clickable: true
                                    ink: ValenPalette.primary
                                    Layout.alignment: Qt.AlignVCenter
                                }

                                Row {
                                    spacing: 4
                                    Layout.alignment: Qt.AlignVCenter
                                    Text {
                                        text: "Playing from"
                                        color: ValenPalette.text2
                                        font.family: Type.uiMediumFamily
                                        font.weight: Font.Medium
                                        font.pixelSize: Type.bodySmallSize
                                    }
                                    Text {
                                        text: MediaService.playerName
                                        color: ValenPalette.text
                                        font.family: Type.uiFamily
                                        font.weight: Font.DemiBold
                                        font.pixelSize: Type.titleSmallSize
                                    }
                                }

                                Item { Layout.fillWidth: true }

                                ValenTap {
                                    visible: Settings.lyricsEnabled
                                    width: 36
                                    height: 36
                                    radius: Dimens.radiusPill
                                    baseColor: stageWin.showLyrics ? ValenPalette.container : "transparent"
                                    onClicked: stageWin.showLyrics = !stageWin.showLyrics

                                    MaterialIcon {
                                        anchors.centerIn: parent
                                        icon: "lyrics"
                                        size: 18
                                        color: stageWin.showLyrics ? ValenPalette.textOnContainer : ValenPalette.text2
                                    }
                                    Rectangle {
                                        visible: stageWin.showLyrics
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 3
                                        width: 4
                                        height: 4
                                        radius: 2
                                        color: ValenPalette.primary
                                    }
                                }

                                ValenTap {
                                    width: 36
                                    height: 36
                                    radius: Dimens.radiusPill
                                    onClicked: {
                                        stageWin.requestDismiss();
                                        MediaService.openPlayerApp();
                                    }
                                    MaterialIcon {
                                        anchors.centerIn: parent
                                        icon: "open_in_new"
                                        size: 17
                                        color: ValenPalette.text2
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                spacing: Dimens.step5

                                Item {
                                    Layout.preferredWidth: 138
                                    Layout.preferredHeight: 138
                                    Layout.alignment: Qt.AlignVCenter

                                    PastedPoster {
                                        anchors.fill: parent
                                        visible: String(MediaService.artUrl).length > 0
                                        source: MediaService.artUrl
                                        seedKey: MediaService.trackKey
                                        reach: Dimens.radiusCard
                                        taped: Settings.posterSlap
                                        paused: !MediaService.playing
                                        back: stageWin.skippedBack
                                    }

                                    CrtTv {
                                        anchors.centerIn: parent
                                        visible: String(MediaService.artUrl).length === 0
                                        implicitWidth: 132
                                        cabinetTint: ValenPalette.primary
                                        channelBadge: ""
                                        fallbackText: (MediaService.playerName || "V").slice(0, 2)
                                        sway: MediaService.playing
                                        interactive: true
                                        tubeFlashOnMount: true
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignVCenter
                                    spacing: 4
                                    opacity: stageWin._trackSlide

                                    transform: Translate {
                                        y: (1.0 - stageWin._trackSlide) * 10
                                    }

                                    Text {
                                        id: titleLbl
                                        Layout.fillWidth: true
                                        text: MediaService.title.length > 0 ? MediaService.title : "Untitled"
                                        color: ValenPalette.text
                                        font.family: Type.displayFamily
                                        font.weight: Font.DemiBold
                                        font.pixelSize: 23
                                        font.letterSpacing: Type.tracking(23, -0.03)
                                        wrapMode: Text.Wrap
                                        maximumLineCount: 2
                                        elide: Text.ElideRight
                                    }

                                    MarkerLine {
                                        id: titleMark
                                        visible: MediaService.hasPlayer && MediaService.title.length > 0
                                        Layout.preferredWidth: Math.max(54, Math.min(138, titleLbl.paintedWidth * 0.65))
                                        Layout.preferredHeight: 10
                                        strokeWidth: 2.4
                                        dripPosition: 0.72
                                        ink: ValenPalette.primary
                                        animate: false
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: MediaService.artist
                                        color: ValenPalette.text2
                                        font.family: Type.uiFamily
                                        font.weight: Font.DemiBold
                                        font.pixelSize: Type.bodyMediumSize
                                        elide: Text.ElideRight
                                        maximumLineCount: 1
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        visible: MediaService.album.length > 0
                                        text: MediaService.album
                                        color: ValenPalette.text3
                                        font.family: Type.uiMediumFamily
                                        font.weight: Font.Medium
                                        font.pixelSize: Type.labelSmallSize + 1
                                        elide: Text.ElideRight
                                        maximumLineCount: 1
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Dimens.step3

                                Text {
                                    text: MediaService.formatTime(MediaService.position)
                                    color: ValenPalette.text2
                                    font.family: Type.uiMediumFamily
                                    font.weight: Font.Medium
                                    font.pixelSize: Type.labelSmallSize
                                    font.features: Type.tabularFeatures
                                    Layout.alignment: Qt.AlignVCenter
                                }

                                PaintRail {
                                    id: stageSeek
                                    Layout.fillWidth: true
                                    value: MediaService.progress
                                    interactive: MediaService.canSeek && MediaService.length > 0
                                    backdropColor: ValenPalette.mediaGlassFill
                                    badgeText: MediaService.length > 0 ? MediaService.formatTime(displayValue * MediaService.length) : ""
                                    onCommitted: (frac) => MediaService.seekFraction(frac)
                                    Layout.alignment: Qt.AlignVCenter
                                }

                                Text {
                                    text: MediaService.length > 0
                                        ? ("-" + MediaService.formatTime(Math.max(0, MediaService.length - MediaService.position)))
                                        : "--:--"
                                    color: ValenPalette.text2
                                    font.family: Type.uiMediumFamily
                                    font.weight: Font.Medium
                                    font.pixelSize: Type.labelSmallSize
                                    font.features: Type.tabularFeatures
                                    Layout.alignment: Qt.AlignVCenter
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true

                                Item { Layout.fillWidth: true }

                                SkipTap {
                                    forward: false
                                    iconSize: 24
                                    enabled: MediaService.canGoPrevious
                                    opacity: enabled ? 1.0 : 0.38
                                    onClicked: {
                                        stageWin.skippedBack = true;
                                        MediaService.previous();
                                    }
                                }

                                PlayToggle {
                                    playing: MediaService.playing
                                    filledCircle: true
                                    iconSize: 26
                                    implicitWidth: 50
                                    implicitHeight: 50
                                    onClicked: MediaService.togglePlaying()
                                }

                                SkipTap {
                                    forward: true
                                    iconSize: 24
                                    enabled: MediaService.canGoNext
                                    opacity: enabled ? 1.0 : 0.38
                                    onClicked: {
                                        stageWin.skippedBack = false;
                                        MediaService.next();
                                    }
                                }

                                Item { Layout.fillWidth: true }
                            }
                        }

                        Rectangle {
                            visible: stageWin.showLyrics
                            Layout.fillHeight: true
                            Layout.preferredWidth: 1
                            color: ValenPalette.hairline
                        }

                        Item {
                            visible: stageWin.showLyrics
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true

                            LiquidWait {
                                anchors.centerIn: parent
                                visible: MediaService.lyricsStatus === "loading"
                                running: visible
                                width: 30
                                height: 30
                            }

                            Column {
                                visible: MediaService.lyricsStatus === "none"
                                anchors.centerIn: parent
                                spacing: 6
                                Text {
                                    text: "No lyrics for this song"
                                    color: ValenPalette.text
                                    font.family: Type.displayFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: Type.headlineSmallSize
                                    anchors.horizontalCenter: parent.horizontalCenter
                                }
                                Text {
                                    text: "LRCLIB had no words for this track."
                                    color: ValenPalette.text2
                                    font.family: Type.uiMediumFamily
                                    font.weight: Font.Medium
                                    font.pixelSize: Type.bodySmallSize
                                    anchors.horizontalCenter: parent.horizontalCenter
                                }
                            }

                            Flickable {
                                visible: MediaService.lyricsStatus === "plain"
                                anchors.fill: parent
                                contentHeight: plainText.implicitHeight + 32
                                clip: true
                                Text {
                                    id: plainText
                                    width: parent.width
                                    text: MediaService.lyricsPlain
                                    color: ValenPalette.text2
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 16
                                    lineHeight: 1.4
                                    wrapMode: Text.WordWrap
                                }
                            }

                            ListView {
                                id: lyricList
                                visible: MediaService.lyricsStatus === "synced"
                                anchors.fill: parent
                                spacing: 14
                                clip: true
                                model: MediaService.lyricsLines
                                highlightMoveDuration: 360
                                preferredHighlightBegin: height * 0.28
                                preferredHighlightEnd: height * 0.44
                                highlightRangeMode: ListView.ApplyRange
                                currentIndex: Math.max(0, MediaService.currentLyricIndex)

                                delegate: ValenTap {
                                    id: lyricRow
                                    required property var modelData
                                    required property int index

                                    readonly property bool isActive: index === MediaService.currentLyricIndex
                                    readonly property int dist: Math.abs(index - MediaService.currentLyricIndex)

                                    width: lyricList.width
                                    height: lyricTxt.implicitHeight + 18
                                    radius: Dimens.radiusRow
                                    onClicked: MediaService.seekSeconds(modelData.time)

                                    PenMark {
                                        visible: lyricRow.isActive
                                        anchors.left: parent.left
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: Math.min(lyricRow.width - 8, lyricTxt.implicitWidth + 28)
                                        height: lyricRow.height + 4
                                        kind: (lyricRow.index % 3 === 0) ? "loop" : "underline"
                                        active: lyricRow.isActive
                                    }

                                    Text {
                                        id: lyricTxt
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 12
                                        text: lyricRow.modelData.text
                                        wrapMode: Text.WordWrap
                                        font.family: Type.uiFamily
                                        font.weight: Font.DemiBold
                                        font.pixelSize: lyricRow.isActive ? 20 : 16
                                        font.letterSpacing: Type.tracking(lyricRow.isActive ? 20 : 16, -0.03)
                                        color: lyricRow.isActive
                                            ? ValenPalette.text
                                            : ValenPalette.withAlpha(ValenPalette.text, Math.max(0.20, 0.50 - lyricRow.dist * 0.09))
                                        scale: lyricRow.isActive ? 1.0 : 0.96
                                        transformOrigin: Item.Left
                                        Behavior on scale { NumberAnimation { duration: Motion.standardMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard } }
                                        Behavior on color { ColorAnimation { duration: Motion.standardMs } }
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
        x: Math.round((stageWin.width - stageWin.liveW) * 0.5) - padPx
        width: stageWin.liveW + padPx * 2
        height: stageWin.liveBodyH + stageWin.dripMax + padPx * 2
        y: stageWin.isBottom
            ? (stageWin.barEdgeY + padPx - height)
            : (stageWin.barEdgeY - padPx)
        z: 10
        visible: stageWin._paintActive

        property vector2d uSize: Qt.vector2d(width, height)
        property vector4d uCardRect: Qt.vector4d(stageWin.cardX - x, stageWin.bodyAbsY - y, stageWin.cardW, stageWin.bodyH)
        property real uRadius: stageWin.cardR
        property real uProgress: stageWin._paint
        property real uSeed: stageWin._paintSeed
        property real uFromBottom: stageWin.isBottom ? 1.0 : 0.0
        property real uFinalW: stageWin.liveW
        property real uDripMax: stageWin.dripMax
        property color uPrimary: ValenPalette.primary

        fragmentShader: Qt.resolvedUrl("../../shaders/stage_pour.frag.qsb")
    }
}
