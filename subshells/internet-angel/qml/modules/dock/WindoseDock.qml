/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

// Optional Windose 20 Floating Desktop Shortcut Strip (Stage-compatible Dock)
PanelWindow {
    id: dockWin

    property var targetScreen: null
    property bool hostManaged: false
    property bool hostVisible: true
    property bool forceReveal: false

    readonly property bool shouldShow: (hostManaged ? hostVisible : Settings.dockEnabled)
    readonly property bool revealed: !Settings.dockAutohide || forceReveal || hoverZone.containsMouse

    visible: shouldShow
    screen: targetScreen || (Quickshell.screens.length > 0 ? Quickshell.screens[0] : null)
    anchors { left: true }
    margins { left: 8 }
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0

    implicitWidth: revealed ? 66 : 8
    implicitHeight: Math.max(200, pinCol.implicitHeight + 48)
    color: "transparent"

    WlrLayershell.namespace: "internet-angel-dock"
    WlrLayershell.layer: WlrLayer.Top

    mask: Region { item: maskRect }

    Rectangle {
        id: maskRect
        x: 0
        y: 0
        width: dockWin.revealed ? dockWin.implicitWidth : 8
        height: dockWin.implicitHeight
        color: "transparent"
    }

    MouseArea {
        id: hoverZone
        anchors.fill: parent
        hoverEnabled: true
        propagateComposedEvents: true
    }

    WindoseWindow {
        visible: dockWin.revealed
        anchors.fill: parent
        title: "Apps"
        showMinimize: false
        showMaximize: false
        showClose: false
        showStatusBar: false

        Column {
            id: pinCol
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 6
            spacing: 6

            Repeater {
                model: DockService.pinnedIds
                delegate: WindoseButton {
                    required property string modelData
                    compact: true
                    implicitWidth: 38
                    implicitHeight: 38
                    iconSize: 22
                    iconSource: {
                        var e = AppService.findById(modelData);
                        return (e && e.icon) ? Quickshell.iconPath(e.icon, true)
                            : Qt.resolvedUrl("../../assets/icons/icon_desktop_internet.png");
                    }
                    onClicked: DockService.launchId(modelData)
                }
            }
        }
    }
}
