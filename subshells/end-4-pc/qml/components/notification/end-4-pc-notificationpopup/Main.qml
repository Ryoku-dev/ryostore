pragma ComponentBehavior: Bound

import QtQuick
import shell.services as Ryoku
import "../../../end4pc/modules/common"
import "../../../end4pc/modules/common/widgets"

// One end-4-PC notification popup card for Ryoku's notification column. Ryoku
// keeps the server and the column; the card is upstream's grouped popup with
// this single notification, in the object shape upstream's widgets read.
// Dismiss, timeout and actions go through the item's Notifications service,
// which forwards them to Ryoku's Notifs.
Item {
    id: root
    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: true

    readonly property var entry: {
        const n = root.notification;
        if (!n)
            return null;
        return {
            notificationId: n.id,
            notification: n,
            actions: (n.actions ?? []).map(a => ({ identifier: a.identifier, text: a.text })),
            popup: true,
            isTransient: n.hints?.transient ?? false,
            appIcon: n.appIcon ?? "",
            appName: n.appName ?? "",
            body: n.body ?? "",
            image: root.showImages ? (n.image ?? "") : "",
            summary: n.summary ?? "",
            time: Ryoku.Notifs.arrivalMs[n.id] ?? Date.now(),
            urgency: n.urgency !== undefined ? n.urgency.toString() : "normal",
            timer: null
        };
    }

    implicitWidth: Appearance.sizes.notificationPopupWidth ?? 400
    implicitHeight: list.contentHeight

    // A one-row list gives the card the delegate context (index, drag state)
    // upstream's NotificationGroup expects.
    StyledListView {
        id: list
        anchors.fill: parent
        interactive: false
        model: root.entry ? [root.entry] : []
        delegate: NotificationGroup {
            required property int index
            required property var modelData
            popup: true
            width: ListView.view.width
            notificationGroup: ({
                appName: modelData.appName,
                appIcon: modelData.appIcon,
                notifications: [modelData],
                time: modelData.time
            })
        }
    }
}
