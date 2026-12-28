pragma ComponentBehavior: Bound

import inir
import inir.modules.common
import inir.modules.common.widgets
import inir.services
import inir.modules.waffle.looks
import QtQuick
import QtQuick.Effects
import QtMultimedia
import Quickshell
import Quickshell.Wayland

Variants {
    id: root
    // Only create backdrop windows if enabled
    model: [] // Ryoku draws the wallpaper behind the overview

    PanelWindow {
        id: backdropWindow
        required property var modelData

        screen: modelData

        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "quickshell:wBackdrop"
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true

        color: "transparent"
        // Umbriel has no place-within-backdrop: a Background surface stacks over the wallpaper in map order and its
        // overview mirrors it into every workspace, blurred. Its overview blurs the desktop by itself, so there the
        // backdrop is mapped only as the desktop ("only the backdrop").
        visible: CompositorService.niriNative || (Config.options?.waffles?.background?.backdrop?.hideWallpaper ?? false)

        // Multi-monitor wallpaper support
        readonly property string _perMonitorMainPath: {
            if (WallpaperListener.multiMonitorEnabled) {
                const monName = WallpaperListener.getMonitorName(backdropWindow.modelData)
                const data = WallpaperListener.effectivePerMonitor[monName]
                if (data && data.path) return data.path
            }
            return Config.options?.background?.wallpaperPath ?? ""
        }

        // Waffle backdrop config
        readonly property var wBackdrop: Config.options?.waffles?.background?.backdrop ?? {}

        readonly property int backdropBlurRadius: wBackdrop.blurRadius ?? 32
        // Match ii: backdrop still needs a full-quality source before blur. A
        // half-resolution decode is visibly softened again when scaled to the
        // output, especially for low-resolution wallpapers and HiDPI screens.
        readonly property int backdropDecodeOverflow: 64
        readonly property real backdropDecodeScale: Math.max(1, backdropWindow.devicePixelRatio ?? 1)
        readonly property size backdropSourceSize: Qt.size(
            Math.ceil(((screen?.width ?? 1920) + backdropDecodeOverflow * 2) * backdropDecodeScale),
            Math.ceil(((screen?.height ?? 1080) + backdropDecodeOverflow * 2) * backdropDecodeScale))
        readonly property int thumbnailBlurStrength: Config.options?.waffles?.background?.effects?.thumbnailBlurStrength ?? (Config.options?.background?.effects?.thumbnailBlurStrength ?? 50)
        readonly property bool enableAnimatedBlur: wBackdrop.enableAnimatedBlur ?? false
        readonly property int backdropDim: wBackdrop.dim ?? 35
        readonly property real backdropSaturation: (wBackdrop.saturation ?? 0) / 100.0
        readonly property real backdropContrast: (wBackdrop.contrast ?? 0) / 100.0
        readonly property bool vignetteEnabled: wBackdrop.vignetteEnabled ?? false
        readonly property real vignetteIntensity: wBackdrop.vignetteIntensity ?? 0.5
        readonly property real vignetteRadius: wBackdrop.vignetteRadius ?? 0.7
        readonly property bool enableAnimation: wBackdrop.enableAnimation ?? false

        // Per-monitor backdrop path (if multi-monitor enabled and monitor has custom backdrop)
        readonly property string _perMonitorBackdropPath: {
            if (WallpaperListener.multiMonitorEnabled) {
                const monName = WallpaperListener.getMonitorName(backdropWindow.modelData)
                const data = WallpaperListener.effectivePerMonitor[monName]
                if (data && data.backdropPath) return data.backdropPath
            }
            return ""
        }

        // Raw wallpaper path (before thumbnail substitution)
        readonly property string wallpaperPathRaw: {
            const useBackdropOwn = !(wBackdrop.useMainWallpaper ?? true);
            if (useBackdropOwn) {
                // Per-monitor backdrop takes priority, then global backdrop
                const perMonBd = _perMonitorBackdropPath
                if (perMonBd) return perMonBd
                if (wBackdrop.wallpaperPath) return wBackdrop.wallpaperPath
            }
            const wBg = Config.options?.waffles?.background ?? {};
            if (wBg.useMainWallpaper ?? true) {
                return _perMonitorMainPath;
            }
            return wBg.wallpaperPath || _perMonitorMainPath;
        }
        
        readonly property bool wallpaperIsVideo: Wallpapers.isVideoFile(wallpaperPathRaw)
        readonly property bool wallpaperIsGif: wallpaperPathRaw.toLowerCase().endsWith(".gif")
        // A still backdrop of a live wallpaper is its frame: no decoder stays open for it.
        readonly property bool liveVideo: wallpaperIsVideo && enableAnimation
        readonly property bool seen: backdropWindow.visible && (Wallpapers.useBackdropWallpaper || NiriService.inOverview)
        readonly property bool mediaPlays: backdropWindow.seen && backdropWindow.enableAnimation && !Wallpapers.batteryPauseActive
            && !GlobalStates.screenLocked && !Looks.gameModeActive
            && Wallpapers.videoMotionAllowedOn(WallpaperListener.getMonitorName(backdropWindow.modelData))

        Item {
            id: backdropMedia
            anchors.fill: parent
            clip: true

            // Blur edge compensation: MultiEffect fades at boundaries because the
            // Gaussian kernel has no pixels beyond the item edge. To fix this, all
            // wallpaper source items are oversized by blurMax (64px) on every side,
            // and this parent clips the result to exact screen bounds.
            readonly property int blurOverflow: backdropWindow.backdropDecodeOverflow

            // Keep the hidden Overview resource settled. The visible desktop owns
            // wallpaper motion; this backdrop follows the path without replaying a
            // second wallpaper transition of its own.
            WallpaperCrossfader {
                id: wallpaper
                onShowingRequestedChanged: glyphs.pictureInvalidated()
                anchors.fill: parent
                anchors.margins: -parent.blurOverflow
                fillMode: Image.PreserveAspectCrop
                source: !backdropWindow.wallpaperIsGif && !backdropWindow.wallpaperIsVideo && !(glyphs.active && glyphs.ownSubject) ? backdropWindow.wallpaperPathRaw : ""
                sourceSize: backdropWindow.backdropSourceSize
                visible: !backdropWindow.wallpaperIsGif && !backdropWindow.wallpaperIsVideo
                enableTransitions: false
            }

            // Animated GIF wallpaper
            // Always loaded for GIFs: plays when animation enabled, frozen (first frame) when disabled
            AnimatedImage {
                id: gifWallpaper
                onStatusChanged: glyphs.pictureInvalidated()
                anchors.fill: parent
                anchors.margins: -parent.blurOverflow
                fillMode: Image.PreserveAspectCrop
                source: backdropWindow.wallpaperIsGif && !(glyphs.active && glyphs.ownSubject) ? Wallpapers.stillUrlFor(backdropWindow.wallpaperPathRaw) : ""
                asynchronous: true
                cache: false
                // No sourceSize for GIFs - let Qt handle native size for performance
                visible: backdropWindow.wallpaperIsGif
                playing: visible && backdropWindow.mediaPlays

                layer.enabled: visible && Appearance.effectsEnabled
                    && backdropWindow.enableAnimatedBlur
                    && backdropWindow.backdropBlurRadius > 0
                layer.effect: MultiEffect {
                    blurEnabled: true
                    blur: (backdropWindow.backdropBlurRadius * Math.max(0, Math.min(1, backdropWindow.thumbnailBlurStrength / 100))) / 100.0
                    blurMax: 64
                    saturation: backdropWindow.backdropSaturation
                    contrast: backdropWindow.backdropContrast
                }
            }

            // When backdrop animation is disabled, a cached representative frame
            // is equivalent to a paused video and lets Qt release the decoder.
            Image {
                id: frozenVideoWallpaper
                onStatusChanged: glyphs.pictureInvalidated()
                anchors.fill: parent
                anchors.margins: -parent.blurOverflow
                visible: backdropWindow.wallpaperIsVideo && !backdropWindow.liveVideo && !(glyphs.active && glyphs.ownSubject)
                source: visible ? Wallpapers.stillUrlFor(backdropWindow.wallpaperPathRaw) : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
                smooth: true
                sourceSize: backdropWindow.backdropSourceSize

                layer.enabled: visible && Appearance.effectsEnabled
                    && backdropWindow.enableAnimatedBlur
                    && backdropWindow.backdropBlurRadius > 0
                layer.effect: MultiEffect {
                    blurEnabled: true
                    blur: (backdropWindow.backdropBlurRadius * Math.max(0, Math.min(1, backdropWindow.thumbnailBlurStrength / 100))) / 100.0
                    blurMax: 64
                    saturation: backdropWindow.backdropSaturation
                    contrast: backdropWindow.backdropContrast
                }
            }

            VideoCrossfader {
                id: video
                anchors.fill: parent
                mirrorOutput: WallpaperListener.getMonitorName(backdropWindow.modelData)
                anchors.margins: -parent.blurOverflow
                visible: backdropWindow.liveVideo && !(glyphs.active && glyphs.ownSubject)
                source: visible ? backdropWindow.wallpaperPathRaw : ""
                decodeHeight: glyphs.item?.videoReadHeight ?? -1
                decodeFps: glyphs.item?.readFps ?? 0
                glyphPlayback: glyphs.active
                seamlessLoop: !glyphs.active || !!glyphs.options.smoothLoop
                reportFrames: glyphs.active
                onFrameShown: glyphs.item?.pictureFrame()
                onPresentationChanged: glyphs.pictureInvalidated()
                fillMode: VideoOutput.PreserveAspectCrop
                enableTransitions: false
                shouldPlay: backdropWindow.mediaPlays

                layer.enabled: visible && Appearance.effectsEnabled
                    && backdropWindow.enableAnimatedBlur
                    && backdropWindow.backdropBlurRadius > 0
                layer.effect: MultiEffect {
                    blurEnabled: true
                    blur: (backdropWindow.backdropBlurRadius * Math.max(0, Math.min(1, backdropWindow.thumbnailBlurStrength / 100))) / 100.0
                    blurMax: 64
                    saturation: backdropWindow.backdropSaturation
                    contrast: backdropWindow.backdropContrast
                }
            }

            // Blur effect (only for static images)
            MultiEffect {
                anchors.fill: wallpaper
                source: wallpaper
                visible: wallpaper.ready && !backdropWindow.wallpaperIsGif && !backdropWindow.wallpaperIsVideo
                blurEnabled: backdropWindow.backdropBlurRadius > 0
                blur: backdropWindow.backdropBlurRadius / 100.0
                blurMax: 64
                saturation: backdropWindow.backdropSaturation
                contrast: backdropWindow.backdropContrast
            }

            Rectangle {
                anchors.fill: parent
                color: "black"
                opacity: backdropWindow.backdropDim / 100.0
            }

            // Vignette effect
            Rectangle {
                anchors.fill: parent
                visible: backdropWindow.vignetteEnabled
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: backdropWindow.vignetteRadius; color: "transparent" }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, backdropWindow.vignetteIntensity) }
                }
            }
        }

        WallpaperGlyphs {
            id: glyphs
            anchors.fill: backdropMedia
            picture: backdropWindow.wallpaperPathRaw.length > 0 ? backdropMedia : null
            path: backdropWindow.wallpaperPathRaw
            output: WallpaperListener.getMonitorName(backdropWindow.modelData)
            publishPhase: Plugins.active === "waffle" && Wallpapers.useBackdropWallpaper
            live: backdropWindow.seen
            pictureTransitioning: video.visualTransition
            framed: video.visible && video.shouldPlay
        }
    }
}
