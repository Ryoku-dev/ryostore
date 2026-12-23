/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../../ryoku"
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
        if (root.showImages && n.image && typeof Ryoku.Notifs.imageUrl === "function")
            return Ryoku.Notifs.imageUrl(n.image, false);
        return (n.appIcon && typeof Ryoku.Notifs.imageUrl === "function")
            ? Ryoku.Notifs.imageUrl(n.appIcon, true) : "";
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

    Loader {
        id: cardLoader
        active: !root.deferredToScene
        sourceComponent: NotificationCard {
            scale: root.us
            transformOrigin: Item.TopLeft
            appName: root.notification ? String(root.notification.appName || "") : ""
            summary: root.notification ? String(root.notification.summary || "") : ""
            body: root.notification ? String(root.notification.body || "") : ""
            timeStr: (root.notification && typeof Ryoku.Notifs.timeLabel === "function")
                ? String(Ryoku.Notifs.timeLabel(root.notification) || "") : ""
            actions: root.actionList
            lifespanMs: root.lifespanMs > 0 ? root.lifespanMs : 5500
            iconSource: root.iconSource

            onActivated: {
                if (!root.notification) return;
                NotificationService.activateRaw(root.notification);
                Ryoku.Notifs.removePopup(root.notification);
            }
            onClosed: if (root.notification) Ryoku.Notifs.removePopup(root.notification)
            onDismissed: if (root.notification) Ryoku.Notifs.dismiss(root.notification)
            onActionInvoked: function(act) {
                if (root.notification) {
                    NotificationService.invokeRawAction(root.notification, act);
                    Ryoku.Notifs.removePopup(root.notification);
                }
            }
        }
    }
}
