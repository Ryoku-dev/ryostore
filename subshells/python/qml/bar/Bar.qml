import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import "../reusables"
import "../"
import shell.services as Ryoku
import shell.modules.stage.frame
import shell.modules.stage.Singletons as StageCfg

Scope {
    id: barScope

    property bool pendingReload: false
    property int configRevision: 0

    Connections {
        target: (typeof Config !== "undefined") ? Config : null
        function onSettingsLoaded() { barScope.configRevision++; }
        function onDataReadyChanged() { barScope.configRevision++; }
        function onRawSettingsChanged() { barScope.configRevision++; }
    }

    function hasBlockingPanel() {
        let list = SurfaceRegistry.windowsOf("bars");
        for (let i = 0; i < list.length; i++) {
            let win = list[i];
            if (win && (win.isNotifOpen || win.isSysOpen)) {
                return true;
            }
        }
        return false;
    }

    // Ryoku seam: no whole-shell reload from inside the resident Ryoku
    // instance; the style's settings apply live through the daemon frames,
    // so a queued reload is simply dropped once no panel blocks it.
    function tryPendingReload() {
        if (barScope.pendingReload && !barScope.hasBlockingPanel()) {
            barScope.pendingReload = false;
        }
    }

    IpcHandler {
        target: "topbar"
        // Ryoku seam: no whole-shell reload (see tryPendingReload). The verbs
        // stay so the ported scripts land.
        function forceReload() {
            barScope.pendingReload = false;
        }
        function queueReload() {
            barScope.pendingReload = false;
        }
        function toggleUpdate() {
            let list = SurfaceRegistry.windowsOf("bars");
            for (let i = 0; i < list.length; i++) {
                let win = list[i];
                if (win && typeof win.toggleUpdate === "function") {
                    win.toggleUpdate();
                }
            }
        }
    }

    Variants {
        // One band per screen that still shows a bar (Ryoku Settings > Displays).
        model: Ryoku.Screens.uniqueByName(Quickshell.screens).filter(screen => Tokens.barEnabledFor(screen.name))

        delegate: Component {
            Scope {
                id: screenBarScope
                required property var modelData
                readonly property string screenName: (screenBarScope.modelData && screenBarScope.modelData.name) ? screenBarScope.modelData.name : ""
                readonly property bool monitorEnabled: {
                    let dummy = barScope.configRevision;
                    if (typeof Config !== "undefined" && Config.dataReady === false) return false;
                    return (typeof Config !== "undefined" && typeof Config.isBarEnabledOnScreen === "function")
                        ? Config.isBarEnabledOnScreen(screenBarScope.screenName)
                        : true;
                }

                LazyLoader {
                    active: screenBarScope.monitorEnabled

                    PanelWindow {
                        id: barWindowRoot
                        readonly property var modelData: screenBarScope.modelData
                        property string registeredScreenName: ""
                        visible: barConfigReady && !shouldHideForRedact

                        // Ryoku: Serpantinum hid the bar while its widget redactor ran on
                        // this screen (Settings › Display › Widgets, "Hide the bar in the
                        // redactor"); the redactor is Ryoku's Stage Editor arranging widgets.
                        property bool hideBarInRedactor: {
                            let dummy = configRevision;
                            if (typeof Config !== "undefined" && Config.rawSettings && Config.rawSettings.widgets && Config.rawSettings.widgets.hideBarInRedactor !== undefined) {
                                return Config.rawSettings.widgets.hideBarInRedactor;
                            }
                            return true;
                        }
                        readonly property bool isRedacting: StageCfg.StageSession.onMonitor(barWindowRoot.modelData ? barWindowRoot.modelData.name : "")
                            && StageCfg.StageSession.section === "widgets"
                        property bool shouldHideForRedact: isRedacting && hideBarInRedactor

                        readonly property bool isFullscreenActive: Compositor.isFullscreenOn(screenBarScope.modelData)

                        WlrLayershell.keyboardFocus: (barWindowRoot.isNotifOpen || barWindowRoot.isSysOpen)
                            ? Compositor.interactiveKeyboardFocus
                            : WlrKeyboardFocus.None

                        property int configRevision: 0

                        Connections {
                            target: (typeof Config !== "undefined") ? Config : null
                            function onSettingsLoaded() {
                                barWindowRoot.configRevision++;
                            }
                            function onDataReadyChanged() {
                                barWindowRoot.configRevision++;
                            }
                            function onRawSettingsChanged() {
                                barWindowRoot.configRevision++;
                            }
                        }

                        Component.onCompleted: {
                            if (typeof Config !== "undefined" && Config.dataReady) {
                                barWindowRoot.configRevision++;
                            }
                            let name = (barWindowRoot.modelData && barWindowRoot.modelData.name) ? barWindowRoot.modelData.name : (barWindowRoot.screen ? barWindowRoot.screen.name : "");
                            barWindowRoot.registeredScreenName = name;
                            if (name) {
                                SurfaceRegistry.registerWindow("bars", name, barWindowRoot);
                            }
                        }

                        Component.onDestruction: {
                            let name = barWindowRoot.registeredScreenName || ((barWindowRoot.modelData && barWindowRoot.modelData.name) ? barWindowRoot.modelData.name : "");
                            SurfaceRegistry.unregisterWindow("bars", name, barWindowRoot);
                            if (barScope.pendingReload && SurfaceRegistry.windowsOf("bars").length > 0) {
                                barScope.tryPendingReload();
                            }
                        }

                        property string barStyle: {
                            let dummy = configRevision;
                            return SurfaceRegistry.barStyle;
                        }
                        property bool isFill: barStyle === "fill"
                        property bool isSolid: barStyle === "solid" || barStyle === "fill"
                        property bool distinctPills: {
                            let dummy = configRevision;
                            return (typeof Config !== "undefined" && Config.rawSettings && Config.rawSettings.bar && Config.rawSettings.bar.distinctPills !== undefined) ? Config.rawSettings.bar.distinctPills : false;
                        }
                        property bool centerByEdges: {
                            let dummy = configRevision;
                            return (typeof Config !== "undefined" && Config.rawSettings && Config.rawSettings.bar && Config.rawSettings.bar.centerByEdges !== undefined) ? Config.rawSettings.bar.centerByEdges : true;
                        }

                        property bool barConfigReady: {
                            let dummy = configRevision;
                            if (typeof Config === "undefined") return true;
                            if (Config.dataReady !== undefined) return Config.dataReady;
                            return true;
                        }

                        property bool autohide: {
                            let dummy = configRevision;
                            return (typeof Config !== "undefined" && Config.rawSettings && Config.rawSettings.bar && Config.rawSettings.bar.autohide !== undefined) ? Config.rawSettings.bar.autohide : false;
                        }
                        property int autohideTimeout: {
                            let dummy = configRevision;
                            return (typeof Config !== "undefined" && Config.rawSettings && Config.rawSettings.bar && Config.rawSettings.bar.autohideTimeout !== undefined) ? Config.rawSettings.bar.autohideTimeout : 1000;
                        }
                        property real barOpacity: {
                            let dummy = configRevision;
                            if (typeof Config !== "undefined" && Config.rawSettings && Config.rawSettings.bar
                                    && Config.rawSettings.bar.opacity !== undefined) {
                                return Math.max(0, Math.min(1, Number(Config.rawSettings.bar.opacity) / 100.0));
                            }
                            return ThemeBackend.elementOpacity;
                        }

                        HoverHandler {
                            id: barHover
                            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                        }

                        // The menu owns a separate surface. Keep its bar up even
                        // while the pointer is between the icon and the menu.
                        readonly property bool trayMenuOpen: TrayMenuController.isVisible
                            && TrayMenuController.screen === barWindowRoot.screen

                        EdgeAutohideController {
                            id: autohideCtrl
                            autohide: barWindowRoot.autohide
                            timeout: barWindowRoot.autohideTimeout
                            hovered: barHover.hovered
                            // The Stage Editor's card always shows the whole bar.
                            keepOpen: frameLayer.framed || barWindowRoot.trayMenuOpen
                            positionChangeDuration: 200
                        }

                        readonly property bool isRevealed: autohideCtrl.isRevealed
                        readonly property bool positionChanging: autohideCtrl.positionChanging

                        function toggleUpdate() {
                            let target = barLayout.getModuleItem("left");
                            if (target && target.faceItem && typeof target.faceItem.toggleUpdate === "function") {
                                target.faceItem.toggleUpdate();
                            }
                        }

                        screen: screenBarScope.modelData

                        property string barPosition: {
                            let dummy = configRevision;
                            return (typeof Config !== "undefined" && Config.rawSettings && Config.rawSettings.bar && Config.rawSettings.bar.position !== undefined) ? Config.rawSettings.bar.position : "top";
                        }

                        onBarPositionChanged: autohideCtrl.triggerPositionChange()

                        property real barWidthPercent: {
                            let dummy = configRevision;
                            return (typeof Config !== "undefined" && Config.rawSettings && Config.rawSettings.bar && Config.rawSettings.bar.width !== undefined) ? Config.rawSettings.bar.width : 100;
                        }
                        property real edgePadding: (autohide && !isFill) ? s(4) : 0
                        // The bar lays out in the framed layer's rest strip, not the whole
                        // window (which grows while the Stage Editor frames this screen).
                        readonly property real barContentWidth: frameLayer.rest.width
                        readonly property real barContentHeight: frameLayer.rest.height
                        property real effectiveBarWidth: Math.round(isVertical ? barContentWidth : ((barContentWidth - (autohide ? edgePadding * 2 : 0)) * (barWidthPercent / 100.0)))
                        property real horizontalOffset: Math.round(isVertical ? 0 : ((barContentWidth - effectiveBarWidth) / 2))

                        property real effectiveBarHeight: Math.round(!isVertical ? barContentHeight : ((barContentHeight - (autohide ? edgePadding * 2 : 0)) * (barWidthPercent / 100.0)))
                        property real verticalOffset: Math.round(!isVertical ? 0 : ((barContentHeight - effectiveBarHeight) / 2))

                        property real currentBarMinX: (!isVertical && barLayout.dynamicMaxX > barLayout.dynamicMinX) ? barLayout.dynamicMinX : horizontalOffset
                        property real currentBarMaxX: (!isVertical && barLayout.dynamicMaxX > barLayout.dynamicMinX) ? barLayout.dynamicMaxX : (horizontalOffset + effectiveBarWidth)

                        property real currentBarMinY: (isVertical && barLayout.dynamicMaxY > barLayout.dynamicMinY) ? barLayout.dynamicMinY : verticalOffset
                        property real currentBarMaxY: (isVertical && barLayout.dynamicMaxY > barLayout.dynamicMinY) ? barLayout.dynamicMaxY : (verticalOffset + effectiveBarHeight)

                        property bool fillAttached: isFill && (isVertical
                            ? (currentBarMinY > 0.5 || currentBarMaxY < barContentHeight - 0.5)
                            : (currentBarMinX > 0.5 || currentBarMaxX < barContentWidth - 0.5))

                        property bool isVertical: barPosition === "left" || barPosition === "right"

                        property real baseScale: Scaler.baseScale

                        function s(val) {
                            return Math.round(Scaler.s(val));
                        }

                        readonly property real baseThickness: 40
                        readonly property real minThickness: 28
                        readonly property real maxThickness: 48
                        property real thicknessSetting: {
                            let dummy = configRevision;
                            let v = (typeof Config !== "undefined" && Config.rawSettings && Config.rawSettings.bar && Config.rawSettings.bar.height !== undefined) ? Number(Config.rawSettings.bar.height) : baseThickness;
                            if (isNaN(v)) v = baseThickness;
                            return Math.max(minThickness, Math.min(maxThickness, v));
                        }
                        property real contentRatio: thicknessSetting / baseThickness

                        function cs(val) {
                            return Math.round(Scaler.s(val) * contentRatio);
                        }

                        property int barHeight: s(thicknessSetting)
                        property real cornerRadius: s(12)
                        readonly property real surfaceThickness: barHeight + (isFill ? cornerRadius : edgePadding)

                        property real baseOffsetY: {
                            if (barPosition === "bottom") {
                                return isFill ? (barContentHeight - barHeight) : (barContentHeight - barHeight - edgePadding);
                            } else {
                                return isFill ? 0 : edgePadding;
                            }
                        }

                        anchors {
                            top: barPosition === "top" || barWindowRoot.isVertical
                            bottom: barPosition === "bottom" || barWindowRoot.isVertical
                            left: barPosition === "left" || !barWindowRoot.isVertical
                            right: barPosition === "right" || !barWindowRoot.isVertical
                        }

                        implicitHeight: barWindowRoot.isVertical ? 0 : frameLayer.extent
                        implicitWidth: barWindowRoot.isVertical ? frameLayer.extent : 0

                        margins {
                            top: isFill ? 0 : (barPosition === "bottom" ? 0 : (autohide ? 0 : s(4)))
                            bottom: isFill ? 0 : (barPosition === "top" ? 0 : (autohide ? 0 : s(4)))
                            left: isFill ? 0 : (barPosition === "right" ? 0 : (autohide ? 0 : s(4)))
                            right: isFill ? 0 : (barPosition === "left" ? 0 : (autohide ? 0 : s(4)))
                        }

                        exclusiveZone: (!barConfigReady || autohide || shouldHideForRedact) ? 0 : barHeight
                        color: "transparent"

                        property real activeMaskHeight: (autohide && !isRevealed) ? s(4) : (isVertical ? (isFill ? barContentHeight : (effectiveBarHeight + edgePadding * 2)) : (isFill ? (barHeight + cornerRadius) : (barHeight + edgePadding)))
                        property real activeMaskWidth: (autohide && !isRevealed) ? s(4) : (isVertical ? (isFill ? (barHeight + cornerRadius) : (barHeight + edgePadding)) : (isFill ? barContentWidth : (effectiveBarWidth + edgePadding * 2)))

                        // Input rects are given in the rest strip and mapped through the
                        // framed layer, so the bar stays clickable inside the editor card.
                        readonly property rect mainInputRect: frameLayer.maskRect(
                            isVertical ? (barPosition === "right" ? (barContentWidth - activeMaskWidth) : 0) : currentBarMinX,
                            isVertical ? currentBarMinY : (barPosition === "bottom" ? baseOffsetY : 0),
                            isVertical ? activeMaskWidth : (currentBarMaxX - currentBarMinX),
                            isVertical ? (currentBarMaxY - currentBarMinY) : (isFill ? barHeight : activeMaskHeight))
                        readonly property rect startCornerInputRect: frameLayer.maskRect(
                            isVertical ? (barPosition === "right" ? (barContentWidth - barHeight - cornerRadius) : barHeight) : 0,
                            isVertical ? 0 : (barPosition === "bottom" ? (baseOffsetY - cornerRadius) : (baseOffsetY + barHeight)),
                            (isFill && !fillAttached) ? cornerRadius : 0,
                            (isFill && !fillAttached) ? cornerRadius : 0)
                        readonly property rect endCornerInputRect: frameLayer.maskRect(
                            isVertical ? (barPosition === "right" ? (barContentWidth - barHeight - cornerRadius) : barHeight) : (barContentWidth - cornerRadius),
                            isVertical ? (barContentHeight - cornerRadius) : (barPosition === "bottom" ? (baseOffsetY - cornerRadius) : (baseOffsetY + barHeight)),
                            (isFill && !fillAttached) ? cornerRadius : 0,
                            (isFill && !fillAttached) ? cornerRadius : 0)

                        mask: Region {
                            Region {
                                x: Math.round(barWindowRoot.mainInputRect.x)
                                y: Math.round(barWindowRoot.mainInputRect.y)
                                width: Math.round(barWindowRoot.mainInputRect.width)
                                height: Math.round(barWindowRoot.mainInputRect.height)
                            }
                            Region {
                                x: Math.round(barWindowRoot.startCornerInputRect.x)
                                y: Math.round(barWindowRoot.startCornerInputRect.y)
                                width: Math.round(barWindowRoot.startCornerInputRect.width)
                                height: Math.round(barWindowRoot.startCornerInputRect.height)
                            }
                            Region {
                                x: Math.round(barWindowRoot.endCornerInputRect.x)
                                y: Math.round(barWindowRoot.endCornerInputRect.y)
                                width: Math.round(barWindowRoot.endCornerInputRect.width)
                                height: Math.round(barWindowRoot.endCornerInputRect.height)
                            }
                        }

                        // Ryoku seam: the panel host reports which panel is open (and on
                        // which screen) instead of the current_widget run file.
                        readonly property string activeWidget: {
                            const host = Runtime.panels;
                            if (!host || !host.isVisible) return "";
                            const current = host.currentActive;
                            const target = host.screen ? host.screen.name : "";
                            const mine = barWindowRoot.screen ? barWindowRoot.screen.name : "";
                            return (!target || target === mine) && ["notifications", "system"].indexOf(current) >= 0 ? current : "";
                        }
                        property bool isNotifOpen: activeWidget === "notifications"
                        property bool isSysOpen: activeWidget === "system"

                        onActiveWidgetChanged: {
                            if (!barWindowRoot.isNotifOpen && !barWindowRoot.isSysOpen) {
                                barScope.tryPendingReload();
                            }
                        }

                        property bool isStartupReady: false
                        Timer { interval: 10; running: true; onTriggered: barWindowRoot.isStartupReady = true }

                        property bool startupCascadeFinished: false
                        Timer { interval: 1050; running: true; onTriggered: barWindowRoot.startupCascadeFinished = true }

                        property bool fastPollerLoaded: false
                        property bool isDataReady: fastPollerLoaded
                        Timer { interval: 400; running: true; onTriggered: barWindowRoot.isDataReady = true }

                        readonly property Item snapshotItem: barLayout

                        // The bar is part of the desktop the Stage Editor shrinks into its card.
                        StageFramedLayer {
                            id: frameLayer
                            interactive: false
                            screenName: barWindowRoot.screen?.name ?? ""
                            edge: barWindowRoot.barPosition
                            restThickness: barWindowRoot.surfaceThickness
                            screenWidth: barWindowRoot.screen?.width ?? 1920
                            screenHeight: barWindowRoot.screen?.height ?? 1080
                            originX: barWindowRoot.anchors.left ? barWindowRoot.margins.left : screenWidth - barWindowRoot.width - barWindowRoot.margins.right
                            originY: barWindowRoot.anchors.top ? barWindowRoot.margins.top : screenHeight - barWindowRoot.height - barWindowRoot.margins.bottom

                            BarLayout {
                                id: barLayout
                                barWindow: barWindowRoot
                            }
                        }
                    }
                }
            }
        }
    }
}
