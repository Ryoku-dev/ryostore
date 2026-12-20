/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import "../../theme"
import "../../primitives"
import "../../services"

FocusScope {
    id: root

    property bool live: true
    property bool authenticating: false
    property string errorText: ""
    property int errorNonce: 0
    property bool unlocked: false
    property string userName: Settings.userName
    property string avatarSource: Settings.userAvatar
    property bool fingerprintAvailable: false
    property var targetScreen: Quickshell.screens.length > 0 ? Quickshell.screens[0] : null

    property real initialPourProgress: -1

    signal submitPassword(string password)
    signal powerAction(string action)

    property var now: new Date()
    property bool _revealPassword: false
    property string _localError: ""
    property string _armedPowerAction: ""
    property bool _decorRevealed: false

    readonly property bool hasWallpaper: WallpaperService.resolvedWallpaper.length > 0
    readonly property bool useValenRoom: Settings.overlayBackdrop === "valen" || !hasWallpaper
    readonly property string effectiveError: _localError.length > 0 ? _localError : errorText

    focus: true

    function focusInput() {
        pwdInput.forceActiveFocus();
    }

    function replayPour() {
        if (initialPourProgress >= 0) {
            pourReveal.pourProgress = initialPourProgress;
            _decorRevealed = true;
            return;
        }
        _decorRevealed = false;
        pourReveal.triggerPour(Math.random() * 10.0);
        decorDelay.restart();
    }

    property bool _alive: true
    Component.onDestruction: _alive = false

    function _focusPwd() {
        Qt.callLater(() => {
            if (root._alive && typeof pwdInput !== "undefined" && pwdInput) {
                pwdInput.forceActiveFocus();
            }
        });
    }

    function triggerFailure(msg) {
        if (msg && msg.length > 0) _localError = msg;
        pwdInput.text = "";
        if (!Motion.reducedMotion) {
            shakeSpring.impulse(0.0, 0.0, 320.0);
        }
        root._focusPwd();
    }

    function submitCurrent() {
        if (authenticating || unlocked) return;
        if (pwdInput.text.length === 0) {
            if (!Motion.reducedMotion) shakeSpring.impulse(0.0, 0.0, 180.0);
            _localError = "Enter your password";
            pwdInput.forceActiveFocus();
            return;
        }
        _localError = "";
        root.submitPassword(pwdInput.text);
    }

    function handlePower(action) {
        if (action === "suspend") {
            _armedPowerAction = "";
            powerDisarm.stop();
            root.powerAction(action);
            PowerService.runSessionAction(action);
            return;
        }
        if (_armedPowerAction === action) {
            _armedPowerAction = "";
            powerDisarm.stop();
            root.powerAction(action);
            PowerService.runSessionAction(action);
        } else {
            _armedPowerAction = action;
            powerDisarm.restart();
        }
    }

    onLiveChanged: {
        if (live) {
            now = new Date();
            replayPour();
            root._focusPwd();
        }
    }

    onActiveFocusChanged: {
        if (activeFocus) root._focusPwd();
    }

    onErrorNonceChanged: {
        if (errorNonce > 0) triggerFailure("");
    }

    onErrorTextChanged: {
        if (errorText.length > 0) triggerFailure("");
    }

    onUnlockedChanged: {
        if (unlocked) {
            _localError = "";
            pwdInput.text = "";
        }
    }

    Component.onCompleted: {
        now = new Date();
        if (initialPourProgress >= 0) {
            pourReveal.pourProgress = initialPourProgress;
            _decorRevealed = true;
        } else if (live) {
            replayPour();
        }
        root._focusPwd();
    }

    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Escape) {
            if (_armedPowerAction.length > 0) {
                _armedPowerAction = "";
                powerDisarm.stop();
            } else {
                pwdInput.text = "";
                _localError = "";
            }
            pwdInput.forceActiveFocus();
            event.accepted = true;
            return;
        }
        if (!pwdInput.activeFocus) {
            pwdInput.forceActiveFocus();
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                submitCurrent();
                event.accepted = true;
                return;
            }
            if (event.key === Qt.Key_Backspace) {
                if (pwdInput.text.length > 0) pwdInput.text = pwdInput.text.slice(0, -1);
                event.accepted = true;
                return;
            }
            if (event.text && event.text.length > 0 && event.text.charCodeAt(0) >= 32) {
                _localError = "";
                pwdInput.text += event.text;
                event.accepted = true;
                return;
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: root.useValenRoom ? ValenPalette.washFloor : "#000000"
    }

    Item {
        id: baseBlurredWall
        anchors.fill: parent
        visible: !root.useValenRoom && root.hasWallpaper
        opacity: _wallFade
        property real _wallFade: 1.0
        Component.onCompleted: {
            if (!Motion.reducedMotion) {
                _wallFade = 0.45;
                Qt.callLater(() => {
                    if (root._alive && baseBlurredWall) baseBlurredWall._wallFade = 1.0;
                });
            }
        }
        Behavior on _wallFade {
            NumberAnimation { duration: 180; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard }
        }

        Item {
            anchors.fill: parent
            layer.enabled: baseBlurredWall.visible && width > 4 && height > 4
            layer.textureSize: Qt.size(Math.max(2, Math.round(width * 0.34)), Math.max(2, Math.round(height * 0.34)))
            layer.effect: MultiEffect {
                blurEnabled: true
                blurMax: 52
                blurMultiplier: 1.3
                blur: Motion.reducedMotion ? 0.65 : 0.84
                autoPaddingEnabled: false
            }

            Image {
                anchors.fill: parent
                source: root.hasWallpaper ? ("file://" + WallpaperService.resolvedWallpaper) : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: false
                cache: true
                smooth: true
                sourceSize: Qt.size(Math.min(1920, Math.round(Math.max(1280, root.width))),
                    Math.min(1080, Math.round(Math.max(720, root.height))))
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: !root.useValenRoom && pourReveal._shaderActive
        color: "#A8040407"
    }

    ValenBackdrop {
        id: lockBackdrop
        targetScreen: root.targetScreen
        needed: root.live
        liveWindows: false
    }

    Timer {
        interval: 1000
        running: root.visible && root.live
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    Timer {
        id: decorDelay
        interval: Motion.reducedMotion ? 0 : 140
        onTriggered: {
            root._decorRevealed = true;
            tagMark.replay();
            clockUnderline.draw();
        }
    }

    Timer {
        id: powerDisarm
        interval: 4200
        onTriggered: root._armedPowerAction = ""
    }

    ValenSpring {
        id: shakeSpring
        stiffness: Motion.springJelly.stiffness
        dampingRatio: Motion.springJelly.dampingRatio
        value: 0.0
        target: 0.0
    }

    ValenPourReveal {
        id: pourReveal
        anchors.fill: parent
        paintInk: ValenPalette.primary

        Rectangle {
            anchors.fill: parent
            visible: root.useValenRoom || pourReveal._shaderActive
            color: ValenPalette.background
        }

        ShaderEffectSource {
            anchors.fill: parent
            visible: !root.useValenRoom && root.hasWallpaper && pourReveal._shaderActive
            sourceItem: baseBlurredWall
            hideSource: false
            live: visible
        }

        Rectangle {
            anchors.fill: parent
            visible: !root.useValenRoom
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#76040407" }
                GradientStop { position: 0.5; color: "#8C050508" }
                GradientStop { position: 1.0; color: "#B8040406" }
            }
        }

        AmbientWash {
            anchors.fill: parent
            opacity: root.useValenRoom ? 0.94 : 0.44
            drift: root.live
            lit: !MediaService.hasPlayer || MediaService.playing
            fade: 0.32
            strength: (root.useValenRoom ? 0.78 : 0.48) * Settings.washStrength
            pourOrigin: Qt.point(0.5, 0.58)
        }

        WallGrain {
            anchors.fill: parent
            opacity: (root.useValenRoom ? 0.66 : 0.36) * Settings.grainStrength
            strength: Settings.grainStrength
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: {
                if (root._armedPowerAction.length > 0) {
                    root._armedPowerAction = "";
                    powerDisarm.stop();
                }
                root.focusInput();
            }
        }

        ValenTag {
            id: tagMark
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.leftMargin: 40
            anchors.topMargin: 32
            implicitWidth: 96
            ink: ValenPalette.primary
            animate: false
            clickable: true
            opacity: root._decorRevealed ? 1.0 : 0.0
            Behavior on opacity {
                NumberAnimation { duration: Motion.standardMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard }
            }
        }

        GlassSurface {
            id: statusPill
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.rightMargin: 40
            anchors.topMargin: 34
            width: statusRow.implicitWidth + 28
            height: 36
            radius: Dimens.radiusPill
            backdrop: lockBackdrop
            screenX: root.width - 40 - width
            screenY: 34
            magnifyMul: 0.0
            liquidStrength: Math.min(0.85, Settings.glassLiquid)
            blurRadius: Math.max(12.0, Settings.glassBlurRadius * 1.4)
            tintStrength: Math.max(0.50, Settings.glassTint + 0.22)
            dispersionStrength: Math.min(0.85, Settings.glassDispersion)
            rimStrength: Settings.glassRim * 0.85
            shadowAmt: 0.55

            RowLayout {
                id: statusRow
                anchors.centerIn: parent
                spacing: 12

                Row {
                    spacing: 6
                    Layout.alignment: Qt.AlignVCenter
                    MaterialIcon {
                        icon: NetworkService.icon
                        size: 16
                        color: NetworkService.connected ? ValenPalette.text2 : ValenPalette.text3
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        visible: NetworkService.connected && NetworkService.subtitle.length > 0
                        text: NetworkService.subtitle
                        color: ValenPalette.text2
                        font.family: Type.uiMediumFamily
                        font.weight: Font.Medium
                        font.pixelSize: Type.labelSmallSize + 1
                        anchors.verticalCenter: parent.verticalCenter
                        maximumLineCount: 1
                        width: Math.min(implicitWidth, 120)
                        elide: Text.ElideRight
                    }
                }

                Rectangle {
                    visible: PowerService.hasBattery
                    width: 1
                    height: 12
                    color: ValenPalette.hairline
                    Layout.alignment: Qt.AlignVCenter
                }

                Row {
                    visible: PowerService.hasBattery
                    spacing: 5
                    Layout.alignment: Qt.AlignVCenter
                    MaterialIcon {
                        icon: PowerService.batteryIcon
                        size: 16
                        color: PowerService.percentage <= 20 && !PowerService.charging
                            ? ValenPalette.danger : ValenPalette.text2
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: PowerService.percentage + "%"
                        color: ValenPalette.text2
                        font.family: Type.uiFamily
                        font.weight: Font.DemiBold
                        font.pixelSize: Type.labelSmallSize + 1
                        font.features: Type.tabularFeatures
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Rectangle {
                    width: 1
                    height: 12
                    color: ValenPalette.hairline
                    Layout.alignment: Qt.AlignVCenter
                }

                Row {
                    spacing: 5
                    Layout.alignment: Qt.AlignVCenter
                    MaterialIcon {
                        icon: root.unlocked ? "lock_open" : "lock"
                        filled: root.unlocked
                        size: 15
                        color: root.unlocked ? ValenPalette.success : ValenPalette.primary
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: root.unlocked ? "Unlocked" : "Locked"
                        color: root.unlocked ? ValenPalette.success : ValenPalette.text2
                        font.family: Type.uiMediumFamily
                        font.weight: Font.Medium
                        font.pixelSize: Type.labelSmallSize + 1
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

        Item {
            id: centerStage

            readonly property real bottomReserve: (MediaService.hasPlayer && MediaService.title.length > 0) ? 128 : 88
            readonly property int clockPx: Math.round(Math.max(84, Math.min(134, root.height * 0.122)))
            readonly property real pillWidth: Math.min(368, Math.max(280, root.width - 64))

            width: Math.min(540, root.width - 48)
            height: stageCol.implicitHeight
            x: Math.round((root.width - width) * 0.5)
            y: Math.round(Math.max(82, (root.height - bottomReserve - height) * 0.44))

            Column {
                id: stageCol
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: 0

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 0

                    Text {
                        text: Qt.formatDate(root.now, "dddd") + " · "
                        color: ValenPalette.text2
                        font.family: Type.uiMediumFamily
                        font.weight: Font.Medium
                        font.pixelSize: Type.bodyLargeSize
                        font.letterSpacing: -0.15
                    }
                    Text {
                        text: Qt.formatDate(root.now, "d MMMM")
                        color: ValenPalette.text
                        font.family: Type.uiFamily
                        font.weight: Font.DemiBold
                        font.pixelSize: Type.bodyLargeSize
                        font.letterSpacing: -0.15
                    }
                }

                Item { width: 1; height: 6 }

                Text {
                    id: heroClock
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatTime(root.now, "HH:mm")
                    color: ValenPalette.text
                    font.family: Type.displayFamily
                    font.weight: Font.DemiBold
                    font.pixelSize: centerStage.clockPx
                    font.letterSpacing: Type.tracking(centerStage.clockPx, -0.048)
                    font.features: Type.tabularFeatures
                    lineHeight: 0.92
                }

                MarkerLine {
                    id: clockUnderline
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Math.round(Math.min(160, centerStage.clockPx * 1.15))
                    height: 15
                    strokeWidth: 3.0
                    dripPosition: 0.74
                    ink: ValenPalette.primary
                    animate: false
                    opacity: root._decorRevealed ? 1.0 : 0.0
                    Behavior on opacity {
                        NumberAnimation { duration: Motion.standardMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard }
                    }
                }

                Item { width: 1; height: 28 }

                Item {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 68
                    height: 70

                    Squircle {
                        anchors.centerIn: parent
                        visible: root.avatarSource.length > 0
                        width: 58
                        height: 58
                        reach: Dimens.radiusRow

                        Image {
                            anchors.fill: parent
                            source: root.avatarSource
                            fillMode: Image.PreserveAspectCrop
                            smooth: true
                        }
                        Rectangle {
                            anchors.fill: parent
                            radius: Dimens.radiusRow
                            color: "transparent"
                            border.width: 1
                            border.color: ValenPalette.glassEdge
                        }
                    }

                    CrtTv {
                        anchors.centerIn: parent
                        visible: root.avatarSource.length === 0
                        implicitWidth: 68
                        cabinetTint: ValenPalette.primary
                        screenSource: MediaService.playing ? MediaService.artUrl : ""
                        channelBadge: ""
                        fallbackText: root.userName.slice(0, 2)
                        sway: false
                        interactive: true
                        tubeFlashOnMount: root.live
                        onClicked: {
                            triggerStatic();
                            root.focusInput();
                        }
                    }
                }

                Item { width: 1; height: 10 }

                Item {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: greetRow.implicitWidth + 24
                    height: 30

                    MarkerSwipe {
                        anchors.fill: parent
                        ink: ValenPalette.container
                        swipeAlpha: pwdInput.activeFocus || pwdInput.text.length > 0 ? 0.56 : 0.34
                        progress: root._decorRevealed ? 1.0 : 0.0
                    }

                    Row {
                        id: greetRow
                        anchors.centerIn: parent
                        spacing: 0

                        Text {
                            text: "Session for "
                            color: ValenPalette.text2
                            font.family: Type.uiMediumFamily
                            font.weight: Font.Medium
                            font.pixelSize: Type.bodyMediumSize
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: root.userName
                            color: ValenPalette.textOnContainer
                            font.family: Type.displayFamily
                            font.weight: Font.DemiBold
                            font.pixelSize: Type.titleMediumSize + 1
                            font.letterSpacing: -0.2
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                Item { width: 1; height: 18 }

                Item {
                    id: pillWrap
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: centerStage.pillWidth
                    height: 56

                    transform: Translate {
                        id: shakeTx
                        x: shakeSpring.value
                    }

                    GlassSurface {
                        id: glassPill
                        anchors.fill: parent
                        radius: Dimens.radiusPill
                        backdrop: lockBackdrop
                        screenX: centerStage.x + pillWrap.x + shakeTx.x
                        screenY: centerStage.y + pillWrap.y
                        magnifyMul: 0.0
                        liquidStrength: Math.min(1.05, Settings.glassLiquid)
                        blurRadius: Math.max(14.0, Settings.glassBlurRadius * 1.6)
                        tintStrength: Math.max(0.48, Settings.glassTint + 0.20)
                        dispersionStrength: Math.min(1.0, Settings.glassDispersion)
                        rimStrength: pwdInput.activeFocus
                            ? Settings.glassRim * 1.05 : Settings.glassRim * 0.78
                        accentRimWeight: (pwdInput.activeFocus || pwdInput.text.length > 0) ? 0.34 : 0.16
                        shadowAmt: 0.9
                        sweepKey: MediaService.trackKey
                        gulpKey: root.errorNonce

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 7
                            spacing: 10

                            Item {
                                width: 22
                                height: 22
                                Layout.alignment: Qt.AlignVCenter

                                LiquidWait {
                                    anchors.centerIn: parent
                                    width: 20
                                    height: 20
                                    visible: root.authenticating
                                    running: root.authenticating
                                    ink: ValenPalette.primary
                                }

                                MaterialIcon {
                                    anchors.centerIn: parent
                                    visible: !root.authenticating
                                    icon: root.effectiveError.length > 0
                                        ? "gpp_maybe"
                                        : (root.fingerprintAvailable && pwdInput.text.length === 0 ? "fingerprint" : "key")
                                    size: 20
                                    color: {
                                        if (root.effectiveError.length > 0) return ValenPalette.danger;
                                        if (pwdInput.activeFocus || pwdInput.text.length > 0) return ValenPalette.primary;
                                        return ValenPalette.text2;
                                    }
                                    Behavior on color { ColorAnimation { duration: Motion.standardMs } }
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    visible: pwdInput.text.length === 0
                                    text: root.fingerprintAvailable ? "Password or touch sensor" : "Enter password"
                                    color: ValenPalette.text3
                                    font.family: Type.uiMediumFamily
                                    font.weight: Font.Medium
                                    font.pixelSize: Type.bodyMediumSize + 1
                                    elide: Text.ElideRight
                                }

                                TextInput {
                                    id: pwdInput
                                    anchors.fill: parent
                                    focus: true
                                    enabled: !root.unlocked
                                    echoMode: root._revealPassword ? TextInput.Normal : TextInput.Password
                                    passwordCharacter: "•"
                                    passwordMaskDelay: 0
                                    color: ValenPalette.text
                                    selectionColor: ValenPalette.container
                                    selectedTextColor: ValenPalette.textOnContainer
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: Type.bodyLargeSize
                                    verticalAlignment: TextInput.AlignVCenter
                                    horizontalAlignment: TextInput.AlignLeft
                                    inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
                                    selectByMouse: true
                                    clip: true
                                    onTextEdited: {
                                        if (root._localError.length > 0) root._localError = "";
                                    }
                                    onAccepted: root.submitCurrent()
                                }
                            }

                            ValenTap {
                                visible: pwdInput.text.length > 0 && !root.authenticating
                                implicitWidth: 32
                                implicitHeight: 32
                                radius: Dimens.radiusPill
                                Layout.alignment: Qt.AlignVCenter
                                onClicked: {
                                    root._revealPassword = !root._revealPassword;
                                    pwdInput.forceActiveFocus();
                                }
                                MaterialIcon {
                                    anchors.centerIn: parent
                                    icon: root._revealPassword ? "visibility_off" : "visibility"
                                    size: 17
                                    color: ValenPalette.text3
                                }
                            }

                            ValenTap {
                                implicitWidth: 42
                                implicitHeight: 42
                                radius: Dimens.radiusPill
                                enabled: !root.authenticating && !root.unlocked
                                baseColor: pwdInput.text.length > 0 ? ValenPalette.primary : "#18FFFFFF"
                                Layout.alignment: Qt.AlignVCenter
                                onClicked: root.submitCurrent()

                                MaterialIcon {
                                    anchors.centerIn: parent
                                    icon: root.unlocked ? "check" : "arrow_forward"
                                    size: 19
                                    color: pwdInput.text.length > 0 ? ValenPalette.textOnPrimary : ValenPalette.text2
                                }
                            }
                        }
                    }
                }

                Item { width: 1; height: 10 }

                Item {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: centerStage.pillWidth
                    height: 24

                    Text {
                        anchors.centerIn: parent
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        opacity: text.length > 0 ? 1.0 : 0.0
                        text: {
                            if (root.unlocked) return "Unlocking session…";
                            if (root.authenticating) return "Checking credentials…";
                            if (root.effectiveError.length > 0) return root.effectiveError;
                            return "";
                        }
                        color: root.effectiveError.length > 0
                            ? ValenPalette.danger
                            : (root.unlocked ? ValenPalette.success : ValenPalette.text2)
                        font.family: Type.uiFamily
                        font.weight: Font.DemiBold
                        font.pixelSize: Type.labelMediumSize
                        Behavior on opacity {
                            NumberAnimation { duration: Motion.standardMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard }
                        }
                    }
                }
            }
        }

        GlassSurface {
            id: mediaCard
            visible: MediaService.hasPlayer && MediaService.title.length > 0
            width: Math.min(416, Math.max(300, root.width - 280))
            height: 78
            x: Math.round((root.width - width) * 0.5)
            y: Math.round(root.height - height - 30)
            radius: Dimens.radiusCard
            backdrop: lockBackdrop
            screenX: x
            screenY: y
            mediaTinted: true
            magnifyMul: 0.0
            liquidStrength: Math.min(1.0, Settings.glassLiquid)
            blurRadius: Math.max(14.0, Settings.glassBlurRadius * 1.5)
            tintStrength: Math.max(0.50, Settings.glassTint + 0.22)
            dispersionStrength: Math.min(0.95, Settings.glassDispersion)
            rimStrength: Settings.glassRim * 0.85
            sweepKey: MediaService.trackKey
            orbitActive: MediaService.playing

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 12

                PastedPoster {
                    Layout.preferredWidth: 56
                    Layout.preferredHeight: 56
                    Layout.alignment: Qt.AlignVCenter
                    source: MediaService.artUrl
                    seedKey: MediaService.trackKey
                    reach: Dimens.radiusCover
                    taped: true
                    paused: !MediaService.playing
                    interactive: true
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 2

                    Row {
                        spacing: 6
                        PlayingBars {
                            playing: MediaService.playing
                            barWidth: 2
                            barMaxHeight: 11
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Row {
                            spacing: 0
                            anchors.verticalCenter: parent.verticalCenter
                            Text {
                                text: "Playing from "
                                color: ValenPalette.text2
                                font.family: Type.uiMediumFamily
                                font.weight: Font.Medium
                                font.pixelSize: Type.labelSmallSize
                            }
                            Text {
                                text: MediaService.playerName
                                color: ValenPalette.text
                                font.family: Type.uiFamily
                                font.weight: Font.DemiBold
                                font.pixelSize: Type.labelSmallSize
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: MediaService.title
                        color: ValenPalette.text
                        font.family: Type.uiFamily
                        font.weight: Font.DemiBold
                        font.pixelSize: Type.titleSmallSize + 1
                        elide: Text.ElideRight
                    }

                    Text {
                        Layout.fillWidth: true
                        visible: MediaService.artist.length > 0
                        text: MediaService.artist
                        color: ValenPalette.text2
                        font.family: Type.uiMediumFamily
                        font.weight: Font.Medium
                        font.pixelSize: Type.labelSmallSize + 1
                        elide: Text.ElideRight
                    }
                }

                Row {
                    spacing: 2
                    Layout.alignment: Qt.AlignVCenter

                    SkipTap {
                        forward: false
                        iconSize: 19
                        implicitWidth: 34
                        implicitHeight: 34
                        onClicked: {
                            MediaService.previous();
                            root.focusInput();
                        }
                    }

                    PlayToggle {
                        playing: MediaService.playing
                        filledCircle: true
                        iconSize: 19
                        implicitWidth: 38
                        implicitHeight: 38
                        onClicked: {
                            MediaService.togglePlaying();
                            root.focusInput();
                        }
                    }

                    SkipTap {
                        forward: true
                        iconSize: 19
                        implicitWidth: 34
                        implicitHeight: 34
                        onClicked: {
                            MediaService.next();
                            root.focusInput();
                        }
                    }
                }
            }
        }

        GlassSurface {
            id: powerPill
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: 40
            anchors.bottomMargin: 34
            width: powerRow.implicitWidth + 14
            height: 44
            radius: Dimens.radiusPill
            backdrop: lockBackdrop
            screenX: root.width - 40 - width
            screenY: root.height - 34 - height
            magnifyMul: 0.0
            liquidStrength: Math.min(0.90, Settings.glassLiquid)
            blurRadius: Math.max(12.0, Settings.glassBlurRadius * 1.4)
            tintStrength: Math.max(0.50, Settings.glassTint + 0.22)
            dispersionStrength: Math.min(0.85, Settings.glassDispersion)
            rimStrength: Settings.glassRim * 0.85
            shadowAmt: 0.65

            Row {
                id: powerRow
                anchors.centerIn: parent
                spacing: 4

                ValenTap {
                    implicitWidth: 36
                    implicitHeight: 36
                    radius: Dimens.radiusPill
                    onClicked: root.handlePower("suspend")
                    MaterialIcon {
                        anchors.centerIn: parent
                        icon: "bedtime"
                        size: 18
                        color: ValenPalette.text2
                    }
                }

                ValenTap {
                    implicitWidth: root._armedPowerAction === "reboot" ? 104 : 36
                    implicitHeight: 36
                    radius: Dimens.radiusPill
                    baseColor: root._armedPowerAction === "reboot" ? ValenPalette.container : "transparent"
                    Behavior on implicitWidth {
                        NumberAnimation { duration: Motion.standardMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard }
                    }
                    onClicked: root.handlePower("reboot")

                    Row {
                        anchors.centerIn: parent
                        spacing: 5
                        MaterialIcon {
                            icon: "restart_alt"
                            size: 18
                            color: root._armedPowerAction === "reboot" ? ValenPalette.textOnContainer : ValenPalette.text2
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            visible: root._armedPowerAction === "reboot"
                            text: "Reboot?"
                            color: ValenPalette.textOnContainer
                            font.family: Type.uiFamily
                            font.weight: Font.DemiBold
                            font.pixelSize: Type.labelSmallSize + 1
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                ValenTap {
                    implicitWidth: root._armedPowerAction === "shutdown" ? 114 : 36
                    implicitHeight: 36
                    radius: Dimens.radiusPill
                    baseColor: root._armedPowerAction === "shutdown" ? ValenPalette.withAlpha(ValenPalette.danger, 0.85) : "transparent"
                    Behavior on implicitWidth {
                        NumberAnimation { duration: Motion.standardMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard }
                    }
                    onClicked: root.handlePower("shutdown")

                    Row {
                        anchors.centerIn: parent
                        spacing: 5
                        MaterialIcon {
                            icon: "power_settings_new"
                            size: 18
                            color: root._armedPowerAction === "shutdown" ? ValenPalette.text : ValenPalette.danger
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            visible: root._armedPowerAction === "shutdown"
                            text: "Power off?"
                            color: ValenPalette.text
                            font.family: Type.uiFamily
                            font.weight: Font.DemiBold
                            font.pixelSize: Type.labelSmallSize + 1
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }
        }
    }
}
