import QtQuick
import shell.services as Ryoku
import "../../../kit"

// Notifications wait behind the bell; a red triangle marks unread ones.
Item {
    id: root
    signal clicked()
    implicitWidth: Look.px(40); implicitHeight: Look.px(40)
    Dial { anchors.fill: parent; size: 40; icon: Ryoku.Notifs.dnd ? "notifications_off" : "notifications"; tip: "Notifications"; onClicked: root.clicked(); onAltClicked: Ryoku.Toggles.toggleDnd() }
    Alert { visible: Ryoku.Notifs.hasUnread; x: Look.px(24); y: -Look.px(3) }
}
