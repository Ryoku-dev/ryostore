pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../../modules/components"
import "../../../modules/services"
import "../../../modules/widgets/launcher"
import "../../../config"

// Upstream's LauncherView (apps, then the clipboard and emoji prefix tabs) on
// its own, for when the 0xta island is not the one hosting it: an
// island-shaped panel at the island's edge of the chosen monitor, built on
// open and released after the close.
//
// It is one of Visibilities' active modules under its own name
// (`<owner>@<monitor>`), so upstream's dismissals (Escape, launching an app,
// copying an entry all call Visibilities.setActiveModule("")) and any other
// 0xta module opening close it, as they close the island upstream. The name
// is not one of the island's modules, so no island opens with it.
Scope {
    id: root

    // Which wrapper owns the window ("oxta-launcher", "oxta-clipboard").
    property string owner: ""
    property string openMon: ""
    property string drawMon: ""
    readonly property string moduleName: root.owner + "@" + root.openMon
    readonly property bool open: root.openMon !== "" && Visibilities.currentActiveModule === root.moduleName

    function present(mon) {
        Visibilities.openModule(root.owner + "@" + mon, mon);
        closing.stop();
        root.drawMon = mon;
        root.openMon = mon;
    }

    function dismiss() {
        if (root.open)
            Visibilities.closeModule(root.moduleName);
    }

    function screenFor(name) {
        for (const s of Quickshell.screens)
            if (s.name === name)
                return s;
        return Quickshell.screens.length > 0 ? Quickshell.screens[0] : null;
    }

    onOpenChanged: {
        if (root.open || root.openMon === "")
            return;
        root.openMon = "";
        closing.restart();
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
            WlrLayershell.namespace: "ryoku:" + root.owner
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            readonly property bool atBottom: Config.notchPosition === "bottom"
            readonly property bool island: Config.notchTheme === "island"
            readonly property int openRadius: Config.roundness > 0 ? Config.roundness + 20 : 0

            MouseArea {
                anchors.fill: parent
                onClicked: root.dismiss()
            }

            FocusScope {
                id: panel

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: win.atBottom ? undefined : parent.top
                anchors.bottom: win.atBottom ? parent.bottom : undefined
                anchors.topMargin: win.island ? 8 : 0
                anchors.bottomMargin: win.island ? 8 : 0
                // Upstream's Notch pads an open view by 16 on every side.
                width: Math.max(view.implicitWidth + 32, 290)
                height: view.implicitHeight + 32
                focus: true

                opacity: root.open ? 1 : 0
                scale: root.open ? 1 : 0.9
                transformOrigin: win.atBottom ? Item.Bottom : Item.Top

                Behavior on width {
                    enabled: Config.animDuration > 0
                    NumberAnimation {
                        duration: Config.animDuration
                        easing.type: Easing.OutQuart
                    }
                }
                Behavior on height {
                    enabled: Config.animDuration > 0
                    NumberAnimation {
                        duration: Config.animDuration
                        easing.type: Easing.OutQuart
                    }
                }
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

                LauncherView {
                    id: view
                    anchors.fill: parent
                    anchors.margins: 16
                    focus: true
                    clip: true
                }

                Component.onCompleted: Qt.callLater(() => view.forceActiveFocus())
            }
        }
    }
}
