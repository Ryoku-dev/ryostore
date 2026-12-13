pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../../modules/components"
import "../../../modules/services"
import "../../../modules/widgets/powermenu"
import "../../../config"

// 0xta's power menu (upstream PowerMenu: one row of session keys) on Ryoku's
// power route (`ryoku-shell power`). With the whole 0xta desktop selected it
// opens inside the island, as upstream does. Otherwise the same row comes up
// on its own in an island-shaped panel at the island's edge of the chosen
// monitor. Every key runs through Ryoku's session actions: lock and suspend at
// once, log out, reboot and power off through the shell's confirmation dialog.
Scope {
    id: root

    // The island's open power menu, shown through Visibilities.
    readonly property bool inlineShown: Visibilities.currentActiveModule === "powermenu"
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
    function show(mon) {
        const name = (mon && mon.length) ? mon : root.focusedMonitor();
        if (Visibilities.opensInline("powermenu", name)) {
            root.openMon = "";
            Visibilities.openModule("powermenu", name);
            return;
        }
        closing.stop();
        root.drawMon = name;
        root.openMon = name;
    }
    function hide() {
        if (root.inlineShown)
            Visibilities.closeModule("powermenu");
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
            monitor: root.inlineShown ? Visibilities.lastFocusedScreen : root.openMon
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
            WlrLayershell.namespace: "ryoku:oxta-powermenu"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            readonly property bool atBottom: Config.notchPosition === "bottom"
            readonly property bool island: Config.notchTheme === "island"
            readonly property int openRadius: Config.roundness > 0 ? Config.roundness + 20 : 0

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
                width: Math.max(menu.implicitWidth + 32, 290)
                height: menu.implicitHeight + 32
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

                Keys.onEscapePressed: root.hide()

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

                PowerMenu {
                    id: menu
                    anchors.centerIn: parent
                    monitor: root.drawMon
                    focus: true
                    onItemSelected: root.hide()
                }
            }
        }
    }
}
