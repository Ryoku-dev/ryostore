pragma ComponentBehavior: Bound

import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.widgets.widgetCanvas
import inir.modules.shared.livePins
import inir.modules.shared.background.widgets
import inir.modules.waffle.looks
import inir.modules.waffle.state
import QtQuick
import QtQuick.Effects
import QtMultimedia
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import inir.host

Variants {
    id: root
    model: (Config.options?.ownDesktop ?? true) ? Quickshell.screens : []
    /// Waffle's desktop while Waffle is worn.
    property IpcHandler editIpc: IpcHandler {
        target: "waffleDesktop"
        enabled: Config.options?.panelFamily === "waffle"
        /// Start arranging the desktop's widgets (Edit Mode).
        function arrange(): void { GlobalStates.setWidgetEditMode(true) }
        /// Open or close the Widgets board.
        function board(): void { WaffleState.widgetsOpen = !WaffleState.widgetsOpen }
    }

    PanelWindow {
        id: panelRoot
        required property var modelData

        // Waffle background config
        readonly property var wBg: Config.options?.waffles?.background ?? {}
        readonly property var wEffects: wBg.effects ?? {}
        readonly property var wClock: wBg.widgets?.clock ?? {}
        readonly property bool activationWatermarkEnabled: Config.options?.waffles?.bar?.activationWatermark?.enable ?? false
        readonly property bool barAtBottom: Config.options?.waffles?.bar?.bottom ?? true
        readonly property real activationWatermarkBottomMargin: panelRoot.barAtBottom
            ? (Looks.barReach(panelRoot.screen) + Looks.dp(8))
            : Looks.dp(14)

        // Multi-monitor wallpaper support
        readonly property bool _multiMonEnabled: WallpaperListener.multiMonitorEnabled
        readonly property string _monitorName: WallpaperListener.getMonitorName(panelRoot.modelData)
        readonly property var _perMonitorData: _multiMonEnabled
            ? (WallpaperListener.effectivePerMonitor[_monitorName] ?? { path: "" })
            : ({ path: "" })

        // What the desktop shows here: this output's own picture, else the family's, else the main one. A preview supplies
        // the path only: whichever engine already owns this wallpaper keeps owning it.
        readonly property string wallpaperSourceRaw: Wallpapers.internalPreviewFor(_monitorName,
            WallpaperListener.multiMonitorEnabled && _perMonitorData.path ? _perMonitorData.path
                : wBg.useMainWallpaper ?? true ? Wallpapers.currentMainWallpaperPath(_monitorName)
                : wBg.wallpaperPath || Wallpapers.currentMainWallpaperPath(_monitorName))

        // A still of this wallpaper as a plain path: a video's frame, else the file itself
        readonly property string wallpaperThumbnail: Wallpapers.stillPathFor(wallpaperSourceRaw)
        readonly property bool enableAnimation: wBg.enableAnimation ?? true
        readonly property bool enableAnimatedBlur: wEffects.enableAnimatedBlur ?? false
        readonly property bool webWallpaperActive: WebWallpaper.active
        readonly property int thumbnailBlurStrength: wEffects.thumbnailBlurStrength ?? Config.options?.background?.effects?.thumbnailBlurStrength ?? 70

        // Wallpapers.fillMode is the one answer every desktop and awww share; span lays one picture across all screens.
        readonly property string fillMode: Wallpapers.fillMode
        readonly property bool spanning: panelRoot.fillMode === "span"
        readonly property bool externalMainWallpaperEligible:
            !panelRoot.webWallpaperActive && !Wallpapers.glyphs &&
            AwwwBackend.supportsVisibleMainWallpaper(
                wallpaperSourceRaw,
                panelRoot.fillMode,
                false,
                enableAnimatedBlur,
                _monitorName
            )
        readonly property bool internalShaderTransitionRequested:
            Wallpapers.transitionEnabled
            && !panelRoot.webWallpaperActive
            && AwwwBackend.isInternalShaderTransitionType(
                Config.options?.background?.transition?.type ?? "crossfade")
            && !panelRoot.wallpaperIsGif
            && !panelRoot.wallpaperIsVideo
        // Shader transitions are owned by the in-shell crossfader. Keep QML as
        // the visible static-wallpaper owner while that mode is selected so the
        // compositor never has to hand the desktop between AWWW and QML during
        // a transition.
        // Ryogami draws the wallpaper on Ryoku: nothing here plays or shows it.
        readonly property bool externalMainWallpaperActive: !Wallpapers.glyphs
        readonly property bool showInternalStaticWallpaper: !externalMainWallpaperActive
        readonly property bool internalShaderPreviewActive: panelRoot.internalShaderTransitionRequested
            && Wallpapers.internalPreviewActive
            && (!Wallpapers.internalPreviewMonitor
                || Wallpapers.internalPreviewMonitor === panelRoot._monitorName)

        // Mirror of Background.qml: the family LazyLoader can retain this tree
        // after a switch, and without this both families kept a video decoding.
        readonly property bool _familyOwnsScreen: (Config.options?.panelFamily ?? "ii") === "waffle"
        readonly property bool wallpaperIsVideo: false
        readonly property bool wallpaperIsGif: false

        screen: modelData
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "quickshell:wBackground"
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        readonly property string outputName: modelData?.name ?? ""
        readonly property bool editing: panelRoot._familyOwnsScreen && GlobalStates.widgetEditMode
        property real editProgress: panelRoot.editing ? 1 : 0
        Behavior on editProgress {
            NumberAnimation { duration: Looks.effectiveDuration(240); easing.type: Easing.OutCubic }
        }
        readonly property real barInset: Looks.barReach(panelRoot.screen)
        readonly property var editStage: [panelRoot.outputName, panelRoot.editProgress,
            editControls.item?.reserveTop ?? 0, panelRoot.barAtBottom ? panelRoot.barInset : 0]
        onEditStageChanged: DesktopEditStage.setStage(editStage[0], editStage[1], editStage[2], editStage[3])
        readonly property var editCard: DesktopEditStage.cardFor(panelRoot.outputName, panelRoot.width, panelRoot.height)
        readonly property bool ownsEditFocus: panelRoot.editing
            && (GlobalStates.focusedScreen?.name ?? panelRoot.outputName) === panelRoot.outputName
        WlrLayershell.keyboardFocus: PolkitService.active || GlobalStates.filePickerOpen ? WlrKeyboardFocus.None : panelRoot.ownsEditFocus ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        onEditingChanged: {
            if (panelRoot.editing)
                DesktopEditStage.look = (Lattice.dark ? "dark-" : "light-") + "waffle"
            else
                DesktopEditStage.unpark()
        }
        onOwnsEditFocusChanged: if (panelRoot.ownsEditFocus) DesktopEditStage.park(panelRoot.outputName)
        Component.onDestruction: if (panelRoot.editProgress > 0) {
            DesktopEditStage.setStage(panelRoot.outputName, 0, 0, 0)
            DesktopEditStage.unpark()
        }
        Shortcut { sequence: "Escape"; enabled: panelRoot.ownsEditFocus; onActivated: if (!(editControls.item?.handleEscape() ?? false)) DesktopEditHistory.requestClose() }
        readonly property bool editTyping: editControls.item?.searching ?? false
        Shortcut { sequence: "Ctrl+F"; enabled: panelRoot.ownsEditFocus; onActivated: editControls.item?.focusSearch() }
        Shortcut { sequences: [StandardKey.Undo]; enabled: panelRoot.ownsEditFocus && !panelRoot.editTyping; onActivated: DesktopEditHistory.undo() }
        Shortcut { sequences: [StandardKey.Redo, "Ctrl+Y"]; enabled: panelRoot.ownsEditFocus && !panelRoot.editTyping; onActivated: DesktopEditHistory.redo() }
        readonly property bool nudging: panelRoot.ownsEditFocus && !panelRoot.editTyping
            && GlobalStates.selectedDesktopWidget.startsWith(panelRoot.outputName + "::")
        Shortcut { sequence: "Left"; enabled: panelRoot.nudging; onActivated: GlobalStates.desktopWidgetNudge(-1, 0) }
        Shortcut { sequence: "Right"; enabled: panelRoot.nudging; onActivated: GlobalStates.desktopWidgetNudge(1, 0) }
        Shortcut { sequence: "Up"; enabled: panelRoot.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, -1) }
        Shortcut { sequence: "Down"; enabled: panelRoot.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, 1) }
        Shortcut { sequence: "Shift+Left"; enabled: panelRoot.nudging; onActivated: GlobalStates.desktopWidgetNudge(-10, 0) }
        Shortcut { sequence: "Shift+Right"; enabled: panelRoot.nudging; onActivated: GlobalStates.desktopWidgetNudge(10, 0) }
        Shortcut { sequence: "Shift+Up"; enabled: panelRoot.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, -10) }
        Shortcut { sequence: "Shift+Down"; enabled: panelRoot.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, 10) }
        Shortcut {
            sequences: [StandardKey.Delete, "Backspace"]
            enabled: panelRoot.nudging
            onActivated: {
                const chosen = DesktopEditStage.chosen
                const widget = chosen?.output === panelRoot.outputName ? chosen.widget : null
                if (!widget || widget.locked) return
                GlobalStates.clearDesktopWidgetSelection()
                widget.takeAway()
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: panelRoot._familyOwnsScreen && !GlobalStates.screenLocked && !GlobalStates.shellLayoutEditMode
            acceptedButtons: Qt.RightButton
            onClicked: mouse => {
                desktopMenu.showAt(mouse.x, mouse.y)
            }
        }
        WaffleDesktopMenu {
            id: desktopMenu
            screen: panelRoot.screen
            model: panelRoot.editing ? [
                { iconName: "board", text: Translation.tr("Snap to grid"),
                    action: () => Config.setNestedValue("background.widgets.editGrid.snap", !(Config.options?.background?.widgets?.editGrid?.snap ?? true)) },
                { iconName: "checkmark", text: Translation.tr("Done"), action: () => DesktopEditHistory.finish() }
            ] : [
                { iconName: "image", text: Translation.tr("Change wallpaper"), action: () => {
                    Config.setNestedValue("wallpaperSelector.selectionTarget", panelRoot.wBg.useMainWallpaper ?? true ? "main" : "waffle")
                    GlobalStates.wallpaperSelectorOpen = true
                } },
                { iconName: "board", text: Translation.tr("Edit widgets"), action: () => GlobalStates.setWidgetEditMode(true) },
                { iconName: "schedule", text: Translation.tr("Today"), action: () => { WaffleState.widgetsOpen = true } },
                { iconName: "settings-cog-multiple", text: Translation.tr("Widget settings"), action: () => GlobalStates.openSettingsAt("widgets") },
                { type: "separator" },
                { iconName: "settings", text: Translation.tr("Settings"), action: () => GlobalStates.openSettingsPage(0) }
            ]
        }
        on_FamilyOwnsScreenChanged: if (!panelRoot._familyOwnsScreen) desktopMenu.open = false

        readonly property int _wallpaperTransitionDurationMs: {
            const transitionBaseDuration = Wallpapers.transitionBaseMs
            const qmlTransitionDuration = Wallpapers.transitionEnabled
                ? Looks.effectiveDuration(transitionBaseDuration)
                : 0
            const awwwTransitionDuration = AwwwBackend.active && AwwwBackend.transitionsEnabled ? AwwwBackend.transitionDurationMs : 0
            return Math.max(qmlTransitionDuration, awwwTransitionDuration)
        }

        property int _blurHoldDurationMs: 0
        function beginBlurSuppression(totalTransitionMs: int): void {
            if (panelRoot.blurProgress <= 0)
                return
            const holdMs = Math.max(0, totalTransitionMs)
            _blurTransitionAnimation.stop()
            panelRoot._blurTransitionFactor = 1
            panelRoot._blurHoldDurationMs = holdMs
            _blurTransitionAnimation.restart()
            _blurTransitionSafetyTimer.interval = holdMs + (Looks.transition.enabled ? Looks.transition.duration.slow + 600 : 900)
            _blurTransitionSafetyTimer.restart()
        }

        onWallpaperSourceRawChanged: {
            if (!Wallpapers._applyInProgress && panelRoot.blurProgress > 0)
                panelRoot.beginBlurSuppression(panelRoot._wallpaperTransitionDurationMs)
        }

        // Hide wallpaper (show only backdrop for overview)
        readonly property bool backdropOnly: (wBg.backdrop?.enable ?? false) && (wBg.backdrop?.hideWallpaper ?? false)

        visible: !backdropOnly
        // Under a fullscreen window the desktop keeps its last frame and draws nothing (GameMode).
        updatesEnabled: GlobalStates.screenLocked || !(wBg.hideWhenFullscreen ?? true)
            || !GameMode.desktopRestsOn(modelData?.name ?? "")

        // Dynamic focus based on windows
        property bool hasWindowsOnCurrentWorkspace: {
            if (CompositorService.isJay) return CompositorService.hasWindowsOnOutput(panelRoot.modelData?.name ?? "")
            try {
                if (CompositorService.isNiri && typeof NiriService !== "undefined" && NiriService.windows && NiriService.workspaces) {
                    const allWs = Object.values(NiriService.workspaces);
                    if (!allWs || allWs.length === 0) return false;
                    const outputName = panelRoot.modelData?.name ?? "";
                    const currentWs = allWs.find(ws => ws.output === outputName
                        && ws.is_active);
                    if (!currentWs) return false;
                    return NiriService.windows.some(w => w.workspace_id === currentWs.id);
                }
                return false;
            } catch (e) { return false; }
        }

        property bool focusWindowsPresent: !GlobalStates.screenLocked && hasWindowsOnCurrentWorkspace
        property real focusPresenceProgress: focusWindowsPresent ? 1 : 0
        Behavior on focusPresenceProgress {
            animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.normal : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
        }

        // Blur suppression during wallpaper transitions — briefly fades blur out
        // so awww/crossfader transitions are visible, then fades back in.
        property real _blurTransitionFactor: 1
        SequentialAnimation {
            id: _blurTransitionAnimation
            NumberAnimation {
                target: panelRoot; property: "_blurTransitionFactor"
                to: 0; duration: Looks.transition.enabled ? 140 : 0; easing.type: Easing.OutQuad
            }
            PauseAnimation {
                duration: panelRoot._blurHoldDurationMs
            }
            NumberAnimation {
                target: panelRoot; property: "_blurTransitionFactor"
                to: 1; duration: Looks.transition.enabled ? 220 : 0; easing.type: Easing.InOutQuad
            }
        }
        Timer {
            id: _blurTransitionSafetyTimer
            interval: panelRoot._wallpaperTransitionDurationMs + (Looks.transition.enabled ? Looks.transition.duration.slow + 800 : 1200)
            repeat: false
            onTriggered: panelRoot._blurTransitionFactor = 1
        }

        Connections {
            target: Wallpapers
            function onWallpaperBlurTransitionRequested(targetMonitors, durationMs): void {
                if (!targetMonitors || targetMonitors.length === 0 || targetMonitors.indexOf(panelRoot._monitorName) >= 0)
                    panelRoot.beginBlurSuppression(durationMs)
            }
        }

        // Blur progress — blur activates only when windows are present on the current workspace
        property real blurProgress: {
            const blurEnabled = wEffects.enableBlur ?? false;
            const blurRadius = wEffects.blurRadius ?? 0;
            if (!blurEnabled || blurRadius <= 0) return 0;
            return focusPresenceProgress * _blurTransitionFactor;
        }

        readonly property real cardCorner: Lattice.radiusPanel * panelRoot.editCard.p
        Rectangle {
            anchors.fill: parent
            visible: panelRoot.editProgress > 0
            opacity: panelRoot.editProgress * 0.94
            color: Lattice.neutral(Lattice.dark ? 0.075 : 0.89, 1)
        }
        RectangularShadow {
            visible: panelRoot.editCard.p > 0
            x: panelRoot.editCard.x
            y: panelRoot.editCard.y + Lattice.s(8) * panelRoot.editCard.p
            width: panelRoot.width * panelRoot.editCard.s
            height: panelRoot.height * panelRoot.editCard.s
            radius: panelRoot.cardCorner
            blur: 36
            spread: -6
            color: Lattice.shadow
            opacity: panelRoot.editCard.p
        }

        Item {
            anchors.fill: parent
            transform: [
                Scale { xScale: panelRoot.editCard.s; yScale: panelRoot.editCard.s },
                Translate { x: panelRoot.editCard.x; y: panelRoot.editCard.y }
            ]
            layer.enabled: panelRoot.editing || panelRoot.editCard.p > 0
            layer.smooth: true
            layer.effect: ShaderEffect {
                property variant source
                readonly property vector2d size: Qt.vector2d(panelRoot.width, panelRoot.height)
                readonly property real corner: panelRoot.cardCorner / Math.max(0.2, panelRoot.editCard.s)
                readonly property real edge: 1 / Math.max(0.05, panelRoot.editCard.s * panelRoot.devicePixelRatio)
                readonly property real tap: panelRoot.editCard.p > 0 ? 0.2 / Math.max(0.2, panelRoot.editCard.s) : 0
                readonly property vector2d reach: Qt.vector2d(
                    tap / Math.max(1, panelRoot.width * panelRoot.devicePixelRatio),
                    tap / Math.max(1, panelRoot.height * panelRoot.devicePixelRatio))
                fragmentShader: Host.shellPath("modules/shared/background/edit/CardPicture.frag.qsb")
            }
            Image {
                anchors.fill: parent
                visible: panelRoot.editProgress > 0 && panelRoot.externalMainWallpaperActive
                source: visible ? Wallpapers.stillUrlFor(panelRoot.wallpaperSourceRaw) : ""
                fillMode: Wallpapers.imageFillFor(panelRoot.fillMode)
                sourceSize: Qt.size(panelRoot.width, panelRoot.height)
                asynchronous: true
            }

            Item {
                id: wallpaperContainer
                // Span: this output's slice of the box around every screen.
                x: panelRoot.spanning ? Wallpapers.spanArea.x - panelRoot.modelData.x : 0
                y: panelRoot.spanning ? Wallpapers.spanArea.y - panelRoot.modelData.y : 0
                width: panelRoot.spanning ? Wallpapers.spanArea.width : parent.width
                height: panelRoot.spanning ? Wallpapers.spanArea.height : parent.height

                readonly property bool localBlurNeedsStaticTexture:
                    panelRoot.visible
                    && Looks.effectsEnabled
                    && panelRoot.blurProgress > 0
                    && !panelRoot.wallpaperIsGif
                    && !panelRoot.wallpaperIsVideo
                // The picture a video replaces stays until the video has something to show.
                readonly property bool liveCovers: panelRoot.wallpaperIsVideo && videoWallpaper.opacity === 1
                readonly property bool needsStaticTexture:
                    (!wallpaperContainer.liveCovers || handoff.busy)
                    && (panelRoot.showInternalStaticWallpaper
                        || wallpaperContainer.localBlurNeedsStaticTexture
                        || panelRoot.internalShaderTransitionRequested || handoff.busy)

                // Fit and center leave bars around the picture: black, as awww draws them, never what awww holds underneath.
                Rectangle {
                    anchors.fill: parent
                    color: "black"
                    visible: (panelRoot.fillMode === "fit" || panelRoot.fillMode === "center") && !panelRoot.webWallpaperActive
                        && (panelRoot.showInternalStaticWallpaper || panelRoot.wallpaperIsGif || panelRoot.wallpaperIsVideo)
                }

                WallpaperCrossfader {
                    id: wallpaper
                    onShowingRequestedChanged: glyphs.pictureInvalidated()
                    onTransitionFinished: glyphs.pictureInvalidated()
                    readonly property bool shaderOverlayHeld: panelRoot.internalShaderTransitionRequested
                        && (wallpaper.shaderTransitionBusy
                            || panelRoot.internalShaderPreviewActive
                            || AwwwBackend.shaderHandoffPending)
                    anchors.fill: parent
                    fillMode: Wallpapers.imageFillFor(panelRoot.fillMode)
                    // Decoded at the size it is drawn, not the file's full resolution; tile and center draw it at its own.
                    sourceSize: panelRoot.fillMode === "tile" || panelRoot.fillMode === "center" ? Qt.size(0, 0)
                        : glyphs.item?.readSize ?? Qt.size(Math.ceil(wallpaperContainer.width * panelRoot.devicePixelRatio),
                            Math.ceil(wallpaperContainer.height * panelRoot.devicePixelRatio))
                    // A scaling awww does not draw (fit, stretch, tile, center, span) hides awww's transition: this one runs.
                    enableTransitions: !handoff.busy && (!AwwwBackend.active
                            || panelRoot.internalShaderTransitionRequested
                            || !AwwwBackend.supportsFillMode(panelRoot.fillMode))
                        && (Config.options?.background?.transition?.enable ?? true)
                    transitionType: Config.options?.background?.transition?.type ?? "crossfade"
                    transitionDirection: Config.options?.background?.transition?.direction ?? "right"
                    transitionBaseDuration: Wallpapers.configuredTransitionDuration
                    source: wallpaperContainer.needsStaticTexture
                        && !(glyphs.active && glyphs.ownSubject) && !panelRoot.webWallpaperActive ? handoff.stillPath : ""
                    hold: handoff.busy ? !handoff.fromVideo : panelRoot.wallpaperIsVideo
                    visible: !panelRoot.webWallpaperActive && (!wallpaperContainer.liveCovers || handoff.busy) && ready
                    z: handoff.busy && !handoff.fromVideo ? 1 : 0
                    opacity: handoff.busy || panelRoot.showInternalStaticWallpaper
                        || wallpaper.shaderOverlayHeld ? 1 : 0
                    layer.enabled: wallpaperContainer.needsStaticTexture
                        && !panelRoot.showInternalStaticWallpaper
                        && !wallpaper.shaderOverlayHeld
                }

                AnimatedImage {
                    id: gifWallpaper
                    anchors.fill: parent
                    fillMode: Wallpapers.imageFillFor(panelRoot.fillMode)
                    source: panelRoot.wallpaperIsGif && !panelRoot.webWallpaperActive && !(glyphs.active && glyphs.ownSubject)
                        ? Wallpapers.stillUrlFor(panelRoot.wallpaperSourceRaw)
                        : ""
                    asynchronous: true
                    cache: false
                    sourceSize: glyphs.item && panelRoot.fillMode !== "tile" && panelRoot.fillMode !== "center"
                        ? glyphs.item.readSize : Qt.size(1920, 1080)
                    onCurrentFrameChanged: glyphs.item?.pictureFrame()
                    onStatusChanged: glyphs.pictureInvalidated()
                    visible: panelRoot.wallpaperIsGif && !blurEffect.visible && !panelRoot.externalMainWallpaperActive
                    playing: visible && panelRoot.enableAnimation
                        && !GlobalStates.screenLocked && !Looks.gameModeActive
                        && !Wallpapers.batteryPauseActive
                        && Wallpapers.videoMotionAllowedOn(panelRoot._monitorName)

                    layer.enabled: visible && Looks.effectsEnabled
                        && panelRoot.enableAnimatedBlur
                        && (panelRoot.wEffects.blurRadius ?? 0) > 0
                    layer.effect: MultiEffect {
                        blurEnabled: true
                        blur: ((panelRoot.wEffects.blurRadius ?? 32) * Math.max(0, Math.min(1, panelRoot.thumbnailBlurStrength / 100))) / 100.0
                        blurMax: 64
                    }
                }

                // Two-slot crossfader — see modules/common/widgets/VideoCrossfader.qml.
                // A single Video went black between clips while the new file loaded.
                VideoCrossfader {
                    id: videoWallpaper
                    anchors.fill: parent
                    publishOutput: panelRoot._monitorName
                    visible: (opacity > 0 || handoff.busy) && !blurEffect.visible
                    z: handoff.busy && handoff.fromVideo ? 1 : 0
                    opacity: videoWallpaper.presents ? 1 : 0
                    Behavior on opacity {
                        enabled: Looks.transition.enabled && !handoff.managed && !Wallpapers.glyphs
                        NumberAnimation { duration: Looks.transition.duration.fast; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
                    }
                    linger: panelRoot._familyOwnsScreen && !handoff.managed ? (glyphs.active ? 1 : panelRoot._wallpaperTransitionDurationMs + 450) : 0
                    releaseOnCover: glyphs.active
                    coverReady: !panelRoot.wallpaperIsVideo && (panelRoot.wallpaperIsGif ? gifWallpaper.status === AnimatedImage.Ready : wallpaper.showingRequested)
                    source: (panelRoot._familyOwnsScreen && !panelRoot.webWallpaperActive && !(glyphs.active && glyphs.ownSubject))
                        ? handoff.videoPath : ""
                    fillMode: Wallpapers.videoFillFor(panelRoot.fillMode)
                    enableTransitions: Config.options?.background?.transition?.enable ?? true
                    transitionBaseDuration: Wallpapers.configuredTransitionDuration
                    decodeHeight: glyphs.item?.videoReadHeight ?? -1
                    decodeFps: glyphs.item?.readFps ?? 0
                    glyphPlayback: glyphs.active
                    seamlessLoop: !glyphs.active || !!glyphs.options.smoothLoop
                    reportFrames: glyphs.active
                    onFrameShown: glyphs.item?.pictureFrame()
                    onPresentationChanged: glyphs.pictureInvalidated()
                    shouldPlay: panelRoot.enableAnimation && !GlobalStates.screenLocked
                        && !Looks.gameModeActive && !Wallpapers.batteryPauseActive
                        && panelRoot._familyOwnsScreen
                        && visible
                        && Wallpapers.videoMotionAllowedOn(panelRoot._monitorName)
                        && !(glyphs.active && glyphs.ownSubject)

                    layer.enabled: visible && Looks.effectsEnabled
                        && panelRoot.enableAnimatedBlur
                        && (panelRoot.wEffects.blurRadius ?? 0) > 0
                    layer.effect: MultiEffect {
                        blurEnabled: true
                        blur: ((panelRoot.wEffects.blurRadius ?? 32) * Math.max(0, Math.min(1, panelRoot.thumbnailBlurStrength / 100))) / 100.0
                        blurMax: 64
                    }
                }
                WallpaperMediaHandoff {
                    id: handoff
                    anchors.fill: parent
                    path: panelRoot.wallpaperSourceRaw
                    available: panelRoot._familyOwnsScreen && !panelRoot.webWallpaperActive
                        && !blurEffect.visible && !(glyphs.active && glyphs.ownSubject)
                    still: wallpaper
                    video: videoWallpaper
                    captureHeight: glyphs.item?.videoReadHeight ?? 0
                    onVisualTransitionChanged: glyphs.pictureInvalidated()
                }
            }

            // Blur effect for static images — reads from crossfader texture (works with both QML and awww rendering)
            MultiEffect {
                id: blurEffect
                anchors.fill: wallpaperContainer
                source: wallpaper
                visible: false && !panelRoot.webWallpaperActive && Looks.effectsEnabled && panelRoot.blurProgress > 0 &&
                         !panelRoot.wallpaperIsGif && !panelRoot.wallpaperIsVideo &&
                         wallpaper.ready
                blurEnabled: visible
                blur: panelRoot.blurProgress * ((panelRoot.wEffects.blurRadius ?? 32) / 100.0)
                blurMax: 64
            }

            WallpaperGlyphs {
                id: glyphs
                requestedReady: panelRoot.wallpaperIsVideo ? (videoWallpaper.currentFrame || videoWallpaper.replaceWithPoster) : (!videoWallpaper.presents && (panelRoot.wallpaperIsGif ? gifWallpaper.status === AnimatedImage.Ready : wallpaper.showingRequested))
                publishPhase: Plugins.active === "waffle" && !panelRoot.backdropOnly
                live: panelRoot._familyOwnsScreen && panelRoot.visible
                pictureTransitioning: handoff.visualTransition || wallpaper.visualTransition || videoWallpaper.visualTransition
                framed: (panelRoot.wallpaperIsVideo && videoWallpaper.shouldPlay) || (panelRoot.wallpaperIsGif && gifWallpaper.playing)
                anchors.fill: wallpaperContainer
                picture: panelRoot.webWallpaperActive ? null : wallpaperContainer
                path: panelRoot.wallpaperSourceRaw
                output: panelRoot._monitorName
            }

            // Dim overlay
            Rectangle {
                anchors.fill: parent
                color: {
                    const baseN = Number(panelRoot.wEffects.dim) || 0;
                    const dynN = Number(panelRoot.wEffects.dynamicDim) || 0;
                    const extra = panelRoot.focusPresenceProgress > 0 ? dynN * panelRoot.focusPresenceProgress : 0;
                    const total = Math.max(0, Math.min(100, baseN + extra));
                    return Qt.rgba(0, 0, 0, total / 100);
                }
                Behavior on color {
                    animation: ColorAnimation { duration: Looks.transition.enabled ? 70 : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
                }
            }

            // Vignette over the workspace wallpaper. This whole window is hidden
            // in backdrop-only mode (visible: !backdropOnly above), so WaffleBackdrop
            // owns the vignette there; here it covers normal mode — making the
            // effect apply over the workspace without hiding the main wallpaper.
            Rectangle {
                anchors.fill: parent
                visible: panelRoot.wBg.backdrop?.vignetteEnabled ?? false
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: panelRoot.wBg.backdrop?.vignetteRadius ?? 0.7; color: "transparent" }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, panelRoot.wBg.backdrop?.vignetteIntensity ?? 0.5) }
                }
            }

            WidgetCanvas {
                anchors.fill: parent
                visible: DesktopWidgetLayout.outputAllowed(
                    panelRoot.modelData?.name ?? "")
                enabled: visible && !GlobalStates.overviewOpen

                WaffleSharedWidgets {
                    id: sharedWidgets
                    anchors.fill: parent
                    desktop: panelRoot
                    outputName: panelRoot.outputName
                    active: panelRoot._familyOwnsScreen && parent.visible
                }

                WaffleBackgroundClock {
                    id: backgroundClockWidget
                    outputName: panelRoot.modelData?.name ?? ""
                    screenWidth: panelRoot.screen?.width ?? panelRoot.width
                    screenHeight: panelRoot.screen?.height ?? panelRoot.height
                    scaledScreenWidth: screenWidth
                    scaledScreenHeight: screenHeight
                    wallpaperScale: 1
                    wallpaperPath: panelRoot.wallpaperIsVideo
                        ? (panelRoot.wallpaperThumbnail || panelRoot.wallpaperSourceRaw)
                        : panelRoot.wallpaperSourceRaw
                }
                WaffleDesktopTile { kind: "calendar"; outputName: panelRoot.outputName }
                WaffleDesktopTile { kind: "weather"; outputName: panelRoot.outputName }
            }

            // Shell layout edit mode: a calm veil over the wallpaper so the taskbar reads as what is edited.
            Rectangle {
                anchors.fill: parent
                z: 1
                visible: opacity > 0
                opacity: GlobalStates.shellLayoutEditMode ? 1 : 0
                color: Qt.rgba(0, 0, 0, 0.3)
                Behavior on opacity {
                    enabled: Looks.transition.enabled
                    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                }
            }

            // Live snips kept on this desktop, in this window as Background.qml keeps them: a layer of their own
            // would stack over this one and take the pointer everywhere.
            Loader {
                anchors.fill: parent
                z: 21
                active: LivePins.supported && LivePins.pins.some(pin => !pin.onTop)
                visible: !GlobalStates.shellLayoutEditMode
                sourceComponent: LivePinDesk { screenName: panelRoot.modelData?.name ?? "" }
            }

            // Windows-style activation watermark
            Column {
                id: activationWatermark
                visible: panelRoot.activationWatermarkEnabled && !GlobalStates.screenLocked && !GlobalStates.overviewOpen
                z: 20
                spacing: 0
                anchors {
                    right: parent.right
                    bottom: parent.bottom
                    rightMargin: Looks.dp(16)
                    bottomMargin: panelRoot.activationWatermarkBottomMargin
                }

                Text {
                    text: Translation.tr("Activate Waffle")
                    font.pixelSize: Math.round(22 * Looks.fontScale)
                    font.family: "Segoe UI"
                    font.weight: Font.Light
                    color: Qt.rgba(1, 1, 1, 0.6)
                    anchors.right: parent.right
                }

                Text {
                    text: Translation.tr("Go to Settings to activate Waffle.")
                    font.pixelSize: Math.round(14 * Looks.fontScale)
                    font.family: "Segoe UI"
                    font.weight: Font.Light
                    color: Qt.rgba(1, 1, 1, 0.5)
                    anchors.right: parent.right
                }
            }
        }

        Rectangle {
            visible: panelRoot.editCard.p > 0
            x: panelRoot.editCard.x
            y: panelRoot.editCard.y
            width: panelRoot.width * panelRoot.editCard.s
            height: panelRoot.height * panelRoot.editCard.s
            radius: panelRoot.cardCorner
            color: "transparent"
            border.width: 1
            border.color: Lattice.strokeSurface
            opacity: panelRoot.editCard.p
        }

        Loader {
            id: editControls
            anchors.fill: parent
            active: panelRoot.editing || panelRoot.editProgress > 0
            enabled: panelRoot.editing
            sourceComponent: WaffleDesktopControls {
                screenData: panelRoot.screen
                presentation: panelRoot.editProgress
                topInset: panelRoot.barAtBottom ? 0 : panelRoot.barInset
                canvas: sharedWidgets
            }
        }
    }
}
