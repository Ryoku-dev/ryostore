import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// An open eye: something is unread and it is red. A closed one: do not disturb.
Item {
    id: root
    signal clicked()
    width: Look.px(28)
    Accessible.role: Accessible.Button; Accessible.name: I18n.tr("Control menu"); Accessible.onPressAction: root.clicked()
    Icon { anchors.centerIn: parent; size: 21; name: Ryoku.Notifs.dnd ? "visibility_off" : "visibility"; color: Ryoku.Notifs.hasUnread ? "#E0302F" : press.containsMouse ? Look.paper : Look.ash }
    Press { id: press; anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton; onActed: m => m && m.button === Qt.RightButton ? Ryoku.Toggles.toggleDnd() : root.clicked() }
}
