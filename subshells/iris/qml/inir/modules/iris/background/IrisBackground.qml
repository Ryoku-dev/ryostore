pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.style

Variants {
    id: root
    model: Quickshell.screens

    PanelWindow {
        id: panel
        required property var modelData

        readonly property string monitorName: WallpaperListener.getMonitorName(panel.modelData)
        readonly property string configuredPath: Wallpapers.currentMainWallpaperPath(panel.monitorName)
        readonly property string previewPath: Wallpapers.internalPreviewFor(panel.monitorName, panel.configuredPath)
        readonly property bool video: Wallpapers.isVideoFile(panel.previewPath)
        readonly property bool gif: panel.previewPath.toLowerCase().endsWith(".gif")
        readonly property bool motion: (Config.options?.background?.enableAnimation ?? true)
            && !GlobalStates.screenLocked && !Appearance._gameModeActive && !Wallpapers.batteryPauseActive
            && Wallpapers.videoMotionAllowedOn(panel.monitorName)
        // Scaling is Wallpapers.fillMode, as on every other desktop; awww only draws fill.
        readonly property string fillMode: Wallpapers.fillMode
        readonly property bool spanning: panel.fillMode === "span"
        readonly property bool transitions: Config.options?.background?.transition?.enable ?? true
        readonly property int transitionMs: panel.transitions ? Wallpapers.transitionMs : 0
        // Shader transitions are drawn by the shell: while one is chosen it owns the picture.
        readonly property bool externalWallpaper: AwwwBackend.supportsVisibleMainWallpaper(
            panel.configuredPath, panel.fillMode, false, false, panel.monitorName)
            && !Wallpapers.internalPreviewActive && !Wallpapers.glyphs
            && !(panel.transitions && AwwwBackend.isInternalShaderTransitionType(Config.options?.background?.transition?.type ?? "crossfade"))
        readonly property bool desktopMenuOpen: desktopMenu.active

        screen: modelData
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "quickshell:iris-background"
        // The lightweight background is used specifically when desktop widgets
        // are disabled. Bare-desktop actions are shell actions, not widget
        // actions, so keep the surface pointer-capable and only request keyboard
        // focus while its menu is actually open.
        WlrLayershell.keyboardFocus: panel.desktopMenuOpen
            ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"

        // Fit and center leave bars: black, as awww draws them, never what awww still holds underneath.
        Rectangle {
            anchors.fill: parent
            color: "black" // iris-literal: letterbox bars, the same black awww pads with
            visible: (panel.fillMode === "fit" || panel.fillMode === "center")
                && !panel.externalWallpaper && panel.previewPath.length > 0
        }

        // Span: this output's slice of one picture laid across the box around every screen.
        Item {
            id: canvas
            x: panel.spanning ? Wallpapers.spanArea.x - panel.modelData.x : 0
            y: panel.spanning ? Wallpapers.spanArea.y - panel.modelData.y : 0
            width: panel.spanning ? Wallpapers.spanArea.width : parent.width
            height: panel.spanning ? Wallpapers.spanArea.height : parent.height

            WallpaperCrossfader {
                id: stillWallpaper
                onShowingRequestedChanged: glyphs.pictureInvalidated()
                onTransitionFinished: glyphs.pictureInvalidated()
                anchors.fill: parent
                // The picture a video replaces stays until the video has something to show.
                readonly property bool needed: handoff.busy || (!panel.externalWallpaper && !(panel.video && player.opacity === 1))
                visible: needed
                z: handoff.busy && !handoff.fromVideo ? 1 : 0
                // Decoded at the size it is drawn; tile and center draw the picture at its own size.
                sourceSize: panel.fillMode === "tile" || panel.fillMode === "center" ? Qt.size(0, 0)
                    : glyphs.item?.readSize ?? Qt.size(canvas.width * (panel.screen?.devicePixelRatio ?? 1), canvas.height * (panel.screen?.devicePixelRatio ?? 1))
                source: needed && !(glyphs.active && glyphs.ownSubject) ? handoff.stillPath : ""
                hold: handoff.busy ? !handoff.fromVideo : panel.video
                fillMode: Wallpapers.imageFillFor(panel.fillMode)
                enableTransitions: panel.transitions && !handoff.busy
            }

            AnimatedImage {
                id: gif
                anchors.fill: parent
                visible: panel.gif && status === AnimatedImage.Ready
                source: panel.gif && !(glyphs.active && glyphs.ownSubject) ? Wallpapers.stillUrlFor(panel.previewPath) : ""
                fillMode: Wallpapers.imageFillFor(panel.fillMode)
                asynchronous: true
                cache: false
                sourceSize: glyphs.item && panel.fillMode !== "tile" && panel.fillMode !== "center"
                    ? glyphs.item.readSize : Qt.size(0, 0)
                onCurrentFrameChanged: glyphs.item?.pictureFrame()
                onStatusChanged: glyphs.pictureInvalidated()
                playing: visible && panel.motion && !(glyphs.active && glyphs.ownSubject)
            }

            VideoCrossfader {
                id: player
                anchors.fill: parent
                publishOutput: panel.monitorName
                visible: opacity > 0 || handoff.busy
                z: handoff.busy && handoff.fromVideo ? 1 : 0
                opacity: player.presents ? 1 : 0
                Behavior on opacity { enabled: !handoff.managed && !Wallpapers.glyphs; animation: NumberAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve } }
                source: !(glyphs.active && glyphs.ownSubject) ? handoff.videoPath : ""
                linger: glyphs.active && !glyphs.ownSubject ? 1 : handoff.managed ? 0 : panel.transitionMs + 450
                releaseOnCover: glyphs.active
                coverReady: !panel.video && (panel.gif ? gif.status === AnimatedImage.Ready : stillWallpaper.showingRequested)
                fillMode: Wallpapers.videoFillFor(panel.fillMode)
                enableTransitions: panel.transitions
                transitionBaseDuration: Wallpapers.configuredTransitionDuration
                shouldPlay: panel.motion && !(glyphs.active && glyphs.ownSubject)
                decodeHeight: glyphs.item?.videoReadHeight ?? -1
                decodeFps: glyphs.item?.readFps ?? 0
                glyphPlayback: glyphs.active
                seamlessLoop: !glyphs.active || !!glyphs.options.smoothLoop
                reportFrames: glyphs.active
                onFrameShown: glyphs.item?.pictureFrame()
                onPresentationChanged: glyphs.pictureInvalidated()
            }
            WallpaperMediaHandoff {
                id: handoff
                anchors.fill: parent
                path: panel.previewPath
                available: !panel.externalWallpaper && !(glyphs.active && glyphs.ownSubject)
                still: stillWallpaper
                video: player
                captureHeight: glyphs.item?.videoReadHeight ?? 0
                onVisualTransitionChanged: glyphs.pictureInvalidated()
            }
        }

        WallpaperGlyphs {
            id: glyphs
            requestedReady: panel.video ? (player.currentFrame || player.replaceWithPoster) : (!player.presents && (panel.gif ? gif.status === AnimatedImage.Ready : stillWallpaper.showingRequested))
            publishPhase: true
            live: panel.motion
            pictureTransitioning: handoff.visualTransition || stillWallpaper.visualTransition || player.visualTransition
            framed: (panel.video && player.shouldPlay) || (panel.gif && gif.playing)
            anchors.fill: canvas
            picture: panel.previewPath.length > 0 ? canvas : null
            path: panel.previewPath
            output: panel.monitorName
        }

        Rectangle {
            anchors.fill: parent
            visible: !panel.externalWallpaper && panel.previewPath.length === 0
            color: IrisStyle.surfaceOpaque
        }

        MouseArea {
            anchors.fill: parent
            z: 20
            acceptedButtons: Qt.RightButton | Qt.LeftButton
            onClicked: function(mouse) {
                if (mouse.button === Qt.LeftButton) {
                    if (desktopMenu.active) desktopMenu.close()
                    return
                }
                desktopMenuAnchor.x = mouse.x
                desktopMenuAnchor.y = mouse.y
                desktopMenu.requestOpen()
            }
        }

        Item {
            id: desktopMenuAnchor
            z: 21
            width: 1
            height: 1
        }

        Connections {
            target: GlobalStates
            function onFamilyDesktopMenuRequested(outputName: string, x: real, y: real): void {
                if (outputName !== (panel.modelData?.name ?? "")) return
                desktopMenuAnchor.x = x
                desktopMenuAnchor.y = y
                desktopMenu.requestOpen()
            }
        }

        IrisDesktopMenu {
            id: desktopMenu
            z: 22
            anchorItem: desktopMenuAnchor
            model: IrisDesktopActions.menu(panel.monitorName, panel.configuredPath, panel.previewPath)
        }
    }
}
