/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import shell.services as Ryoku
import "../../../ryoku"
import "../../../theme"
import "../../../primitives"
import "../../../services"
import "../../../modules/notifications"

Item {
    id: root

    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: true

    RyokuAdapter {}

    readonly property bool deferredToScene: Runtime.sceneMounted

    readonly property string iconSource: {
        var n = root.notification;
        if (!n) return "";
        if (String(n.appIcon || "").indexOf("material:") === 0) return n.appIcon;
        if (root.showImages && n.image) return Ryoku.Notifs.imageUrl(n.image, false);
        return n.appIcon ? Ryoku.Notifs.imageUrl(n.appIcon, true) : "";
    }

    readonly property var actionList: {
        var out = [];
        var n = root.notification;
        if (!n || !n.actions) return out;
        for (var i = 0; i < n.actions.length; ++i) {
            var a = n.actions[i];
            if (!a) continue;
            var label = String(a.text || a.label || a.identifier || "");
            if (label.length === 0) continue;
            out.push({ identifier: String(a.identifier || i), text: label, raw: a });
        }
        return out;
    }

    visible: !deferredToScene
    implicitWidth: deferredToScene ? 0 : (cardLoader.item ? cardLoader.item.implicitWidth * root.us : 0)
    implicitHeight: deferredToScene ? 0 : (cardLoader.item ? cardLoader.item.implicitHeight * root.us : 0)

    ValenBackdrop {
        id: mixBackdrop
        targetScreen: Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
        needed: !root.deferredToScene && root.visible && Settings.glassBlur && !Motion.reducedMotion
    }

    Loader {
        id: cardLoader
        active: !root.deferredToScene
        sourceComponent: NotificationCard {
            scale: root.us
            transformOrigin: Item.TopLeft
            notifId: root.notification ? String(root.notification.id) : ""
            appName: root.notification ? String(root.notification.appName || "") : ""
            summary: root.notification ? String(root.notification.summary || "") : ""
            body: root.notification ? String(root.notification.body || "") : ""
            timeStr: (root.notification && typeof Ryoku.Notifs.timeLabel === "function")
                ? String(Ryoku.Notifs.timeLabel(root.notification) || "") : ""
            actions: root.actionList
            urgency: root.notification ? Number(root.notification.urgency) : NotificationUrgency.Normal
            lifespanMs: root.lifespanMs > 0 ? root.lifespanMs : 5500
            iconSource: root.iconSource
            anchorSide: root.position === "Left" ? "left" : (root.position === "Center" ? "center" : "right")
            backdrop: mixBackdrop
            screenX: root.position === "Left" ? 12 : Math.max(0, mixBackdrop.screenW - implicitWidth - 12)
            screenY: 64

            onActivated: {
                if (!root.notification) return;
                var acts = root.notification.actions || [];
                var defAct = null;
                for (var i = 0; i < acts.length; ++i) {
                    if (acts[i].identifier === "default") { defAct = acts[i]; break; }
                }
                if (defAct) defAct.invoke();
                else Ryoku.Notifs.removePopup(root.notification);
            }
            onClosed: if (root.notification) Ryoku.Notifs.removePopup(root.notification)
            onDismissed: if (root.notification) Ryoku.Notifs.dismiss(root.notification)
            onActionInvoked: function(act) {
                if (act && act.raw && typeof act.raw.invoke === "function") act.raw.invoke();
                if (root.notification) Ryoku.Notifs.removePopup(root.notification);
            }
        }
    }
}
