// Nomarchy is based on Omarchy by 37signals LLC and Omarchy contributors, MIT.
// Ryoku adapter: Omarchy's notification card (plugins/notifications/Toast.qml)
// as Ryoku's notification component. Ryoku keeps the server, the column and
// the lifespan; this fills the card from the notification as Omarchy's
// service snapshots it (Store.snapshot) and answers its close, click and
// buttons. While the complete subshell's Host shows its own toasts, the card
// stays empty.
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import nomarchy
import nomarchy.Commons
import shell.services as Ryoku
import "../../../plugins/notifications" as Cards
import "../../../plugins/notifications/Store.js" as Store
import "../../../plugins/notifications/Security.js" as Security

Item {
    id: root

    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: false

    readonly property bool ownToasts: Runtime.hostShowsNotifications
    readonly property var row: root.notification ? root.rowFor(root.notification, Ryoku.Notifs.arrivalMs[root.notification.id]) : null

    implicitWidth: card.width
    implicitHeight: root.ownToasts || !root.row ? 0 : card.height
    visible: !root.ownToasts && root.row !== null

    // Ryoku times the popup, so the card's own countdown stays off (duration 0).
    function rowFor(n, arrivedMs) {
        const row = Store.snapshot(n, "ryoku-" + n.id, NotificationUrgency);
        row.ts = Number(arrivedMs || Date.now()) / 1000;
        return row;
    }

    // The sender's buttons, as the service offers them: its default action is
    // the click, and a "Settings" button is left out.
    readonly property var actions: {
        const list = root.notification && root.notification.actions ? root.notification.actions : [];
        const out = [];
        for (let i = 0; i < Math.min(list.length, Security.MAX_ACTIONS); i++) {
            const id = String(list[i].identifier || "");
            if (!id || id === "default" || id.length > Security.MAX_ACTION_ID) continue;
            const label = Security.bounded(String(list[i].text || id), Security.MAX_ACTION_LABEL);
            if (/^settings$/i.test(label) || /^settings$/i.test(id)) continue;
            out.push({ id: id, text: label });
        }
        return out;
    }

    function invoke(identifier) {
        const list = root.notification && root.notification.actions ? root.notification.actions : [];
        for (let i = 0; i < Math.min(list.length, Security.MAX_ACTIONS); i++) {
            if (String(list[i].identifier) !== identifier) continue;
            list[i].invoke();
            return true;
        }
        return false;
    }

    function finish(n) {
        if (n) Ryoku.Notifs.removePopup(n);
    }

    function activate() {
        const n = root.notification;
        if (!n) return;
        // Omarchy's own toasts carry a command to run in their hints.
        const argv = Security.parseExecArgv(root.row ? root.row.execArgv : "");
        if (argv) Util.execAppArgv(argv);
        else root.invoke("default");
        root.finish(n);
    }

    function runExec(index) {
        const n = root.notification;
        const list = Security.parseExecActions(root.row ? root.row.execActions : "");
        if (list && index >= 0 && index < list.length) Util.execAppArgv(list[index].argv);
        root.finish(n);
    }

    // Kept out of clipboard history and cleared after a minute if it is still
    // what is on the clipboard, as the service does; the code never sits in argv.
    function copyCode(code) {
        const value = String(code || "");
        if (!value || value.length > 64) return;
        Quickshell.execDetached({
            command: ["bash", "-c",
                "printf %s \"$NOMARCHY_CODE\" | wl-copy --sensitive || exit 0\n" +
                "sleep 60\n" +
                "[[ $(wl-paste --no-newline 2>/dev/null) == \"$NOMARCHY_CODE\" ]] && wl-copy --clear",
                "code-clear"],
            environment: { NOMARCHY_CODE: value }
        });
        // A card with one code is done once it is copied, after its tick shows.
        if (card.foundCodes.length <= 1) codeTaken.restart();
    }

    Timer {
        id: codeTaken
        interval: 900
        onTriggered: root.finish(root.notification)
    }

    Cards.Toast {
        id: card
        x: root.position === "Left" ? 0
            : root.position === "Center" ? Math.round((root.width - card.width) / 2)
            : root.width - card.width
        row: root.row || ({})
        actions: root.actions
        sole: true
        // The deck owns hover upstream; here the card's own area does, in
        // the coordinates the card reads it in.
        HoverHandler { id: hover }
        hovered: hover.hovered
        hoverX: hover.point.position.x + card.x
        hoverY: hover.point.position.y + card.y

        onDismissed: Ryoku.Notifs.dismiss(root.notification)
        onActivated: root.activate()
        onActionInvoked: function(identifier) {
            const n = root.notification;
            root.invoke(identifier);
            root.finish(n);
        }
        onExecInvoked: function(index) { root.runExec(index) }
        onCodeCopied: function(code) { root.copyCode(code) }
    }

    Component.onCompleted: Runtime.acquire("notification")
    Component.onDestruction: Runtime.release("notification")
}
