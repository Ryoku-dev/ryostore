/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../services"

PanelWindow {
    id: stackWin

    property var targetScreen: null

    screen: targetScreen || (Quickshell.screens.length > 0 ? Quickshell.screens[0] : null)
    anchors {
        top: true
        right: true
    }
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    margins {
        top: 8
        right: 12
    }
    implicitWidth: 368
    implicitHeight: Math.min(540, Math.max(10, col.implicitHeight + 8))
    color: "transparent"

    WlrLayershell.namespace: "internet-angel-notifications"
    WlrLayershell.layer: WlrLayer.Overlay

    Column {
        id: col
        width: 360
        spacing: 8

        Repeater {
            model: NotificationService.popups.slice(0, 4)
            delegate: NotificationCard {
                required property var modelData
                width: 360
                appName: modelData ? String(modelData.appName || "") : ""
                summary: modelData ? String(modelData.summary || modelData.title || "") : ""
                body: modelData ? String(modelData.body || "") : ""
                onActivated: {
                    NotificationService.activateRaw(modelData);
                    NotificationService.removePopup(modelData);
                }
                onClosed: NotificationService.removePopup(modelData)
                onDismissed: NotificationService.dismiss(modelData)
                onActionInvoked: function(act) {
                    NotificationService.invokeRawAction(modelData, act);
                    NotificationService.removePopup(modelData);
                }
            }
        }
    }
}
