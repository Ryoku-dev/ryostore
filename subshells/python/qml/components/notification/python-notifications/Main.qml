// Python is based on Serpantinum by ilyamiro, AGPL-3.0-or-later.
// Ryoku adapter: one Serpantinum notification card (notifications/types/*.qml)
// in Ryoku's column. Ryoku keeps the server, the column and the lifespan; this
// builds the popup row Serpantinum's NotificationManager builds and stands in
// for the popup delegate the card expects. While Python's own bar is up, its
// popup window draws the banners and this card stays empty.
import QtQuick
import shell.services as Ryoku
import "../../.."

Item {
    id: root

    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: false

    readonly property bool ownBanners: Runtime.barActive

    function s(val) {
        return Math.round(val * Scaler.baseScale);
    }

    // What a card reads from its popup delegate (notifications/NotificationPopups.qml).
    readonly property bool isPopupContext: true
    readonly property var realNotif: root.notification
    readonly property var msgModel: root.row
    readonly property var actionArray: {
        try {
            return root.row && root.row.actionsJson ? JSON.parse(root.row.actionsJson) : [];
        } catch (e) {
            return [];
        }
    }
    function removeThisNotif() {
        if (root.notification) Ryoku.Notifs.removePopup(root.notification);
    }

    readonly property var row: {
        const n = root.notification;
        if (!n || n.id === undefined || n.id === null) return null;
        const base = NotificationManager.rowFor(n, n.id);
        const app = NotificationManager.resolveApp(n);
        return Object.assign({}, base, {
            "latestUid": n.id,
            "uidsJson": JSON.stringify([n.id]),
            "groupKey": app.groupKey,
            "displayName": app.displayName,
            "icon": app.icon || base.iconPath,
            "combinedBody": base.body,
            "messagesJson": JSON.stringify(base.body !== "" ? [base.body] : []),
            "messagesCount": 1
        });
    }

    implicitWidth: root.s(350)
    implicitHeight: !root.ownBanners && card.item ? card.item.implicitHeight : 0
    visible: !root.ownBanners

    Loader {
        id: card
        width: root.width
        active: !root.ownBanners && root.row !== null
        source: {
            const app = String(root.row?.appName ?? "").toLowerCase();
            if (app === "weather") return "../../../notifications/types/Weather.qml";
            if (app === "screenshot" || app === "screen recorder") return "../../../notifications/types/Screenshot.qml";
            return "../../../notifications/types/Default.qml";
        }
        onLoaded: {
            // Ryoku already sounded this notification.
            item._soundPlayed = true;
            item.model = root.row;
            item.root = root;
            item.delegateWrapper = root;
        }
    }

    Component.onCompleted: Runtime.acquire("notification")
    Component.onDestruction: Qt.callLater(function() { Runtime.release("notification"); })
}
