import QtQuick
import shell.services as Ryoku
import "../../../chroma" as C

// One CHROMA toast in Ryoku's notification column. Ryoku keeps the
// notification server, the column, Do Not Disturb (with its critical-alert
// rule) and the timing (CHROMA's bar hands its notification timeout to Ryoku);
// this draws upstream's toast card (NotificationToast) from the notification
// and dismisses it through Ryoku's Notifs. The card grows open as upstream's.
//
// CHROMA's "Notification toasts" switch (showNotificationToasts) off means, as
// upstream, no toast while the notification still reaches the history: the
// card draws nothing and takes this notification out of Ryoku's banner list
// (Notifs.removePopup), so no empty slot is held for its lifespan and Ryoku's
// notification centre still lists it. A transient notification has no history
// entry, so it is expired, as Ryoku's popup timer would have.
Item {
    id: root

    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: false

    readonly property bool suppressed: chroma.settingsStore.ready && !chroma.showNotificationToasts
    property bool released: false

    function release() {
        if (root.released || !root.suppressed || !root.notification) {
            return
        }

        root.released = true
        var n = root.notification
        Qt.callLater(function() {
            Ryoku.Notifs.removePopup(n)
            if (n.transient && typeof n.expire === "function") {
                n.expire()
            }
        })
    }

    onSuppressedChanged: root.release()
    Component.onCompleted: {
        root.release()
        // Upstream's toast started closed and grew open once shown.
        toast.showing = !root.suppressed && root.notification !== null
    }

    implicitWidth: Math.ceil(420 * root.us)
    implicitHeight: root.suppressed ? 0 : Math.ceil(toast.height * root.us)

    C.ChromaShell {
        id: chroma
    }

    C.NotificationToast {
        id: toast

        shell: chroma
        notification: root.notification
        showImages: root.showImages
        // Ryoku's column sets the width; upstream's card was 420 wide.
        width: root.width > 0 ? root.width / root.us : 420
        scale: root.us
        transformOrigin: Item.TopLeft
        onCloseClicked: Ryoku.Notifs.dismiss(root.notification)
    }
}
