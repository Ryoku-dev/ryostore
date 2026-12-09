import QtQuick

// Yu Card for RyoStore: the shell's notification host creates one for each
// popup. Face.qml is the repo's notifications/NotificationCard.qml, copied here
// by dev/notification-local.sh, so the card has one source.
Item {
    id: root

    required property var notification
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: true

    implicitHeight: face.implicitHeight

    Face {
        id: face
        objectName: "face"
        width: root.width
        notif: root.notification
        hosted: true
        compact: true
        us: root.us
        lifespanMs: root.lifespanMs
        showImages: root.showImages
        transformOrigin: root.position === "Left" ? Item.TopLeft
            : root.position === "Center" ? Item.Top : Item.TopRight
    }
}
