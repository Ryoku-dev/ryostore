import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Services.SystemTray
import inir
import inir.services
import inir.modules.ii.barM3
import inir.modules.ii.bar as BarKit
import inir.modules.ii.frame
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.common.m3

Item {
    id: root
    readonly property bool vertical: BarEdge.vertical
    // The bar's two axes: everything along it is a position or a length, whichever screen edge it stands on.
    readonly property real barLength: root.vertical ? root.height : root.width
    property bool framed: false
    readonly property var framedSections: [leftSection, centerSection, rightSection].map(section => ({
        pos: section.pos, length: section.length })).filter(section => section.length > 1)
    property string blurBackend: "off"
    readonly property bool nativeBlurActive: root.blurBackend === "compositor"
    readonly property bool wallpaperBlurActive: root.blurBackend === "wallpaper"
    readonly property int cornerStyle: Config.options?.material?.bar?.m3?.cornerStyle ?? 3
    readonly property string groupStyle: Config.options?.material?.bar?.m3?.borderless ?? "pills"
    readonly property bool showBackground: Config.options?.material?.bar?.m3?.showBackground ?? true
    readonly property real gapsOut: Config.options?.material?.bar?.m3?.gapsOut ?? 5
    readonly property bool floating: root.cornerStyle === 1 && !root.framed
    // The same backend and material are used by every painted topology, including separated groups.
    readonly property bool liquid: Appearance.liquidEverywhere && root.blurBackend !== "off"
    readonly property color glassFill: root.wallpaperBlurActive ? ColorUtils.applyAlpha(Appearance.colors.colLayer0, 0.01)
        : Appearance.glassTint(Appearance.colors.colLayer0, root.nativeBlurActive)
    readonly property bool huggingFrost: root.cornerStyle === 0 && root.wallpaperBlurActive
    readonly property real hugBlur: Appearance.liquidEverywhere ? (LiquidStyle.blur > 0 ? 1 : 0) : 1
    readonly property int hugBlurMax: Appearance.liquidEverywhere ? Math.max(2, Math.round(LiquidStyle.blur)) : 64
    readonly property real hugSaturation: Appearance.liquidEverywhere ? 0 : Appearance.aurora.backdropSaturation
    readonly property real hugContrast: Appearance.liquidEverywhere ? 0 : Appearance.aurora.backdropContrast
    readonly property real hugBrightness: Appearance.liquidEverywhere ? 0 : Appearance.aurora.backdropBrightness
    readonly property real hugTint: Appearance.liquidEverywhere ? LiquidStyle.tint : (Config.options?.material?.glassOpacity ?? 72) / 100
    readonly property bool litEdge: root.nativeBlurActive && !root.liquid && !root.framed
    // Groups with no bar or section behind them are the plates.
    readonly property bool looseGroups: root.showBackground && !root.framed
        && (root.cornerStyle === 2 || (root.isMaterial && root.groupStyle === "separated"))
    readonly property var blurItems: root.looseGroups
        ? [...leftSection.groups, ...centerSection.groups, ...rightSection.groups].map(group => group.spectrumClipItem)
        : root.isMaterial
        ? [leftSection.pill, centerSection.pill, rightSection.pill]
        : root.centerOnly ? [centerPill] : [barBackground]
    // A plate with a drawn edge keeps its blur a pixel in; one flush with the screen and its hug corners takes it all.
    readonly property real blurInset: root.looseGroups || root.isMaterial || root.cornerStyle === 1 ? 1 : 0
    property var screen: root.QsWindow.window?.screen
    readonly property bool isMaterial: root.cornerStyle === 3
    readonly property real centerPillPos: root.vertical ? centerPill.y : centerPill.x
    readonly property real centerPillLength: root.vertical ? centerPill.height : centerPill.width
    readonly property real sectionOuterMargin: Math.round(root.isMaterial ? root.gapsOut
        : (root.cornerStyle === 1 ? 4 : 10))
    readonly property real contentOrigin: root.floating ? root.gapsOut : 0
    readonly property real contentLength: Math.max(0, root.barLength - root.contentOrigin * 2)
    readonly property real availableHostLength: Math.max(0, root.contentLength - root.sectionOuterMargin * 2)
    readonly property real hostGap: 6 * Appearance.fontSizeScale
    readonly property bool hasLeftHost: leftSection.demand > 0.5
    readonly property bool hasCenterHost: centerSection.demand > 0.5
    readonly property bool hasRightHost: rightSection.demand > 0.5
    readonly property real leftCenterGap: root.hasLeftHost && root.hasCenterHost ? root.hostGap : 0
    readonly property real centerRightGap: root.hasCenterHost && root.hasRightHost ? root.hostGap : 0
    readonly property real sideOnlyGap: !root.hasCenterHost && root.hasLeftHost && root.hasRightHost ? root.hostGap : 0
    readonly property real totalHostGap: root.leftCenterGap + root.centerRightGap + root.sideOnlyGap
    readonly property real naturalHostLength: leftSection.demand + centerSection.demand
        + rightSection.demand + root.totalHostGap
    readonly property real hostScale: root.naturalHostLength > root.totalHostGap
        ? Math.min(1, Math.max(0, root.availableHostLength - root.totalHostGap)
            / Math.max(1, root.naturalHostLength - root.totalHostGap))
        : 1
    readonly property bool layoutCompressionActive: root.hostScale < 0.999
    readonly property real preferredCenter: (root.contentLength - centerSection.length) / 2
    readonly property real minimumCenter: root.sectionOuterMargin + leftSection.length + root.leftCenterGap
    readonly property real maximumCenter: root.contentLength - root.sectionOuterMargin - rightSection.length
        - root.centerRightGap - centerSection.length
    readonly property real centerHostPos: root.layoutCompressionActive
        ? root.minimumCenter
        : Math.round(Math.max(root.minimumCenter, Math.min(root.preferredCenter, root.maximumCenter)))

    readonly property bool trayHasItems: SystemTray.items.values.length > 0
    readonly property bool spectrumOutputEnabled:
        (Config.options?.material?.bar?.visualizer?.multiMonitorMode ?? "primary") === "all"
        || Quickshell.screens.length <= 1
        || String(root.screen?.name ?? "") === String(GlobalStates.primaryScreen?.name ?? "")

    // In edit mode nothing is filtered: every module on the bar keeps its slot, so a mark can carry it.
    function editMinLength(item) {
        if (!ShellEditSession.active || (item && (root.vertical ? item.implicitHeight : item.implicitWidth) >= 1)) return 0
        return root.vertical ? Appearance.sizes.baseVerticalBarWidth - 10 : BarKit.BarModules.standInWidth
    }

    function filterLayout(layout) {
        let filtered = Array.from(layout ?? [])
        if (ShellEditSession.active)
            return filtered
        if (!root.trayHasItems)
            filtered = filtered.filter(name => name !== "sysTray")
        if (!Battery.available)
            filtered = filtered.filter(name => name !== "batteryIndicator")
        if (!root.spectrumSignalActive)
            filtered = filtered.filter(name => name !== "visualizer")
        return filtered
    }

    readonly property var effectiveLeftLayout:   filterLayout(Config.options.material.bar.m3.layouts.leftLayout)
    readonly property var effectiveMiddleLayout: filterLayout(Config.options.material.bar.m3.layouts.middleLayout)
    // iNiR's update stands beside the key at the end, and only while there is one.
    readonly property bool updateWaits: ShellUpdates.showUpdate || ShellUpdates.isUpdating
    readonly property var effectiveRightLayout: {
        const layout = filterLayout(Config.options.material.bar.m3.layouts.rightLayout)
        if (!root.updateWaits || ShellEditSession.active) return layout
        const at = layout.length - (["rightSidebarButton", "powerButton"].includes(layout[layout.length - 1]) ? 1 : 0)
        return [...layout.slice(0, at), "shellUpdate", ...layout.slice(at)]
    }

    function getWidgetUrl(name) {
        if (!name) return "";
        let formattedName = name.charAt(0).toUpperCase() + name.slice(1);
        return Qt.resolvedUrl("./" + formattedName + ".qml");
    }

    function getMirroredForIndex(layout, idx) {
        const prevCount = layout.slice(0, idx).filter(w => w === "visualizer").length
        return prevCount % 2 === 1
    }

    // One cava process for the whole bar. The showcase layout puts a visualizer
    // on each side of the centre, and a per-widget process would have spawned
    // one subprocess per instance for the exact same spectrum.
    readonly property bool wantsVisualizer: root.spectrumOutputEnabled
        && ((Config.options?.material?.bar?.m3?.layouts?.leftLayout ?? []).includes("visualizer")
            || (Config.options?.material?.bar?.m3?.layouts?.middleLayout ?? []).includes("visualizer")
            || (Config.options?.material?.bar?.m3?.layouts?.rightLayout ?? []).includes("visualizer"))
    readonly property bool wantsBackgroundVisualizer: (Config.options?.material?.bar?.visualizer?.enable ?? false)
        && (Config.options?.material?.bar?.m3?.showBackground ?? true)
        && root.spectrumOutputEnabled
        && root.visible
    readonly property bool audioPlaying: MprisController.isPlaying || YtMusic.isPlaying
    readonly property real spectrumFillRatio: Math.max(0.1,
        Math.min(1, Config.options?.material?.bar?.visualizer?.height ?? 0.6))
    readonly property real spectrumOpacity: Math.max(0,
        Math.min(1, Config.options?.material?.bar?.visualizer?.opacity ?? 0.35))
    readonly property string spectrumType: Config.options?.material?.bar?.visualizer?.type ?? "bars"
    readonly property string spectrumBarsOrigin: Config.options?.material?.bar?.visualizer?.barsOrigin ?? "bottom"
    readonly property real spectrumDensity: Math.max(4, Config.options?.material?.bar?.visualizer?.density ?? 12)
    readonly property real spectrumGap: Math.max(0, Config.options?.material?.bar?.visualizer?.gap ?? 2)
    readonly property int spectrumSmoothing: Math.max(0, Config.options?.material?.bar?.visualizer?.smoothing ?? 2)
    readonly property string spectrumWaveMode: Config.options?.material?.bar?.visualizer?.waveMode ?? "fill"
    readonly property real spectrumLineWidth: Math.max(1, Config.options?.material?.bar?.visualizer?.lineWidth ?? 2)
    readonly property real spectrumEdgeInset: Math.max(6, Config.options?.material?.bar?.visualizer?.edgeInset ?? 6)
    readonly property real spectrumEdgeSoftness: Math.max(0,
        Math.min(1, (Config.options?.material?.bar?.visualizer?.edgeSoftness ?? 36) / 100))
    readonly property string spectrumFrequencyProfile: Config.options?.material?.bar?.visualizer?.frequencyProfile ?? "flat"
    readonly property real spectrumAccentStrength: Math.max(0,
        Math.min(1, (Config.options?.material?.bar?.visualizer?.accentStrength ?? 70) / 100))
    readonly property string spectrumOrganicFit: Config.options?.material?.bar?.visualizer?.organicFit ?? "auto"
    readonly property real spectrumOrganicLayoutScale: spectrumOrganicFit === "aura" ? 1
        : spectrumOrganicFit === "contained" ? 0.72 : 0.68
    readonly property real spectrumOrganicSensitivity: Math.max(0, Math.min(1,
        (Config.options?.material?.bar?.visualizer?.organicSensitivity ?? 42) / 100)) * spectrumOrganicLayoutScale
    readonly property real spectrumOrganicPulse: Math.max(0, Math.min(1,
        (Config.options?.material?.bar?.visualizer?.organicPulse ?? 55) / 100)) * spectrumOrganicLayoutScale
    readonly property real spectrumOrganicMotionSpeed: Math.max(0.25, Math.min(1.5,
        (Config.options?.material?.bar?.visualizer?.organicMotionSpeed ?? 80) / 100))
    readonly property real spectrumOrganicIdleMotion: Math.max(0, Math.min(1,
        (Config.options?.material?.bar?.visualizer?.organicIdleMotion ?? 0) / 100))
    readonly property real spectrumOrganicGlow: Math.max(0, Math.min(1,
        (Config.options?.material?.bar?.visualizer?.organicGlow ?? 25) / 100)) * spectrumOrganicLayoutScale
    readonly property real spectrumOrganicBaseRadius: Math.max(0, Math.min(1,
        (Config.options?.material?.bar?.visualizer?.organicBaseRadius ?? 36) / 100))
    readonly property bool spectrumOrganicEdgeAura: spectrumOrganicFit === "aura"
    readonly property bool materialSpectrum: root.isMaterial && root.groupStyle !== "transparent"

    function spectrumStartRatio(item): real {
        if (!item || !(root.barLength > 0))
            return 0
        const at = item.mapToItem(root, 0, 0)
        return Math.max(0, Math.min(1, (root.vertical ? at.y : at.x) / root.barLength))
    }

    function spectrumEndRatio(item): real {
        if (!item || !(root.barLength > 0))
            return 1
        const start = root.spectrumStartRatio(item)
        return Math.max(start, Math.min(1, start + (root.vertical ? item.height : item.width) / root.barLength))
    }

    CavaProcess {
        id: barCava
        active: (root.wantsVisualizer || root.wantsBackgroundVisualizer)
            && root.audioPlaying
        sampleCount: root.wantsBackgroundVisualizer
            ? Math.max(50, Math.round(Math.max(1, root.barLength) / root.spectrumDensity))
            : 20
    }
    readonly property bool spectrumSignalActive: barCava.audioSignalActive

    // Every widget is loaded through a URL, so its optional inputs are wired
    // here rather than declared. `sharedPoints` must stay a binding: assigned
    // by value it would freeze on the first spectrum frame.
    function wireWidget(item, layout, idx) {
        if (!item) return
        if (item.hasOwnProperty("vertical"))
            item.vertical = Qt.binding(() => root.vertical)
        if (item.hasOwnProperty("spectrumMirrored"))
            item.spectrumMirrored = root.getMirroredForIndex(layout, idx)
        if (item.hasOwnProperty("sharedPoints"))
            item.sharedPoints = Qt.binding(() => barCava.points)
        if (item.hasOwnProperty("sharedCeiling"))
            item.sharedCeiling = Qt.binding(() => barCava.normalizationCeiling)
        if (item.hasOwnProperty("sharedSignalActive"))
            item.sharedSignalActive = Qt.binding(() => barCava.audioSignalActive)
    }

    function shouldPaintMaterialPill(name) {
        if (!root.isMaterial || !root.showBackground) return false
        if (root.groupStyle === "transparent") return false
        if (root.groupStyle === "separated") return name !== "divisor"

        // Preserve the Material hierarchy in joined mode: the section keeps
        // its base capsule while information-rich widgets retain tonal pills.
        const joinedBlacklist = [
            "workspaces", "divisor", "powerButton", "docktoPanel",
            "leftSidebarButton", "rightSidebarButton", "activeWindow", "visualizer",
            "notificationUnreadCount"
        ]
        return !joinedBlacklist.includes(name)
    }

    function getMaterialPillColor(name) {
        return M3Palette.pillContainer(name)
    }

    function appendClipSegment(segments, item, surface): void {
        const clipItem = item?.spectrumClipItem ?? item
        if (!clipItem || !surface || !clipItem.visible || !(clipItem.width > 0)
                || !(clipItem.height > 0))
            return
        const position = clipItem.mapToItem(surface, 0, 0)
        segments.push({
            x: position.x,
            y: position.y,
            width: clipItem.width,
            height: clipItem.height,
            radii: item?.spectrumClipRadii ?? [
                clipItem.topLeftRadius ?? clipItem.radius ?? 0,
                clipItem.topRightRadius ?? clipItem.radius ?? 0,
                clipItem.bottomRightRadius ?? clipItem.radius ?? 0,
                clipItem.bottomLeftRadius ?? clipItem.radius ?? 0
            ]
        })
    }

    function appendRepeaterSegments(segments, repeater, surface): void {
        for (let i = 0; i < repeater.count; ++i) {
            const item = repeater.itemAt(i)
            if (item?.paintMaterialPill ?? false)
                root.appendClipSegment(segments, item, surface)
        }
    }

    function materialSectionSegments(repeater, surface): var {
        const segments = []
        if (root.groupStyle === "separated")
            root.appendRepeaterSegments(segments, repeater, surface)
        return segments
    }

    // Edge scroll: the M3 bar honours the same keys as the classic bar, so
    // brightness and volume stay where the user learned them.
    readonly property string leftAction: Config.options?.material?.bar?.leftScrollAction ?? "brightness"
    readonly property string rightAction: Config.options?.material?.bar?.rightScrollAction ?? "volume"

    function performScrollAction(action: string, isUp: bool): void {
        if (action === "brightness") {
            Brightness.stepBrightness(root.screen, isUp ? 0.05 : -0.05);
        } else if (action === "volume") {
            if (isUp) Audio.incrementVolume();
            else Audio.decrementVolume();
        } else if (action === "workspace") {
            let up = isUp;
            if (Config.options?.interactions?.scrolling?.invertWorkspaces ?? false) up = !up;

            if (CompositorService.isNiri) {
                if (up) NiriService.focusWorkspaceUp();
                else NiriService.focusWorkspaceDown();
            }
        }
    }

    function closeOSD(action: string): void {
        if (action === "brightness") GlobalStates.osdBrightnessOpen = false;
        else if (action === "volume") GlobalStates.osdVolumeOpen = false;
    }

    function getScrollIcon(action: string): string {
        if (action === "brightness") return "light_mode";
        if (action === "volume") return "volume_up";
        if (action === "workspace") return "workspaces";
        return "";
    }

    function getScrollTooltip(action: string): string {
        if (action === "brightness") return Translation.tr("Scroll to change brightness");
        if (action === "volume") return Translation.tr("Scroll to change volume");
        if (action === "workspace") return Translation.tr("Scroll to switch workspaces");
        return "";
    }

    component MaterialPlate: Loader {
        id: lens
        required property Rectangle plate
        anchors.fill: parent
        active: root.blurBackend !== "off" && lens.plate.visible && lens.plate.color.a > 0
            && (root.wallpaperBlurActive || root.liquid)
        sourceComponent: GlassBackground {
            radius: lens.plate.radius
            topLeftRadius: lens.plate.topLeftRadius
            topRightRadius: lens.plate.topRightRadius
            bottomLeftRadius: lens.plate.bottomLeftRadius
            bottomRightRadius: lens.plate.bottomRightRadius
            followWindow: true
            blurArea: "bar"
            liquid: root.liquid && !root.huggingFrost
            blurStrength: root.huggingFrost ? root.hugBlur : 1
            blurMax: root.huggingFrost ? root.hugBlurMax : 64
            saturationStrength: root.huggingFrost ? root.hugSaturation : Appearance.aurora.backdropSaturation
            contrastStrength: root.huggingFrost ? root.hugContrast : Appearance.aurora.backdropContrast
            brightnessStrength: root.huggingFrost ? root.hugBrightness : Appearance.aurora.backdropBrightness
            forceBackdrop: root.wallpaperBlurActive
            compositorBacked: root.nativeBlurActive
            fallbackColor: Appearance.colors.colLayer0
            auroraTransparency: root.nativeBlurActive ? 1 : Appearance.liquidEverywhere ? 1 - LiquidStyle.tint : 1 - (Config.options?.material?.glassOpacity ?? 72) / 100
        }
    }

    // The spectrum renderer runs horizontally: on a side bar it is turned, so it follows the bar's long axis and
    // stands on the desktop's side, as a top bar's does.
    component SurfaceSpectrum: Item {
        id: surface
        required property Rectangle plate
        property bool active: false
        property var clipSegments: []
        property real sampleStartRatio: 0
        property real sampleEndRatio: 1
        readonly property bool turned: root.vertical && root.spectrumType !== "organic"
        readonly property var radii: {
            const p = surface.plate
            if (!surface.turned) return [p.topLeftRadius, p.topRightRadius, p.bottomRightRadius, p.bottomLeftRadius]
            return BarEdge.far ? [p.topRightRadius, p.bottomRightRadius, p.bottomLeftRadius, p.topLeftRadius]
                : [p.bottomLeftRadius, p.topLeftRadius, p.topRightRadius, p.bottomRightRadius]
        }
        // A module's rectangle and corners, turned as the renderer is.
        function turn(segment) {
            if (!surface.turned) return segment
            const r = segment.radii
            return BarEdge.far
                ? { x: segment.y, y: surface.width - segment.x - segment.width, width: segment.height, height: segment.width,
                    radii: [r[1], r[2], r[3], r[0]] }
                : { x: surface.height - segment.y - segment.height, y: segment.x, width: segment.height, height: segment.width,
                    radii: [r[3], r[0], r[1], r[2]] }
        }
        anchors.fill: parent

        AudioVisualizerLayer {
            anchors.centerIn: parent
            width: surface.turned ? surface.height : surface.width
            height: surface.turned ? surface.width : surface.height
            rotation: surface.turned ? (BarEdge.far ? 90 : -90) : 0
            threadedRendering: true
            active: surface.active
            points: active ? barCava.points : []
            normalizationCeiling: active ? barCava.normalizationCeiling : 100
            visualizerType: root.spectrumType
            spectrumOpacity: root.spectrumOpacity
            fillRatio: root.spectrumFillRatio
            spectrumColor: Appearance.colors.colPrimary
            barsOrigin: root.spectrumBarsOrigin
            pixelsPerBar: root.spectrumDensity
            barSpacing: root.spectrumGap
            smoothing: root.spectrumSmoothing
            waveMode: root.spectrumWaveMode
            lineWidth: root.spectrumLineWidth
            edgeInset: root.spectrumEdgeInset
            edgeSoftness: root.spectrumEdgeSoftness
            frequencyProfile: root.spectrumFrequencyProfile
            accentStrength: root.spectrumAccentStrength
            organicSensitivity: root.spectrumOrganicSensitivity
            organicPulse: root.spectrumOrganicPulse
            organicMotionSpeed: root.spectrumOrganicMotionSpeed
            organicIdleMotion: root.spectrumOrganicIdleMotion
            organicGlow: root.spectrumOrganicGlow
            organicOpacity: root.spectrumOpacity
            organicEdgeAura: root.spectrumOrganicEdgeAura
            organicBaseRadius: root.spectrumOrganicBaseRadius
            sampleStartRatio: surface.turned && !BarEdge.far ? 1 - surface.sampleEndRatio : surface.sampleStartRatio
            sampleEndRatio: surface.turned && !BarEdge.far ? 1 - surface.sampleStartRatio : surface.sampleEndRatio
            clipSegments: surface.clipSegments.map(segment => surface.turn(segment))
            topLeftRadius: surface.radii[0]
            topRightRadius: surface.radii[1]
            bottomRightRadius: surface.radii[2]
            bottomLeftRadius: surface.radii[3]
        }
    }

    // One stretch of the bar: its modules in order, the plate behind them, and what it asks of the bar's length.
    component Section: Item {
        id: section
        required property var layout
        property real pos: 0
        readonly property alias pill: plate
        readonly property alias repeater: modules
        property var groups: []
        readonly property real padding: root.isMaterial ? 10 : 0
        readonly property real rowLength: root.vertical ? row.implicitHeight : row.implicitWidth
        readonly property real demand: section.rowLength > 0 ? section.rowLength + section.padding : 0
        readonly property real length: section.demand * root.hostScale

        x: root.vertical ? 0 : section.pos
        y: root.vertical ? section.pos : 0
        width: root.vertical ? parent.width : section.length
        height: root.vertical ? section.length : parent.height
        clip: root.layoutCompressionActive

        Rectangle {
            id: plate
            visible: root.isMaterial && section.demand > 0
            anchors.centerIn: parent
            width: root.vertical ? row.implicitWidth : section.length
            height: root.vertical ? section.length : row.implicitHeight
            radius: Math.min(width, height) / 2
            color: root.showBackground && root.groupStyle === "pills"
                ? (root.framed ? "transparent" : root.glassFill) : "transparent"
            border.width: root.litEdge && plate.color.a > 0 ? 1 : 0
            border.color: Appearance.glassRim

            MaterialPlate { plate: section.pill }

            SurfaceSpectrum {
                id: sectionSpectrum
                plate: section.pill
                z: 2
                active: root.wantsBackgroundVisualizer && root.materialSpectrum
                    && plate.visible && root.spectrumSignalActive
                sampleStartRatio: root.spectrumStartRatio(plate)
                sampleEndRatio: root.spectrumEndRatio(plate)
                clipSegments: root.materialSectionSegments(modules, plate)
            }
        }

        GridLayout {
            id: row
            anchors.centerIn: parent
            // Plain groups fill the bar across; Material's keep their own capsule.
            width: root.vertical && !root.isMaterial ? section.width : implicitWidth
            height: !root.vertical && !root.isMaterial ? section.height : implicitHeight
            columns: root.vertical ? 1 : -1
            columnSpacing: root.isMaterial ? 3 : root.groupStyle === "transparent" ? -7 : 2
            rowSpacing: columnSpacing
            scale: root.layoutCompressionActive && section.demand > 0 ? Math.min(1, section.length / section.demand) : 1

            Repeater {
                id: modules
                model: section.layout
                onItemAdded: (index, item) => section.groups = [...section.groups, item]
                onItemRemoved: (index, item) => section.groups = section.groups.filter(group => group !== item)
                delegate: BarGroup {
                    id: group
                    required property int index
                    required property string modelData
                    vertical: root.vertical
                    Layout.fillHeight: !root.vertical
                    Layout.fillWidth: root.vertical
                    currentIndex: group.index
                    totalCount: section.layout.length
                    paintMaterialPill: root.shouldPaintMaterialPill(group.modelData)
                    bgColor: root.getMaterialPillColor(group.modelData)
                    blurBackend: root.looseGroups ? root.blurBackend : "off"
                    Loader {
                        Layout.fillHeight: !root.vertical
                        Layout.alignment: root.vertical ? Qt.AlignHCenter : Qt.AlignVCenter
                        Layout.minimumWidth: root.vertical ? -1 : root.editMinLength(item)
                        Layout.minimumHeight: root.vertical ? root.editMinLength(item) : -1
                        source: root.getWidgetUrl(group.modelData)
                        onLoaded: root.wireWidget(item, section.layout, group.index)
                    }
                }
            }
        }
    }

    component EdgeScroll: FocusedScrollMouseArea {
        id: scrollArea
        required property string action
        // The end that meets the centre: true for the bar's first stretch.
        required property bool leading
        // The bare stretch between the sections: the hint shows only where it fits, never over a module.
        required property real gap
        readonly property bool overFrame: root.framed && MaterialFrame.groupedBar
        // Clear of the section beside it, and of its join to the frame.
        readonly property real hintInset: Appearance.sizes.spacingLarge + (scrollArea.overFrame ? MaterialFrame.join : 0)
        onScrollDown: root.performScrollAction(scrollArea.action, false)
        onScrollUp: root.performScrollAction(scrollArea.action, true)
        onMovedAway: root.closeOSD(scrollArea.action)

        ScrollHint {
            reveal: scrollArea.hovered && (Config.options?.material?.bar?.showScrollHints ?? true)
                && scrollArea.action !== "none" && scrollArea.gap >= demand + 2 * scrollArea.hintInset
            vertical: root.vertical
            plated: root.framed ? scrollArea.overFrame : !barBackground.painted
            icon: root.getScrollIcon(scrollArea.action)
            tooltipText: root.getScrollTooltip(scrollArea.action)
            side: scrollArea.leading ? "left" : "right"
            x: root.vertical ? (parent.width - width) / 2
                : scrollArea.leading ? parent.width - width - scrollArea.hintInset : scrollArea.hintInset
            y: !root.vertical ? (parent.height - height) / 2
                : scrollArea.leading ? parent.height - height - scrollArea.hintInset : scrollArea.hintInset
            z: 1
        }
    }

    Rectangle {
        id: barBackground
        readonly property bool painted: !root.framed && !root.centerOnly && root.showBackground
            && root.cornerStyle !== 2 && !root.isMaterial
        anchors.fill: parent
        anchors.margins: root.contentOrigin
        color: barBackground.painted ? root.glassFill : "transparent"
        radius: root.cornerStyle === 1 ? Appearance.rounding.windowRounding : 0
        border.width: barBackground.painted && !root.liquid && root.cornerStyle === 1 ? 1 : 0
        border.color: Appearance.glassBorder(Appearance.colors.colLayer0Border, root.litEdge)

        MaterialPlate { plate: barBackground }

        SurfaceSpectrum {
            plate: barBackground
            active: root.wantsBackgroundVisualizer && !root.isMaterial
                && !root.centerOnly && root.spectrumSignalActive
        }
    }

    // center-only
    readonly property bool centerOnly: !root.isMaterial
        && root.effectiveLeftLayout.length === 0
        && root.effectiveRightLayout.length === 0

    Rectangle {
        id: centerPill
        readonly property bool hugging: root.cornerStyle === 0
        readonly property real hugRadius: Appearance.rounding.screenRounding
        visible: root.centerOnly && root.showBackground && root.cornerStyle !== 2
        anchors.centerIn: parent
        width: root.vertical ? parent.width - root.contentOrigin * 2 : centerSection.demand + 10
        height: root.vertical ? centerSection.demand + 10 : parent.height - root.contentOrigin * 2
        color: root.framed ? "transparent" : root.glassFill
        radius: root.cornerStyle === 1 ? Appearance.rounding.windowRounding : 0
        border.width: !root.liquid && !root.framed && root.cornerStyle === 1 ? 1 : 0
        border.color: Appearance.glassBorder(Appearance.colors.colLayer0Border, root.litEdge)

        // Hugging, only the corners on the desktop's side are round.
        topLeftRadius: hugging && (BarEdge.edge === "bottom" || BarEdge.edge === "right") ? hugRadius : radius
        topRightRadius: hugging && (BarEdge.edge === "bottom" || BarEdge.edge === "left") ? hugRadius : radius
        bottomLeftRadius: hugging && (BarEdge.edge === "top" || BarEdge.edge === "right") ? hugRadius : radius
        bottomRightRadius: hugging && (BarEdge.edge === "top" || BarEdge.edge === "left") ? hugRadius : radius

        MaterialPlate { plate: centerPill }

        SurfaceSpectrum {
            plate: centerPill
            active: root.wantsBackgroundVisualizer && root.centerOnly
                && root.spectrumSignalActive
        }
    }

    Item {
        id: contentContainer
        anchors.fill: barBackground

        // Declared before the sections so a widget always wins the click; only
        // the bare bar around them feeds these.
        EdgeScroll {
            action: root.leftAction
            leading: true
            gap: centerSection.pos - leftSection.pos - leftSection.length
            width: root.vertical ? parent.width : Math.max(0, centerSection.pos)
            height: root.vertical ? Math.max(0, centerSection.pos) : parent.height
        }
        EdgeScroll {
            readonly property real start: centerSection.pos + centerSection.length
            action: root.rightAction
            leading: false
            gap: rightSection.pos - start
            x: root.vertical ? 0 : start
            y: root.vertical ? start : 0
            width: root.vertical ? parent.width : Math.max(0, parent.width - start)
            height: root.vertical ? Math.max(0, parent.height - start) : parent.height
        }

        Section {
            id: leftSection
            layout: root.effectiveLeftLayout
            pos: root.sectionOuterMargin
        }
        Section {
            id: centerSection
            layout: root.effectiveMiddleLayout
            pos: root.centerHostPos
        }
        Section {
            id: rightSection
            layout: root.effectiveRightLayout
            pos: root.contentLength - root.sectionOuterMargin - rightSection.length
        }
    }
    readonly property var editZones: [
        { name: "left", repeater: leftSection.repeater, rtl: false },
        { name: "middle", repeater: centerSection.repeater, rtl: false },
        { name: "right", repeater: rightSection.repeater, rtl: false }
    ]
    readonly property bool editDragging: editMarks.item ? editMarks.item.dragging : false
    Loader {
        id: editMarks
        anchors.fill: parent
        z: 50
        active: ShellEditSession.active && (root.screen?.name ?? "") === ShellEditSession.targetOutputName
        sourceComponent: BarKit.BarEditMarks {
            zones: root.editZones
            screenObject: root.screen
            vertical: root.vertical
            barBottom: BarEdge.far
        }
    }
}
