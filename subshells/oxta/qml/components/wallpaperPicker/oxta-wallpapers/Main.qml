pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../../modules/components"
import "../../../modules/globals"
import "../../../modules/services"
import "../../../modules/widgets/dashboard/wallpapers"
import "../../../config"

// 0xta's wallpaper picker (upstream WallpapersTab: the thumbnail grid, type
// and folder filters, per-screen mode, palette tint and the Material scheme
// selector) on Ryoku's wallpaper route (Super+W). With the whole 0xta desktop
// selected it opens where upstream's wallpaper shortcut did, on the island
// dashboard's wallpapers tab. Otherwise the same tab comes up on its own in an
// island-shaped panel at the island's edge of the chosen monitor. The grid
// lists Ryogami's library and Ryogami applies the choice (OxtaWallpapers).
Scope {
    id: root

    // Upstream's dashboard tab index for wallpapers.
    readonly property int wallpapersTab: 1
    readonly property bool inlineShown: Visibilities.currentActiveModule === "dashboard"
        && GlobalStates.dashboardCurrentTab === root.wallpapersTab
    property string openMon: ""
    property string drawMon: ""
    readonly property bool open: root.openMon !== ""
    readonly property bool shown: root.inlineShown || root.open

    function focusedMonitor() {
        if (AxctlService.focusedMonitor)
            return AxctlService.focusedMonitor.name;
        return Quickshell.screens.length > 0 ? Quickshell.screens[0].name : "";
    }
    function screenFor(name) {
        for (const s of Quickshell.screens)
            if (s.name === name)
                return s;
        return Quickshell.screens.length > 0 ? Quickshell.screens[0] : null;
    }
    // The island shows the wallpapers tab only when it is on that screen and
    // the selected wallpaper picker is this one.
    function opensInline(name) {
        return Visibilities.getNotchPanelForScreen(name) !== null && OxtaDesktop.hosted("wallpaperPicker");
    }
    function show(mon) {
        const name = (mon && mon.length) ? mon : root.focusedMonitor();
        if (root.opensInline(name)) {
            root.openMon = "";
            GlobalStates.dashboardCurrentTab = root.wallpapersTab;
            Visibilities.openModule("dashboard", name);
            return;
        }
        closing.stop();
        root.drawMon = name;
        root.openMon = name;
    }
    function hide() {
        if (root.inlineShown)
            Visibilities.closeModule("dashboard");
        if (!root.open)
            return;
        root.openMon = "";
        closing.restart();
    }
    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }
    function stateDump() {
        return {
            shown: root.shown,
            inline: root.inlineShown,
            open: root.open,
            monitor: root.inlineShown ? Visibilities.lastFocusedScreen : root.openMon,
            wallpapers: GlobalStates.wallpaperManager ? GlobalStates.wallpaperManager.wallpaperPaths.length : 0
        };
    }

    // Keeps the panel mapped while it plays its close.
    Timer {
        id: closing
        interval: Math.max(Config.animDuration, 1)
    }

    LazyLoader {
        active: root.open || closing.running

        PanelWindow {
            id: win

            screen: root.screenFor(root.drawMon)
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: "transparent"
            exclusionMode: ExclusionMode.Normal
            WlrLayershell.namespace: "ryoku:oxta-wallpapers"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            readonly property bool atBottom: Config.notchPosition === "bottom"
            readonly property bool island: Config.notchTheme === "island"
            readonly property int openRadius: Config.roundness > 0 ? Config.roundness + 20 : 0

            // The tab's search field hands Escape to the island; here it closes the panel.
            Shortcut {
                sequence: "Escape"
                enabled: root.open
                onActivated: root.hide()
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.hide()
            }

            FocusScope {
                id: panel

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: win.atBottom ? undefined : parent.top
                anchors.bottom: win.atBottom ? parent.bottom : undefined
                anchors.topMargin: win.island ? 8 : 0
                anchors.bottomMargin: win.island ? 8 : 0
                // The island dashboard's content area (900 x 344 less its tab rail).
                width: 820 + 32
                height: 328 + 32
                focus: true

                opacity: root.open ? 1 : 0
                scale: root.open ? 1 : 0.9
                transformOrigin: win.atBottom ? Item.Bottom : Item.Top

                Behavior on opacity {
                    enabled: Config.animDuration > 0
                    NumberAnimation {
                        duration: Config.animDuration
                        easing.type: Easing.OutQuart
                    }
                }
                Behavior on scale {
                    enabled: Config.animDuration > 0
                    NumberAnimation {
                        duration: Config.animDuration
                        easing.type: root.open ? Easing.OutBack : Easing.OutQuart
                        easing.overshoot: 1.2
                    }
                }

                // Swallow clicks on the panel so they do not dismiss it.
                MouseArea {
                    anchors.fill: parent
                }

                StyledRect {
                    anchors.fill: parent
                    variant: "bg"
                    animateRadius: false
                    radius: win.openRadius
                    topLeftRadius: win.island || win.atBottom ? win.openRadius : 0
                    topRightRadius: win.island || win.atBottom ? win.openRadius : 0
                    bottomLeftRadius: win.island || !win.atBottom ? win.openRadius : 0
                    bottomRightRadius: win.island || !win.atBottom ? win.openRadius : 0
                    layer.enabled: true
                    layer.effect: Shadow {}
                }

                WallpapersTab {
                    id: tab
                    anchors.fill: parent
                    anchors.margins: 16
                    focus: true
                }
            }
        }
    }
}
