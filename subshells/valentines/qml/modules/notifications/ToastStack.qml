/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

PanelWindow {
    id: toastWin

    property var targetScreen: Runtime.targetScreen
    screen: targetScreen

    readonly property string pos: Settings.notificationPosition || "top-right"
    readonly property bool isBottom: pos.indexOf("bottom-") === 0
    readonly property bool isLeft: pos.indexOf("-left") > 0
    readonly property bool isCenter: pos.indexOf("-center") > 0
    readonly property bool isRight: !isLeft && !isCenter
    readonly property string sideName: isLeft ? "left" : (isCenter ? "center" : "right")

    readonly property int topClearance: (Settings.barVisible && Settings.barEdge === "top")
        ? (Dimens.barHeight + Dimens.chromeInset * 2)
        : Dimens.chromeInset
    readonly property int bottomClearance: (Settings.barVisible && Settings.barEdge === "bottom")
        ? (Dimens.barHeight + Dimens.chromeInset * 2)
        : (Settings.dockEnabled && !Settings.dockAutohide ? (Dimens.dockHeight + Dimens.chromeInset * 2) : (Dimens.chromeInset + 8))

    readonly property var orderedPopups: {
        var list = NotificationService.popups || [];
        if (!isBottom) return list;

        return list.slice().reverse();
    }

    visible: orderedPopups.length > 0 && !Runtime.controlCenterOpen
    anchors {
        top: !isBottom
        bottom: isBottom
        left: isLeft
        right: isRight
    }
    margins {
        top: !isBottom ? topClearance : 0
        bottom: isBottom ? bottomClearance : 0
        left: isLeft ? Dimens.chromeInset : 0
        right: isRight ? Dimens.chromeInset : 0
    }

    implicitWidth: 376
    implicitHeight: Math.max(1, stackCol.implicitHeight + 12)
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "valentines:notifications"
    WlrLayershell.layer: WlrLayer.Overlay

    ValenBackdrop {
        id: toastBackdrop
        targetScreen: toastWin.screen
        needed: toastWin.visible && Settings.glassBlur && !Motion.reducedMotion
    }

    readonly property real windowScreenX: {
        var sw = toastBackdrop.screenW > 0 ? toastBackdrop.screenW : (toastWin.screen ? toastWin.screen.width : 1920);
        if (isLeft) return Dimens.chromeInset;
        if (isCenter) return Math.round((sw - toastWin.implicitWidth) * 0.5);
        return Math.max(0, sw - toastWin.implicitWidth - Dimens.chromeInset);
    }

    readonly property real windowScreenY: {
        var sh = toastBackdrop.screenH > 0 ? toastBackdrop.screenH : (toastWin.screen ? toastWin.screen.height : 1080);
        if (!isBottom) return topClearance;
        return Math.max(0, sh - bottomClearance - toastWin.implicitHeight);
    }

    Column {
        id: stackCol
        anchors.horizontalCenter: toastWin.isCenter ? parent.horizontalCenter : undefined
        anchors.left: toastWin.isLeft ? parent.left : undefined
        anchors.right: toastWin.isRight ? parent.right : undefined
        y: 4
        spacing: 10

        Repeater {
            model: toastWin.orderedPopups

            NotificationCard {
                id: tCard
                required property var modelData
                notifId: modelData.id
                appName: modelData.appName
                summary: modelData.summary
                body: modelData.body
                timeStr: modelData.timeStr || modelData.time || ""
                iconSource: modelData.icon
                actions: modelData.actions || []
                urgency: modelData.urgency
                anchorSide: toastWin.sideName
                backdrop: toastBackdrop
                screenX: toastWin.windowScreenX + tCard.x
                screenY: toastWin.windowScreenY + stackCol.y + tCard.y
                onActivated: {
                    if (modelData.actions && modelData.actions.length > 0) {
                        NotificationService.invokeAction(modelData.id, modelData.actions[0]);
                    }
                    NotificationService.closePopup(modelData.id);
                }
                onClosed: NotificationService.closePopup(modelData.id)
                onDismissed: NotificationService.dismiss(modelData.id)
                onActionInvoked: function(act) {
                    NotificationService.invokeAction(modelData.id, act);
                    NotificationService.closePopup(modelData.id);
                }
            }
        }
    }
}
